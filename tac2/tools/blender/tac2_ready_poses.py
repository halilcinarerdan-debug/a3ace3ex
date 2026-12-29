"""
TAC 2 - hazir pozisyonlari (low ready / high ready) icin Blender yardimcisi.

Ne yapar:
  1. Armature'un o anki durusunu TEMEL (baseline) olarak kaydeder (vanilla tufek / tabanca bosta
     animasyonunun bir karesini Object Builder ile ice aktardiktan sonra).
  2. Sanatci pozu elle verir; "capture" kemik donusunu temelden FARK (delta) olarak yakalar ve
     tac2_poses.json dosyasina yazar. Eksen yonleri rig'e bagli oldugu icin sayilari tahminle
     yazmak yerine pozu Blender'da gozle verip yakalamak tasarim karari.
  3. "bake" her poz icin ayri bir Blender action'i uretir (onizleme / elle disa aktarma icin; export bunu GEREKTIRMEZ).
  4. "export" pozu uygular ve Object Builder'in a3ob.export_rtm operatoruyle TEK KARELIK STATIK POZ olarak yazar
     (operator adi ve ozellikleri Object Builder kaynak kodundan dogrulandi; iskelet tanimi sart).

Bes cikti (adlar config ile BIREBIR ayni olmali, tac2/addons/ready/CfgMoves.hpp):
  ready_low_rifle, ready_high_rifle, ready_low_pistol, ready_high_pistol, ready_exit

Kullanim (Blender icinde: Scripting sekmesi > bu dosyayi ac > Run Script; ya da N paneli "TAC2" sekmesi):
  baseline   : armature Pose Mode'da, temel durus verilmisken "Temel kaydet"
  poz ver    : kemikleri elle dondur
  capture    : "Poz yakala" (ad sec)
  bake       : "Hepsini pisir"
  export     : "RTM yaz" (Object Builder gerekir)

Komut satiri (arka planda):
  blender dosya.blend -b -P tac2_ready_poses.py -- --armature ARMATUR_ADI --bake --export CIKIS_KLASORU
  (--list-bones kemik adlarini ve eksik olanlari listeler)

Not: Bu betik Arma 3 Object Builder'a bagimli degildir (yalnizca "export" adimi icin gerekir).
"""

import json
import os
import sys

try:
    import bpy
    from mathutils import Euler, Matrix
    from math import radians, degrees
except ImportError:  # Blender disinda: yalnizca sabitler ve json okunabilir
    bpy = None

# --------------------------------------------------------------------------------------
# Sabitler
# --------------------------------------------------------------------------------------

# Arma 3 piyade iskeletindeki (OFP2_ManSkeleton) kol / govde kemikleri. Adlar buyuk-kucuk harfe
# duyarsiz eslenir. Gesture maskesi ("handsWeapon") yalnizca kol / elleri etkiler; omurga kemikleri
# omuz ve govde durusu icin dahil.
ARM_BONES = [
    "Spine", "Spine1", "Spine2", "Spine3", "Neck", "Head",
    "LeftShoulder", "LeftArm", "LeftArmRoll", "LeftForeArm", "LeftForeArmRoll", "LeftHand",
    "RightShoulder", "RightArm", "RightArmRoll", "RightForeArm", "RightForeArmRoll", "RightHand",
]

# Her poz: {kemik: (x, y, z) derece} - TEMELE gore yerel (kemik uzayi) donus FARKI.
# Buradaki sayilar YER TUTUCUDUR (eksen yonleri rig'e gore degisir): pozu gozle verip "capture" ile degistir.
DEFAULT_POSES = {
    "ready_low_rifle": {
        "Spine1": (4, 0, 0), "Spine2": (4, 0, 0),
        "RightArm": (28, 0, 0), "RightForeArm": (8, 0, 0),
        "LeftArm": (34, 0, 0), "LeftForeArm": (6, 0, 0),
    },
    "ready_high_rifle": {
        "Spine1": (-3, 0, 0), "Spine2": (-3, 0, 0),
        "RightArm": (-32, 0, 0), "RightForeArm": (-14, 0, 0),
        "LeftArm": (-38, 0, 0), "LeftForeArm": (-12, 0, 0),
    },
    "ready_low_pistol": {
        "RightArm": (30, 0, 0), "RightForeArm": (6, 0, 0),
        "LeftArm": (30, 0, 0), "LeftForeArm": (6, 0, 0),
    },
    "ready_high_pistol": {
        "RightArm": (-30, 0, 0), "RightForeArm": (-16, 0, 0),
        "LeftArm": (-30, 0, 0), "LeftForeArm": (-16, 0, 0),
    },
    # Cikis: temel durus (delta yok). Config'te kisa, dongusuz jest olarak oynar.
    "ready_exit": {},
}

