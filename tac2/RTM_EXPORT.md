# RTM üretme ve dışa aktarma

> Object Builder (Blender) belgelerine bu oturumdan erişilemedi (ağ izin listesi); menü yolları ve operatör adları **hafızadandır** ve
> işaretlenmiştir. Betik bu yüzden operatörü kendisi arar ve bulamazsa elle adımları yazdırır.

## Gerekenler

- **Blender** (betik 5.0.1'de denendi; eski sürümler denenmedi) + **Arma 3 Object Builder for Blender** eklentisi (RTM içe / dışa aktarma).
- **Arma 3 Tools** (Binarize), oyunun çıkarılmış verisi `P:\a3`.
- Vanilla **tüfek bosta animasyonu** (ve tabanca için bir tabanca bosta animasyonu), temel durus olarak.

## 1. Temel durusu hazirla

1. Object Builder ile oyun iskeletine uygun bir armature kur ya da vanilla bir RTM'i içe aktar (`File > Import`, RTM seçeneği; **yol doğrulanamadı**).
2. Tüfek için rifle bosta animasyonunun bir karesine armature'ı getir (standart duruş).
3. Beklenen kemikler: `Spine..Spine3, Neck, Head, Left/RightShoulder, Left/RightArm, Left/RightForeArm, Left/RightHand` (rolls varsa onlar da).
   Eksik / farklı ad kontrolü:

```bash
blender dosya.blend -b -P tac2/tools/blender/tac2_ready_poses.py -- --armature ARMATUR_ADI --list-bones
```

## 2. Poz ver ve yakala

Blender'da `Scripting` sekmesinde betiği çalıştır (`Run Script`), sonra 3B görünümde **N paneli > TAC2** sekmesi:

1. `Temel kaydet`: o anki duruş referans olur (poz farkları bunun üzerine hesaplanır).
2. Pose Mode'da kolları elle ver: alçak hazır = namlu aşağıda (yaklaşık 30-45 derece), kollar gövdeye yakın; yüksek hazır = namlu yukarıda, silah göğse çekili.
3. `Yakala` (ilgili poz satırı): pozu temelden fark olarak `tac2_poses.json` dosyasına yazar (blend dosyasının yanına).
   `Önizle` kayıtlı pozu uygular; temel duruşa dönmek için `ready_exit` satırında `Önizle` (delta yok = temel).
4. Beş poz için tekrarla: `ready_low_rifle`, `ready_high_rifle`, `ready_low_pistol`, `ready_high_pistol`, `ready_exit` (exit = delta yok, hiçbir şey yakalamana gerek yok).

Betikteki varsayılan sayılar **yer tutucudur**: eksen yönleri rig'e bağlı, tahminle yazmak yerine pozu gözle verip yakalama kararı bu yüzden.

## 3. Pişir (action üret)

`Hepsini pişir`: her poz için `1` ve `2`. karelerde aynı pozu içeren bir action üretir (tutma pozu, config'te `looped = 1`).

## 4. RTM olarak dışa aktar

- Betik: `RTM yaz` (ya da `--export KLASOR`). Object Builder'ın dışa aktarma operatörünü **adında "rtm" ve "export" geçen** operatörler arasından
  kendisi arar; tek aday bulursa `filepath=` ile çağırır. Bulamazsa ya da operatör farklı özellik bekliyorsa nedenini yazdırır.
- **Elle (her zaman çalışmalı)**: action'ı armature'a ata, sahne kare aralığını `1 - 2` yap, `File > Export > Arma 3 animation (.rtm)`
  menüsünden (**menü adı doğrulanamadı**) aşağıdaki adla kaydet.
- Dosya adları config ile **birebir**: `ready_low_rifle.rtm`, `ready_high_rifle.rtm`, `ready_low_pistol.rtm`, `ready_high_pistol.rtm`, `ready_exit.rtm`.
- Hedef: `tac2/addons/ready/anim/`.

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
