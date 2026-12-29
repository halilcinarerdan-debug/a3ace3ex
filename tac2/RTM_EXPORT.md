# RTM üretme ve dışa aktarma

> Object Builder (Blender) belgelerine bu oturumdan erişilemedi (ağ izin listesi); menü yolları ve operatör adları **hafızadandır** ve
> işaretlenmiştir. Betik bu yüzden operatörü kendisi arar ve bulamazsa elle adımları yazdırır.

## Gerekenler

- **Blender** (betik 5.0.1'de denendi; eski sürümler denenmedi) + **Arma 3 Object Builder for Blender** eklentisi (RTM içe / dışa aktarma).
- **Arma 3 Tools** (Binarize), oyunun çıkarılmış verisi `P:\a3`.
- Vanilla **tüfek bosta animasyonu** (ve tabanca için bir tabanca bosta animasyonu), temel durus olarak.

## 1. Temel durusu hazirla (Object Builder kaynak koduyla dogrulandi)

Object Builder, RTM'i **yalnizca bir iskelet tanimi yukluyken** disa aktarir ve RTM'i **aktif armature**'a aktarir. Sirayla:

1. **Iskelet tanimi**: model.cfg ARAMAYA GEREK YOK (vanilla asker iskeleti model.cfg dosyasinda durmuyor). Object Builder'da hazir dugme var:
   3B gorunumde `N` paneli > **Object Builder** sekmesi > **Rigging** paneli > **Skeleton Specials** menusu > **Add OFP2_ManSkeleton**
   (Object Builder kaynak kodunda `a3ob.rigging_skeletons_ofp2manskeleton`). Listede `OFP2_ManSkeleton` gorunmeli. `Validate For RTM` ile dogrulayabilirsin.
2. **Armature**: `File > Import > Arma 3 armature` (kaynak kodda `a3ob.import_armature`, etiketi "Import Pivots"), bir **pivot `.p3d`** ister ve iskeletle eslestirir:
   Memory LOD'daki, kemik adini tasiyan secimlerin ilk noktasini pivot olarak alir. Pivotu olmayan kemikler yer tutucu konuma konur.
   **Object Builder yalnizca MLOD (acik) P3D okur; oyunun vanilla `.p3d` dosyalari ikilidir (ODOL), onlari OKUYAMAZ.** Elinde kemik adli Memory secimleri olan
   bir MLOD karakter modeli (ornegin kiyafet projen ya da Arma 3 Samples icindeki bir karakter) gerekir. Klasorde MLOD olanlari bulmak icin (salt okunur):

   `Get-ChildItem "KLASOR" -Recurse -Filter *.p3d | Where-Object { $fs=[IO.File]::OpenRead($_.FullName); $b=New-Object byte[] 4; [void]$fs.Read($b,0,4); $fs.Close(); [Text.Encoding]::ASCII.GetString($b) -eq 'MLOD' } | Select-Object -ExpandProperty FullName`

3. Armature'u **aktif yap** (Pose Mode'a gec), sonra `File > Import > Arma 3 animation (.rtm)`: oyundan aldigin **tufek** dosyasi
   `amovpercmstpsraswrfldnon.rtm` (yol: `a3\anims_f\data\anim\sdr\mov\erc\stp\ras\rfl\`). Ayarlar: **Apply Motion** acik, **Mute Constraints** acik,
   **Make Active** acik, Mapping Method **Direct**.
4. Zaman cizelgesinde ilk kareye gel; bu tufekli duran temel durustur. Betikte `Temel kaydet`.
5. Tabanca pozlari icin ayni islemi `amovpercmstpsraswpstdnon.rtm` ile tekrarla ve temeli yeniden kaydet.

## 2. Poz ver ve yakala

Blender'da `Scripting` sekmesinde betiği çalıştır (`Run Script`), sonra 3B görünümde **N paneli > TAC2** sekmesi:

1. `Temel kaydet`: o anki duruş referans olur (poz farkları bunun üzerine hesaplanır).
2. Pose Mode'da kolları elle ver: alçak hazır = namlu aşağıda (yaklaşık 30-45 derece), kollar gövdeye yakın; yüksek hazır = namlu yukarıda, silah göğse çekili.
3. `Yakala` (ilgili poz satırı): pozu temelden fark olarak `tac2_poses.json` dosyasına yazar (blend dosyasının yanına).
   `Önizle` kayıtlı pozu uygular; temel duruşa dönmek için `ready_exit` satırında `Önizle` (delta yok = temel).
4. Beş poz için tekrarla: `ready_low_rifle`, `ready_high_rifle`, `ready_low_pistol`, `ready_high_pistol`, `ready_exit` (exit = delta yok, hiçbir şey yakalamana gerek yok).

Betikteki varsayılan sayılar **yer tutucudur**: eksen yönleri rig'e bağlı, tahminle yazmak yerine pozu gözle verip yakalama kararı bu yüzden.

## 3. (Istege bagli) Pisir

`Hepsini pisir` her poz icin bir Blender action'i uretir (onizleme icin). RTM disa aktarma bunu **gerektirmez**: betik pozu dogrudan uygular.

## 4. RTM olarak disa aktar

- Betik: `RTM yaz` (ya da `--export KLASOR`): her poz icin pozu uygular ve **`a3ob.export_rtm`** operatorunu `static_pose=True, skeleton_index=0` ile cagirir
  (Object Builder kaynak kodundan dogrulandi). Sonuc **tek karelik statik poz**tur: tutma pozu icin ayni iki kare gerekmez.
- **Elle**: pozu uygula (`Onizle`), `File > Export > Arma 3 animation (.rtm)` penceresinde **Static Pose** isaretle, `Force Lowercase` acik, iskeleti sec, kaydet.
- Dosya adlari config ile **birebir**: `ready_low_rifle.rtm`, `ready_high_rifle.rtm`, `ready_low_pistol.rtm`, `ready_high_pistol.rtm`, `ready_exit.rtm`.
- Hedef: `tac2/addons/ready/anim/`.
- Tek karelik RTM'in `looped = 1` jest olarak oyunda tutunup tutunmadigi dogrulanmadi (TASARIM.md liste madde 3). Tutunmazsa betikte
  `HOLD_FRAMES` ile iki kare ve action tabanli disa aktarmaya donulur.

## 5. PBO

pboProject, RTM'leri paketlerken ikiliye çevirmeyi (binarize) dener; hata verirse ya da animasyon oyunda bozuk görünürse
binarize kapalı denemeyi dene (düz RTM'in oyunda okunup okunmadığı doğrulanamadı). Oyunda RPT'de `Cannot load animation` benzeri satır aranmalı.

## Sık sorunlar

| Belirti | Olası neden |
|---|---|
| Pbo derlenmiyor, "file not found" | RTM'lerden biri `anim/` içinde yok ya da adı farklı |
| Oyunda poz hiç oynamıyor | `CfgMoves.hpp` eylem eşlemesi / maske adı (TASARIM.md doğrulama listesi 1-3) |
| Kollar çıkışta sıçrıyor | `ready_exit.rtm` temele uymuyor: CBA'dan "Çıkış yöntemi" = switchMove |
| Poz yalnızca ayakta doğru, çömelince bozuk | tek temel durusla tüm duruşlar için aynı RTM kullanılıyor (tasarım sınırı, TASARIM.md "Bilinen sınırlar") |