POSE_NAMES = list(DEFAULT_POSES.keys())
HOLD_FRAMES = (1, 2)  # tutma pozu: ayni iki kare (dongulu jest)
BASELINE_PROP = "tac2_baseline"


# --------------------------------------------------------------------------------------
# Yardimcilar
# --------------------------------------------------------------------------------------

def _json_path():
    if bpy and bpy.data.filepath:
        return os.path.join(os.path.dirname(bpy.data.filepath), "tac2_poses.json")
    return os.path.join(os.getcwd(), "tac2_poses.json")


def load_poses(path=None):
    """tac2_poses.json varsa onu, yoksa varsayilan yer tutuculari dondurur."""
    path = path or _json_path()
    poses = {k: dict(v) for k, v in DEFAULT_POSES.items()}
    if os.path.isfile(path):
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
        for name, bones in data.items():
            poses[name] = {b: tuple(v) for b, v in bones.items()}
    return poses


def save_poses(poses, path=None):
    path = path or _json_path()
    with open(path, "w", encoding="utf-8") as f:
        json.dump({k: {b: list(v) for b, v in bones.items()} for k, bones in poses.items()}, f, indent=2, ensure_ascii=False)
    return path


def find_bone(arm, name):
    """Pose kemigini buyuk-kucuk harfe duyarsiz bulur; yoksa None."""
    low = name.lower()
    for pb in arm.pose.bones:
        if pb.name.lower() == low:
            return pb
    return None


def missing_bones(arm):
    return [b for b in ARM_BONES if find_bone(arm, b) is None]


def pick_armature(name=None):
    if name:
        obj = bpy.data.objects.get(name)
        if obj is None or obj.type != "ARMATURE":
            raise RuntimeError("Armature bulunamadi: %s" % name)
        return obj
    obj = bpy.context.view_layer.objects.active
    if obj is not None and obj.type == "ARMATURE":
        return obj
    arms = [o for o in bpy.data.objects if o.type == "ARMATURE"]
    if len(arms) == 1:
        return arms[0]
    raise RuntimeError("Armature secilemedi: birini aktif yap ya da --armature ile ad ver (%d armature var)." % len(arms))


# --------------------------------------------------------------------------------------
# Tam armature (eksik pivotlari tahmin ederek)
# --------------------------------------------------------------------------------------
# Neden: Object Builder "Import Armature" yalnizca modelin Memory LOD'unda pivotu olan kemikleri kurar ve pivotu
# olmayan bir kemigin tum alt zincirini atlar. Arma 3 Samples karakter modelinde iskeletin (OFP2_ManSkeleton, 103 kemik)
# yalnizca 23'unun pivotu var (Spine, Spine1, Spine2, LeftArm, RightArm, roller, parmaklar, yuz yok). Ustelik ikili (BMTR)
# animasyonu duz RTM'e cevirirken Object Builder armature'un TAM hiyerarsisini kullanir. Bu bolum eksik pivotlari tahmin eder.
#
# Tahmin kurali (A): eksik kemik, iki bilinen kemik arasindaki zincirdeyse dogrusal ara deger
#   (Spine/Spine1/Spine2: Pelvis -> Spine3; LeftArm / LeftArmRoll: LeftShoulder -> LeftForeArm; bacak rolleri, neck1 ...).
# Kural (B): altinda bilinen kemik olmayanlar (parmak, yuz, ayak ucu) ebeveyn pivotunun biraz ilerisine (varsayilan 3 cm).
# Sonuc TAHMINdir (birkac santim sapabilir); poz onizleme icin yeterli, nihai dogrulama oyunda.

