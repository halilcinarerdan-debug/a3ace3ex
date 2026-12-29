# TAC 2 - Animasyon paketi (0.1.0, taslak)

`@TAC` paketine ek, **ayrı** bir mod: `tac2_ready.pbo`. Yalnızca **CBA_A3** gerektirir (ACE gerekmez; ACE ile birlikte kullanılabilir).
İlk özellik: **hazır pozisyonlar** (low ready / high ready), tüfek ve tabancada.

| Belge | İçerik |
|---|---|
| [TASARIM.md](TASARIM.md) | tasarım kararları, çakışma matrisi, **doğrulama listesi** (oyunda denenecekler) |
| [RTM_EXPORT.md](RTM_EXPORT.md) | Blender'da poz üretme ve `.rtm` dışa aktarma adımları |

## Ne yapar

- **T** (CBA tuşu, yeniden atanabilir): normal -> alçak hazır -> yüksek hazır -> normal.
- **Sol tık**: poz sırasında normale döner (o tık ateş etmez).
- **Otomatik**: namlu (silah türüne göre tahmin edilen uzunlukta) bir yüzeye yaklaşınca otomatik poz, uzaklaşınca otomatik dönüş.
- Tüfek ve tabanca. Roketatar, el bombası, dürbün: yok. **Araçta (sürücü, yolcu, nişancı, FFV, taret) devre dışı.**
- Nişan alma (ADS / optik) pozu bitirir. Yalnızca oyuncu birimi; yapay zekâ etkilenmez.

CBA ayarları ("TAC 2 - Animasyon" kategorisi, hepsi istemci ayarı): aktif, otomatik, otomatik poz (alçak / yüksek / yüzeye göre),
namlu mesafesi çarpanı, güvenlik payı, çıkış yöntemi (jest / switchMove), teşhis günlüğü.

## Depo yapısı

```
tac2/mod.cpp
tac2/addons/ready/                -> tac2_ready.pbo  (prefix: z\tac2\addons\ready)
    $PBOPREFIX$  config.cpp  CfgMoves.hpp  XEH_preInit.sqf  XEH_postInit.sqf
    anim/                         RTM dosyaları buraya (Blender betiği üretir)
    fn_ready*.sqf                 işlevler (readySet, readyTick, readyCanUse ...)
tac2/tools/blender/tac2_ready_poses.py
```

## Derleme

1. Beş RTM'i üret ve `addons/ready/anim/` içine koy ([RTM_EXPORT.md](RTM_EXPORT.md)). Yoksa pboProject "file not found" ile durur.
2. Klasörü `P:\z\tac2` olarak yerleştir (ana paketin `P:\z\tac` düzeniyle aynı mantık), `addons\ready` için pboProject çalıştır.
3. Çıkan `tac2_ready.pbo`'yu `@TAC2\addons\` içine koy, `mod.cpp`'yi `@TAC2\` köküne. `@TAC2` modunu `@CBA_A3` ile birlikte yükle.

## Durum

Kod yazıldı ve söz dizimi / parantez denetimi yapıldı; Blender betiği Blender (bpy 5.0.1) ile uçtan uca denendi. **Oyunda hiçbir şey denenmedi**
(RTM'ler henüz yok). Config özelliklerinin bir kısmı dokümantasyondan doğrulanamadı, hafızadan yazıldı: [TASARIM.md](TASARIM.md) sonundaki
doğrulama listesi ilk oyun içi denemenin planıdır.