MISSING_STEP = 0.03  # metre, kural (B)
# Kontrol / proxy kemikleri (silah, roketatar, kamera): konumlari bilinen ama anatomik zincirin parcasi degil; ara deger icin BAGLAYICI sayilmazlar
NOT_ANCHORS = {"weapon", "launcher", "camera"}
# Bu modelin Memory LOD'unda bazi kemik adli secimler BIRDEN COK nokta icerir ve ilk nokta kemik pivotu degildir
# (Samples A3_character_example.p3d, dosyadan okundu):
#   Head      -> [BubblesEffect, BubblesDir, pilot] (ilk nokta yuzun onundeki baloncuk efekti noktasi: kafa kemigi one kayardi;
#                head_axis ise boyunla ayni yerde. Kafa pivotu boyun ile goz noktasi (pilot) arasindan hesaplanir, bkz. memory_pivots)
#   LeftFoot  -> [footstepL (zemin izi, z=-1.01), lankle (bilek, z=-0.90)] ve ayni sekilde RightFoot
# Bu yuzden pivot, kemigin KENDI ADLI noktasindan (varsa) alinir: {kemik: nokta}
POINT_ALIASES = {"leftfoot": "lankle", "rightfoot": "rankle"}


def _lc(s):
    return s.lower() if s else ""


def _sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def _add(a, b):
    return (a[0] + b[0], a[1] + b[1], a[2] + b[2])


def _mul(a, k):
    return (a[0] * k, a[1] * k, a[2] * k)


def _len(a):
    return (a[0] ** 2 + a[1] ** 2 + a[2] ** 2) ** 0.5


def estimate_pivots(bones, known):
    """bones: [(ad, ebeveyn_ad)] HIYERARSIK sirada; known: {kucuk_harf_ad: (x, y, z)}.
    Dondurur: ({kucuk_harf_ad: (x, y, z)} tum kemikler icin, {kucuk_harf_ad: "bilinen" | "ara_deger" | "ileri"})."""
    parent, children, order = {}, {}, []
    for name, par in bones:
        n, p = _lc(name), _lc(par)
        parent[n] = p
        children.setdefault(p, []).append(n)
        order.append(n)

    pos = {n: tuple(known[n]) for n in order if n in known}
    how = {n: "bilinen" for n in pos}

    def nearest_known_descendant(n):
        frontier, depth = list(children.get(n, [])), 1
        while frontier:
            hit = [c for c in frontier if c in known and c not in NOT_ANCHORS]
            if hit:
                return hit[0], depth
            frontier = [g for c in frontier for g in children.get(c, [])]
            depth += 1
        return None, 0

    # Kural A
    for n in order:
        if n in pos:
            continue
        up, k = parent.get(n, ""), 1
        while up and up not in known:
            up, k = parent.get(up, ""), k + 1
        down, m = nearest_known_descendant(n)
        if up and down:
            t = k / float(k + m)
            pos[n] = _add(known[up], _mul(_sub(known[down], known[up]), t))
            how[n] = "ara_deger"

    # Kural B (hiyerarsik sirada: ebeveyn konumu once hazir)
    for n in order:
        if n in pos:
            continue
        par = parent.get(n, "")
        base = pos.get(par, (0.0, 0.0, 0.0))
        gp = parent.get(par, "")
        d = _sub(base, pos[gp]) if gp in pos else (0.0, 0.0, 1.0)
        if _len(d) < 1e-4:
            d = (0.0, 0.0, 1.0)
        pos[n] = _add(base, _mul(d, MISSING_STEP / _len(d)))
        how[n] = "ileri"

    return pos, how


def memory_pivots(obj):
    """Memory LOD nesnesinin kemik adli vertex gruplarindan pivot noktalari: grubun ILK kosesi (en dusuk indeks), dunya uzayi.
    Object Builder'in kendi armature ice aktarmasi da seciminin ilk kosesini kullanir (bazi gruplar eksen cifti gibi birden cok kose icerir)."""
    names = {vg.index: vg.name.lower() for vg in obj.vertex_groups}
    pivots = {}
    for v in obj.data.vertices:
        for g in v.groups:
            nm = names.get(g.group)
            if nm is not None and nm not in pivots:
                w = obj.matrix_world @ v.co
                pivots[nm] = (w.x, w.y, w.z)
    for bone, point in POINT_ALIASES.items():
        if point in pivots:
            pivots[bone] = pivots[point]
    # Kafa: boynun tepesi ile goz noktasi arasinin yarisi yukarida; ileri-geri (y) boyunla ayni, yani kafa one kaymaz
    if "neck" in pivots and "pilot" in pivots:
        n, e = pivots["neck"], pivots["pilot"]
        pivots["head"] = (n[0], n[1], n[2] + 0.5 * (e[2] - n[2]))
    return pivots


def find_memory_object():
    cands = [o for o in bpy.data.objects if o.type == "MESH" and o.name.lower().startswith("memory") and len(o.vertex_groups) > 0]
    if not cands:
        raise RuntimeError("Memory LOD nesnesi bulunamadi: once karakter modelini (.p3d) ice aktar.")
    return cands[0]


def skeleton_from_scene(index=0):
    """Object Builder'in sahnedeki iskelet tanimi: [(kemik, ebeveyn)] (Rigging paneli > Add OFP2_ManSkeleton)."""
    props = getattr(bpy.context.scene, "a3ob_rigging", None)
    if props is None or len(props.skeletons) == 0:
        raise RuntimeError("Iskelet tanimi yok: Rigging paneli > Skeleton Specials > Add OFP2_ManSkeleton.")
    sk = props.skeletons[index]
    return sk.name, [(b.name, b.parent) for b in sk.bones]


def build_full_armature(name, bones, pivots):
    """Tum kemikleri pivotlariyla kurar (Object Builder'in armature insasiyla ayni mantik: kuyruk = cocuklarin ortalamasi,
    yaprak kemik = +Z, tek cocuk ebeveyne bagli). Dondurur: armature nesnesi."""
    from mathutils import Vector

    lc_pos = {n: Vector(p) for n, p in pivots.items()}
    kids = {}
    for b, p in bones:
        kids.setdefault(_lc(p), []).append(b)

    arm_data = bpy.data.armatures.new(name)
    obj = bpy.data.objects.new(name, arm_data)
    bpy.context.view_layer.active_layer_collection.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")

    for b, p in bones:
        eb = arm_data.edit_bones.new(b)
        eb.head = lc_pos[_lc(b)]
        ch = kids.get(_lc(b), [])
        if ch:
            tail = sum((lc_pos[_lc(c)] for c in ch), Vector()) / len(ch)
        else:
            sib = kids.get(_lc(p), [])
            if len(sib) == 1 and _lc(p) in lc_pos:
                tail = eb.head + Vector((0, 0, 1)) * (lc_pos[_lc(b)] - lc_pos[_lc(p)]).length
            else:
                tail = eb.head + Vector((0, 0, 0.2))
        if (tail - eb.head).length < 0.005:
            tail = eb.head + Vector((0, 0, 0.05))
        eb.tail = tail

    for b, p in bones:
        if p:
            eb = arm_data.edit_bones[b]
            eb.parent = arm_data.edit_bones[p]
            if len(kids.get(_lc(p), [])) == 1:
                eb.use_connect = True

    bpy.ops.object.mode_set(mode="OBJECT")
    return obj


def rebuild_armature_from_scene(skeleton_index=0):
    """Sahnedeki iskelet tanimi + Memory LOD pivotlari + tahmin -> tam armature. Dondurur: (obj, rapor_metni)."""
    name, bones = skeleton_from_scene(skeleton_index)
    known = memory_pivots(find_memory_object())
    pivots, how = estimate_pivots(bones, known)
    obj = build_full_armature(name, bones, pivots)
    sayac = {}
    for v in how.values():
        sayac[v] = sayac.get(v, 0) + 1
    return obj, "%d kemik: %s" % (len(bones), ", ".join("%s %d" % (k, v) for k, v in sorted(sayac.items())))


# --------------------------------------------------------------------------------------
# Temel (baseline), poz uygulama, yakalama
# --------------------------------------------------------------------------------------

def save_baseline(arm):
    """Tum pose kemiklerinin matrix_basis degerini armature uzerine JSON olarak yazar (donus modundan bagimsiz)."""
    data = {pb.name: [list(row) for row in pb.matrix_basis] for pb in arm.pose.bones}
    arm[BASELINE_PROP] = json.dumps(data)
    return len(data)


def _baseline(arm):
    raw = arm.get(BASELINE_PROP)
    if not raw:
        raise RuntimeError("Temel kaydedilmemis: once temel durusu verip 'Temel kaydet'.")
    return {name: Matrix(rows) for name, rows in json.loads(raw).items()}


def reset_to_baseline(arm):
    base = _baseline(arm)
    for pb in arm.pose.bones:
        if pb.name in base:
            pb.matrix_basis = base[pb.name]


def apply_pose(arm, pose):
    """Temele donup pose={kemik: (x, y, z derece)} farklarini yerel olarak uygular."""
    reset_to_baseline(arm)
    base = _baseline(arm)
    applied, skipped = [], []
    for bone, rot in pose.items():
        pb = find_bone(arm, bone)
        if pb is None:
            skipped.append(bone)
            continue
        delta = Euler([radians(a) for a in rot], "XYZ").to_matrix().to_4x4()
        pb.matrix_basis = base[pb.name] @ delta
        applied.append(bone)
    return applied, skipped


def capture(arm, name):
    """Armature'un o anki durusunu temele gore FARK olarak yakalar ve JSON'a yazar (yalnizca donusu degismis kemikler)."""
    base = _baseline(arm)
    pose = {}
    for pb in arm.pose.bones:
        b = base.get(pb.name)
        if b is None:
            continue
        delta = (b.inverted() @ pb.matrix_basis).to_3x3().to_euler("XYZ")
        vals = tuple(round(degrees(a), 3) for a in delta)
        if any(abs(v) > 0.01 for v in vals):
            pose[pb.name] = vals
    poses = load_poses()
    poses[name] = pose
    return save_poses(poses), pose


# --------------------------------------------------------------------------------------
# Pisirme (action uretme)
# --------------------------------------------------------------------------------------

def _key_all(pb, frame):
    pb.keyframe_insert("location", frame=frame)
    mode = pb.rotation_mode
    if mode == "QUATERNION":
        pb.keyframe_insert("rotation_quaternion", frame=frame)
    elif mode == "AXIS_ANGLE":
        pb.keyframe_insert("rotation_axis_angle", frame=frame)
    else:
        pb.keyframe_insert("rotation_euler", frame=frame)


def bake(arm, names=None):
    """Her poz icin tutma action'i uretir (1. ve 2. kare ayni). Eskisi varsa uzerine yazar. Dondurur: [action adi]."""
    poses = load_poses()
    names = names or POSE_NAMES
    if arm.animation_data is None:
        arm.animation_data_create()
    made = []
    for name in names:
        if name not in poses:
            raise RuntimeError("Tanimsiz poz: %s" % name)
        old = bpy.data.actions.get(name)
        if old is not None:
            arm.animation_data.action = None
            bpy.data.actions.remove(old)
        action = bpy.data.actions.new(name)
        arm.animation_data.action = action
        _, skipped = apply_pose(arm, poses[name])
        if skipped:
            print("[TAC2] %s: kemik yok, atlandi: %s" % (name, ", ".join(skipped)))
        for frame in HOLD_FRAMES:
            for pb in arm.pose.bones:
                _key_all(pb, frame)
        action.use_fake_user = True
        made.append(name)
    reset_to_baseline(arm)
    arm.animation_data.action = None
    return made


# --------------------------------------------------------------------------------------
# RTM disa aktarma
# --------------------------------------------------------------------------------------

def discover_rtm_exporter():
    """Object Builder'in RTM dislama operatorunu (adi dogrulanamadi) bpy.ops icinde arar. Dondurur: [(kategori, ad)]."""
    # Object Builder kaynak kodundan dogrulandi: bpy.ops.a3ob.export_rtm (filepath, static_pose, skeleton_index, ...)
    if hasattr(bpy.ops, "a3ob") and "export_rtm" in dir(bpy.ops.a3ob):
        return [("a3ob", "export_rtm")]
    found = []
    for cat in dir(bpy.ops):
        if cat.startswith("_"):
            continue
        ops = getattr(bpy.ops, cat)
        for op in dir(ops):
            low = op.lower()
            if "rtm" in low and "export" in low:
                found.append((cat, op))
    return found


def export_rtm(arm, name, out_dir):
    """Pozu uygular ve TEK KARELIK STATIK POZ olarak RTM yazar (Object Builder: static_pose). Action pisirmek gerekmez.
    Object Builder disa aktarmasi icin sahnede bir iskelet tanimi (Import Skeletons) sart. Dondurur: (basarili, mesaj)."""
    poses = load_poses()
    if name not in poses:
        return False, "tanimsiz poz: %s" % name
    found = discover_rtm_exporter()
    path = os.path.join(out_dir, name + ".rtm")
    if len(found) != 1:
        return False, (
            "RTM dislama operatoru otomatik bulunamadi (%d aday: %s). Elle: pozu uygula (Onizle), "
            "File > Export > Arma 3 animation (.rtm) penceresinde 'Static Pose' isaretli, '%s' olarak kaydet."
            % (len(found), found, path)
        )
    apply_pose(arm, poses[name])
    cat, op = found[0]
    os.makedirs(out_dir, exist_ok=True)
    kwargs = {"filepath": path}
    if (cat, op) == ("a3ob", "export_rtm"):
        kwargs.update(static_pose=True, skeleton_index=0)
    try:
        getattr(getattr(bpy.ops, cat), op)(**kwargs)
    except Exception as exc:
        return False, "operator %s.%s hata verdi: %s (iskelet tanimi yuklu mu, armature aktif mi?)" % (cat, op, exc)
    finally:
        reset_to_baseline(arm)
    return os.path.isfile(path), path


# --------------------------------------------------------------------------------------
# Arayuz (N paneli) - yalnizca arka planda DEGILKEN kaydedilir
# --------------------------------------------------------------------------------------

def _make_ui():
    class TAC2_OT_armature(bpy.types.Operator):
        bl_idname = "tac2.build_armature"
        bl_label = "Tam armature kur (eksik pivotlari tahminle)"

        def execute(self, context):
            try:
                obj, rapor = rebuild_armature_from_scene()
            except RuntimeError as exc:
                self.report({"ERROR"}, str(exc))
                return {"CANCELLED"}
            self.report({"INFO"}, "%s: %s" % (obj.name, rapor))
            return {"FINISHED"}

    class TAC2_OT_baseline(bpy.types.Operator):
        bl_idname = "tac2.baseline"
        bl_label = "Temel kaydet"

        def execute(self, context):
            n = save_baseline(pick_armature())
            self.report({"INFO"}, "%d kemik temele yazildi" % n)
            return {"FINISHED"}

    class TAC2_OT_preview(bpy.types.Operator):
        bl_idname = "tac2.preview"
        bl_label = "Onizle"
        pose: bpy.props.EnumProperty(items=[(n, n, "") for n in POSE_NAMES])

        def execute(self, context):
            apply_pose(pick_armature(), load_poses().get(self.pose, {}))
            return {"FINISHED"}

    class TAC2_OT_capture(bpy.types.Operator):
        bl_idname = "tac2.capture"
        bl_label = "Poz yakala"
        pose: bpy.props.EnumProperty(items=[(n, n, "") for n in POSE_NAMES])

        def execute(self, context):
            path, pose = capture(pick_armature(), self.pose)
            self.report({"INFO"}, "%s: %d kemik -> %s" % (self.pose, len(pose), path))
            return {"FINISHED"}

    class TAC2_OT_bake(bpy.types.Operator):
        bl_idname = "tac2.bake"
        bl_label = "Hepsini pisir"

        def execute(self, context):
            made = bake(pick_armature())
            self.report({"INFO"}, "%d action uretildi" % len(made))
            return {"FINISHED"}

    class TAC2_OT_export(bpy.types.Operator):
        bl_idname = "tac2.export"
        bl_label = "RTM yaz"
        directory: bpy.props.StringProperty(subtype="DIR_PATH", default="//rtm/")

        def execute(self, context):
            arm = pick_armature()
            out = bpy.path.abspath(self.directory)
            for name in POSE_NAMES:
                ok, msg = export_rtm(arm, name, out)
                print("[TAC2] %s: %s" % (name, msg))
                if not ok:
                    self.report({"WARNING"}, msg)
                    return {"CANCELLED"}
            return {"FINISHED"}

    class TAC2_PT_panel(bpy.types.Panel):
        bl_label = "TAC2 hazir pozisyonlar"
        bl_idname = "TAC2_PT_panel"
        bl_space_type = "VIEW_3D"
        bl_region_type = "UI"
        bl_category = "TAC2"

        def draw(self, context):
            col = self.layout.column(align=True)
            col.operator("tac2.build_armature")
            col.operator("tac2.baseline")
            for n in POSE_NAMES:
                row = col.row(align=True)
                row.label(text=n)
                row.operator("tac2.preview", text="Onizle").pose = n
                row.operator("tac2.capture", text="Yakala").pose = n
            col.operator("tac2.bake")
            col.operator("tac2.export")

    return [TAC2_OT_armature, TAC2_OT_baseline, TAC2_OT_preview, TAC2_OT_capture, TAC2_OT_bake, TAC2_OT_export, TAC2_PT_panel]


_UI_CLASSES = []


def register_ui():
    global _UI_CLASSES
    unregister_ui()
    _UI_CLASSES = _make_ui()
    for c in _UI_CLASSES:
        bpy.utils.register_class(c)


def unregister_ui():
    global _UI_CLASSES
    for c in reversed(_UI_CLASSES):
        try:
            bpy.utils.unregister_class(c)
        except RuntimeError:
            pass
    _UI_CLASSES = []


# --------------------------------------------------------------------------------------
# Komut satiri
# --------------------------------------------------------------------------------------

def main(argv):
    import argparse

    ap = argparse.ArgumentParser(prog="tac2_ready_poses")
    ap.add_argument("--armature", help="Armature nesnesinin adi (verilmezse aktif / tek armature)")
    ap.add_argument("--list-bones", action="store_true", help="Beklenen kol kemiklerini ve eksikleri yazdir")
    ap.add_argument("--save-baseline", action="store_true", help="O anki durusu temel olarak kaydet")
    ap.add_argument("--bake", action="store_true", help="Besi pozu action olarak pisir")
    ap.add_argument("--export", metavar="KLASOR", help="Pisirilen action'lari RTM olarak yaz (Object Builder gerekir)")
    args = ap.parse_args(argv)

    arm = pick_armature(args.armature)

    if args.list_bones:
        miss = missing_bones(arm)
        print("[TAC2] armature: %s | kemik sayisi: %d" % (arm.name, len(arm.pose.bones)))
        print("[TAC2] eksik beklenen kemikler: %s" % (miss if miss else "yok"))

    if args.save_baseline:
        print("[TAC2] temel kaydedildi: %d kemik" % save_baseline(arm))

    if args.bake:
        print("[TAC2] pisirildi: %s" % ", ".join(bake(arm)))

    if args.export:
        rc = 0
        for name in POSE_NAMES:
            ok, msg = export_rtm(arm, name, args.export)
            print("[TAC2] %s: %s" % (name, msg))
            rc |= 0 if ok else 1
        return rc
    return 0


if bpy is not None:
    if "--" in sys.argv and bpy.app.background:
        sys.exit(main(sys.argv[sys.argv.index("--") + 1:]))
    elif not bpy.app.background:
        register_ui()
        print("[TAC2] panel hazir: 3D gorunum > N > TAC2")
