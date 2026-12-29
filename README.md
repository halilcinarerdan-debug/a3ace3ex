# TAC – Realism Pack (CBA_A3 + ACE3)

Tek bir mod (`@TAC`): ana PBO `tac_main.pbo` + dört **opsiyonel** uyumluluk PBO'su (`tac_compat_rhs.pbo`, `tac_compat_rhs_afrf.pbo`, `tac_compat_tmt.pbo`, `tac_compat_cup.pbo`). Yalnızca **CBA_A3** ve **ACE3**
(ACE overheating dahil, ACE ile gelir) gerektirir; RHS, CUP, Project OPFOR, ACM, LAMBS, ACRE2 ile birlikte kullanılır. Uyumluluk PBO'ları dışında hiçbir mod zorunlu bağımlılık değildir.
Mission dosyasına (`initPlayerLocal.sqf`, `description.ext` vb.) **hiçbir şey eklemek gerekmez**.

## Yol haritası

| # | Özellik | Durum |
|---|---------|-------|
| 1 | Taktiksel Not Defteri (ACE etkileşimli) | ✅ hazır |
| 2 | Gelişmiş NVG pili ve efektleri | ✅ hazır (test bekliyor) |
| 3 | Kalibreye göre dinamik recoil | ✅ hazır (test bekliyor) |
| 4 | Baskı altında artan sway | ✅ hazır (test bekliyor) |
| 5 | Mermi yakın geçiş (crack) + patlama + ekran efekti + HUD kapatma | ✅ hazır (test bekliyor) |
| 6 | Silah bakım ve arıza (tüfek + MG): kir, yağ, aşınma, ACE arızası | ✅ hazır (test bekliyor) |
| 7 | MG: gerçekçi yedek namlu ağırlığı + sıcak namlu değiştirme yanığı (ısı eldiveni) | ✅ hazır (test bekliyor) |
| 7a | MG: RHS ve CUP Minimi için hafif namlu (opsiyonel compat PBO'lar) | ✅ hazır (test bekliyor) |
| 7b | MG: besleme kapağı / kayış adımı | ✅ hazır (test bekliyor) |
| 8 | Optik: buğulanma ve kirlenme (kapalı lensli optikler) | ✅ hazır (test bekliyor) |
| 9 | Roketatar / füze: ateşlenmeme, bekleme, mühimmat çıkarma (tüm türler) | ✅ hazır (test bekliyor) |

Her özelliğin kendi CBA "aktif" ayarı vardır; parça parça test ederken diğerlerini kapatabilirsin.

## TAC 2 (ayrı mod)

`tac2/` klasörü, bu pakete **ek** ayrı bir animasyon modudur (`@TAC2`, kendi PBO'su): hazır pozisyonlar (low / high ready). Yalnızca CBA gerektirir.
Ayrıntı: [tac2/README.md](tac2/README.md). Ana paketi (`@TAC`) etkilemez.

## Depo yapısı

Depo kökü, P: sürücüsünde `P:\z\tac` olacak şekilde konumlandırılır (aşağıya bak).

```
mod.cpp                                  @TAC kök klasörüne kopyalanır
addons/main/                             -> tac_main.pbo   (prefix: z\tac\addons\main)
    $PBOPREFIX$                          Mikero bu dosyadan prefix'i okur
    config.cpp                           CfgPatches, CfgFunctions, CBA XEH tanımı
    XEH_preInit.sqf                      tüm makineler: CBA ayarları
    XEH_postInit.sqf                     yalnızca istemci: modül kurulumları
    notebook/                            1. özellik
        CfgFunctions.hpp
        fn_notebookInitSettings.sqf      CBA ayarları (CBA_settings_fnc_init)
        fn_notebookInitActions.sqf       ACE self-action ağacı (sınıfa eklenir, moda göre)
        fn_notebookPostInit.sqf          CBA olay dinleyicileri
        fn_notebookCanUse.sqf            menü görünme koşulu (eşya, hayatta, bilinç)
        -- Basit mod --
        fn_notebookAddNote.sqf           "Not Al": anı yakala + ilerleme çubuğu
        fn_notebookStoreNote.sqf         yerel listeye yaz + CBA olayı
        fn_notebookShow.sqf              "Notları Oku": kaydırılabilir pencere
        fn_notebookFormatEntry.sqf       kayıt -> metin
        -- Gelişmiş mod --
        fn_notebookOpenPad.sqf           Notepad benzeri düz metin editörü
        fn_notebookPadSave.sqf           metni yerel depoya yazar + karakter sayacı
    nvg/                                 2. özellik
        CfgFunctions.hpp
        CfgWeapons.hpp                   TAC_NVGBattery, TAC_NVGBattery_Lithium (envanter eşyaları)
        fn_nvgInitSettings.sqf           CBA ayarları
        fn_nvgPostInit.sqf               "NVG Pil Değiştir" eylemi + CBA oyuncu olayları
        fn_nvgOnVisionMode.sqf           NVG açıldı/kapandı -> tüketimi başlat/durdur
        fn_nvgStart.sqf / fn_nvgStop.sqf PFH'yi başlatır/durdurur (yalnızca NVG açıkken)
        fn_nvgTick.sqf                   şarjı düşürür, efekt şiddetini hesaplar, test göstergesi
        fn_nvgApplyEffects.sqf           parazit (FilmGrain) + kararma/flicker (ColorCorrections)
        fn_nvgClearEffects.sqf           efektleri yok eder
        fn_nvgParseBatteryTable.sqf      "Pil tablosu" ayarını çözer (classname -> saat)
        fn_nvgGetHours.sqf               pil sınıfının ömrünü verir
        fn_nvgFindBattery.sqf            envanterde tablodaki ilk pili bulur
        fn_nvgSwapBattery.sqf            "NVG Pil Değiştir": cihazı kapat + ilerleme çubuğu
        fn_nvgSwapFinish.sqf             pili düş, şarjı %100 yap, sınıfı kaydet
        fn_nvgNotify.sqf                 bildirim yardımcısı
        fn_nvgDebug.sqf                  teşhis (call TAC_fnc_nvgDebug)
    recoil/                              3. özellik
        CfgFunctions.hpp
        fn_recoilInitSettings.sqf        CBA ayarları (kategoriler, çarpanlar, tavan)
        fn_recoilPostInit.sqf            CBA oyuncu olayları (unit/weapon/muzzle/vehicle)
        fn_recoilAttach.sqf              oyuncuya Fired/Reloaded dinleyicisi bağlar
        fn_recoilUpdate.sqf              mühimmattan çarpanı hesaplar, setUnitRecoilCoefficient
        fn_recoilGetCategory.sqf         enerji -> kategori (istisna tablosu dahil)
        fn_recoilGetEnergy.sqf           mühimmat -> kinetik enerji (önbellekli)
        fn_recoilParseOverrides.sqf      istisna tablosunu çözer
        fn_recoilRefresh.sqf             ayar değişince yeniden hesapla
        fn_recoilDebug.sqf               teşhis (call TAC_fnc_recoilDebug)
    stress/                              4. özellik
        CfgFunctions.hpp
        fn_stressInitSettings.sqf        CBA ayarları
        fn_stressPostInit.sqf            "TAC_suppressed" dinleyicisi + CBA "unit" olayı
        fn_stressAttach.sqf              oyuncuya "Suppressed" EH bağlar -> TAC_suppressed olayı
        fn_stressOnSuppressed.sqf        mermi geçişi -> stres seviyesi artışı
        fn_stressResolveVar.sqf          sway değişkenini bulur (ace_common_swayFactor vb.)
        fn_stressTick.sqf                seviyeyi düşürür, çarpanı uygular (yalnızca stres varken)
        fn_stressReset.sqf               temel değeri geri yazar, döngüyü kaldırır
        fn_stressDebug.sqf               teşhis (call TAC_fnc_stressDebug)
    crack/                               5. özellik
        CfgFunctions.hpp
        fn_crackInitSettings.sqf         CBA ayarları
        fn_crackPostInit.sqf             "TAC_suppressed" dinleyicisi + CBA "unit" olayı + ACE firlatma olayi
        fn_crackAttach.sqf               oyuncuya Explosion / Fired / FiredNear baglar
        fn_crackTrack.sqf                patlayici mermiyi izler, patlama noktasini bulur
        fn_crackBlast.sqf                mesafe + engel -> siddet, efekti baslatir
        fn_crackOnSuppressed.sqf         koşullar: mesafe, hız (>343 m/s), dost, bekleme
        fn_crackStart.sqf                blur + vignette + HUD gizleme, zamanlayıcılar
        fn_crackEnd.sqf                  temizlik + HUD'u geri yükleme
        fn_crackDebug.sqf                teşhis (call TAC_fnc_crackDebug)
    weapon/                              6. özellik
        CfgFunctions.hpp / CfgWeapons.hpp  bakım malzemesi eşyaları (kit, yağ, yedek parça)
        fn_wpnInitSettings.sqf           CBA ayarları
        fn_wpnPostInit.sqf               "unit" olayı, ace_weaponJammed dinleyicisi, ACE "Silah Bakımı" menüsü
        fn_wpnOnFired.sqf                her atışta kir/yağ/aşınma + arıza zarı (oyuncuya bağlı Fired)
        fn_wpnJamChance.sqf              arıza ihtimali formülü (1/MRBS x durum x ortam)
        fn_wpnProfile.sqf                silah başına gerçek güvenilirlik profili (MRBS, kir / yağ duyarlılığı)
        fn_wpnCategory.sqf / fn_wpnGetState.sqf / fn_wpnEnvFactor.sqf   kategori, durum, ortam
        fn_wpnClean / wpnLube / wpnClearJam / wpnReplaceParts / wpnInspect   bakım eylemleri ve kart
    mg/                                  7. özellik
        CfgMagazines.hpp                 gerçekçi yedek namlu ağırlıkları (ACE_SpareBarrel yaması + hafif/ağır sınıf)
        CfgWeapons.hpp                   vanilla MG'lere namlu ataması, ACE_SpareBarrel_Item ağırlığı, Isı Eldiveni
        fn_mgInitSettings.sqf            CBA ayarları (yanık)
        fn_mgInit.sqf                    ACE namlu değiştirme olayına sunucu dinleyicisi + istemci olayı
        fn_mgBurn.sqf                    sıcak namlu yanığı
    optic/                               8. özellik
        CfgFunctions.hpp / CfgWeapons.hpp  Lens Bezi eşyası
        fn_optInitSettings.sqf           CBA ayarları
        fn_optPostInit.sqf               "cameraView" / "weapon" / "unit" olayları + ACE "Optiği sil"
        fn_optRefresh / optStart / optStop / optTick   optikten bakarken çalışan döngü (0.5 sn PFH)
        fn_optApply.sqf / optClearEffects.sqf          DynamicBlur + ColorCorrections (kalıcı PP)
        fn_optIsSealed / optGetState / optActive / optInspectLines / optWipe
    rocket/                              9. özellik
        CfgFunctions.hpp
        fn_rktInitSettings.sqf           CBA ayarları
        fn_rktPostInit.sqf               "unit" olayı + ACE "Roketatar" menüsü
        fn_rktAttach.sqf                 Fired / Reloaded + ACE DefaultAction dinleyicisi (tetik anında zar)
        fn_rktProfile / rktGetState / rktParseTable   tür profili, durum, elle tablo
        fn_rktMisfireCheck / rktMisfireDo / rktOnFired / rktOnReloaded
        fn_rktRemoveRound / rktInspect / rktDebug
addons/compat_rhs/                       -> tac_compat_rhs.pbo (OPSİYONEL; RHS Minimi ailesine hafif namlu + FIM-92 kilit sesleri)
addons/compat_rhs_afrf/                  -> tac_compat_rhs_afrf.pbo (OPSİYONEL; RHS AFRF Igla kilit sesleri)
addons/compat_tmt/                       -> tac_compat_tmt.pbo (OPSİYONEL; TMT_FIM92_launcher kilit sesleri)
addons/compat_cup/                       -> tac_compat_cup.pbo (OPSİYONEL; CUP Minimi / M249 ailesine hafif namlu)
```

## Mikero ile derleme

1. Mikero araçlarını (**pboProject**, MakePbo, DePbo) ve P: sürücüsünü kur.
2. Depoyu `P:\z\tac` yoluna getir. Ya doğrudan oraya klonla ya da yönetici komut isteminde:
   ```bat
   mklink /J "P:\z\tac" "C:\yol\a3ace3ex"
   ```
   (`P:\z` klasörü önceden var olmalı.) Sonuçta `P:\z\tac\addons\main\config.cpp` bulunmalı.
3. pboProject'te kaynak klasör: `P:\z\tac\addons\main`, çıktı klasörü: `...\@TAC\addons`.
   Prefix, klasördeki `$PBOPREFIX$` dosyasından okunur (`z\tac\addons\main`).
4. `mod.cpp` dosyasını `...\@TAC\` köküne kopyala.
5. pboProject `requiredAddons` (cba_main, ace_main, ace_common, ace_interact_menu, ace_overheating) bulunamadı diye uyarı verirse,
   CBA ve ACE PBO'larını DePbo ile P: sürücüsüne açman veya bu denetimi pboProject ayarlarından gevşetmen gerekir.
6. Dedicated sunucuda imza doğrulaması açıksa: Arma 3 Tools'taki `DSCreateKey` ile anahtar üret,
   PBO'yu `.biprivatekey` ile imzala (pboProject imzalama seçeneği veya `DSSignFile`) ve `.bikey` dosyasını sunucunun `keys/` klasörüne koy.
   **`.biprivatekey` dosyasını asla depoya koyma** (`.gitignore` zaten engeller).

### Opsiyonel uyumluluk PBO'ları (RHS, CUP)

`addons/compat_rhs` ve `addons/compat_cup` küçük, **opsiyonel** PBO'lardır; `tac_main` ile aynı yöntemle derlenir
(kaynak: `P:\z\tac\addons\compat_rhs`, prefix `$PBOPREFIX$` dosyasından okunur: `z\tac\addons\compat_rhs`; aynısı `compat_rhs_afrf`, `compat_tmt` ve `compat_cup` için).
Her biri `skipWhenMissingDependencies = 1` taşır: ilgili mod (RHS USAF / CUP Weapons) yüklü değilse config'leri **sessizce atlanır**, hata vermez.
Bu PBO'ları `@TAC\addons` içine koymazsan o modun MG'leri yalnızca varsayılan orta namluyu kullanır. İçerik: 7. özellik bölümü.
pboProject `requiredAddons` uyarısı verirse (örn. `rhsusf_main_loadorder`, `CUP_Weapons_LoadOrder`), yukarıdaki 5. adımdaki gibi ilgili modu P: sürücüsüne aç ya da denetimi gevşet.

Sonuç: `@TAC\addons\tac_main.pbo` (+ varsa `tac_compat_rhs.pbo`, `tac_compat_rhs_afrf.pbo`, `tac_compat_tmt.pbo`, `tac_compat_cup.pbo`, `.bisign` dosyaları) ve `@TAC\mod.cpp`.

## Kurulum / başlatma

```
-mod=@CBA_A3;@ace;@TAC
```

(RHS, Project OPFOR, ACM, LAMBS, ACRE2 yanına serbestçe eklenebilir; `@TAC`'ın CBA ve ACE'den sonra gelmesi yeterli.)
**Sunucu ve tüm oyuncular aynı sürümü yüklemelidir:** ayarlar sunucuda da kaydedildiği için sunucuda `@TAC` yoksa
global ayarlar senkronlanmaz ve force çalışmaz.

## Özellik 1 – Taktiksel Not Defteri

İki mod vardır; `TAC_notebook_mode` CBA ayarıyla seçilir (varsayılan: **Gelişmiş**) ve sunucudan zorlanabilir.
Menü yalnızca oyuncunun elinde/üstünde `ItemCompass` (veya ayarlanan eşya) varsa görünür.

### Gelişmiş mod – serbest yazı (Notepad)

**ACE self-interaction** (varsayılan: `Ctrl + Sol Windows`) → `Not Defteri` tek tıkla düz bir metin editörü açar.
Oyuncu istediğini yazar; süslü arayüz yok: bir yazı kutusu, başlıkta karakter sayacı, iki düğme.

- Metin her tuş bırakılışında yerel olarak saklanır. `ESC` veya `KAYDET VE KAPAT` ile kapanır; yeniden açınca kaldığın yerden devam edersin.
- `ZAMAN / KONUM EKLE`: metnin sonuna `[30.10 14:32 | Grid 123456 | 087° | 142 m ASL] ` ekler (basit moddaki otomatik kayıt).
- Pencere modaldır: yazarken WASD vb. oyunu etkilemez.
- Maksimum uzunluk `TAC_notebook_maxChars` ile sınırlıdır (varsayılan 5000 karakter), aşan kısım kesilir.

### Basit mod – otomatik kayıt

`Taktiksel Not Defteri` alt menüsü:

- **Not Al**: o anki oyun içi tarih/saat, grid koordinatı, yön (derece) ve irtifayı kaydeder.
  Ayarlardaki süre kadar ACE ilerleme çubuğu gösterir (varsayılan 2 sn).
- **Notları Oku**: kayıtları en yeni üstte olacak şekilde pencerede gösterir. `TEMİZLE` hepsini siler, `KAPAT`/`ESC` kapatır.

Bu mod, test edilip çalıştığı doğrulanan ilk sürümün (commit `f542715`) aynısıdır.

### CBA ayarları (`Options > Addon Options > TAC - Gerçekçilik Paketi`)

| Ayar | Varsayılan | Kapsam |
|------|-----------|--------|
| `TAC_notebook_enabled` | açık | global (force edilebilir) |
| `TAC_notebook_itemClass` | `ItemCompass` | global |
| `TAC_notebook_mode` | 1 = Gelişmiş (0 = Basit) | global |
| `TAC_notebook_maxChars` | 5000 (500–20000), yalnız Gelişmiş | global |
| `TAC_notebook_maxEntries` | 40 (5–100), yalnız Basit | global |
| `TAC_notebook_writeTime` | 2 sn (0–10), yalnız Basit | global |
| `TAC_notebook_clearOnDeath` | kapalı (iki modda da geçerli) | global |
| `TAC_notebook_notify` | açık, yalnız Basit | kişisel (istemci) |

Sunucudan zorlamak için sunucunun `userconfig/cba_settings.sqf` dosyasını (veya mission köküne `cba_settings.sqf`) kullan:

```sqf
force force TAC_notebook_enabled = true;
force force TAC_notebook_mode = 1;
force force TAC_notebook_itemClass = "ItemCompass";
force force TAC_notebook_writeTime = 3;
force force TAC_notebook_clearOnDeath = true;
```

### MP mantığı (server / client)

- **Ayarlar** `XEH_preInit` ile **tüm makinelerde** kaydedilir. Sunucu da kaydetmek zorundadır; global ayarları CBA sunucudan istemcilere senkronlar ve `force` ile kilitler.
- **Eylemler ve veri**: tamamen **istemci tarafı** (`XEH_postInit` içinde `hasInterface` kontrolü). ACE menüsü yerel arayüzdür; notlar yalnızca o oyuncunun `missionNamespace`'inde durur ve ağa **yayınlanmaz**. Sunucuya yük sıfır; döngü, `waitUntil` ya da `onEachFrame` yok.
- **Respawn / JIP**: eylemler `CAManBase` sınıfına bir kez eklenir (ACE kalıtımla tüm askerlere uygular), self-menü zaten yalnızca oyuncunun kendi birimi için açılır. Bu yüzden respawn, JIP, `selectPlayer` sonrası eylemleri yeniden eklemek gerekmez.
  `Ölünce notlar silinsin` ayarı CBA `"unit"` oyuncu olayıyla işler (eski birim ölüyse, respawn sayılır).
- Gelişmiş modda yazılan metin de aynı şekilde yalnızca istemcide (`TAC_notebook_text`) durur, ağa yayınlanmaz.
- Notlar/metin bağlantı kopunca sıfırlanır (kalıcılık gerekirse sonraki adımda eklenebilir).

### Test adımları

Mission dosyası gerekmez; mod her mission'da çalışır.

1. `@TAC` ile oyunu başlat. Ana menüde `Options > Addon Options` içinde **TAC - Gerçekçilik Paketi** kategorisi görünmeli.
2. Eden'de bir oyuncu birimi koy ve `Play Scenario`. Debug konsolunda (yerel çalıştır) yükleme kontrolü:
   - `isClass (configFile >> "CfgPatches" >> "tac_main")` → `true`
   - `isNil "TAC_fnc_notebookShow"` → `false`
3. **Gelişmiş mod** (varsayılan): `Ctrl + Sol Windows` → **Not Defteri**. Editör açılır; bir şeyler yaz, `ZAMAN / KONUM EKLE`'ye bas,
   `ESC` ile kapat, tekrar aç: metin duruyor olmalı. Ham veri: `TAC_notebook_text`.
   Yazarken karakterin hareket etmediğini ve başlıktaki sayacın arttığını kontrol et.
   Sınır testi: debug konsolunda `TAC_notebook_maxChars = 500;` yapıp 500'den fazla yazmayı dene, fazlası kesilmeli.
4. **Basit mod**: `Options > Addon Options > TAC` içinde `Not defteri modu`nu Basit yap (ayar anında uygulanır).
   `Taktiksel Not Defteri` → **Not Al** → ilerleme çubuğu → onay mesajı. **Notları Oku** ile kaydı gör. Ham veri: `TAC_notebook_entries`.
5. Eşya kontrolü: `player unlinkItem "ItemCompass"` → menü kaybolmalı; `player linkItem "ItemCompass"` → geri gelmeli.
6. Respawn: Eden'de `Play Scenario in Multiplayer` ile, oyuncu birimi özelliklerinde / mission ayarlarında respawn aç, konsolda `player setDamage 1`.
   Yeniden doğunca menü yine görünmeli ve notlar/metin duruyor olmalı. `Ölünce notlar silinsin` ayarını açıp tekrar dene: defter boş gelmeli.
   Editör açıkken ölürsen pencere kapanmalı.
7. Gerçek MP (host veya dedicated + en az 2 istemci): A oyuncusu yazınca B'nin defteri boş kalmalı (notlar kişiye özel).
   `cba_settings.sqf` ile `force` ettiğin ayar (örn. `TAC_notebook_mode`) istemcide kilitli görünmeli.
8. Hata varsa `%LOCALAPPDATA%\Arma 3\*.rpt` içinde script hatalarına ve `TAC_` geçen satırlara bak (`-showScriptErrors` ile başlat).

> Not: Menü ikonları vanilla `ui_f` yollarıdır. Biri bulunamazsa yalnızca ikon boş kalır ve RPT'ye uyarı düşer; işlev etkilenmez.
> Script değişikliği sonrası PBO'yu yeniden derle; oyun açıkken PBO değiştirilemez.

## Özellik 2 – Gelişmiş NVG Pili

NVG açıkken pil azalır; %20'nin altında görüntüde **parazit** ve **kararma/flicker** başlar, %0'da cihaz kapanır.
Pil, envanterdeki **NVG Bataryası** eşyasıyla ACE self-menüsünden değiştirilir.

### Nasıl çalışır

- **Şarj** yüzde olarak (100 → 0) birimin üzerinde yerel tutulur (`TAC_nvg_charge`). Respawn'da yeni beden otomatik %100 başlar. Mission başında herkes dolu pille başlar.
- **Tüketim yalnızca NVG açıkken** (görüş modu 1 ve `hmd` dolu) işler. CBA `"visionMode"` oyuncu olayı döngüyü başlatır/durdurur; döngü (0.25 sn'lik PFH) sadece NVG açıkken vardır, kapalıyken sıfır maliyet.
- **Pil ömrü (gerçek dakika)** = `pil saati × (1 pil saati = kaç dk)`. Varsayılan: 40 sa × 1 dk = **40 dakika** NVG kullanımı.
- **Düşük pil:** şarj eşiğin (varsayılan %20) altına inince `şiddet = 1 − şarj/eşik` (eşikte 0, şarj 0'da 1).
  Şiddet arttıkça parazit (FilmGrain) güçlenir, kalıcı kararma artar ve ani sönmeler (flicker) sıklaşıp derinleşir.
- **Pil bitince** (%0) NVG kapanır ve yeni pil takılana kadar açılmaz.
- **ACE self-menü > NVG Pili** (NVG takılıyken görünür):
  - **Pil durumu:** takılı pilin şarjı, tahmini kalan kullanım (pil saati ve oyunda dakika), tüketim çarpanı ve envanterdeki yedek piller. Yazı kartı, ayrı pencere yok.
  - **Pil tak / değiştir:** envanterdeki her pil türü (ve kısmen kullanılmış kademe) ayrı satır. Seçilen takılır, **eski pil kalan şarjıyla envantere geri döner** (yer yoksa yere düşer).
  - **Pili çıkar:** pil söküldüğünde NVG pilsiz kalır, yeni pil takılana kadar açılmaz.

### Kısmen kullanılmış piller (v0.8)

Eşyalar şarj tutamadığı için sökülen pil, kalan şarjına göre **kademeli sınıfa** döner. Kademeler her zaman **aşağı** yuvarlanır (pil bedava yenilenemez):

| Kalan şarj | Envantere dönen |
|-----------|-----------------|
| %97+ | dolu pil (ana sınıf) |
| %72-97 | `..._p75` (~%75) |
| %47-72 | `..._p50` (~%50) |
| %22-47 | `..._p25` (~%25) |
| %7-22 | `..._p10` (~%10) |
| %7 altı | `TAC_NVGBattery_Dead` (bitik pil, kullanılamaz) |

Kademe sınıfları (`TAC_NVGBattery_p50`, `TAC_NVGBattery_Lithium_p25` ...) arsenal'de gizlidir. Başka modların pilleri pil tablosuna yazılabilir ama kademesi yoktur:
%97 üstü iade edilir, altı tükenmiş sayılıp atılır. Config alanları: `TAC_base` (ana sınıf), `TAC_charge` (taşıdığı şarj), `TAC_coldK` (soğuk hassasiyeti).

### Gerçekçilik ayarları (v0.8)

- **Cihaz tüketim çarpanı** (`TAC_nvg_deviceTable`, `classname=çarpan, ...`): takılı NVG'nin pil tüketimini ölçekler. Varsayılan: ENVG tipi gözlükler (`NVGogglesB_*_F`) 1.5. Tabloda olmayan cihaz 1.
- **Soğukta kapasite** (`TAC_nvg_cold`): ACE hava durumu açıksa `kapasite = 1 - TAC_coldK x (20 - sıcaklık)` (alt sınır 0.25), tüketim `1/kapasite` katına çıkar. Alkalin 0.012 (0 °C'de ~%76), lityum 0.003. ACE hava durumu yoksa 20 °C sayılır, etkisizdir.
- **Voltaj düşümü** (`TAC_nvg_sag`): şarjın son %15'inde tüketim 1x'ten 2x'e hızlanır.

### Pil eşyaları ve sınıf bazlı ömür

| Eşya | Varsayılan ömür |
|------|-----------------|
| `TAC_NVGBattery` – NVG Bataryası (AA) | 40 saat |
| `TAC_NVGBattery_Lithium` – NVG Bataryası (AA Lityum) | 60 saat |

Ömürler eşyanın içinde değil, CBA ayarındaki **Pil tablosu**ndadır (`TAC_nvg_batteryTable`), böylece sunucudan zorlanabilir:

```
TAC_NVGBattery=40, TAC_NVGBattery_Lithium=60, baskaMod_Pil=25
```

- Biçim: `classname=gerçek saat`, girişler `,` ile ayrılır (`;` kullanma: CBA ayar dosyasında komut ayracıdır, import bozulur). Başka modların eşyaları da yazılabilir.
- **Sıra öncelik sırasıdır:** pil değiştirirken envanterde bulunan *ilk* pil kullanılır.
- Takılı pilin sınıfı birimde saklanır; tüketim hızı o sınıfın ömrüne göre belirlenir. Tabloda olmayan veya başlangıçtaki pil için **Varsayılan pil ömrü** geçerlidir.
- Geçersiz girişler (sayı değil, saat ≤ 0) atlanır. Tablo boşsa `TAC_NVGBattery` varsayılan kullanılır.

Pili almak için: Arsenal/loadout veya `player addItem "TAC_NVGBattery"`. Mission'a pil koymak için Eden'de sandık envanterine eşya ekleyebilir veya loadout'a yazabilirsin.

### CBA ayarları (`Options > Addon Options > TAC - Gerçekçilik Paketi > NVG Pili`)

| Ayar | Varsayılan | Kapsam |
|------|-----------|--------|
| `TAC_nvg_enabled` | açık | global |
| `TAC_nvg_batteryHours` | 40 sa (1–100): başlangıç/tabloda olmayan pil | global |
| `TAC_nvg_batteryTable` | `TAC_NVGBattery=40, TAC_NVGBattery_Lithium=60` | global |
| `TAC_nvg_deviceTable` | `NVGogglesB_blk_F=1.5, NVGogglesB_grn_F=1.5, NVGogglesB_gry_F=1.5` | global |
| `TAC_nvg_cold` | açık | global |
| `TAC_nvg_sag` | açık | global |
| `TAC_nvg_minutesPerHour` | 1 (0.1–60): 1 pil saati = kaç gerçek dk | global |
| `TAC_nvg_lowThreshold` | %20 | global |
| `TAC_nvg_noiseMax` | 0.8 (0–2) | global |
| `TAC_nvg_flickerMax` | 0.7 (0–1) | global |
| `TAC_nvg_swapTime` | 3 sn (0–15) | global |
| `TAC_nvg_testMode` | kapalı | global |
| `TAC_nvg_testSpeed` | ×60 (1–600) | global |
| `TAC_nvg_notify` | kapalı | kişisel (istemci) |

Sunucudan zorlamak için `cba_settings.sqf`:

```sqf
force force TAC_nvg_enabled = true;
force force TAC_nvg_batteryTable = "TAC_NVGBattery=40, TAC_NVGBattery_Lithium=60";
force force TAC_nvg_minutesPerHour = 1;
force force TAC_nvg_lowThreshold = 20;
force force TAC_nvg_testMode = false;
```

### Test modu

`TAC_nvg_testMode` açıkken pil ömrü `TAC_nvg_testSpeed`'e bölünür; **sınıflar arası fark korunur**.
×60 ile standart pil 40 sn, lityum 60 sn sürer. NVG açıkken ekranda şu bilgi görünür ve yerinde güncellenir:

```
[TEST] NVG pili
Şarj: 63.4%
Pil: TAC_NVGBattery
Ömür: 40 sn (x60)
Kalan: 25 sn
```

Üretimde (ve sunucuda) test modunu kapalı bırak.

### Test adımları

1. Eden'de `Play Scenario`. Debug konsolunda (yerel çalıştır):
   ```sqf
   player linkItem "NVGoggles"; player addItem "TAC_NVGBattery"; player addItem "TAC_NVGBattery_Lithium";
   ```
2. Addon Options'ta **Test modu**nu aç (×60). `N` ile NVG'yi aç: "NVG pili: 100%" bildirimi ve test göstergesi gelmeli, şarj düşmeli.
3. Şarj %20'nin altına inince "NVG pili zayıf" uyarısı, parazit ve kararma/flicker başlamalı; %0'da NVG kapanmalı. `N` ile tekrar açmayı dene: açılmamalı ("NVG pili bitmiş").
4. `Ctrl + Sol Windows` → **NVG Pili** → **Pil tak / değiştir** → listeden bir pil → ilerleme çubuğu → şarj pilin taşıdığı değere ayarlanmalı, seçilen pil envanterden düşmeli, **eski pil kalan şarjına uygun kademede envantere dönmeli** (ör. %50 kalmışsa "~%50"). Hangi pilin takıldığını test göstergesindeki `Pil:` satırından gör.
4b. **Pili çıkar:** NVG pilsiz kalır, `N` ile açılmaz; pil envantere kalan şarjıyla döner. **Pil durumu** kartı şarjı ve yedekleri göstermeli.
4c. **Kısmi pil:** `player addItem "TAC_NVGBattery_p50"` ile ~%50'lik pil ekle, tak: şarj %50 olmalı. Şarjı `ACE_player setVariable ["TAC_nvg_charge", 3]` ile %3 yapıp pili çıkar: "bitik pil" gelmeli.
4d. **Soğuk:** `ace_weather_currentTemperature = -10` ile (`call TAC_fnc_nvgDebug` çarpanı gösterir) alkalin pilde tüketim ~1.5x, lityumda ~1.04x olmalı.
5. **Sınıf bazlı ömür:** envanterden `TAC_NVGBattery`'yi at (`player removeItem "TAC_NVGBattery"`), lityumu tak ve ömrün 60 sn göründüğünü doğrula. Tablodaki sayıyı değiştirip (`TAC_NVGBattery=20, ...`) ömrün değiştiğini gör. Tablodaki sıranın önceliği: iki pil varken ilk yazılan takılır.
6. Hızlı manuel kontrol: `ACE_player setVariable ["TAC_nvg_charge", 22];` ile şarjı doğrudan ayarlayıp eşiği test et. Şarjı okumak için: `ACE_player getVariable ["TAC_nvg_charge", 100]`.
7. Test modunu kapatıp `TAC_nvg_minutesPerHour`'u küçültmek de (örn. 0.1) gerçek formülü hızlı doğrular.
8. Respawn: `player setDamage 1`; yeni bedende şarj %100 olmalı, efektler temizlenmeli.
9. MP: efektler ve şarj kişiye özeldir; A oyuncusunun NVG'si B'yi etkilemez. Sunucuda `cba_settings.sqf` ile `force` ettiğin değerler istemcide kilitli görünmeli.

### MP mantığı (NVG)

- Ayarlar `XEH_preInit` ile tüm makinelerde kaydedilir; pil tablosu değişince CBA her makinede çözümleyiciyi çalıştırır.
- Şarj, takılı pil, efektler ve döngü **tamamen istemcidedir**; ağa hiçbir şey yayınlanmaz. Sunucuya yük sıfır.
- `TAC_NVGBattery*` eşyaları `config.cpp`'dedir: **sunucuda da yüklü olmaları gerekir** (envanter eşyaları iki tarafta da bilinmeli).

### Sorun giderme (NVG pili)

"NVG Pil Değiştir" görünmüyor veya pil yenilenmiyorsa debug konsolunda (**Yerel çalıştır**):

```sqf
call TAC_fnc_nvgDebug
```

Rapor ekranda görünür, panoya kopyalanır (Ctrl+V) ve RPT'ye `[TAC][NVG-DEBUG]` olarak yazılır. İlk satır eylemin görünüp görünmemesi gerektiğini söyler; altındaki satırlar hangi koşulun tutmadığını gösterir:

| Satır | Anlamı |
|-------|--------|
| `Surum (yuklu PBO)` | oyunda yüklü PBO'nun sürümü. Eski PBO'da `TAC_fnc_nvgDebug` hiç yoktur ("undefined" hatası = eski PBO) |
| `Son pil degistirme` | son denemenin sonucu: `BASARILI`, `BASARISIZ` (nedeniyle), `IPTAL` veya `BASLAMADI` |
| `sistem aktif / hayatta / bilinci açık` | hepsi `true` olmalı |
| `meşgul değil` | `false` ise önceki değiştirme takılı kalmıştır (en fazla süre + 3 sn sonra kendiliğinden düzelir) |
| `NVG takılı (hmd)` | `false` ise NVG kafada değildir; eylem yalnızca NVG takılıyken görünür |
| `envanterde tablodaki pil` | `''` ise pil envanterde yok ya da sınıf adı tablodakiyle uyuşmuyor |
| `Envanterde TAC_ eşyaları` | envanterdeki `TAC_...` eşyaları; boşsa `addItem` eşyayı eklememiş (envanter dolu olabilir) |
| `Config: TAC_NVGBattery ...` | `false` ise PBO eski/yanlış derlenmiş; eşya config'te yok |

RPT'de ayrıca şu satırlar çıkar (arama: `[TAC][NVG]`):

- Açılışta: `hazir | pil 'TAC_NVGBattery': config true (scope 2) | omur 40 saat`
- Her pil değiştirmede: `pil degistirme istendi ...`, ardından `pil degistirildi ...` veya `basarisiz ...` ile nedeni.

Pil çıkarılamazsa şarj **yenilenmez** ve ekranda "NVG bataryası envanterden çıkarılamadı." görünür (bedava pil olmaz).

### Notlar

- Tüketim, **görüş modu 1** olduğu sürece işler. `hmd` boşsa (NVG takılı değilse) işlemez; silah üstü NV optiği de görüş modu 1 verebilir.
- Parazit ve kararma için ACE'nin `ace_nightvision_noiseScaling` değerini sürmek yerine kendi PP katmanlarımı (FilmGrain + ColorCorrections) kullandım. ACE'nin iç fonksiyonunu tahminle çağırmak yanlış parametrede RPT hatası/sessiz başarısızlık riski taşır. Efektler ACE'nin kendi NVG efektlerinin **üstüne** biner.
- `picture` yolu (`itemacc_ca.paa`) vanilla arsenal ikonudur. pboProject "dosya bulunamadı" derse A3 verisini P: sürücüsüne aç veya `CfgWeapons.hpp` içindeki `picture` satırını sil.

## Özellik 3 – Kalibreye göre dinamik recoil

Mühimmatın **kinetik enerjisine** göre 5 kategori; her kategori için **tek bir çarpan**. Çarpan silahın
**mevcut recoil'inin üstüne** biner (config + ACE + A3RO değerleri korunur; `setUnitRecoilCoefficient`).

| Kat. | Sınıf | Enerji (varsayılan) | Tipik mühimmat | Çarpan |
|------|-------|---------------------|----------------|--------|
| 1 | Tabanca / PDW | < 1000 J | 9mm, .45, 5.7 | x1.2 |
| 2 | Hafif | 1000–1950 J | 5.56, 5.45, 5.8 | x1.5 |
| 3 | Orta | 1950–3000 J | 7.62x39, 6.5 | x1.9 |
| 4 | Ağır | 3000–5500 J | 7.62x51, 7.62x54R | x2.4 |
| 5 | Aşırı | >= 5500 J | .338, .50 | x2.9 |

- **Enerji:** `E = 0.5 · kütle · hız²`; kütle `CfgAmmo >> ACE_bulletMass` (grain), hız `typicalSpeed`.
  ACE kütlesi yoksa `hit² · 20` ile tahmin edilir. Roket, bomba atar, havan gibi **mermi olmayan** mühimmatta
  ve araç silahlarında recoil'e dokunulmaz.
- **Ekrana girmesin:** son çarpan **Maksimum çarpan** (varsayılan 3.0) ile sınırlanır. Silah kameraya giriyorsa
  tavanı düşür; his yetersizse kategori çarpanlarını yükselt.
- **Güncelleme:** silah / namlu / araç değişince (CBA oyuncu olayları), şarjör değişince (`Reloaded`) ve
  her atışta o anki mühimmatla (`Fired`, **yalnızca oyuncuda**; yapay zekâ atışları kod çalıştırmaz).
  Mühimmat değişmediyse atış başına tek karşılaştırma yapılır.
- **Yanlış sınıflanan mühimmat:** `Kategori istisnaları` ayarına `mühimmat=kategori` yaz
  (`B_762x51_Ball=4, rhs_ammo_556x45_M855A1_Ball=2`). `0` = o mühimmatta recoil değişmesin.

### CBA ayarları (`Options > Addon Options > TAC - Gerçekçilik Paketi > Recoil`)

| Ayar | Varsayılan |
|------|-----------|
| `TAC_recoil_enabled` | açık |
| `TAC_recoil_scale` (genel ölçek) | 1.0 |
| `TAC_recoil_maxCoef` (tavan) | 3.0 |
| `TAC_recoil_t1..t4` (kategori sınırları, J) | 1000 / 1950 / 3000 / 5500 |
| `TAC_recoil_m1..m5` (kategori çarpanları) | 1.2 / 1.5 / 1.9 / 2.4 / 2.9 |
| `TAC_recoil_overrides` | boş |
| `TAC_recoil_debug` (test göstergesi) | kapalı, kişisel |

Sunucudan zorlamak için `cba_settings.sqf`:

```sqf
force force TAC_recoil_enabled = true;
force force TAC_recoil_maxCoef = 3;
force force TAC_recoil_m2 = 1.5;
force force TAC_recoil_m4 = 2.4;
```

### MP mantığı (recoil)

Ayarlar tüm makinelerde kaydedilir (global, `force` edilebilir). Çarpan **yalnızca yerel oyuncuda** uygulanır;
ağa hiçbir şey yayınlanmaz, sunucuya yük sıfırdır. Döngü yok, her şey olay tabanlı.

### Test adımları

1. `Test göstergesi`ni aç. Farklı silahlara geç (5.56, 7.62x39, 7.62x51, .338 vb.): ekranda mühimmat, enerji, kategori ve çarpan görünmeli.
2. Debug konsolunda (**Yerel çalıştır**): `call TAC_fnc_recoilDebug`. `Motorun uyguladigi katsayi` kategori çarpanıyla uyuşmalı.
3. Aynı silahla `Genel ölçek`i 0.1 ve 3 yapıp recoil farkını hisset; `Maksimum çarpan`ı 1 yapınca recoil'in vanilla'ya döndüğünü doğrula.
4. Şarjör türü değiştir (ör. normal -> AP): çarpan bir sonraki atışta yeni mühimmata göre güncellenmeli.
5. Roketatar / araç silahı: çarpan 1 olmalı. Respawn: yeni bedende çarpan hemen yeniden uygulanmalı.

## Özellik 4 – Baskı altında artan sway

Oyuncunun yakınından mermi geçince **stres seviyesi** (0..1) yükselir, ateş kesilince **doğrusal** olarak
sıfıra iner (varsayılan 15 sn). Sway çarpanı seviyeye göre artar ve **nabız gibi** hafifçe dalgalanır:

`çarpan = 1 + (maksimum - 1) · seviye · (1 + nabız · sin(2π · 1.4 · t))`

- **Algılama:** vanilla `Suppressed` olayı (mermi oyuncunun yanından geçince, mermiye en yakın mesafeyle tetiklenir).
  Yalnızca oyuncuya bağlıdır. Olay genel bir CBA yerel olayına çevrilir (`TAC_suppressed`); 5. özellik de bunu dinleyecek.
- **Stres eşiği:** mermi `Stres eşiği: mermi mesafesi` (varsayılan 12 m) içinden geçmeli. Artış mesafeyle azalır:
  `artış = mermi_başına_artış · (1 - 0.6 · mesafe / eşik)`. Dost atışları varsayılan olarak sayılmaz.
- **Uygulama:** sway değişkeni otomatik bulunur: `ace_common_swayFactor`, yoksa `ace_advanced_fatigue_swayFactor`,
  o da yoksa vanilla `setCustomAimCoef`. Stres başlarken temel değer kaydedilir, bitince geri yazılır.
  Döngü (0.1 sn PFH) **yalnızca stres varken** çalışır.

### CBA ayarları (`... > TAC - Gerçekçilik Paketi > Baskı altında sway`)

| Ayar | Varsayılan |
|------|-----------|
| `TAC_stress_enabled` | açık |
| `TAC_stress_maxMult` (maks. sway çarpanı) | 3.0 |
| `TAC_stress_range` (eşik mesafe, m) | 12 |
| `TAC_stress_gain` (mermi başına artış) | 0.30 |
| `TAC_stress_decay` (sönüm süresi, sn) | 15 |
| `TAC_stress_pulse` (nabız dalgalanması) | 0.15 |
| `TAC_stress_friendly` (dost atışı da say) | kapalı |
| `TAC_stress_swayVar` (sway değişkeni) | `auto` |
| `TAC_stress_debug` (test göstergesi) | kapalı, kişisel |

Hepsi global ve `cba_settings.sqf` ile `force` edilebilir (`TAC_stress_debug` hariç).

### MP mantığı (stres)

Her şey yerel oyuncuda; ağa hiçbir şey yayınlanmaz, sunucuya yük sıfır. Yapay zekâ için kod çalışmaz.

### Test adımları

1. `Test göstergesi`ni aç. Debug konsolunda (**Yerel çalıştır**) `call TAC_fnc_stressDebug`: `Bulunan sway degiskeni` dolu olmalı.
2. Yapay stres: `["TAC_suppressed", [ACE_player, 2, objNull, ""]] call CBA_fnc_localEvent` (birkaç kez çalıştır): seviye yükselip ~15 sn'de sıfırlanmalı, silah belirgin sallanmalı.
3. Gerçek test: Zeus ile bir AI'ya oyuncunun yakınından ateş ettir; mermi geçince sway artmalı. Uzak (12 m üstü) geçişler etki etmemeli.
4. Bitince `Bulunan sway degiskeni`nin değeri eski haline dönmeli. Respawn'da stres sıfırlanmalı.
5. Sway etkisi görünmüyorsa `TAC_stress_swayVar`a ACE'nin gerçek değişken adını yaz ve `stressDebug` çıktısını gönder.

> Not: ACE gelişmiş yorgunluk sway çarpanını belirli aralıklarla okur; etki ilk anda saniyenin kesri kadar gecikebilir.

## Özellik 5 – Mermi yakın geçiş (crack) + tam ekran efekti + HUD kapatma

Ses hızından (343 m/s) hızlı bir mermi oyuncunun kafasından **2-3 m** yakından geçerse 1-2 sn'lik şok dalgası efekti:

- **Tam ekran bulanıklık:** `DynamicBlur` PP efekti.
- **Kenar kararması (vignette):** ekran kenarlarından (genişlikte %20, yükseklikte %32) içe doğru `smoothstep` eğrisiyle şeffaflaşan, **üst üste binen katmanlar (ayar: varsayılan 48)** (kenara doğru opaklık birikir: bant dikişi yok, köşeler doğal olarak daha koyu); orta bölge temiz kalır (display 46 üzerinde kalıcı kontroller: ilk tetiklemede bir kez kurulur, sonra yalnızca gizlenip gösterilir; blur PP efekti de kalıcıdır ve bitince kapatılır, silinmez; yaratıp silmek takılma yapıyordu).
- **HUD kapanır:** `showHUD false`. Efektten önceki HUD durumu (`shownHUD`) saklanır ve efekt bitince **aynen** geri yüklenir (HUD'u zaten gizleyen bir mission varsa bozulmaz).
- **Zaman çizelgesi:** ilk ~%40 tam şiddet, kalanı sönümlenir. Efekt arada yeniden tetiklenirse eski zamanlayıcılar geçersiz sayılır (jeton), HUD iki kez kaydedilmez.

**Tetikleme koşulları (hepsi):** modül açık ve oyuncu hayatta · mermi `Tetik mesafesi` (3 m) içinden geçti · hız `Minimum hız`
(343 m/s) üstünde (hız olaydaki **gerçek mermi nesnesinden**, alınamazsa config `typicalSpeed`) · atıcı dost değil · bekleme süresi (3 sn) doldu.
Olay 4. özellikteki `Suppressed` dinleyicisinden gelir (`TAC_suppressed`); ek maliyet yoktur, döngü yoktur.

### CBA ayarları (`... > TAC - Gerçekçilik Paketi > Mermi yakın geçiş (crack)`)

| Ayar | Varsayılan |
|------|-----------|
| `TAC_crack_enabled` | açık |
| `TAC_crack_dist` (tetik mesafesi, m) | 3 |
| `TAC_crack_minSpeed` (m/s) | 343 |
| `TAC_crack_duration` (sn) | 1.6 |
| `TAC_crack_blur` (bulanıklık) | 2.5 |
| `TAC_crack_vignette` (kenar kararması) | 0.7 |
| `TAC_crack_layers` (vignette katman sayısı, 16-96) | 48, kişisel |
| `TAC_crack_blast` (patlama efekti) | açık |
| `TAC_crack_blastDist` (patlama etki mesafesi, m) | 25 |
| `TAC_crack_blastDuration` (patlama efekt süresi, sn) | 3.5 |
| `TAC_crack_hideHud` | açık |
| `TAC_crack_cooldown` (sn) | 3 |
| `TAC_crack_friendly` (dost atışı) | kapalı |
| `TAC_crack_debug` (test göstergesi) | kapalı, kişisel |

Hepsi global ve `cba_settings.sqf` ile `force` edilebilir (`TAC_crack_debug` hariç).

### Patlama senaryosu (el bombası, 40mm, roket, havan/top)

Aynı efekt (blur + vignette + HUD gizleme) yakın patlamalarda da çalışır. Şiddet mesafeyle **doğrusal** azalır
(0 m = tam, etki mesafesi = 0), arada engel (duvar, araç, zemin) varsa **yarıya** iner; süre = `patlama süresi * (0.5 + 0.5 * şiddet)`.
İki yol vardır:

- **Hasar yolu:** oyuncuya bağlı vanilla `Explosion` olayı (patlamadan hasar aldı) -> şiddet 1.
- **Mesafe yolu:** patlayıcı mermi (config `indirectHit >= 5` ve `indirectHitRange >= 2`, ya da `explosive >= 0.5`) izlenir; yok olduğu son konum patlama noktasıdır.
  Mermi kaynakları: oyuncunun kendi `Fired` olayı, çevredekilerin `FiredNear` olayı (~69 m) ve **ACE Gelişmiş Fırlatma**'nın
  `ace_throwableThrown` olayı (ACE gerçek bombayı kendi yarattığı için). Ek maliyet: her yakın atışta tek hashmap araması (kurşun
  hemen elenir); kare-başı işleyici yalnızca havada patlayıcı varken çalışır ve kendini kaldırır.
- Etki mesafesi mermi büyüklüğüne göre ölçeklenir: `ayar * clamp(indirectHitRange / 8, 0.5, 3)`.
- ACE'nin sildiği vanilla bomba (0.4 sn'den kısa ömürlü `GrenadeCore`) patlama sayılmaz. ACE olayının adından bağımsız olarak, atılan el bombasından 0.15 sn sonra atanın çevresinde aynı sınıftan nesne aranır ve o izlenir.
- `Test göstergesi` açıkken zincir ekrana yazılır: `mermi sınıfı ... patlayıcı: true/false` -> `patlayıcı izleniyor` -> `... patladı | mesafe | etki mesafesi` -> `PATLAMA | şiddet`. Hangi adımda kesildiği görülür.
- Aynı patlama iki yoldan gelirse 0.5 sn içinde tek efekt (güçlü olan kazanır).
- Çok uzak topçu isabetleri (FiredNear 69 m dışı) yalnızca hasar yoluyla yakalanır.

### MP mantığı (crack)

Tamamen yerel oyuncuda; ağa hiçbir şey yayınlanmaz, sunucuya yük sıfır. Yapay zekâ için kod çalışmaz.

### Test adımları

1. Debug konsolunda (**Yerel çalıştır**): `[] call TAC_fnc_crackStart`. Blur + vignette + HUD kapanması ~1.6 sn sürüp HUD geri gelmeli.
2. Gerçek geçişi taklit: `["TAC_suppressed", [ACE_player, 1.5, objNull, "B_762x51_Ball", 800]] call CBA_fnc_localEvent`. Hız 300 yap: tetiklenmemeli. Mesafeyi 5 yap: tetiklenmemeli.
3. `Test göstergesi`ni aç: her mermi geçişi için `hız / mesafe / TETİKLENDİ veya atlandı: neden` yazar.
4. Gerçek test: Zeus ile bir AI'ya oyuncunun çok yakınından ateş ettir. Bekleme süresi (3 sn) içinde ikinci efekt çıkmamalı.
5. **Patlama:** `[5] call TAC_fnc_crackBlast` (5 m uzakta patlama taklidi), `[0] call TAC_fnc_crackBlast` (doğrudan). Sonra gerçek test: yakına el bombası at (vanilla ve ACE Gelişmiş Fırlatma ile ayrı ayrı), 40mm/roket ile yakın bir duvara ateş et. `Test göstergesi` açıkken `PATLAMA | mesafe | etki mesafesi | şiddet` yazılır; duvar arkasında "(engelli)" görünmeli.
6. `call TAC_fnc_crackDebug` ile durum raporu al (efekt takılı kalırsa `[-1] call TAC_fnc_crackEnd` ile zorla temizle).

> Not: ACE gibi arayüz modlarının kendi öğeleri `showHUD`'a bağlı değilse ekranda kalabilir. HUD'u geri yükleyen kod `shownHUD` değerini birebir kullanır.

## Özellik 6 – Silah bakım ve arıza (tüfek + MG)

Her silahın **kir**, **yağ** ve **aşınma** durumu vardır. Atış kirletir ve yağı azaltır; ortam (yağmur, sığ su, tozlu zeminde yatma) ve susturucu hızlandırır.
Arıza ihtimali bunlardan hesaplanır ve **ACE'nin kendi arıza sistemine** verilir (`ace_overheating_fnc_jamWeapon`): arıza türleri Eject / Extract / Feed / Fire / Dud, ACE'nin
"arıza gider" eylemi aynen çalışır. ACE'nin ısıya bağlı arızası ayrıca devam eder; bizim sistem onu değiştirmez.

**İlke: oyuncuya kendiliğinden bilgi verilmez** (uyarı, ipucu, bildirim yok). Silahın durumu yalnızca ACE menüsünden **"Silahı incele"** ile, gözlem diliyle okunur.

### Model

| Değer | Artış / azalış | Etkisi |
|-------|----------------|--------|
| **Kir** 0-100 | atış başına `kirlenme hızı/1000 x kategori x ortam x susturucu`. Tüfek 1, MG x1.3, tabanca x0.5 | arıza çarpanına `kir duyarlılığı x 40 x (kir/100)^2.5` eklenir: temizken ihmal edilebilir, kirlendikçe hızla artar |
| **Yağ** 0-100 | atış başına azalır, yağlayınca +65 | %30 altı sürtünme arızaları; %90 üstü aşırı yağlı: tozda daha çok kirlenir |
| **Aşınma** (atış) | her atış +1 | çarpana `6 x (aşınma/ömür)^3` eklenir; yalnızca silahçı parça değiştirerek sıfırlar |

Arıza türü nedene göre ağırlıklanır: kir -> besleme / kovan atma, düşük yağ ve aşınma -> kovan çıkarma, küçük sabit pay -> kusurlu mühimmat.
Ortam çarpanı (3 sn önbellekli, atış başına hesaplanmaz): yağmur +0.4 x şiddet, sığ suda +0.8, tozlu/çamurlu zeminde yatarken +0.6 (çömelirken +0.2).

**Kategori** config'ten otomatik: birincil silah, şarjör/kayış kapasitesi (`magazines` + `magazineWell`) `MG eşiği`ni (60) aşıyorsa **MG** (daha çok kirlenir, temizlik 45 sn), değilse tüfek (25 sn); tabanca 15 sn. Yanlış sınıflananı `MG olarak zorla` tablosuna yaz. Fırlatıcı ve bomba takip edilmez.

### Güvenilirlik verisi: gerçekçi arıza oranları (silah ve kalibre başına)

Arıza ihtimali artık sabit bir sayı değil, **silahın gerçek güvenilirlik verisine (MRBS)** dayanır:

```
atış başına arıza ihtimali = (1 / MRBS) x durum çarpanı x ortam x genel ölçek
durum çarpanı = 1 + kir duyarlılığı x 40 x (kir/100)^2.5 + yağ duyarlılığı x 10 x ((30 - yağ)/30)^2 + 6 x (aşınma/ömür)^3
```

**MRBS** (Mean Rounds Between Stoppages), temiz, yağlı, yeni silahta iki tıkanma arası ortalama atıştır. Temiz silahta ihtimal tam 1/MRBS'tir (M4'te atış başına ~%0.028).
**Kir duyarlılığı**, tam kirli silahta MRBS'in ne kadar çöktüğünü belirler (çarpan = 1 + duyarlılık x 40); 40 değeri ABD Ordusu 2007 aşırı toz testinden türetildi (aşağıda).
`Arıza ihtimali ölçeği` 1 = gerçek; oyunu zorlaştırmak için artır (gerçek MRBS binlerce atış olduğu için normal bir görevde pek arıza görmezsin; kirlendikçe/yağsız kalınca belirginleşir).
Bilinmeyen silahlar için **kalibre** (ilk şarjörün mühimmat adından) ve **kategori** (tüfek / MG / tabanca) genel değerleri kullanılır; yerleşik tablonun gerçek RHS/CUP sınıf adlarına karşı doğruluğu ACE'nin uyumluluk yamalarındaki sınıf listesiyle sınandı.

| Silah ailesi (örnek sınıflar) | Temiz MRBS | Kir duyarlılığı | Veri kalitesi |
|-------------------------------|-----------:|----------------:|---------------|
| M16A2/A4 (`rhs_weap_m16a4`, `CUP_arifle_M16*`), M4/M4A1/Mk18 | 3600 | 1.0 | **kaynak**: M4A1 + M855 taban değeri 3.592 MRBS; aşırı tozda M4 ~68-195 |
| M16A1 / XM16E1 | 1500 | 1.2 | tahmin (erken hizmet sorunları) |
| HK416 / M27 | 4500 | 0.41 | **kaynak**: aşırı tozda ~257 MRBS |
| FN SCAR (Mk16/17/H/L) | 4000 | 0.35 | **kaynak**: aşırı tozda ~265 MRBS |
| XM8 | 5000 | 0.24 | **kaynak**: aşırı tozda ~472 MRBS |
| G36, L85A2, G3/HK417, FAL, M14, SR-25 | 4000, 2500, 4000, 3500, 3000, 3200 | 0.4-0.9 | tahmin |
| AK ailesi (AKM, AK-74, AK-12, Vz.58, Galil...) | 5000 | 0.25 | tahmin (resmi sayı yok; itibar + tek tüfek günlükleri) |
| M240 / Mk48 | 2900 | 0.55 | **kaynak**: 2002 testinde 2.962 MRBS |
| M60 | 850 | 0.6 | **kaynak**: 2002 testinde 846 MRBS |
| M249 / Minimi | 1000 | 0.6 | tahmin (kullanıcılar M60'tan az güvenilir buluyor ama sayı yok) |
| PKM / PKP / Zafir | 3000 | 0.35 | tahmin |
| MG3 / MG42 | 2500 | 0.5 | tahmin |
| Beretta M9 | 5000 | 0.5 | tahmin: Beretta 17.500 iddia ediyor, ABD MHS şartı 2.000; ortası alındı |
| Glock 17/19 | 6000 | 0.4 | tahmin |
| M1911 / .45 ACP | 2500 | 0.7 | tahmin |
| Makarov / TT | 4000 | 0.3 | tahmin |
| Sürgülü tüfekler | 15000 | 0.2 | tahmin |
| Kalibre genel değerleri (kayıt yoksa) | tüfek 5.56: 3200, 7.62x39: 4500, 7.62/6.5: 3500; MG 5.56: 1000, 7.62: 2500; ağır: 2000; tabanca: 4000 | 0.3-0.6 | tahmin |

**Dürüst not:** gerçekten yayımlanmış sayı bulabildiklerim yalnızca M16/M4 (taban değer ve aşırı toz testi), HK416, SCAR-L, XM8 (aşırı toz testi), M240 ve M60 (2002 testi). Diğerleri yayımlanmış veri bulunamadığı için bilinen itibar ve aile benzerliğine göre
**tahmin**dir ve tabloda öyle işaretlidir. Aşırı toz testinin kendisi tartışmalıdır: Ordu'nun kendi sunumunda iki koşuda M4 için 296 ve 863 tıkanma çıkmış, yani protokol tekrarlanabilir değil. Rakamlar oyun dengesi için makul bir başlangıçtır, kesin bilgi değildir.
> _0.26.2_: adında `arifle_` geçen tüm tüfekler (`ef_arifle_*`, `CUP_arifle_*`...) MG / kayışlı sayılmaz (ilk mermide besleme arızası düzeltmesi).

### Hazırlık görseli (0.30.0)

Adımlar yine ACE self-menü > Roketatar > **Atışa hazırla** altından yapılır (etkileşim yalnızca menüdedir). Her adımdan sonra ekranda kısa süre (`TAC_rkt_hintTime`, 3 sn) siyah zeminli sade bir görsel belirir: fırlatıcının yalnızca prosedürde dokunulan parçaları. Yapılan adımın parçası "açık" konuma geçer (pim çıkar, dayanak açılır, nişangah / horoz kolu kalkar, iç tüp uzar, takılan birim tüpe oturur, durum ışığı kırmızıdan yeşile döner). Hatalı sırada ya da yeniden yüklemede (R) hazırlık sıfırlanınca parçalar katlanmış görünür. Sıradaki adım hiç gösterilmez. Kapatmak için `TAC_rkt_hint`. Görsel ekranın köşesinde küçük durur (siyah zemin yalnızca çizimi kaplar, hızlı solar); **istemci ayarları** (her oyuncu kendisi seçer, sunucu zorlamaz): `TAC_rkt_hintCorner` (sağ üst / sol üst / sağ alt / sol alt), `TAC_rkt_hintSize` (%, 30), `TAC_rkt_hintTime` (sn, 3). Arka bölge (backblast) kontrolü adım değildir; oyuncu kendisi ayarlar.

Görsel, `rktPrepSteps` ile aynı ailelerde çalışır; başlığa özel ek adım gelirse "Başlık fünyesi" parçası otomatik eklenir. Çizim tablosu: `rocket/fn_rktHintLayout.sqf` (parça türleri dosya başlığında).

**Kayışlı makineli tüfekler (0.32.0):** aynı görsel besleme prosedürü için de çıkar (`TAC_mg_feedStep` açıkken). Parçalar silaha özel adım metinlerinden anahtar sözcükle seçilir: besleme kapağı, yatak (tepsiyi kaldır / yatağı kontrol et), kutu, kayış, kapak kilidi, kurma kolu. Yeni kayış takılınca (R) parçalar katlanmış görünür. Ayarlar roketle ortak (`TAC_rkt_hint`, boyut, köşe, süre). Adım sırası M240 ve M249 için TM 9-1005-313-10 / 201-10'dan, diğerleri tahmin.

| Aile | Adım sırası | Kaynak |
|------|-------------|--------|
| M136 AT4, M72, M141 BDM | pim, omuz dayanağı / tüp, nişangah, horoz / ateşleme kapağı | **FM 3-23.25 (2006)** |
| RPG-7, RPG-18/22/26, Panzerfaust, NLAW, SMAW, Carl Gustaf, SPG-9, Javelin, Stinger, Igla, TOW, Metis / Kornet, Titan | genel çalışma sırası | **kaynaksız, tahmin**; resmi kılavuz gelince düzeltilmeli |

### Kilit / uyarı sesleri (hazırlık, 0.31.0)

`addons/main/sound/` içinde beş mono 44,1 kHz `.ogg` var (Python ile üretildi; harmonikler azaltılmış, sıkıştırıcı + limiter ile dinamik aralık daraltılmış, tepe -4,4 dBFS): `tac_seeker_search` (600 Hz titreşimli), `tac_seeker_locking` (1,2 kHz, 4 bip/sn), `tac_seeker_locked` (2 kHz sabit), `tac_rwr_lock` (1 kHz, 2,5 bip/sn), `tac_rwr_launch` (2,2 kHz, 8 bip/sn). **Bağlananlar:** `rhs_weap_fim92` (`tac_compat_rhs.pbo`) `rhs_weap_igla` (`tac_compat_rhs_afrf.pbo`) ve `TMT_FIM92_launcher` (`tac_compat_tmt.pbo`; üst sınıf `Launcher_Base_F`, addon `TMT_Weapon`, oyundan doğrulandı): arama sesi `tac_seeker_locking`, kilit sesi `tac_seeker_locked` (hacim 0,35; ilgili config dosyasında ayarlanır). Motor yalnızca "arama" ve "kilit" olmak üzere iki ses kullanır; `tac_seeker_search` ve RWR sesleri henüz bağlı değil. Üst sınıf adları (`launch_O_Titan_F`, `rhs_weap_strela`) ve `requiredAddons` değerleri ACE'nin RHS uyumluluk yamalarından alındı. Diğer fırlatıcılar için önce `["titan"] call TAC_fnc_lockScan` (fırlatıcılar) ve uçakta `[vehicle player] call TAC_fnc_lockScan` ile hangi sınıfların kilit sesi tanımladığı taranır, çıktıya göre config yaması yazılır. Kilit sesini susturmak değil, değiştirmek mümkün.

### Envanter ikonları (0.33.0)

Tüm TAC eşyalarının kendi ikonu var (`addons/main/data/icons/*_ca.png`, 256x256, şeffaf zemin; mat, soluk renkli, gerçekçi ışık ve doku; sade çizgi film stili değil): AA ve lityum NVG pili (%100 / 75 / 50 / 25 / 10 kademeleri ayrı, altta sade tek renkli 5 çizgilik şarj göstergesi; bitik pil sızıntılı ve kararmış), lens bezi, silah bakım kiti, silah yağı, yedek parça seti, ısı eldiveni, füze pili (BCU), hafif ve ağır yedek namlu. İkonlar 2D yükseklik haritası + ışık yöntemiyle çizilir (telsiz referansındaki gibi: bevel, çukur, kabartma, kenar aşınması, çizik, gren, girinti kiri, yumuşak gölge; mat, eskitilmiş, milsim stil). `tools/gen_icons.py` ile üretilir (`python3 tools/gen_icons.py`; Pillow + numpy gerekir, ~5 sn); beğenmediğini script'te değiştirip yeniden çalıştır. Yeni eşya eklemek için parçaları (`part`, `cyl`, `recess`, `text`) tanımlaman yeter.

**Önemli:** config `.paa` yoluna bakar (`..._ca.paa`), repoda ise `.png` kaynaklar durur. Paketlerken PNG'lerin `.paa`'ya çevrilmesi gerekir: **Mikero pboProject** bunu otomatik yapar (`_ca` son eki = renk + alfa). Addon Builder kullanıyorsan "Binarize all textures" seçeneğini aç ya da PNG'leri TexView 2 ile `.paa` olarak kaydet (aynı klasöre, aynı adla). Çevrilmezse eşya çalışır ama envanterde ikon boş görünür.

### Soğuk Savaş modu (0.36.0; M16 notu 0.36.3)

CBA ayarı **Soğuk Savaş modu** (`TAC_coldWar`, varsayılan kapalı, sunucu zorlayabilir): S.O.G. Prairie Fire, Global Mobilization (GM) ve CSLA gibi içeriklerle kullanmak için sistemi döneme uydurur. Açıkken:

- **Erken M16 ailesi:** `M16` (A2 / A4 değil) M16A1 güvenilirliğine düşer (MRBS 1500, kir duyarlılığı 1.2; Vietnam dönemi tozlanma ve temizlik sorunları), `XM177` / `CAR-15` ayrı profil alır (2200). M16A2 / A4 modern değerinde kalır.
- **Lityum AA pil dönem dışı:** NVG pil ömrü hesabında lityum pil alkalin gibi davranır.
- Modern M4 / HK416 / SCAR gibi aileler tabloda durur ama dönem içeriklerinde zaten bulunmaz.
- Ek olarak mod bağımsız tanıma eklendi: `gm_mg3` (MG3), `pzf44` (Panzerfaust 44, hazırlık adımları ve görsel dahil). Değerler kaynaksız tahmindir.

Dönem içeriğinin silahları (S.O.G. `vn_*`, GM `gm_*`, CSLA `CSLA_*`) kalibre ve alt dize eşleşmeleriyle büyük ölçüde tanınır; tabloda adı bulunamayanlar "GENEL" profile düşer. Hangilerinin düştüğünü görmek için mod yüklüyken tarama aracı çalıştırılır (`["vn_"] call TAC_fnc_wpnScan`, `["gm_"] ...`, `["csla"] ...`); çıktıya göre eşleşmeler eklenir.

**S.O.G. Prairie Fire taraması (`vn_`, 0.36.1):** taramada 129 silah "GENEL" profile düşmüştü; düzeltmeler:
- Mühimmatsız "silahlar" (bıçak, kazma, el aleti: `vn_m_*`) artık takip edilmez (arıza / bakım menüsü çıkmaz).
- `vn_xm177*`, `vn_type56*`, `vn_ak_01`, `vn_kbkg*`, `vn_ppsh41`, `vn_k50m`, `vn_gau5a*`, `vn_type64*` MG değil tüfek sayılır (büyük tambur şarjörler yüzünden MG çıkıyordu); `vn_mg42` MG sayılır.
- `vn_m16*` M16A1 (MRBS 1500) profilindedir (mod açık / kapalı fark etmez), `xm177` ayrı profil; `xm148` eki yüzünden M14 sanılan `vn_xm177_xm148*` ve `vn_l34a1_xm148` düzeltildi.
- Yeni dönem profilleri (hepsi **tahmin**): Stoner 63, BAR M1918, Bren L4, RPD, DP-28, PK, M79, pompalı / av tüfeği, dönem SMG'leri (PPSh, PPS, MAT-49, Sterling, Thompson, vz.61...), M1 / M2 Carbine, Garand, SKS M4956, M21 / L2A1, dönem sürgülü tüfekleri (Springfield, Kar98k, MAS-36, Mosin, vz.54).
- Fırlatıcılar: `vn_rpg2` ve `vn_m20a1b1` (bazuka) güdümlü sanılıyordu, güdümsüz yeniden doldurulabilir oldu.
- `vn_sa7`, `vn_rpg7`, `vn_m72` zaten doğru tanınıyordu. Statik silahlar (M2, M1919, M60, DShK, PK, RPD, SGM, MG42, ZPU-4, ZGU-1, Maxim) doğru türde.
GM (`gm_`) ve CSLA taramaları bekleniyor.

**Global Mobilization (`gm_`) ve CSLA taraması (0.36.2):** 154 + 41 silahtan GENEL kalanlar için dönem profilleri eklendi (hepsi **tahmin**):
- **Doğu Almanya:** `gm_mpikm*` / `mpiak*` AK ailesi, `gm_lmgk500*` RPK. **Batı Almanya / NATO:** `gm_g11` (HK G11), SIG 540 / 550 serisi, `PSG1` / `MSG90`, `HK G8` / `HK21`, `HK53`, `HK512` (pompalı), `C7A1`, `GVM75` / `GVM95`, `gm_lmgm62` (MG3 / Danimarka M/62; internet araştırmasıyla düzeltildi: M/62, MG3'ün Danimarka adlandırması).
- **MG sınıflaması:** `gm_mp5*`, `gm_akm*`, `gm_mpi*`, `gm_hk53*`, `gm_c7a1*`, `gm_gvm*`, `gm_mpm85` büyük şarjörleri yüzünden MG çıkıyordu; tüfek / SMG sayılır. `CSLA_UK59*` MG sayılır.
- **CSLA:** vz.52 / vz.57 tüfekleri, Sa24 / Sa26 SMG, av tüfeği (sürgülü), `LK` hafif makineli tüfek ve CSLA / GM tabancaları dönem profili aldı. `UK59` zaten MG3 / MG42 ailesindeydi.
- **Fırlatıcılar:** `gm_fim43` (Redeye) güdümlü ve Igla adımlarıyla, `gm_milan*` / `ace_compat_gm_milan*` güdümlü ATGM, `gm_pzf84` / `gm_pzf3` Carl Gustaf tipi omuz atarı, `CSLA_P27` RPG-7 tipi. `gm_rpg7`, `gm_rpg18`, `gm_m72a3`, `gm_pzf44`, `gm_9k32m`, `CSLA_RPG7`, `CSLA_RPG75`, `CSLA_9K32` zaten doğru tanınıyordu. Statik silahlar (MG3, DShK, SPG-9, Milan, Fagot, 9K113) doğru türde.
- Tanınmayan / önemsiz: `gm_pallad_d`, `gm_pn3`, `gm_hk69a1` (takip edilmiyor), `CSLA_VG70`, `CSLA_OP54` / `OP63`, `CSLA_M52`, `CSLA_ZH59`, `*Pylons` (uçak askıları) hâlâ GENEL kalabilir.

**İnternet araştırması (0.36.3):** `gm_lmgm62` M60 sanılıyordu; Danimarka M/62 = MG3 çıktı, profil MG3 (2500) yapıldı. M16 için yayımlanmış bir MRBS sayısı bulunamadı; yalnızca 1967 Ordu anketinde (yaklaşık %80 arıza bildirimi), WC 846 barutunun daha kirli yanması ve kromsuz yatak sorunları ile XM16E1 → M16A1 (28 Şubat 1967, kromlu yatak) geçişi doğrulandı. Buna göre kromsuz `xm16e1` 1000 MRBS ve kir duyarlılığı 1.3 (daha kötü), M16A1 1500 olarak tahmin edildi. CSLA `LK` (vz.52 / 52/57 LMG): 25 mermilik şarjör ve 50 mermilik kayış kullanır, saha yorumlarına göre kayış şarjörden kötüdür; MRBS değeri yine tahmin.

**Tarama aracı (0.36.4):** `TAC_fnc_wpnScan` çıktısında artık her silahın / statiğin oyundaki **görünen adı** da yazar (`gm_mpikm72_brn [MPi KM 72]` gibi); sınıf adıyla gerçek silahın eşleşmesini doğrulamak için. İnternet araştırması GM ve CSLA'nın tam silah listesini sınıf adlarıyla vermedi; doğrulama oyundan yapılır.

**GM / CSLA sınıf adı doğrulaması (0.36.5, oyundaki görünen adlara göre):** Taramadaki `[görünen ad]` kısmına göre doğrulananlar: `gm_mpikm*` = MPi KM / KMS-72 (AKM), `gm_lmgk500*` = LMG K 500 (RPK), `gm_mp5*` = MP5 (SG5 adı), `gm_hk33*` = G33 (HK33), `gm_hk53*` = G53 (HK53), `gm_hk512*` = MZF512 (12 kalibre pompalı), `gm_lmgm62` = LMG M/62 (MG3), `gm_g8*` / `gm_mg8*` = G8 / MG8, `gm_sg5xx` = SIG SG550 / 551 / 542, `CSLA_Sa58*` = Sa-58, `CSLA_Pu52/57` = vz.52 / 52/57, `CSLA_LK*` = LK vz.52 (/57) hafif makineli tüfek, `CSLA_UK59*` = UK-59, `CSLA_P27` = P27 ATGL (Pancéřovka). **Düzeltilenler:** `gm_gvm75` = GV M/75 = Danimarka G3'ü (dürbünlü değil); `gm_gvm95` = GV M/95 = Danimarka C7A1'i (G36 benzeri sanmıştım); `gm_mpm85` = Mp M/85 (5.56) = HK53 profili; `CSLA_VG70` = Sa-58 + tüfek bombaatar; `CSLA_OP63` ("OP-63 (NSPU)", gece dürbünü) SVD tipi, `CSLA_OP54` sürgülü nişancı tüfeği (OP = odstřelovací puška varsayımı; kaynaksız). Takip edilmeyen / önemsiz: `gm_pallad_d` (40 mm bombaatar), `gm_hk69a1` (GraPi), `gm_pn3` (gece görüş), `gm_lp1` / `gm_p2a1_launcher` (26.5 mm fişek tabancası), `CSLA_M52` / `CSLA_ZH59` (statik silah parçaları), `*Pylons` (uçak askıları).

**Spearhead 1944 (`SPE_`, 0.36.6):** taramada 69 silahın 51'i GENEL kalmıştı; görünen adlara göre profiller eklendi (hepsi **tahmin**): MG 34 (MG3 / MG42 ailesi: besleme prosedürü çıkar), M1919A4 / A6 (kayışlı MG: M60 / M240 tipi besleme adımları), BAR M1918, FM 24/29, Bren (Brno-Enfield Mk II), StG 44, FG 42, G43, M1 / M1A1 Carbine, sürgülü tüfekler (Kar 98k, Springfield, Enfield No.3, MAS 36), pompalılar (Fusil Mle 208, M37), Luger P08, Sten (düşük güvenilirlik, MRBS 2000), MP 40 / MP 35, Thompson / M3 Grease Gun. Fırlatıcılar: `Faustpatrone` Panzerfaust ailesinde, `RPzB 43 / 54` (Panzerschreck) bazuka tipi. Alev makineleri (M2 Flamethrower, Flammenwerfer 41) takip edilmez. **Statik düzeltme:** PaK 40, FlaK 30 / 36 / 38, leFH 18, 57 mm M1 ve 105 mm obüs "MG" sanılıyordu, top sayılıp bakım dışı bırakıldı (MG42 / MG34 / M1919 / M2 / M45 doğru "MG"). Tripod / havan namlusu "fırlatıcıları" (`SPE_M2_Tripod`, `SPE_M1_81_*`...) silah parçasıdır, atış mantığı için önemsiz. Soğuk Savaş modu bu içerik için değil; ayrı bir II. Dünya Savaşı modu istenirse eklenir.

**Şok dalgası ve optik (0.36.7):** efekt sürerken optiğe geçince / çıkınca bulanıklık kayboluyordu (oyun görüş değişiminde post-process'i sıfırlayabiliyor). Artık görüş, optik, silah ve taret değişimlerinde (CBA oyuncu olayları) efekt SÜRÜYORSA bulanıklık yeniden açılır ve son değerine ayarlanır; geçişten 0.15 ve 0.5 sn sonra bir kez daha uygulanır. Döngü yoktur; efekt sürmüyorsa hiçbir şey yapmaz. `TAC_crack_debug` açıkken "blur yeniden uygulandi" satırı çıkar. **0.36.8:** LPVO dürbünlerinde bulanıklık hiç geri gelmiyordu (dürbün modu efekti silmiş olabilir): artık efekt sürerken optik değişimlerinde bulanıklık efekti SİLİNİP yeniden yaratılır, efekt sürmüyorsa "kirli" işaretlenir ve sonraki şok dalgasında yeniden yaratılır. Düzeltme kaynağı **tahmindir**: sorun oyunun optik çizim aşamasında post-process'i hiç uygulamamasıysa (ör. PiP dürbünler) bulanıklık yine görünmeyebilir.

### İsabet etkileri (0.37.0)

CBA kategorisi **TAC - Gerçekçilik Paketi > İsabet etkileri**. İki bağımsız özellik, hepsi CBA'dan ayarlanır:

**1) Silah isabeti** (`TAC_hit_enabled`, açık): Arma'da silah modeline isabet algılanamaz; bunun yakın karşılığı **kola / ele isabet**tir (`TAC_hit_zone`: kol + el | kol + el + gövde | tüm vücut | **yalnızca el**, kol hariç: vanilla hasar modelinde "eller" bölgesi; ACE tıbbında el ayrı bölge değildir, kol sayılır). Elde birincil silah ya da tabanca varken isabet eden mermi `TAC_hit_weaponChance` (%35) ihtimalle silahı vurur:
- `TAC_hit_unusable` (açık): silah hasarlanır; tetik yalnızca tık verir. Hasar silahın bakım durumunda (indeks 10) tutulur: yere düşünce, kutuya girince, başkası alınca da hasarlı kalır. Onarım: silahçı "Silah Bakımı > Parça değiştir" (Silah Yedek Parça Seti gerekir). "Silahı incele" kartı "HASARLI" yazar.
- `TAC_hit_drop` (açık): silah nişangah, susturucu ve şarjörüyle yere düşer (0.37.3: `DropWeapon` eylemi bazı durumlarda sessizce çalışmadığı için silah doğrudan çıkarılıp yerdeki kaba eklenir). İkisi de bağımsız kapatılabilir.
- Yalnızca mermi (shotBullet) sayılır; patlama / düşme etkilemez. ACE tıbbı varsa `ace_medical_woundReceived` olayı, yoksa vanilla `HandleDamage` kullanılır (hasarı değiştirmez).

**Algılama yöntemi** (`TAC_hit_detect`, varsayılan **ikisi birden**): *Kol / el isabeti* (yukarıdaki) ve *silah nesnesine isabet*: mermi oyuncunun yanından geçerken (vanilla "Suppressed" olayı; mermi konumu + hız vektörü) mermi yolu ile elindeki silahın doğrusu (RightHand elinden `weaponDirection` yönünde, birincil silah dipçik 0.30 m geri / namlu 0.55 m ileri, tabanca 0.05 / 0.15 m) arasındaki en yakın mesafe `TAC_hit_weaponRadius` (cm, 12) altındaysa silah vurulmuş sayılır; silah mermiyi motor düzeyinde durdursa bile tetiklenir. `TAC_wpn_debug` açıkken her geçen mermi için "mermi yolu - silah mesafesi" satırı çıkar (eşiği ayarlamak için). **Kapsam:** oyuncunun elindeki her birincil silah (tüfek, karabina, SMG, MG, keskin nişancı; tüm modlar) ve tabanca; yalnızca oyuncular (yapay zekâ etkilenmez), her oyuncu kendi makinesinde.

**Kararma ayarları sıfırlandı (0.38.1):** ekran bazen yarı kararıyordu: CBA daha önce kaydettiğin eski şiddet değerini (%65) koruyordu. `TAC_hit_blinkPower` -> `TAC_hit_blinkStrength` ve `TAC_hit_blinkMinDamage` -> `TAC_hit_blinkMinHit` olarak yeniden adlandırıldı; eski kayıtlı değerler geçersiz, varsayılanlar (şiddet %100 = tam siyah, asgari hasar 0) geçerli. Şiddeti elle düşürmedikçe her isabet tam siyah verir.

### Recoil güçlendirme (0.42.1)

CBA "TAC - Gerçekçilik Paketi > Recoil": **Recoil güçlendirme** (`TAC_recoil_boost`, 0.5-6, varsayılan 1.8) kategori çarpanı ve "Maksimum çarpan" (tavan) uygulandıktan **sonra** çarpılır, yani eski tavana (3) takılmadan tüm silahların recoil'ini artırır; son güvenlik **Sert tavan** (`TAC_recoil_hardCap`, 1-30, varsayılan **4**; 0.42.3: çok yüksek çarpanlarda nişan "kilitlenebiliyor", güvenli varsayılan 4, güçlendirme varsayılanı 1.5). **Hangi kategoriler** (`TAC_recoil_boostC1..C5`): güçlendirme varsayılan olarak yalnızca **5.56 / 5.45 (kat. 2), 7.62x39 / 6.5 (kat. 3) ve 7.62x51 / 54R (kat. 4)** silahlara uygulanır; tabanca kalibreli SMG / PDW (kat. 1) ve yüksek kalibre .338 / .50 (kat. 5) güçlendirilmez (yalnızca kendi kategori çarpanları geçerli; kutularla değiştirilebilir). **Tabancalara dokunma** (`TAC_recoil_skipPistols`, açık): elde tabanca (el silahı) varken çarpan 1'dir; tabanca kalibreli SMG / PDW'ler normal uygulanır. Üst sınırlar yükseltildi: genel ölçek 5, tavan 20, kategori çarpanları 12. Önbellek anahtarı silah türünü de içerir (aynı mühimmatla tabanca <-> SMG geçişi doğru yeniden hesaplanır). Test göstergesi (`TAC_recoil_debug`) güçlendirmeyi ve tabancayı yazar. **Not:** gerçek motor tavanını bilmiyorum; `setUnitRecoilCoefficient` belgelerde üst sınır belirtmiyor, çok yüksek çarpanlarda nişan kontrolden çıkabilir; sert tavanı ona göre ayarla.

### Hardcore recoil: atış sarsıntısı, SMG / AR / AK (0.43.0)

Güçlendirme varsayılan kategorileri değişti: **SMG / PDW (kat. 1), AR 5.56 (kat. 2) ve AK 7.62x39 (kat. 3) AÇIK; ağır kalibre 7.62x51 (kat. 4), .338 / .50 (kat. 5) ve tabanca KAPALI.** Üst sınırlar kaldırıldı: güçlendirme 30'a, sert tavan 100'e kadar. **Atış sarsıntısı** (`TAC_recoil_kick`, açık, istemci ayarı): her atışta `addCamShake [güç, süre, sıklık]` (`TAC_recoil_kickPower` 5, `TAC_recoil_kickTime` 0.4 sn, `TAC_recoil_kickFreq` 22; güç kategoriye göre SMG x0.7, AR x1, AK x1.3, ağır x1.6, aşırı x2); aynı kategori kutularını ve tabanca kuralını kullanır. Silahın kendi recoil'i sıfır / çok düşükse (başka mod kısıyorsa) recoil çarpanı 0 x N = 0 kaldığından sarsıntı yine de recoil hissi verir. Kamera sarsıntısı silahın nişan yönünü kaldırmaz (motorda piyade nişan yönünü doğrudan ayarlayan bir komut yok); yukarı tırmanma için `TAC_recoil_boost` gerekir.

### 0.51.3: duman ayarlarının maksimumları 1.5 kat

CBA slider üst sınırları 1.5 kat: genel çarpan `TAC_smk_scale` 3 -> 4.5, seri atış / ısı / kir (`TAC_smk_burst` / `_heat` / `_dirt`) 3 -> 4.5, opaklık 8 -> 12, süre 4 -> 6. Yoğunluğun işlevde kıstığı üst sınırlar da 1.5 kat artırıldı (boyut / ömür 1.6 -> 2.4, parça sayısı 3 -> 4.5 ve en çok 12 -> 18, alfa yoğunluk payı 1.5 -> 2.25 ve en çok 4 -> 6), yoksa slider'ı yükseltmek bir noktadan sonra görüntüyü değiştirmezdi. Varsayılan ayarlarda görünüm aynı.

### 0.51.2: birinci şahıs duman önlemi kaldırıldı

Duman her kamera açısında aynı: 0.55 m ileride doğar, boyut ve alfa birinci şahısta da üçüncü şahıstaki gibi (önceden 1.1 m ileride, x0.55 boyut, x0.6 alfa). Küçük / şeffaf başlayıp büyüyen doğuş eğrisi (ani perde olmasın) tüm açılarda duruyor.

### 0.51.1: duman daha opak

`TAC_smk_opacity` üst sınırı 4 -> 8, varsayılan 1 -> 1.5. Taban alfa 0.7 + 0.5 x yoğunluk -> 0.9 + 0.6 x yoğunluk (en çok 4). Opaklık 1'in üstüne çıkınca atış başına parça sayısı da artıyor (`floor((opaklık - 1) x 1.5)` ek parça, en çok 12): tek parçanın alfası 1'de doyduğu için gerçek yoğunluğu üst üste binen parçalar veriyor. Birinci şahıs azaltmaları (x0.6 alfa, x0.55 boyut, 1.1 m ileride doğma) aynen duruyor.

### 0.51.0: namlu parlaması geri alındı, yalnızca kıvılcım kaldı

Oyunun parlamasını değiştirme denemeleri (0.48.1 - 0.50.1) geri alındı: `CfgCloudlets >> RifleAssaultCloud2` (gaz bulutu) ve `CfgWeapons >> Default` (namlu ışığı) yamaları, `requiredAddons`'taki `A3_Data_F` / `A3_Weapons_F` eklemeleri, isteğe bağlı `addons/flash` doku PBO'su, `assets/flash`, `tools/gen_flash_tex.py` ve `tools/make_pbo.py` kaldırıldı. Oyunun kendi gaz bulutu / duman / ışık / model parlaması aynen geri geldi (model parlama dokusu zaten betikle değiştirilemiyordu).

TAC tarafında yalnızca kıvılcım kaldı: CBA `TAC_flash_enabled` (kıvılcım açık / kapalı) ve `TAC_flash_sparks` (sıklık çarpanı). Gece ışığı (`TAC_flash_light`) ve klasik bulut biçimi (`TAC_flash_style`) kaldırıldı. Kıvılcım: 2 - 4 parça, çok hızlı (0.05 - 0.12 sn), küçük, turuncu-beyaz; gündüz nadir, geceye doğru ve uzun seri atışta artar; susturucuda neredeyse yok. TAC namlu dumanı (`TAC_smk_*`) olduğu gibi duruyor.

### 0.50.1: flash PBO'su için ham PBO paketleyici (`tools/make_pbo.py`)

Oyunda doğrulandı: PBO önekini oyun klasör düzeyinde eşliyor, bizim PBO'da olmayan dosyalar (ör. `muzzleflash_rocket_set01_ca.paa`) orijinalinden okunmuyor. Bu yüzden orijinal `data` klasörünün TÜM dosyaları (paa + binarize rvmat) PBO'da olmalı. Mikero pboProject binarize dosyaları reddettiği için `tools/make_pbo.py` (işleme / kontrol yapmayan ham PBO paketleyici; kendi ayrıştırıcımla doğrulandı) ve güncel `addons/flash/README_KURULUM.txt` eklendi. `assets/flash/seffaf` PNG'leri alfa 1/255 (bazı dönüştürücüler tam sıfırı boş yazıyor).

### 0.50.0: model parlaması için isteğe bağlı doku PBO'su (`addons/flash`, `tac_flash`)

Yıldız şeklindeki parlama bir **proxy modeli** (MX: `\a3\data_f\proxies\muzzle_flash\muzzle_flash_rifle_mk20`), betikle / config ile gizlenemez. MX modelinden (`MX_F.p3d`) ve proxy dosyalarından okunan yollara göre neredeyse tüm tüfek / tabanca / MG / susturucu proxy'leri aynı iki dokuyu kullanıyor: `a3\data_f\proxies\muzzle_flash\data\muzzleflash_rifle_set01_front_ca.paa` ve `..._side_ca.paa`. Roket parlaması (`muzzleflash_rocket_set01_ca.paa`) ve eski set'ler (`muzzle_flash1/2/3`, `2x2`, GMG, GM6, XM25) etkilenmez.

- Yeni ayrı PBO iskeleti `addons/flash/` (`$PBOPREFIX$` = `a3\data_f\proxies\muzzle_flash\data`, `config.cpp` yalnız `CfgPatches`, `README_KURULUM.txt`). İçine aynı adlı iki `.paa` konup paketlenince oyundaki dokuyu aynı yolda değiştirir.
- Kaynak PNG'ler `assets/flash/` (`tools/gen_flash_tex.py` üretir): `seffaf/` (parlama tamamen yok) ve `kucuk_kivilcim/` (şeffaf zemin + birkaç küçük turuncu-beyaz nokta). `.paa`'ya Arma 3 Tools `ImageToPAA` ya da TexView 2 ile çevrilir.
- İsteğe bağlı: PBO yüklenmezse oyunun parlaması aynen kalır (CBA ile açılıp kapanmaz). Oyunun aynı yoldaki dosyayı bizim PBO'dan alıp almadığı oyunda denenmeli.
- `tac_main` kodu değişmedi (yalnız sürüm).

### 0.49.1: config.cpp'de fazladan `};` düzeltildi (derleme hatası)

0.49.0'da `CfgWeapons >> Default` yamasından sonra fazladan bir `};` kalmıştı: `CfgWeapons` erken kapanıyor, sonraki `#include`'lar (NVG pili, bakım kiti, MG) dışarıda kalıp Mikero'da "inherit class 'CBA_MiscItem' does not exist / pbo_Make failed" veriyordu. Kaldırıldı. Ek: `config.cpp` ve tüm `.hpp` dosyaları için süslü / köşeli / normal parantez dengesi kontrolü yapıldı.

### 0.49.0: oyunun namlu parlaması kökten kaldırıldı, CBA'dan seçilebilir kıvılcım / klasik bulut

- **Config (kökten):** `CfgCloudlets >> RifleAssaultCloud2` görünmez (alfa 0, boyut 0.01, ömür 0.02 sn, aralık 1); `CfgWeapons >> Default` namlu ışığı kapalı (`fireLightIntensity` 0, süre 0.01). Yani oyunun sarı bulutu ve ışığı hiç çizilmez. Kendi bulutunu / ışığını tanımlayan mod silahları (RHS, CUP) etkilenmez.
- **Yerine (betik, CBA `TAC_flash_style`, istemci ayarı):** 0 Kapalı; 1 Kıvılcım + gece ışığı (varsayılan); 2 Klasik küçük gaz bulutu (şeffaf gri, sarı değil).
- **Kıvılcım:** çok hızlı (0.05 - 0.12 sn), küçük (1.5 - 3 cm), turuncu-beyaz, 2 - 4 adet. İhtimal = (0.06 + 0.54 x (1 - `sunOrMoon`)) x aparat x `TAC_flash_sparks` x (1 + 0.6 x seri atış payı): gündüz nadir, akşama / geceye doğru artar, uzun seri atışta biraz daha sık. Gece kısa (0.05 sn) sıcak-beyaz ışık (`TAC_flash_light`).
- Aparat: susturucu ışık x0.08 / kıvılcım x0.05, alev gizleyici x0.35 / x0.4.
- `TAC_flash_enabled` kaldırıldı, yerine `TAC_flash_style`.
- Config değişikliği CBA ile açılıp kapanamaz (yükleme anında sabit): oyunun eski bulutunu geri istersen `config.cpp`'deki iki yamayı (`CfgCloudlets`, `CfgWeapons >> Default`) kaldırıp PBO'yu yeniden paketle.

### 0.48.1: vanilla namlu gaz bulutu küçültüldü (gündüz sarı perde)

Oyunun parlamasını `configFile >> "CfgWeapons" >> <silah> >> "GunParticles"` -> `RifleAssaultCloud1` -> `type = RifleAssaultCloud2` (`CfgCloudlets`) olarak buldum: renk gri (0.9, alfa 0.055), boyut 0.33 -> 1.8 m, ömür 0.8 sn. Sarı görünmesinin sebebi namlu ışığının (0.48.0'da zaten yumuşattım) bu gri bulutu turuncuya boyaması. Yama (`CfgCloudlets >> RifleAssaultCloud2`): ömür 0.45 sn, boyut 0.2 -> 0.85 m, alfa 0.035 / 0.016 / 0.005 / 0.001 (yaklaşık %35 daha saydam). Config yaması CBA ile ayarlanamaz (sabit); küçük bırakıldı. RHS / CUP gibi kendi gaz bulutunu tanımlayan silahlar etkilenmez.

### 0.48.0: gerçekçi namlu parlaması, duman görüşü kapatmıyor

Yeni dal değil, aynı dal (`claude/tac-0-47-muzzle-smoke`). Ekran görüntüsündeki dev sarı bulut büyük ihtimalle benim 0.47.3 dumanımdı: alfa 1'in üstü + kamera önünde doğan büyük parçacıklar, namlu ışığıyla sarı aydınlanıp görüşü kapatıyordu.

- **Duman (birinci şahıs):** 1.1 m ileride doğar (3. şahıs 0.55), boyut x0.55, alfa x0.6, küçük başlayıp büyür, şeffaftan başlar (gözün önünde bir anda koyu perde olmaz).
- **Yeni "namlu parlaması" (`TAC_flash_enabled`, `TAC_flash_sparks`, `TAC_flash_light`):** gece 0.05 sn kısa sıcak-beyaz yerel ışık (1 - `sunOrMoon`), gündüz ve akşam seyrek küçük kıvılcımlar (ihtimal 0.12 + 0.38 x sqrt(`sunOrMoon`): gece nadir, gündüz / akşam daha sık; 1-3 parça, 2-3 cm, 0.10 - 0.22 sn, turuncu-beyaz). Namlu aparatı config'ten okunur: susturucu ışık x0.08 / kıvılcım x0.05, alev gizleyici x0.35 / x0.4, fren ışık x1.1; susturucu sayımı duman şiddetinde de artık yalnızca gerçek susturucu (önceden her namlu aparatı susturucu sayılıyordu).
- **Config yaması (`CfgWeapons >> Default`):** `fireLightDuration` 0.05 -> 0.03, `fireLightIntensity` 0.2 -> 0.1, `fireLightDiffuse` [0.937, 0.631, 0.259] -> [0.95, 0.85, 0.7] (daha az sarı). `requiredAddons`: `A3_Data_F`, `A3_Weapons_F` eklendi. RHS / CUP gibi kendi `fireLight*` değerini tanımlayan silahlar etkilenmez.
- **Yapılamayan:** silah modelinin kendi parlama dokusu (zasleh) config'te ve betikle gizlenemez; vanilla `GunParticles` efektleri değiştirilmedi.

### 0.47.4: duman süresi uzatıldı

Parçacık ömrü taban x1.3 -> x1.9 (yoğunluğa göre yaklaşık 1.7 - 4.9 sn). Yeni ayar `TAC_smk_life` ("Duman süresi çarpanı", 0.3 - 4, varsayılan 1) süreyi çarpar.

### 0.47.3: duman 1'in üstünde alfa, daha yoğun

Parçacık alfası 1'in üstüne çıkabilir (taban 0.7 + 0.5 x yoğunluk, çarpanla en çok 2.5); atış başına parça sayısı 1 - 4 yerine 2 - 5; orta aşama alfa x0.9. `TAC_smk_opacity` üst sınırı 3 -> 4.

### 0.47.2: duman daha opak ve %30 uzun ömürlü

Taban alfa 0.22 + 0.30 x yoğunluk -> 0.40 + 0.35 x yoğunluk (en çok 0.95), orta aşama alfa x0.85; parçacık ömrü %30 uzun (1.2 - 3.3 sn). `TAC_smk_opacity` yine çarpandır.

### 0.47.1: duman daha opak

Duman çok saydamdı: taban alfa 0.10 + 0.20 x yoğunluk -> 0.22 + 0.30 x yoğunluk (en çok 0.95), orta aşama alfa x0.7 (önceden x0.5). Yeni ayar `TAC_smk_opacity` ("Duman opaklığı", 0.2 - 3, varsayılan 1) alfayı çarpar.

### 0.47.0: namlu dumanı (seri atış / ısı / kir), respawn sonrası gri ekran, makul varsayılanlar

Yeni dal: `claude/tac-0-47-muzzle-smoke`.

**Namlu dumanı (yeni `smoke` modülü, CBA "Namlu dumanı", hepsi istemci ayarı):** atışta namlu ucunda gözle görülür duman tütmesi. Yoğunluk = mühimmat enerjisi (5.56 ~0.85, tabanca ~0.35, .50 ~2; susturucu x0.4) x `TAC_smk_scale` (genel çarpan) x (0.15 + 0.6 x **seri atış** x `TAC_smk_burst` + 0.8 x **namlu ısısı** x `TAC_smk_heat` + 0.7 x **silah kiri** x `TAC_smk_dirt`). Seri atış: birim başına sayaç (2.5 sn'de sönümlenir, 8 atış ~ tam etki): katsayı seri atışta artar. Isı: kendi silahında ACE namlu sıcaklığı (`ace_overheating_<silah>_temp` / 200 °C; ACE sıcaklığı yoksa seri atış sayacı), başkalarında yavaş birikimli (25 sn) vekil sayaç. Kir: kendi silahında TAC bakım kiri (kirli silah daha koyu ve daha çok duman). Temiz soğuk silahta tek atış neredeyse görünmez (abartısız), seri atışta, ısınınca, kirliyse belirgin. Silah sınıfı hiç kullanılmaz: vanilla ve tüm CDLC / mod silahlarında aynı çalışır. Kendi atışın `Fired`, yakındaki arkadaş / yapay zekâ atışları `FiredNear` ile (ek ağ trafiği yok; `TAC_smk_others`, `TAC_smk_range` 50 m). Parçacık (`drop`, `\A3\data_f\cl_basic`): yoğunluğa göre 1 - 4 parça, boyut, ömür (0.9 - 2.5 sn) ve saydamlık artar; kirliyse koyulaşır; rüzgârla sürüklenir; çizim hızı sınırlı (0.06 sn). Parçacıkların görünümü oyunda denenmedi (sprite / boyut ayarı gerekebilir: `TAC_smk_scale`).

**Respawn sonrası ekran gri kalıyor (DRO ve benzeri):** iki sebep düzeltildi. (1) 0.45.0'daki sönme gözlemcisi (`dthWatch`) sönme penceresinin sonunda, zamanlayıcı efekti kapattıktan sonra son bir turda efekti küçük artık değerle yeniden açabiliyordu (özellikle uzun `TAC_dth_respawnFade`'de ekran hafif gri kalırdı): artık pencere bitince efektler kesin nötr + kapalı, karartma gizli (son garanti) ve sönmenin son %10'unda efekt yeniden açılmaz. (2) Takılı kalma koruması: efekt sürerken oyuncu CANLI ve yaralı değilse 1.5 sn sonra efekt sönmeye alınır (ölümde yeni beden: respawn süresi, yaralıdan kalkış: kalkış süresi); DRO gibi sistemlerde birim değişimi olayı gelmese de efekt takılı kalmaz. CBA istemci ayarlarının sunucudan zorlanması (`force`) bunu etkilemez (değerleri okur, yaşam döngüsü kodda).

**Makul varsayılanlar:** 0.46.0'daki sert değerler geri alındı (recoil ölçek 1 / güçlendirme 1.3, silah düşürme %70, vurulma ekranı süre 4 sn / blur 1.2 / vignette 80, ölüm ekranı bekleme 2 / 1 sn, koyuluk 80, blur 3, gri 80, crack mesafe 3 / blur 1.5 / vignette 0.6 / süre 1.6, stres kazanç 0.3 / en çok 3, ...). Toplam 24 ayar.

### 0.46.3: 6.5 mm recoil'i düşürüldü

6.5 mm (6.5x39 vb.) enerjiye göre "orta" (kategori 3, 7.62x39 ile aynı) sayılıp ~3.6 kat recoil alıyordu (m3 1.9 x ölçek 1.27 x güçlendirme 1.5). Adında `65x` / `6.5` geçen mühimmat artık en fazla kategori 2 (hafif, 5.56 ile aynı: ~2.9 kat) sayılır (`TAC_fnc_recoilGetCategory`). Başka kalibreye ya da başka kategoriye almak için "Kategori istisnaları" tablosu (`ammo=kategori`) bunu ezer. Daha da düşük istersen `TAC_recoil_m2` ya da `TAC_recoil_boost` değerini azalt.

### 0.46.1: roket varsayılanları gerçek veriye yakın

0.46.0'daki test değerleri geri alındı: `TAC_rkt_scale` 5 -> 1 (profil tablosundaki taban ihtimaller kullanılır: tek kullanımlık modern ~%1, eski / Doğu ~%2, RPG-7 tipi %2, modern omuz atarı %0.8, güdümlü %2.5; hepsi tahmin, yayımlanmış tek sayı yok), `TAC_rkt_dudChance` 7 -> 2 (hedefte patlamama; RPG-7 / M72 sınıfı mühimmatta gerçekte yaklaşık %1 - 3), `TAC_rkt_testChance` 0.777 -> 0 (test asgarisi kapalı). Daha sık arıza istersen `TAC_rkt_scale` değerini artır.

### 0.46.0: optik kirlenmesi kaldırıldı, varsayılanlar güncellendi, silah kameraya girmesin

Yeni dal: `claude/tac-0-46-defaults`.

**Optik buğu / kir sistemi kaldırıldı:** `optic` modülü silindi (buğu / kir PP efektleri, "Optiği sil", `TAC_opt_*` ayarları, Lens Bezi eşyası `TAC_LensCloth` ve ikonu). Atışla lens kirlenmesi, tam temizlikte lens silme ve incele kartındaki optik satırları kaldırıldı. Eski kayıtlı `TAC_opt_*` ayarları ve envanterdeki `TAC_LensCloth` (varsa) yok sayılır / eksik eşya olarak görünür.

**Varsayılanlar:** paylaşılan `cba_settings.sqf` değerleri koddaki varsayılan oldu (32 ayar değişti: crack, ölüm / yaralı ekranı, isabet, nvg dakika/saat 60, recoil, roket, stres, bakım vb.). Gerekli yerlerde kaydırıcı aralıkları genişletildi. Dikkat çeken değerler: `TAC_rkt_scale` 5 (ateşlenmeme ihtimali 5 kat), `TAC_rkt_testChance` 0.777322 (asgari ateşlenmeme %0.78), `TAC_hit_detect` 0 (kol / el isabeti), `TAC_hit_zone` 3 (yalnızca el), `TAC_hit_weaponRadius` 2 cm, `TAC_dth_*` (anında siyah, bekleme 0, `TAC_dth_dark` 100).

**Silah kameranın içine giriyor (Western Sahara FN FAL vb.):** `setUnitRecoilCoefficient` silahın geri gitme hareketini de çarptığından ağır silahlarda (7.62x51 kategori 4: m4 1.96 x ölçek 1.27 = ~2.5) model kameraya girebiliyordu. 0.46.0'daki `CfgRecoils >> kickBack` okuması YANLIŞTI (CfgRecoils girdileri sınıf değil dizi: RPT'de `recoil_single_mx/ is not a class (kickBack accessed)` uyarısı); 0.46.2'de kaldırıldı. Yerine `TAC_recoil_heavyMax` (varsayılan 1.6): ağır kalibre (kategori 4 - 5) silahların toplam çarpanı bu değeri geçmez, taban recoil'in altına inmez; 0 = sınır yok. Girmeye devam ederse değeri düşür (1 = taban recoil). Recoil kapalıyken de giriyorsa sorun silahın kendisindedir.

### Gevşek şarjör: 30 yerine 29 / 28 daha az arıza (0.45.8)

Kutu şarjör kapasitesinden 1 - 2 mermi eksik yüklenirse (yaylanma azalır) besleme arızası ihtimali azalır. CBA "Silah bakım ve arıza": `TAC_wpn_underload` (açık), `TAC_wpn_underloadBonus` (%, varsayılan 12; sunucu ayarı). Yükleme anında (`Reloaded`; oturum başı takılı şarjörde ilk atışta yedek kayıt) şarjörün kapasitesi (config `count`) ve mermi sayısı durum indeksi 11'e yazılır; `TAC_fnc_wpnUnderload`: eksik = kapasite - yüklenen, birim = max(1, yuvarla(kapasite / 30)) (bantlı / çift şarjör 60 ve benzerleri orantılı: 60'lıkta 2 eksik = "1 mermi", 4 eksik = "2 mermi"), seviye <= 1 -> seviye x B, 1 - 2 -> (1 + (seviye - 1) x 0.6) x B: 29/30 ~%12, 28/30 ~%19 daha az arıza; daha fazla eksik (yarım şarjör) bonus vermez; kapasite 10 - 100 dışı ve kayışlı MG'de yok. RHS / CUP / vanilla fark etmez (kapasite config'ten). Karta satır EKLENMEZ (0.45.9: istenmedi); etki yalnızca daha seyrek arıza olarak hissedilir ve o şarjör değişene kadar sürer.

**GreenMag (Steam 2352603233, CoseDola | Miller, APL-ND, ACE + CBA gerekir):** boş şarjörleri envanterde tutar, ACE self-menüden şarjör boşaltma / doldurma ve paketli mermi ekler; ACE magazinerepack'i kapatır; RHS USAF için ayrı uyumluluk yaması var, diğer modlar kalibreye göre temel sistemle çalışır; jam / arıza davranışına dokunmaz. TAC ile uyumlu: TAC şarjör sınıflarını değiştirmez, yalnızca `Reloaded` olayındaki sayıyı okur; GreenMag ile şarjörü boşaltıp 28 doldurup takmak tam bu özelliği tetikler. Bilinen GreenMag sorunu: boş şarjörü sürükle-bırakla silah yuvasından çıkarmak şarjörü kaybettirir (GreenMag'in kendi hatası). CUP için yama listede yok; temel sistem çalışmalı (denenmedi).

### Fragmentasyon silahı düşürmez (0.45.7)

ACE frag (el bombası / patlama parçaları) parçacıkları `shotBullet` simülasyonuyla üretilir ve silahı düşürüyordu. Yeni `TAC_fnc_hitIsBullet`: mühimmat `shotBullet` olmalı ve sınıf adında `frag` / `spall` geçmemeli (ACE_frag_tiny ... huge, ACE_frag_spall_*); sonuç sınıf başına önbelleğe alınır. Silah düşürme / bozma yolları (`hitProjectile` izleme, `hitOnSuppressed` olay, `hitOnWound` kol isabeti) yalnızca gerçek mermide çalışır. Vurulma ekranı (vignette / tünel) frag isabetinde yine gelir. Başka bir parçacık sınıfı hâlâ düşürürse sınıf adını söyle (adında frag / spall geçmiyorsa ekleriz).

### Roket hazır ama ateşlenmiyor: incele kartı nedeni yazar (0.45.6)

Hazırlık yapılmış fırlatıcının ateşlenmemesinin nedeni (ACE emniyeti, hazırlığın geçersiz sayılması, güdümlü güç / pil / soğutma, ateşlenmeme zarı) kartta görünmüyordu. Artık `TAC_fnc_rktMisfireCheck` her çıkışında son tetik denemesinin sonucunu birime yazar (`TAC_rkt_why`, `TAC_rkt_whyT`) ve **"Fırlatıcıyı / mühimmatı incele"** kartı **"Son tetik denemesi (N sn önce): ..."** satırını gösterir: `emniyet` (ACE emniyeti AÇIK: silah ateşlenmez), `hazirlik` (hazırlık yapılmamış ya da geçersiz: mühimmat / fırlatıcı değişince imza uyuşmaz), `kullanamaz` (CBA: silah kullanılamıyor), `guc` / `pil` / `sogutma` / `isindi` (güdümlü), `zar` (ateşlenmeme: tetik tık verir), `serbest` (engel yok). Ayrıca **"Tetik engeli eylemi: yerinde / KAYIPTI, yeniden kuruldu"** satırı (ACE gizli DefaultAction eylemi). Not: ateşlenmeme zarının sonucu ("Ateşlenmedi: bekle ...") kart / menüde tetik çekilmeden gösterilmez (0.45.0): ilk çekişte tık sesi + bekleme başlar, ondan sonra görünür. Bilgi yalnızca isteyince (incele) gösterilir.

### Vignette: varsayılan yine dosyasız katmanlar, doku isteğe bağlı (0.45.5)

Doku modunda ilk mermide "tamam"a tıklatan oyun uyarısı çıktı (`.paa` pakette olsa da çıkıyor; RPT silindiği için metin görülemedi; en olası sebep: oyun `vignette_ca.paa` resmini ya da dosyayı yükleyemiyor: PBO'da yok / yanlış önek / geçersiz `.paa`; `loadFile` ile dosya yoklaması da ikili dosyada tetik olabilir). Çözüm: **varsayılan artık dosyaya hiç dokunmaz.** CBA "Vignette biçimi" (`TAC_crack_vigStyle`; eski `TAC_crack_vigMode` kayıtlı değeri karışmasın diye yeni ad): **0 Katmanlar** (varsayılan): üst üste binen dikdörtgen katmanlar (opaklık kenara doğru birikir; dikiş / ince çizgi olmaz; dosya gerekmez; maliyet ~0.5 x katman sayısı tam ekran alfa karışımı: 32 katmanda ~17 ekran, orta seviye kartta 1080p'de tahminen 0.4-0.8 ms), 1 Halkalar (çakışmayan halkalar, en hafif, ince çizgi görülebilir), 2 Doku (tek resim; yalnızca seçilirse dosyaya bakılır; yoksa katmanlara düşer). `TAC_crack_layers` varsayılanı 32 (bantlaşma / maliyet dengesi; FPS düşerse azalt). Tam şiddet aşamasında aynı şiddetle yeni çağrı kontrollere hiç dokunmaz (komut yağmuru yok).

### Vignette dokusu yoksa uyarı vermez, halkaya düşer (0.45.4)

Doku modunda (0.45.3) `vignette_ca.paa` pakette yoksa (PNG `.paa`'ya çevrilmemişse) ilk vignette'te (mermi yakından geçince / vurulunca) oyun `ctrlSetText` için ekranda "Picture ... not found" UYARISI veriyordu. Artık oturumda bir kez `loadFile` ile dosyanın varlığına bakılır; **yoksa halka moduna otomatik düşülür** (uyarı çıkmaz, RPT'ye `[TAC][CRACK] vignette dokusu (vignette_ca.paa): BULUNAMADI ...` yazılır); varsa doku modu kullanılır (RPT: `bulundu`). Çizgisiz vignette için PNG'yi `.paa`'ya çevir (bkz. 0.45.3): `addons/main/data/vignette_ca.png` -> `vignette_ca.paa`.

### Vignette çizgileri ve maliyeti: doku modu (0.45.3)

**Çizgiler:** 0.45.1'deki halka vignette'i (çakışmayan dikdörtgen şeritler) şerit birleşimlerinde ince çizgi / bant veriyordu: bitişik kontrollerin kenarları piksele ayrı ayrı yuvarlanıyor (1 piksellik boşluk ya da çift kaplama) ve her halkanın alfası sabit olduğundan halkalar arası basamaklar görünüyordu. **Doku modu (varsayılan, `TAC_crack_vigMode` = 1):** tek bir `RscPicture` (`addons/main/data/vignette_ca.png` -> `vignette_ca.paa`, 512x512, siyah, alfa: kenarda opak, merkeze yumuşak sıfırlanır, titreşimli yani bantsız); şiddet `ctrlSetFade (1 - şiddet)` ile ayarlanır. Çizgi / dikiş / bant yoktur. Profil eski vignette'le aynı (genişlikte %20, yükseklikte %32, yumuşak geçiş, köşeler doğal olarak daha koyu). Doku `tools/gen_vignette.py` ile üretilir (`python3 tools/gen_vignette.py`; Pillow + numpy). **Doku `.paa`'ya çevrilmeli** (ikonlarla aynı şart: Mikero pboProject `_ca` son ekiyle otomatik çevirir; Addon Builder'da "Binarize all textures"; ya da TexView 2). Çevrilmezse vignette görünmez: CBA'dan "Vignette biçimi" = Halkalar'ı seç (doku gerekmez, ince çizgiler olabilir).

**Maliyet (ölçülmedi, tahmin):** doku modu = 1 kontrol, 1 tam ekran alfa karışımı: 1080p'de orta seviye ekran kartında yaklaşık 0.05-0.2 ms, 4K'da 0.2-0.8 ms (yüzlerce FPS'te birkaç FPS). Halka modu: 4 x halka çakışmayan şerit (~0.8 ekran dolgusu, 128 kontrol). Eski üst üste binen katmanlar: 48 katmanda ~25 ekran dolgusu. Vignette tek başına 70 FPS kaybettirmez; asıl ağır olan **DynamicBlur** (vurulma tünelinde varsayılan değer `TAC_crack_blur` 2.5 x `TAC_hit_tunnelBlur` 2 = 5: çözünürlükle ve değerle büyür, yüksek çözünürlükte ya da zayıf ekran kartında birkaç ms) ve ppEffect yaratma takılmaları (0.45.0'da kaldırıldı). Ayırmak için debug konsolu: yalnız vignette `[8, 1, false, 0, 1, false, 0.9] call TAC_fnc_crackStart`, yalnız blur `[8, 1, false, 2, 1, false, 0] call TAC_fnc_crackStart`; FPS izleme `[] spawn {for "_i" from 1 to 20 do {hintSilent format ["FPS %1 | en düşük %2", round diag_fps, round diag_fpsMin]; sleep 0.5}}`.

### Revive / respawn sonrası tetik engeli (0.45.2)

Vanilla revive ve respawn kullanıldığı bildirildi: bu sistemler birimin eylemlerini (`addAction`) sıfırlayabilir; ACE "DefaultAction" gizli eylemi kaybolur, tetik engeli çalışmaz, yalnızca atış-sonrası güvenlik ağı iptal eder ve roket "direkt" çıkmış görünür. Önceki yeniden kurma yalnızca respawn gecikmeleri ve fırlatıcı seçiminde çalışıyordu; **revive'den kalkışta tetikleyici yoktu** (aynı birim, silah değişmediği için hiçbir olay gelmiyordu). Yeni `TAC_fnc_trigReassert` (roket dinleyicilerini zorla yeniden bağlar + `TAC_fnc_actionRegister` ile gizli eylemi taze kurar) şu anlarda çağrılır: respawn / birim değişimi (1 ve 4 sn sonra), **revive'den kalkış** (`AnimStateChanged`: bilinçsiz animasyondan çıkış, 0.4 ve 2.5 sn sonra; ölüm / yaralı efekt ayarından bağımsız), fırlatıcı ele alınırken. Döngü yok. Kesin sebep (revive / respawn'ın eylemleri gerçekten silip silmediği) oyunda doğrulanmadı.

### Vignette FPS düşürmesi, respawn sonrası roket (0.45.1)

**Vignette (FPS):** kenar kararması eskiden üst üste binen katmanlardan oluşuyordu (katman j kenardan j+1 adım derinliğe kadar); toplam alfa karışımı yaklaşık 0.5 x katman sayısı kadar TAM EKRAN alanıydı (48 katmanda ~25 ekran). Vurulunca / yakından kurşun geçince ekran kartında dolgu patlıyordu. Artık **iç içe dikdörtgen halkalar**: halka j yalnızca kendi bandını kaplar (4 çakışmayan şerit: üst, alt, sol, sağ), toplam dolgu ~0.8 ekran ve halka sayısından bağımsız; halka alfası = vignette x yumuşak geçiş (kenar 1 .. merkez 0). Kontroller yine bir kez kurulur. Ayrıca tam şiddet aşamasında (sönme başlamadan) yeni çağrı aynı şiddetteyse (±0.03) kontrollere HİÇ dokunulmaz: sık isabette her seferinde 4 x halka x 3 komut yağmuru olmaz. `TAC_crack_layers` varsayılanı 48 -> 32 (artık "halka sayısı"). Köşeler eskisi kadar koyu değildir (halka profili köşede kenarla aynı). FPS hâlâ düşerse: `TAC_hit_tunnelBlur` (varsayılan 2; DynamicBlur 5 yüksek çözünürlükte ağırdır) ve `TAC_crack_blur` değerlerini düşür; halka sayısını 16-24'e indir.

**Respawn sonrası roket direkt atılıyor:** kesin sebep kodda bulunamadı (RPT elde yok); tek ortak bağımlılık, blokajın da güvenlik ağının da respawn'da yeni birime bağlanan olaylara ve ACE gizli eylemine dayanması. Kaybolabilecek her yol kapatıldı: (1) `rktAttach` yeni `_force` parametresi: dinleyicileri (Fired / Reloaded / Take / Put) önce kaldırıp yeniden ekler (çift olmaz) ve her seferinde `[TAC][RKT] attach` satırını RPT'ye yazar; (2) birim değişince (respawn / selectPlayer) 1 ve 4 sn sonra dinleyiciler ve gizli eylem eksiksiz yeniden kurulur (`rktAttach` zorla + `TAC_fnc_actionRegister`); (3) fırlatıcı ELE alınırken (CBA `weapon`) aynı yeniden kurma yapılır: respawn / Zeus / başka mod kaynaklı her kayıp ilk atıştan hemen önce kapanır. Teşhis: respawn sonrası debug konsolunda `["actions"] call TAC_fnc_hitTest`; RPT'de `[TAC][RKT] attach` ve (kayıpsa) `tetik engeli ... yeniden kuruldu` satırları.

### Denetim 2: roket hazırlığı sertleştirildi, blur nişan alınca kaybolmuyor, bakım / stres (0.45.0)

Tüm modüller 5 paralel okuma denetiminden geçti (silah isabeti, bakım + MG + yardım, roket + taret, NVG + not defteri + optik, crack + ölüm + recoil + stres + config); bulgular koda karşı doğrulanıp düzeltildi. `tools/check_sqf_quotes.py` ve fonksiyon / değişken tutarlılık taramaları temiz.

**Roket hazırlıksız ateşleniyor (en olası yollar kapatıldı):**
1. *Yakın-konum yedeği başka fırlatıcıya "hazır" veriyordu:* `TAC_stashGlobal` ve `TAC_rkt_regList` yedek yolu sınıf + 8 m ile eşleşiyordu; sandıktan / araçtan / cesetten alınan taze aynı sınıf fırlatıcı da kayıtlı fırlatıcının hazır işaretini devralıyordu. Artık yedek yol yalnızca **yer kabından** (WeaponHolder) alınan eşyada, kayıtlı kap **artık yoksa** (ya da aynı kapsa), **10 dk içinde** (`serverTime`, makineler arası tutarlı) çalışır; kayıtlı kap hâlâ varsa başka kaptan alınan eşya o kaydı alamaz. Kayıtlar kabın referansını taşır.
2. *Sandık / araç / ceset aynı sınıfı sınıfa göre tutar:* oraya konan fırlatıcının **hazırlığı saklanmaz** (atış sayısı / zar / ateşlenmeme taşınır); yerdeki fırlatıcı eskisi gibi hazırlığını korur.
3. *Put, takılı fırlatıcının durumunu yedek fırlatıcıya klonluyordu:* slot hâlâ aynı sınıfla doluyken bırakılan yedeğe durum yazılmaz.
4. *Durum sınıfa bağlıydı, Take / Put olmayan değişimde bayat kalıyordu (Zeus addWeapon / removeWeapon, arsenal, setUnitLoadout):* yeni `TAC_fnc_rktOnLoadout` (CBA `loadout`): fırlatıcı gittiyse tüm roket durumları, sınıf değiştiyse yeni sınıfın kalıntı durumu silinir (Take / Put sırasına karşı 0.7 sn ertelenir; az önce Take ile devralındıysa dokunulmaz). Hazırlık **imzası** (`[fırlatıcı, yüklü mühimmat]`, durum indeksi 11) eşleşmezse (`TAC_fnc_rktIsReady`) hazırlık geçersizdir.
5. *Güvenlik ağı tek kullanımlık fırlatıcı atışta `_used` sınıfına dönünce devre dışıydı:* `Fired` ağı artık fırlatıcı mı diye config türüne bakar (sınıf başına bir kez), mermi iadesi yalnızca fırlatıcı hâlâ birimdeyse.
6. *Tetik engeli sırası:* hazırlık kontrolü `CBA_fnc_canUseWeapon` ve emniyet çıkışlarından önce yapılır... (emniyet açıkken ACE kendi tıkını verir).
7. `rktPrepDone`: pil boşken `exitWith` yalnızca `then {}` bloğundan çıkıyordu, hazır işareti yine konuyordu; güdümlüde güç kapalı + hazır = kalıcı kilit (menü gizlenir) oluyordu. Düzeltildi; `rktGuidedCheck` güç / pil gidince hazırlığı sıfırlar; `TAC_rkt_prepare` kapalıyken güdümlü atar artık atabilir. Taret hazırlığı da aynı şekilde.
8. *Zeus remote control:* hazırlık adımı, kontrol edilen sunucu-yerel AI birimine de uygulanır; yardım / ikinci tık aynı adımı bitirince prosedür sıfırlanmaz (`index < ilerleme` yok sayılır). Zar sonucu tetik çekilmeden menüde / incelemede sızmaz (`bekleme başlamadan` gösterilmez). `rpg75` RPG-7 prosedürüne düşmüyordu (satır sırası).

**Blur nişan alınca kaybolması (crack / vurulma tüneli / ölüm):** (a) eski yeniden-kurma yalnızca olaydan sonra 0 / 0.15 / 0.5 sn çalışıyor ve sönme aşamasında hiçbir şey yapmıyordu; yerine efekt sürerken **0.1 sn'lik gözlemci** (`TAC_fnc_crackWatch`) bulanıklığı programa göre (tepe + sönme) yeniden uygular, kapanmışsa açar, tutamak ölüyse yeniden yaratır. (b) Efekt sürerken yeni çağrı artık daha güçlü / uzun efekti **ezmez** (vurulma tüneli sürerken yakından kurşun geçince tünel yarıda kesiliyordu): blur ve vignette = eski kalan ile yeninin büyüğü, bitiş = daha geç olan. (c) Vurulma tüneli süresi artık ayar açıklamasıyla uyumlu: toplam = `TAC_hit_tunnelTime` x 1.7 (önceden toplam 5 sn: 2 sn tam, 3 sn sönme). (d) Ölüm / yaralı efekti için `TAC_fnc_dthWatch` (0.25 sn, yalnızca efekt sürerken ya da sönerken): kapanan / silinen blur ve renk efektini geri kurar, sönme eğrisini korur (respawn sonrası 6 sn'lik sönmede nişan alınca kaybolma). (e) `TAC_crack_blast` kapalıyken `Fired` / `FiredNear` artık boşuna `nearestObject` çalıştırmaz. (f) Revive'de yerdeyken `TAC_dth_enabled` kapatılırsa kalkınca efekt yine biter.

**Bakım / stres / yardım:** (1) `TAC_fnc_isAwake`: vanilla revive'de `ACE_isUnconscious` hiç konmuyordu; bakım çubuğu, menüler, yardım, NVG / not defteri / taret / roket menüleri ve jest döngüsü yerdeki (INCAPACITATED) oyuncuya artık kapalı. (2) MG besleme / roket adımı ortak tıklamasında ikinci tık prosedürü sıfırlamaz. (3) MRBS tablosuyla elle ayarlanan MG ("... (elle)") ve S.O.G. PK kayışlı sayılır; kayış önbelleği ayar / tablo değişince sıfırlanır. (4) Jest döngüsü her adımda çoğalmaz (jeton). (5) Büyük / küçük harf: ısı eldiveni, yedek namlu sayımı. (6) Stres: ACE gelişmiş yorgunluk kapalıyken sway değişkeni seçilmez; reset stresin başladığı birime yazılır.

**Bilinçli bırakılanlar / not:** bakım çubuğu sırasında ateş / koşma serbest (tasarım tercihi; istersen çubuğu atışta iptal ederiz); taret güdümlü durumu her değerlendirmede yayınlanıyor (ağ trafiği, ayrı iş); vignette katman sayısı (48) olduğu gibi; `TAC_stashGlobal` / `TAC_hit_brokenList` / `TAC_rkt_regList` iki istemcinin aynı anda yazmasına karşı sunucuya taşınmadı (kap kaydı birincil kayıt). Sunucuda `force TAC_rkt_prepare = true;` ve `force TAC_rkt_enabled = true;` ile ayarları kilitlemeni öneririm (istemci değeri sunucuyu ezmesin).

### Denetim 1: silah isabeti, optik / NVG / not defteri (0.44.4)

**Silah isabeti:** (1) Sağlam silah yanlışlıkla hasarlı sayılmıyor: yedek defter (`TAC_hit_brokenList`) yalnızca yer kabından (WeaponHolder) alınan silahta ve kabın 4 m içinde eşleşir; ceset / sandık / araç kendi kaydını taşır; kayıtlı sağlam silahta defter hiç sorulmaz. (2) Mermi siperde (duvar, kum torbası, araç gövdesi) bittiyse süpürme ilk engelde kesilir (`lineIntersectsSurfaces`): siperin ardındaki silah vurulmuş sayılmaz. (3) Bir isabet yalnızca o hedefin izlenen mermilerini bitirir (aynı seride başka oyuncuya giden mermiler sürer). (4) `TAC_hit_weapon` olayı vurulan silahı taşır; sahibi o sırada başka silaha geçtiyse yok sayılır. (5) Dedicated sunucuda headless client yapay zekâ mermileri de izlenir. (6) Düşen silah birimin bulunduğu zemin / katta yaratılır (üst kat, çatı). (7) Vanilla kol / el hasar farkı seçim hasarıyla karşılaştırılır. (8) Güvenlik ağı bakım sistemi (`TAC_wpn_enabled`) kapalıyken de çalışır ve harcanan mermiyi atan NAMLUYA geri verir; `OnPut` / `OnTake` hasar bakım kapalıyken de taşınır.

**Optik / NVG / not defteri:** (1) Optik buğu / kir PP tutamakları her uygulamada doğrulanır; oyun / LPVO modu efekti silerse yeniden yaratılır, `ForceInNVG`, görüş değişiminde (`cameraView`, `visionMode`, `weapon`, `turret`, `vehicle`) hemen ve 0.15 / 0.5 sn sonra yeniden uygulanır; kapanma eşiğinde histerezis (%5 açılır, %3 kapanır); birim değişince durum yeniden değerlendirilir. Nişan alırken blur / pusun bir daha gelmemesi buydu. (2) NVG düşük pil efektleri `ForceInNVG`; pil yok / bitti mesajları bildirim ayarından bağımsız gösterilir; birim değişince NVG zaten açıksa tüketim döngüsü başlar. (3) Not defteri eşya sınıfı büyük / küçük harf duyarsız, boş = gereksinim yok; basit mod penceresi birim değişince kapanır.

**Bilinçli bırakılanlar:** NVG pil kademesi yuvarlamasındaki 0.03 pay (kullanılmış pilin yaklaşık 1.2 dk'lık kullanımı dolu sayılır) tasarım payı olarak duruyor; her ~1 dk'da pil çıkarıp takmak bu payı istismar eder. Sıkı yuvarlama istenirse `nvgTierClass` payı 0.002'ye indirilebilir.

### Tetik engeli kendini onarıyor: düşen silah ateşleniyor, roket prosedürü çalışmıyor (0.44.3)

**Sebep (ACE kaynağından):** hasarlı silah ve roketatar (hazırlık / ateşlenmeme) tetik engeli, ACE'nin `addActionEventHandler` mekanizmasına bağlı. ACE bunu birimde **gizli bir `addAction`** (tetik kısayolu "DefaultAction") ve birim değişkeni `ACE_Action_DefaultAction` ile yapar; ACE hiçbir yerde yeniden kurmaz. Başka bir betik `removeAllActions` çağırırsa ya da uzun oturumda eylem kaybolursa liste yerinde kalır ama tetik hiçbir şeye bağlı kalmaz: engel çalışmaz, yalnızca 0.40.0 "atışı geri al" güvenlik ağı devreye girer (mermi silinir, harcanan mermi geri verilir). Belirtiler tam olarak buydu: silah ateşleniyormuş gibi görünür, sonra "iptal" olur, mermi bitmez, roket hazırlıksız çıkar. (Sebep koddan çıkarıldı, oyunda doğrulanmadı.)

**Çözüm:** yeni `TAC_fnc_actionEnsure` gizli eylemin ve iki dinleyicimizin (silah, roket) yerinde olduğunu doğrular, kayıpsa `TAC_fnc_actionRegister` ile yeniden kurar. Yeniden kurarken ACE'nin ve başkalarının kayıtları korunur; yalnızca bizimkiler çıkarılıp tekrar eklenir. Döngü yok: CBA `weapon`, `loadout`, `vehicle` oyuncu olaylarında ve iki güvenlik ağı (`wpnOnFired`, `rktOnFired`) tetiklendiğinde çalışır. Kayıp bulunursa RPT'ye (`[TAC] tetik engeli ... yeniden kuruldu`, ilk 5 kez) yazılır; `TAC_wpn_debug` / `TAC_rkt_debug` açıksa sohbete de.

**Teşhis:** debug konsolunda `["actions"] call TAC_fnc_hitTest` gizli eylemin motorda olup olmadığını, silah ve roket dinleyicilerinin listede olup olmadığını yazar ve kayıpsa onarır.

### Revive'de simsiyah ekran (0.44.2)

Yeni ayar `TAC_dth_incapDark` (CBA "Ölüm ve yaralı ekranı", **istemci ayarı**, % ; varsayılan **100**): revive'de yerdeyken ekran simsiyah kalır (kaldırılana ya da öldürülene kadar; kalkınca `TAC_dth_reviveFade` sürede söner). Ölüm ekranı ayrı kalır: `TAC_dth_dark` ("Ölünce: kararma", 55). Ölümde de simsiyah istersen `TAC_dth_dark` = 100. `TAC_dth_incapHold` ve `TAC_dth_deathHold` hâlâ "tam siyah bekleme" süresidir; seviye zaten 100 ise fark etmez.

### Recoil ayarları görünmüyordu: derleme hatası düzeltildi (0.44.1)

`fn_recoilInitSettings.sqf` içindeki "Sert tavan" açıklamasında dizenin içine kaçışsız çift tırnak yazılmıştı (`nişan "kilitlenebilir" (kamera ...`). Bu, dosyayı **derlenmez** yapıyordu: `TAC_fnc_recoilInitSettings` çalışmıyor, CBA'da "Recoil" kategorisi ve `TAC_recoil_*` ayarları kaydolmuyor, ayarlar tanımsız kaldığı için recoil güncellemesi de çalışmıyordu. Hata **0.42.3, 0.43.0 ve 0.44.0** sürümlerinde vardı (0.42.2 ve öncesi sağlam). Düzeltme: tırnaklar tek tırnak yapıldı. Yeni denetim aracı `tools/check_sqf_quotes.py` (dize içinde kaçışsız çift tırnağı bulur; paketlemeden önce çalıştır: `python3 tools/check_sqf_quotes.py`, çıktı `temiz` olmalı). Kural: dize içinde tırnak gerekiyorsa tek tırnak (`'...'`) kullan.

### Ani kararma: ölüm / revive, vurulunca vignette (0.44.0)

**Eski "her isabette karar" kaldırıldı** (`fn_hitBlink`, `TAC_hit_blink`, `TAC_hit_blinkStrength / ScaleDamage / Time / Scale / Hold / Mute / MuteLevel / MinHit`). Kayıtlı eski CBA değerleri varsa görmezden gelinir. Artık iki ayrı iş var (hepsi **istemci ayarı**):

**1) Vurulunca vignette** (CBA "İsabet etkileri"): sıradan mermi isabetinde ekranın kenarları kararır (vignette) ve bulanıklık artar, ekranın tamamı kararmaz. `TAC_hit_tunnel` (açık), `TAC_hit_vignette` (% kenar kararması; 90, **şok dalgası crack ayarlarından bağımsız**, `crackStart` 7. parametre: mutlak vignette), `TAC_hit_tunnelTime` (sn; 5), `TAC_hit_tunnelBlur` (çarpan; 2).

**2) Ani kararma: ölüm ve revive'de yere düşme** (CBA "Ölüm ve yaralı ekranı", `TAC_dth_instant`, açık): ölümcül mermi isabet ettiği **an** (öldün: `Killed`; revive'de yere düştün: `AnimStateChanged` + `lifeState` INCAPACITATED) ekran **tam siyah** olur ve sesler **kesilir** (`TAC_dth_instantTime`: 0.05 sn, `TAC_dth_instantMute`: %100). Sonra tam karanlıkta kalma süresi: ölünce `TAC_dth_deathHold` (4 sn), yere düşünce `TAC_dth_incapHold` (1.5 sn); süre dolunca `TAC_dth_fadeIn` sürede mevcut ölüm / yaralı ekranına (`TAC_dth_dark` % kararma, `TAC_dth_blur`, `TAC_dth_gray`, `TAC_dth_muffle` % ses kısma) yumuşakça geçer. Tam siyah kalmasını istersen `TAC_dth_dark` = 100. Yaralıdan ölüme geçerken (yere düşmüşken öldürülürsen) ani kararma yeniden olur. Kalkınca (`TAC_dth_reviveFade`) ve yeniden doğunca (`TAC_dth_respawnFade`) yumuşakça söner; bekleme sırasında söndürülürse zamanlayıcı geçersiz sayılır (jeton). Ani kararma kapalıysa eski gibi yavaş gelir. Yeni işlev `TAC_fnc_dthDark`; `["blink"] call TAC_fnc_hitTest` artık yere düşme kararmasını dener (4 sn sonra söner).

**Bilinmeyenler / tahmin:** revive'de yere düşme animasyon olayıyla yakalanır; olay mermi isabetinden birkaç kare sonra gelebilir (ölümde `Killed` anında gelir). ACE tıbbı yüklüyse bilinçsizlik de aynı yolla (animasyon + lifeState) yakalanır. Denenmedi.

### Vurulma ekranı ve ölüm ekranı (0.42.0)

İki ayrı özellik, hepsi **istemci ayarı** (CBA: "TAC - Gerçekçilik Paketi > İsabet etkileri" ve "Ölüm ve yaralı ekranı"):

**1) Vurulma ekranı (yaralanma ekranı + tünel görüşü):** mermi yiyince (ACE yara olayı ya da vanilla `HandleDamage`) önce göz kapanması (tam siyah; yukarıdaki ayarlar), ardından **tünel görüşü**: şok dalgası (crack) efektinin vignette (kenar kararması) ve bulanıklık altyapısı yüksek çarpanla çalışır: `TAC_hit_tunnel` (açık), `TAC_hit_tunnelTime` (sn; 5, toplam ~1.7 katı), `TAC_hit_tunnelBlur` (crack bulanıklığının katı; 2), `TAC_hit_tunnelVignette` (crack vignette'inin katı; 1.8, üst sınır tam siyah kenar). HUD gizlenmez, crack bekleme süresi etkilenmez. (`TAC_fnc_crackStart` yeni isteğe bağlı parametreler: HUD gizle, bulanıklık çarpanı, vignette çarpanı, bekleme güncelle.)

**2) Ölüm / yaralı ekranı** (`TAC_dth_*`, yeni `death` modülü): *vanilla revive'de yere düşünce* (oyuncu "bilinçsiz" animasyonuna girer ve `lifeState` = INCAPACITATED; `AnimStateChanged` olayıyla yakalanır) ve *öldüğünde* (`Killed` olayı): sesler kısılır (`TAC_dth_muffle` %; ACE `setHearingCapability`, yoksa `fadeSound`), ekran bulanıklaşır (`TAC_dth_blur`), griye döner (`TAC_dth_gray` %) ve kararır (`TAC_dth_dark` %); efekt `TAC_dth_fadeIn` sn'de gelir. Kalkınca (revive) `TAC_dth_reviveFade` sn'de yumuşakça söner. **Yeniden doğunca efekt KESİLMEZ:** birim değişince efekt yeni bedende `TAC_dth_respawnFade` sn (6) boyunca yumuşakça söner, sesler de aynı sürede geri açılır. Post-process efektleri ve karartma kontrolü bir kez kurulur ve kalıcıdır (birim değişiminde silinmez). Olay tabanlıdır, döngü yoktur. Ayrı kutular: `TAC_dth_incap` (yere düşünce), `TAC_dth_death` (ölünce), `TAC_dth_enabled`.

**Bilinmeyenler / tahmin:** bilinçsizlik algısı animasyon adı "unconscious" ve `lifeState` INCAPACITATED'a dayanır (vanilla revive için standart; denenmedi). Respawn ekranını gösteren görev şablonu display 46'yı yeniden yaratırsa karartma kontrolü kaybolabilir (bulanıklık / renk / ses yine sürer). Ölü ve yeniden doğma sırasında ACE kulak çınlaması gibi başka sistemler sesi ayrıca etkiliyorsa en düşük ses ayarı geçerlidir.

**Roketatar hazırlık durumu uzun oturumda kaybolmaz (0.41.2):** roketatar bırakılınca durumu (hazırlık ilerlemesi / hazır, atış sayısı, zar ve ateşlenmeme, güdümlü güç / soğuma / pil) üç yere yazılır: kap (`TAC_stash`), genel yedek liste (`TAC_stashGlobal`, sınırı 60 -> 200) ve yeni **dayanıklı defter** (`TAC_rkt_regList`, 300 kayıt, herkese yayınlanır). Alırken önce kap, kayıp ise defter (aynı sınıf, 8 m içinde en yeni kayıt) kullanılır; böylece yer kapları silinse, listeler dolsa ya da uzun oturumda motor kapları birleştirse bile "Atışa hazırla" yeniden gerekmez. Güdümlüde güç kapanır (açık kalma süresi pilden düşülür); bu bilinçli. Roketatar vurulması / hasarı bu sürümde YOK (roketatar kapsam dışı).

**Güvenlik ağları (0.40.0):** (1) *Roket:* tetik engeli (`DefaultAction`) herhangi bir nedenle atlanıp roket hazırlık yapılmadan / güdümlü şartlar eksikken / ateşlenmeme zarı "ateşlenmeyecek" demişken çıkarsa, `Fired` olayında atış GERİ ALINIR (roket silinir, harcanan mermi geri verilir; misfire ise bekleme işlenir). (2) *Hasarlı silah:* hasarlı silahtan atış çıkarsa mermi silinir ve harcanan mermi geri verilir. (3) *Dayanıklı hasar defteri* (`TAC_hit_brokenList`, herkese yayınlanır, en çok 300 kayıt: sınıf + konum + zaman): silah alınırken normal kayıt (`TAC_stash` kabı / `TAC_stashGlobal` yedek listesi, 60 kayıt sınırı) kaybolmuş olsa bile aynı sınıftan 6 m içindeki en yeni defter kaydı varsa silah hasarlı sayılır ve kayıt tüketilir. Uzun oturumda kaplar silindiğinde / listeler dolduğunda "düşen silah geri ateşlenebiliyor" sorununa karşıdır.

**Zeus remote control / dedicated sunucu (0.39.3):** yapay zekâ mermileri sunucuda yerel olduğundan, mermi izleme (`ProjectileCreated`) artık **sunucuda da** kurulur (`TAC_fnc_hitInit`, `hasInterface` kontrolünden önce); önceden yalnızca istemcilerde kuruluydu, bu yüzden yapay zekâ ateşi dedicated sunucuda hiç izlenmiyordu ve Zeus ile kontrol edilen asker (oyuncu olmadığı için `allPlayers`'ta yok) hedef sayılmıyordu. Her istemci kontrol ettiği birimi CBA olayı `TAC_hit_ctl` ile herkese bildirir (`TAC_hit_ctlList`); izleme bu birimleri de hedef alır, isabette silahın sahibine `TAC_hit_weapon` olayı gider. Kol / el isabeti yolu (vanilla `HandleDamage`) zaten yerel birimde çalıştığından Zeus'ta çalışıyordu.

**Yalnızca silaha değince (0.39.0):** varsayılan algılama yöntemi artık **silah nesnesine isabet (geometri)** (`TAC_hit_detect` = 1) ve ihtimal **%100** (`TAC_hit_weaponChance`): yalnızca mermi silah doğrusuna değerse silah bozulur ve düşer, kola / gövdeye isabet silahı bozmaz (ekran kararması yine her isabette). Ayarlar yeniden adlandırıldı (`TAC_hit_mode` -> `TAC_hit_detect`, `TAC_hit_chance` -> `TAC_hit_weaponChance`); eski kayıtlı değerler (yöntem 2, ihtimal %25) geçersiz. Eski davranış için yöntemi "İkisi birden" / "Kol / el isabeti" seç. **Başka oyuncunun ateşi (0.39.0):** mermiyi atıcının makinesi izler (`ProjectileCreated`), tüm oyuncuların silah doğrusuyla test eder ve isabette silahın sahibine `TAC_hit_weapon` olayı gönderir; bunun için atıcının makinesinde de güncel PBO olmalı.

**Mermi izleme (0.38.0):** silah nesnesine isabet artık "Suppressed" olayına bağlı değildir. `ProjectileCreated` ile oyuncuya doğru gelen mermiler (yolu göğsünden 2 m içinden geçen, 2 sn içinde ulaşan; 50 m/s üstü kurşun) izlenir ve her karede önceki-şimdiki konum arasındaki süpürme parçası silah doğrusuyla test edilir (mermi silinirse son hız yönünde bir kare daha): mermi silahta durup silinse de mesafe hesaplanır. İzleme döngüsü yalnızca izlenen mermi varken çalışır. Bu yol oyuncunun makinesinde yerel mermilerde çalışır (tek başına, sunucuda yapay zekâ mermileri); başka oyuncunun merminde yalnızca "Suppressed" yolu vardır. Debug: "izlenen mermi eklendi", "izlenen mermi silaha X cm yaklaştı".

**Sürüm sorgusu (0.39.4):** `["version"] call TAC_fnc_hitTest` yüklü TAC PBO sürümlerini (tac_main ve varsa tac_compat_*) yazar; `["info"] ...` ilk satırda sürümü de verir. Çok oyunculuda herkesin aynı sürümde olduğunu doğrulamak için.

**Mermi testi (0.38.2):** `["supp", 0] call TAC_fnc_hitTest` sentetik Suppressed olayı gönderir (0 = silahı tam kesen yol; `["supp", 0.6]` = silahın 0.6 m üstünden geçen ıska); `["bullet", 0] call TAC_fnc_hitTest` GERÇEK bir mermi nesnesi yaratıp silahın ortasından geçirir (oyuncu 2.5 sn hasar almaz; `ProjectileCreated` mermiyi vermezse izleme elle eklenir). `TAC_wpn_debug` açık ve `TAC_hit_weaponChance` %100 olmalı.

**Test araçları (0.37.2):** debug konsolunda (Yerel çalıştır) `["info"] call TAC_fnc_hitTest` (işlevler ve ayarlar yüklü mü, ACE tıbbı var mı), `["blink"] call TAC_fnc_hitTest` (ekran kararmasını olaydan bağımsız dener), `["drop"] call TAC_fnc_hitTest` (elindeki silahı hasarlı yapıp düşürür; ihtimal zarı atlanır). `TAC_wpn_debug` açıkken her olayda neden atlandığı yazılır ("[TAC isabet] ..." satırları): olay geliyor mu, mermi nesnesi var mı, silah mesafesi kaç cm.

**2) Göz kapanması (KALDIRILDI, 0.44.0):** her mermi isabetinde ekranın kararması ve `TAC_hit_blink*` ayarları kaldırıldı. Ekranın tamamen kararması artık yalnızca ölümde / revive'de yere düşmede olur (aşağıdaki 0.44.0 bölümü); sıradan isabetlerde vignette gelir.

**Bilinmeyenler / tahmin:** ACE olayının argüman sırası (`[unit, hasarlar, atıcı, mühimmat]`) sürüme göre değişebilir; olay gelmezse kararma ve silah isabeti çalışmaz. Bölge adları ACE'nin `leftarm / rightarm / body` adlarıdır. `GroundWeaponHolder` + `DropWeapon` eylemi oyunda denenmedi.

Beğenmediğin bir değeri CBA'daki `MRBS tablosu` ayarına `classname=MRBS` yazarak (ör. `rhs_weap_m4a1=2500, CUP_arifle_AK74=4000`) ezebilirsin; Silahı incele kartında silahçı, silahın profilini (etiket, MRBS, kalite) görür.

**Kaynaklar:**
[M4 aşırı toz testi (The Firearm Blog)](https://www.thefirearmblog.com/blog/2007/12/19/m4-beaten-by-piston-carbines/) ·
[M4 toz testi tartışması (ShadowSpear)](https://shadowspear.com/threads/m4-carbine-fares-poorly-in-dust-test.1667/) ·
[Ordu: M4A1 3.592 MRBS şartı (Military.com, 2013)](https://365.military.com/daily-news/2013/06/14/army-gun-makers-didnt-meet-reliability-standard.html) ·
[Improved Carbine yarışması (Breaking Defense, 2013)](https://breakingdefense.com/2013/06/army-killed-new-carbine-because-it-wasnt-twice-as-good-as-current-m4/2/) ·
[M60 / M240 2002 testi (StrategyPage)](https://www.strategypage.com/htmw/htweap/articles/20021218.aspx) ·
[M240 / M60 güvenilirlik (SA Defense Journal)](https://sadefensejournal.com/?p=164) ·
[M17/M9 güvenilirlik şartları (Military.com, 2019)](https://365.military.com/kitup/2019/02/21/pentagon-says-design-fixes-improve-reliability-new-army-service-pistol.html) ·
[AK işkence testleri (Thin Line wiki)](https://thinlineweapons.com/wiki/index.php/Torture_Testing)

### ACE self-menü > Silah Bakımı

| Eylem | Ne yapar |
|-------|----------|
| **Silahı incele** | Kir / yağ / parçalar / namlu ısısı, son temizlikten atış, son arıza, şu an arızalı mı. Sayı yok, sözlü bantlar |
| **Silahı temizle** | Bakım Kiti ister (tükenmez). Kir %5'e iner, **yağ da gider** (en çok %12 kalır), yani sonra yağlamak gerekir |
| **Silahı yağla** | Silah Yağı ister (her seferinde 1 tükenir). Yağ +65 |
| **Arızayı gider (ayrıntılı)** | Silah arızalıyken görünür. ACE'nin hızlı müdahalesi (tap-rack, şansa bağlı) başarısız olursa **ikinci kademe**: başarı garantili, temizlik süresinin %40'ı |
| **Parça değiştir** | Yalnızca **silahçı**. Yedek Parça Seti ister (tükenir). Aşınma sıfırlanır |

Silahçı: test modu açık, birimde `TAC_isArmorer = true` (Eden: birim init'ine `this setVariable ["TAC_isArmorer", true, true]`) ya da ACE mühendis özelliği.
Silahçı, incele kartında ayrıca **sayısal değerleri ve tahmini arıza ihtimalini** görür.

**Hareket ve ses:** her bakım eyleminde silahın kendi yükleme hareketi (ACE'nin arıza gidermede kullandığıyla aynı üst gövde jesti, duruş değişmez) süre bitene kadar 2.8 sn'de bir tekrarlanır; çubuk iptal edilirse durur.
Sesler yalnızca kaynağı doğrulanmış olanlardır: temizlik başlangıcı vanilla `Acts_carFixingWheel`, arıza giderme ACE `ace_overheating_fixing_rifle/pistol`, parça değiştirme ACE `ACE_BarrelSwap`, bitişlerde vanilla sürgü (`reload_Katiba`) ve kuru tık (`dry9`) dosyaları.
Eksik sınıf sessizce atlanır. `playSound3D` globaldir: yakındaki oyuncular da duyar. Kapatmak: `TAC_wpn_fx`.

Eşyalar: `TAC_WeaponCleaningKit`, `TAC_WeaponOil`, `TAC_WeaponSpareParts`. Hedef silah: elindeki takipli silah, yoksa birincil silah.

### CBA ayarları (`... > TAC - Gerçekçilik Paketi > Silah bakım ve arıza`)

| Ayar | Varsayılan |
|------|-----------|
| `TAC_wpn_enabled` | açık |
| `TAC_wpn_dirtRate` (1000 atışta kir %) | 60 |
| `TAC_wpn_lubeLoss` (1000 atışta yağ kaybı %) | 50 |
| `TAC_wpn_jamScale` (arıza ihtimali ölçeği; 1 = gerçek MRBS) | 1 |
| `TAC_wpn_jamCooldown` (iki arıza arası asgari atış) | 60 |
| `TAC_wpn_mrbsTable` (elle MRBS: `classname=MRBS, ...`) | boş |
| `TAC_wpn_wearLife` (parça ömrü, atış) | 15000 |
| `TAC_wpn_suppressorMult` | 1.6 |
| `TAC_wpn_env` (ortam etkisi) | açık |
| `TAC_wpn_mgThreshold` (MG eşiği) | 60 |
| `TAC_wpn_mgTable` (MG olarak zorla, virgülle) | boş |
| `TAC_wpn_needKit` (bakım malzemesi gerekli) | açık |
| `TAC_wpn_fx` (bakım hareketi ve sesi) | açık |
| `TAC_wpn_cleanTimeMult` (bakım süresi çarpanı) | 1 |
| `TAC_wpn_testMode` / `TAC_wpn_testMult` (test çarpanı) | kapalı / 20 |
| `TAC_wpn_debug` (arıza nedeni göstergesi) | kapalı, kişisel |

### Başka modların silahlarıyla uyum (TMT, RHS, CUP...)

Sistem classname'e **ve görünen ada**, bilinmeyen silahta mühimmat **kalibresine** ve **kategoriye** (tüfek / MG / tabanca / fırlatıcı / güdümlü) bakar; yani TMT gibi tabloda adı olmayan modların silahları da bir profil alır (kalibre yedeği, "tahmin"). Doğrulamak ve yanlış sınıflananı bulmak için tarama aracı:

```sqf
["tmt"] call TAC_fnc_wpnScan     // classname'inde "tmt" geçen tüm silahlar ve statikler (mod yüklüyken, yerel çalıştır)
```

Çıktı (ekrana özet, RPT'ye `[TAC][SCAN]` satırları, panoya tam liste) her silah için kategori, güvenilirlik profili (etiket, MRBS, kalite), kayışlı MG mi, fırlatıcıysa tür ve taban ateşlenmeme; tabloda adı bulunamayıp **GENEL** profile düşenleri işaretler; statik silahlar için atanan türü yazar.
Yanlış çıkanı elle düzeltmek: CBA `MRBS tablosu` (`classname=MRBS`), `MG olarak zorla`, `Ateşlenmeme tablosu`. Kalıcı düzeltme için çıktıyı bana gönder, tablolara alt dize eklenir. ACE yedek namlu / namlu değiştirme için MG'nin ACE'de işaretli (`ace_overheating_allowSwapBarrel`) olması gerekir; TMT MG'leri işaretli değilse besleme prosedürü ve namlu değiştirme onlarda çıkmaz (gerekirse ayrı bir TMT uyumluluk PBO'su yazılır: sınıf adları gerekir).

**TMT (taranıp doğrulandı, 99 silah + 5 statik):** tüm TMT M4 / M16 / HK416 / SVD / AK / PKM / Minimi / M60E4 / M72 / Stinger / TOW eşleşti. GENEL'e düşenler için eşleşmeler eklendi: Tar-21, Sig516, HK G3A4 / HK33, MPT-76, M200 / L115 / JNG90 (sürgülü), M82, M92 (Beretta), düz TMT_M4, MG3, Milkor MGL, ERYX (güdümlü). TMT MG'leri ACE'de namlu değiştirilebilir işaretli olmadığı için kayışlı MG sayılmıyordu; artık güvenilirlik profili kayışlı aileden (M60, M240, M249 / Minimi, PKM, MG3) olan MG'ler ACE işareti olmasa da kayışlı sayılır ve besleme prosedürü çıkar.

**TMT, 2. tarama (146 silah):** eşleşmeler eklendi: MPT-76 / KNT-76 (G3 ailesi profili), MPT55 / KCR556 / SAR-223 / HK33 (5.56 modern), SAR-308 (AR-10 tipi), SAR-56 (AK ailesi), Bora-12 / Accuracy (sürgülü), Canik TP9 / Zigana PX9 (modern 9 mm tabanca). MPT76_AK40 gibi adlardaki "AK40" bir optik adı olduğu için artık AK ailesine karışmaz (MPT / KNT satırları AK satırından önce eşleşir). Kayışlı olmayan tüfeklerin (SAR-308 gibi) magazineWell'lerindeki tambur / kutu şarjörler yüzünden MG sayılması engellendi.

### Silahı yere atmak / başkasının alması (kalıcılık)

Silah yere / kutuya / araca / cesede konunca **her şey** silahla birlikte saklanır ve alan kişiye (aynı oyuncu ya da başkası) geçer:

| Ne | Saklanan / devralınan |
|----|----------------------|
| Bakım durumu | kir, yağ, aşınma, son arıza, arıza sayısı |
| MG besleme | hazır mı, prosedür ilerlemesi |
| Optik | lens buğusu ve kiri |
| ACE namlu sıcaklığı | bırakıldığı andaki sıcaklık; geçen süre için ACE'nin soğuma hesabıyla (ortam sıcaklığına kadar) soğutulup yeni sahibine yazılır |
| Roketatar | tüp aşınması, zar / ateşlenmeme / bekleme, hazırlık ve prosedür ilerlemesi, güdümlüde güç / soğuma / pil (açık kalma süresi önce pilden düşülür) |

**İki katmanlı kayıt:** durum hem bırakılan **kapta** (`TAC_stash`, herkese yayınlanır) hem **yedek genel listede** (`TAC_stashGlobal`, en çok 60 kayıt: sınıf, konum, zaman) tutulur. Motor envanterden atılan eşya için bazen farklı / yeni bir yer-kabı yarattığından kap değişkeni kaybolabilir; o zaman aynı sınıftan **8 m içindeki en yeni** kayıt devralınır. Bulunan kayıt iki yerden de silinir.
Sabit silahlarda (taret) durum zaten araçta, herkese yayınlanan değişkende tutulur (taşınmaz, silah araçla kalır).
"At, yenisini al" hilesi yok: aynı sınıftan yeni (arsenal) silah sıfırdan başlar. Mühimmat nemi (roket) birime bağlıdır, taşınmaz. Test göstergesi (`TAC_wpn_debug`, `TAC_rkt_debug`) bırakma ve alma satırlarını yazar (hangi kayıtlar saklandı / devralındı, sıcaklık değişimi).
**Sınırlar:** kap yok olursa ve 8 m yedeği de tutmazsa (uzağa atılmış / başka biri aldıysa) durum kaybolur; ölü oyuncunun silahı alana sıfırdan başlar; aynı sınıftan iki silah taşıyorsan durumu paylaşırlar. ACE yedek namlu sıcaklıkları (ayrı magazine'ler) buradan bağımsızdır.

### MP mantığı (silah bakım)

Tamamen yerel oyuncuda: durum birimin üzerinde tutulur, ağa hiçbir şey yayınlanmaz, sunucuya yük sıfır, yapay zekâ için kod çalışmaz. Atış başına maliyet: bir hashmap araması, birkaç toplama, bir `random`. Döngü yok.
Durum "birim + silah sınıfı" başınadır (Arma'da silahların ayrı kimliği yok): aynı sınıftan iki silah ortak durum paylaşır. Respawn'da yeni beden varsayılanla başlar.

### Test adımları (tek kişi, MG dahil)

1. Eden'de oyna. Ayarlarda **Test modu**nu aç (x20; seni silahçı yapar, sayıları görürsün). Debug konsolunda (yerel çalıştır):
   ```sqf
   player addWeapon "arifle_MX_SW_F"; player addMagazines ["100Rnd_65x39_caseless_mag", 6];
   player addItem "TAC_WeaponCleaningKit"; player addItem "TAC_WeaponOil"; player addItem "TAC_WeaponSpareParts";
   ```
   (MG yerine kendi RHS/CUP makineli tüfeğini kullanabilirsin.)
2. ACE menü > **Silah Bakımı > Silahı incele**: "temiz, yeterli yağ" görmelisin. `call TAC_fnc_wpnDebug` ile kategori **mg** çıkmalı.
3. Ateş et. Test çarpanıyla ~100 atışta kir yükselir; incele kartı "kirli"ye döner, silahçı satırı kir yüzdesini gösterir. Kir yükseldikçe arızalar çıkmalı. Test göstergesini açıp neden/ihtimalin ekrana yazılmasını izle.
4. Arıza çıkınca ACE'nin eylemiyle gider; **başarısız olursa** Silah Bakımı > **Arızayı gider (ayrıntılı)** ile kesin gider.
5. **Silahı temizle**: kir ~%5, yağ düşük. Hemen ateş et: yağ azlığı arızaları çıkabilir. **Silahı yağla**: yağ yükselir. Yağdan malzeme düşmeli.
6. Hızlı durum ayarı: `([ACE_player, currentWeapon ACE_player] call TAC_fnc_wpnGetState) set [0, 80];` (kir %80).
7. Ortam: yağmuru aç, toz/çamurda yat, sığ suda ateş et: `call TAC_fnc_wpnDebug` ortam çarpanını gösterir.
8. Susturucu tak, ateş et: kir daha hızlı artmalı. Bakım malzemesini envanterden at: temizle/yağla eylemleri görünmemeli (`Bakım malzemesi gerekli` açıkken).
9. Test modunu kapat, normal hızı gör.
10. **Hareket ve ses:** temizle / yağla / arıza gider / parça değiştir: silah hareketi tekrar etmeli, başlangıç ve bitiş sesi çalmalı; çubuğu iptal edince hareket durmalı. Yan oyuncu varsa onun da duyduğunu kontrol et.
11. **Bırakıp alma:** silahı kirletip yere at (envanterden), tekrar al: kir/yağ aynı kalmalı. Başka bir oyuncu (ya da Zeus ile kontrol ettiğin birim) alınca da aynı durumu görmeli. Aynı sınıftan yeni silahı arsenal'den al: sıfırdan başlamalı.
12. Yeni özellik dışında bir RHS/CUP tüfeğiyle de dene: kategori ve eylemler çalışmalı. Yanlış MG/tüfek çıkarsa `MG olarak zorla`'ya ekle.

> Not: `ace_overheating_fnc_jamWeapon` kaynağı `ace_overheating_enabled` ayarını kontrol etmiyor, ama ACE'nin "arıza gider" eyleminin ayar kapalıyken görünüp görünmediği **doğrulanmadı**. Garanti için ACE overheating açık kalsın; kapalıysa "Arızayı gider (ayrıntılı)" eylemi her durumda çalışır.

## Özellik 7 – Makineli tüfek: yedek namlu ağırlığı + sıcak namlu yanığı

ACE overheating zaten ısıyı, yedek namlu değiştirmeyi (yardımcı veya kendin), namlu sıcaklığı takibini ve cook-off'u yapıyor; bu modül onun **üstüne** gerçekçilik ekler, ACE'nin akışını değiştirmez.

### Yedek namlu ağırlığı (envanterde)

ACE'nin yedek namlusu tüm MG'ler için tek tip ve 25 birimdi (~1.1 kg). Arma kütle birimi: **22 birim = 1 kg** (ACE de aynı oranı kullanır). Gerçekçi değerler:

| Sınıf | Silahlar | Kütle | Yaklaşık |
|-------|----------|-------|----------|
| `TAC_SpareBarrel_Light` | MX SW, Mk200, LIM-85 (5.56 / 6.5 mm SAW tipi) | 42 | ~1.9 kg |
| `ACE_SpareBarrel` (orta) | Zafir ve **ACE varsayılanını kullanan her MG**: RHS (PKM/PKP, M240, MG42...), CUP (M240, M60, MG3, Mk48, PKM, UK59), TMT | 59 (eskiden 25) | ~2.7 kg |
| `TAC_SpareBarrel_Heavy` | Navid (9.3), SPMG (.338) | 84 | ~3.8 kg |

**RHS ve CUP uyumluluk yamaları** (opsiyonel PBO'lar, yukarıdaki derleme bölümü): yalnızca **5.56 mm Minimi ailesine hafif namlu** atar; diğer her şey orta kalır.

| PBO | Gerekli mod | Hafif namlu verilen sınıf | Kapsam |
|-----|-------------|---------------------------|--------|
| `tac_compat_rhs` | RHS USAF (`rhsusf_main_loadorder`) | `rhs_weap_saw_base` | tüm RHS Minimi / M249 / Mk46 türevleri |
| `tac_compat_cup` | CUP Weapons (`CUP_Weapons_LoadOrder`) | `CUP_saw_base` | CUP Minimi / M249 (minimi, para, railed, pip1-4, E2) |

Sınıf ve üst sınıf adlarını ACE'nin kendi `compat_rhs_usf3` ve `compat_cup_weapons` yamalarından birebir aldım (kendi derlemelerinde çalışan ad ve hiyerarşi). RHS/CUP güncellenip adları değişirse yamanın derlemesi yine geçer ama atama sessizce uygulanmaz: o silah orta namluya döner.

- ACE'nin envanter-eşyası sarmalayıcısı `ACE_SpareBarrel_Item` de 59 olur (editör/arsenal tutarlılığı).
- Atama ACE'nin kendi config özelliğiyle yapılır: `ace_overheating_barrelClassname`. Sınıf ve üst sınıf adları ACE'nin overheating yamasıyla aynıdır (derleme hatası olmaz).
- **ACE'nin ısınma hesabı değişmez** (namlu ısı kütlesi): yalnızca envanter ağırlığı. İstersek ısı kütlesini de bu değerlere çekeriz; MG'ler daha hızlı ısınır.
- Değerler yaklaşık: gerçekte silah modeline göre değişir. İstediğin silaha farklı namlu atamak için `mg/CfgWeapons.hpp`'ye `ace_overheating_barrelClassname = "..."` eklemen yeterli.
- Incele kartı (MG): `Yedek namlu: 2 (her biri ~2.7 kg)`.

### Sıcak namlu yanığı

ACE ile namlu değiştirilirken (kendin ya da yardımcı) çıkarılan **namlunun sıcaklığı** eşiğin üstündeyse ve namluyu tutan oyuncuda **Isı Eldiveni** (`TAC_HeatGlove`) envanterde **yoksa** sağ kolda yanık oluşur.

- Hasar: `maksimum x (0.3 + 0.7 x clamp((sıcaklık - eşik) / 350, 0, 1))`. ACE tıbbı varsa `ace_medical_fnc_addDamageToUnit` ("RightArm", "burn"), yoksa vanilla `HitHands`.
- **Oyuncuya bildirim yok**: acı ve yara ACE tıbbından görünür.
- Eldiven tükenmez; envanterde bulunması yeterli.
- MP: ACE'nin sunucu olayına (`ace_overheating_loadCoolestSpareBarrel`) sunucuda dinleyici bağlanır, sıcaklık eşiğin üstündeyse namluyu tutan oyuncuya olay gönderilir; hasar yalnızca onun makinesinde (yerel birim) uygulanır.

### CBA ayarları (`... > TAC - Gerçekçilik Paketi > Makineli tüfek (namlu)`)

| Ayar | Varsayılan |
|------|-----------|
| `TAC_mg_burn` | açık |
| `TAC_mg_burnTemp` (°C eşiği) | 150 |
| `TAC_mg_burnDamage` (azami hasar) | 0.35 |
| `TAC_mg_feedStep` (besleme kapağı adımı, 7b) | açık |
| `TAC_mg_debug` (test göstergesi) | kapalı, kişisel |

### Test adımları

1. Debug konsolunda (yerel çalıştır): MG + yedek namlu:
   ```sqf
   player addWeapon "arifle_MX_SW_F"; player addMagazines ["100Rnd_65x39_caseless_mag", 8];
   player addMagazine "TAC_SpareBarrel_Light"; player addMagazine "TAC_SpareBarrel_Light";
   ```
   Envanterde yedek namlunun ağırlığına bak (~1.9 kg). Navid/SPMG ile `TAC_SpareBarrel_Heavy`, Zafir/RHS MG'siyle `ACE_SpareBarrel` dene.
2. Test göstergesini aç. Sıcak ateşle namluyu ısıt (ACE'nin sıcaklık eylemiyle kontrol edebilirsin: ACE self-menü > Namlu sıcaklığı).
3. Namlu değiştir (ACE self-menü > Namlu değiştir, ya da yardımcıyla). Eldivensiz sıcak değiştirince sağ kolda yanık oluşmalı; ekranda `sicaklik / esik / eldiven / hasar` yazmalı.
4. `player addItem "TAC_HeatGlove"` ile eldiven ekle, tekrar dene: yanık olmamalı.
5. Soğuk namluyu (eşiğin altında) değiştir: yanık olmamalı.
6. Zafir / RHS PKM / CUP M240 (atanmamış): orta namlu (`ACE_SpareBarrel`, ~2.7 kg) kullanılmalı.
6b. **RHS / CUP Minimi** (compat PBO'ları yüklüyse): `weapon player` ile sınıfı doğrula, `player addMagazine "TAC_SpareBarrel_Light"` ekle, ACE ile değiştir: hafif namlu (~1.9 kg) kullanılmalı. `getText (configFile >> "CfgWeapons" >> currentWeapon player >> "ace_overheating_barrelClassname")` değeri `TAC_SpareBarrel_Light` dönmeli. Compat PBO'sunu çıkarıp aynı testi yap: orta namluya dönmeli.
7. `call TAC_fnc_wpnDebug` ile MG kategorisini, Silahı incele ile yedek namlu satırını doğrula.

> Sonraki adım (7b): besleme kapağı / kayış adımı.

## Özellik 8 – Optik: buğulanma ve kirlenme

Yalnızca **2D resimli büyütmeli dürbünler** etkilenir (ACOG, RCO, tarama dürbünleri...). Config ölçütü: `ItemInfo >> OpticsModes` altında en az bir mod `useModelOptics = 1` **ve** büyütme >= 1.5
(`opticsZoomMin <= 0.16`; Arma'da 0.25 = 1x). Kırmızı nokta, holografik ve diğer 1x nişangahlar (bazıları `useModelOptics = 1` kullansa da), 3D (PiP) dürbünler ve demir nişan **etkilenmez**. Etki **yalnızca optikten bakarken** görünür: görüntü bulanır ve kontrast düşer.
**Çok modlu optik:** Ctrl + sağ tıkla kırmızı nokta / demir nişan moduna geçince efekt **kapanır** (`getTurretOpticsMode` ile mevcut mod, optiğin `OpticsModes` sınıfıyla eşleştirilir; mod alınamazsa eski davranış). Büyütmeli moda dönünce efekt geri gelir, lens durumu korunur.
Yine **oyuncuya bildirim yok**; durum "Silahı incele" kartında gözlem diliyle okunur.

### Model (silah başına: buğu 0-100 ve kir 0-100)

| Değer | Nasıl artar | Nasıl azalır |
|-------|-------------|--------------|
| **Buğu** | optikten bakarken, soğukta ve ıslakta: `hız x fogF`, `fogF = min(1, 0.7 x soğuk + 0.6 x ıslaklık)`; soğuk = `(10 - sıcaklık)/15` (10 °C ve üstü 0, -5 °C altı 1), ıslaklık = yağmur ya da sığ su | koşul yoksa bakarken saniyede 0.8; **bakmıyorken** saniyede 1.5 (bakışın başında hesaplanır); optiği silince 0 |
| **Kir** | atış başına `0.05 x ortam çarpanı` (silah bakımındaki aynı ortam çarpanı: yağmur, tozda yatma); yağmurda optikten bakarken saniyede 0.15 x yağmur | optiği silince %70 azalır; **Silahı temizle** (tam temizlik) kiri %5'e, buğuyu 0'a indirir |

Etki seviyesi `min(1, (buğu + 0.6 x kir)/100)`: bulanıklık `En fazla bulanıklık x seviye^1.3` (DynamicBlur), kontrast düşüşü `0.3 x pus ayarı x seviye` (ColorCorrections).
Sıcaklık vanilla `ambientTemperature` ile okunur (ACE hava durumu gerekmez).

### ACE self-menü > Silah Bakımı

- **Optiği sil:** 4 sn (bakım süresi çarpanı kadar), `Lens Bezi` (`TAC_LensCloth`, tükenmez) ister. Buğu 0, kir %70 azalır.
- **Silahı incele** kartına satır eklenir: `Optik lensi: temiz | buğu: yok` (silahçı yüzdeleri de görür).

### CBA ayarları (`... > TAC - Gerçekçilik Paketi > Optik (buğu / kir)`)

| Ayar | Varsayılan |
|------|-----------|
| `TAC_opt_enabled` | **kapalı** (varsayılan; açınca sistem devreye girer) |
| `TAC_opt_fogRate` (saniyede % buğulanma) | 1.5 |
| `TAC_opt_shotDirt` (atış başına % kir) | 0.05 |
| `TAC_opt_rainDirt` (yağmurda saniyede % damlacık) | 0.15 |
| `TAC_opt_blurMax` (en fazla bulanıklık) | 2, kişisel |
| `TAC_opt_haze` (kontrast kaybı) | 0.3, kişisel |

Test hızlandırması silah bakım sisteminin `Test modu` / `Test çarpanı` ayarını kullanır (x20).

### MP mantığı (optik)

Tamamen yerel oyuncuda: durum birimin üzerinde, görsel etki yalnızca oyuncunun ekranında. Ağa hiçbir şey yayınlanmaz, sunucuya yük sıfır, yapay zekâ için kod çalışmaz.
Döngü yalnızca kapalı lensli optikten bakarken vardır (CBA `cameraView` olayı başlatıp durdurur); bakmıyorken sıfır maliyet. PP efektleri bir kez yaratılıp kalıcı tutulur.
Durum "birim + silah sınıfı" başınadır; silah yere atılınca optik durumu silah bakımı gibi **taşınmaz** (buğu zaten geçici, kir ise silmeyle kolay temizlenir).

### Test adımları

1. Kapalı lensli optikli bir silah al (ör. vanilla `arifle_MX_F` + `optic_Hamr` ya da RHS ACOG) ve `player addItem "TAC_LensCloth"`. Silah Bakımı Test modunu aç (x20).
2. **Soğuk / yağmur:** Debug konsolunda `0 setRain 1; setDate [2026,1,1,6,0]` ya da yeterince soğuk bir harita/saat dene. Nişan alıp optikten bak: birkaç saniyede görüntü bulanmalı. Nişanı bırakıp biraz bekle: tekrar bakınca buğu azalmış olmalı.
3. **Atışla kir:** Test modunda ~100 atış sonra optikten bak: hafif bulanıklık. Silah Bakımı > **Silahı incele**: `Optik lensi: lekeli`.
4. **Optiği sil:** menüden sil, buğu gitmeli, kir azalmalı. **Silahı temizle** ile kir ~%5'e inmeli.
5. **Kırmızı nokta / demir nişan:** hiçbir bulanıklık olmamalı, incele kartında optik satırı çıkmamalı.
6. Ayarlardan `En fazla bulanıklık`'ı 0 yap: bulanıklık kalkar, kontrast hâlâ düşer. `Kontrast kaybı`nı 0 yap: görüntü bozulmaz.
7. **Dikkat edilecekler (görsel):** `ColorCorrections` optiğin siyah çerçevesini hafif grileştirebilir; rahatsız ederse `Kontrast kaybı`'nı düşür. Bulanıklık tüm ekranı etkiler (reticle dahil).

## Özellik 7b – MG besleme kapağı adımı

**Yalnızca kayışlı MG'ler** (MG kategorisi + ACE'nin namlu değiştirilebilir MG işareti: M249, M240, PKM, MG3, Mk200, MMG...; tamburlu MX SW tipi hariç) ve eylem yalnızca bu silah **elde seçiliyken** görünür. MG'ye şarjör veya kayış takılınca (`Reloaded`) silah **hazır sayılmaz**. ACE self-menü > Silah Bakımı > **Kayışı yerleştir, kapağı kapat** (4 sn, silah hareketi ve ses) yapılmalı.
Yapılmadan ilk atışta **besleme arızası** (ACE `feed`, bir kez) çıkar; ACE'nin arıza gider eylemleriyle düzelir. İncele kartında `Besleme: hazır / kayış yerleştirilmedi`. CBA: `TAC_mg_feedStep` (açık). Başlangıçta ve tüfek / tabancada adım yoktur.

## Silaha ve başlığa özel hazırlık prosedürleri (MG besleme, roketatar atışa hazırlama)

MG besleme ve roketatar atış hazırlığı artık tek bir "hazırla" düğmesi değil, **silaha (ve roket başlığına) özel, oyuncunun kendisinin sırayla uygulaması gereken prosedürlerdir**:

- ACE self-menü > Silah Bakımı > **Besleme prosedürü** (kayışlı MG elde seçiliyken) ve Roketatar > **Atış hazırlığı prosedürü** altında silaha özel **adımlar ayrı ayrı** listelenir (ör. "Emniyet kapağını çıkar", "Başlığı itici barutla birleştir", "Horozu kur").
- Adımlar menüde **alfabetik** sırayla durur, doğru sırayı **oyuncu bilmelidir** (sıra ipucu verilmez). Yapılan adım kendi ilerleme çubuğu, hareketi ve sesiyle yürür; tamamlanan adımlar menüden kalkar.
- **Yanlış sırada** bir adım yapılırsa (adım yine de zaman alır) prosedür **sıfırlanır** ("Hatalı sıra: prosedür baştan başlamalı"), baştan başlanır. Tüm adımlar doğru sırayla bitince silah hazır olur.
- İncele kartında "Prosedür: N adım tamamlandı" yazar; doğru sıra kartta veya menüde gösterilmez.
- Süreler `Bakım süresi çarpanı` ile çarpılır (saniye, yaklaşık). Aşağıdaki tablolar **doğru sırayı** gösterir (oyuncuya gösterilmez).

**Sürgü / şarj kolu adımları varsayılan olarak yoktur** (reload animasyonu sürgüyü zaten çeker): aşağıdaki tablolardaki "sürgüyü çek", "kolu çek", "sürgü kolunu çek" adımları CBA `Sürgü / şarj kolu adımı` (`TAC_mg_chargingStep`, varsayılan kapalı) açılırsa devreye girer. Bu, sabit silahlar için de geçerli. Roketatarın "horozu kur" gibi elle yapılan adımları korunur.

**MG besleme (elde seçili kayışlı MG):**

| Silah | Adımlar |
|-------|---------|
| M249 / Minimi / Mk46 | kapağı aç (1.5) > tepsiyi kaldır, yatağı kontrol et (2) > kutuyu tak (2) > kayışı yerleştir (2.5) > kapat, kilidi kontrol et (1.5) > sürgüyü çek (1.5). **Kaynak: TM 9-1005-201-10 (Loading)** |
| M240 / Mk48 / M60 | kapağı aç (1.5) > tepsiyi kaldır, yatağı kontrol et (2) > kayışı yerleştir, açık yan aşağı (2.5) > kapat, kilidi kontrol et (1.5) > sürgüyü çek (1.5). **Kaynak (M240): TM 9-1005-313-10 (Loading)**; Mk48 / M60 aynı sıra = tahmin |
| PKM / PKP / Zafir | kapağı aç (1.5) > kayışı tepsiye yerleştir (2.5) > kapat (1) > sürgüyü çek (1.5) |
| MG3 / MG42 / UK59 | kapağı kaldır (1.5) > kayışı yerleştir (2.5) > indir (1) > kolu çek (2) |
| Navid / SPMG (ağır MMG) | aynı adımlar, daha uzun (2 / 3 / 1.5 / 2) |
| diğer kayışlı MG | kapağı aç (1.5) > kayışı yerleştir (2) > kapat (1) |

**Roketatar atışa hazırlama (fırlatıcıya göre):**

| Fırlatıcı | Adımlar |
|-----------|---------|
| RPG-7 / RPG-32 | emniyet kapağını çıkar (2) > başlığı itici barutla birleştir (3) > horozu kur (2) |
| M72, RPG-18/22/26/75 | emniyet pimini çek (1.5) > tüpü uzat (2-2.5) |
| M136 / AT4 | kapakları çıkar (2) > emniyeti aç, nişangahı kaldır (2) |
| NLAW / APILAS | emniyet kapaklarını aç (2) > nişangahı kaldır, sistemi çalıştır (2.5) |
| SMAW / Mk153 | tüp kilidini kontrol et (2) > fünye ayarı ve emniyeti aç (2) > horoz (1.5) |
| MAAWS / Carl Gustaf / MRAWS | kama kilidini kontrol et (2) > emniyeti ve ateşleme modunu ayarla (2.5) > horoz (1) |
| Panzerfaust | emniyet çevirmesini aç (2) > tüpü ve nişangahı kaldır (2) |
| Javelin | BCU'yu bağla (2) > CLU'ya güç ver (2) > arayıcı soğutmasını başlat (2) |
| Stinger / FIM-92 | BCU / soğutucu kartuşunu tak (2.5) > güç ver (1.5) > IFF ve arayıcıyı başlat (2) |
| Igla / Strela | pil-soğutma ünitesini tak (2.5) > güç ver (1.5) > arayıcıyı başlat (2) |
| Titan / Vorona / Metis / TOW | güç ve sistem kontrolü (2.5) > arayıcıyı başlat (2) |
| tanınmayan | türe göre tek adım (tek kullanımlık 3, omuz atarı 5, güdümlü 6 sn) |

**Başlığa özel ek adım (güdümsüz roketlerde, son adımdan önce):** mühimmatın `warheadName` / sınıf adına göre: **tandem** -> çift fünye kontrolü (2.5), **termobarik** -> emniyet halkası kontrolü (2), **HE / parçalı** (OG-7 vb.) -> fünye ayarı ani / gecikmeli (2). HEAT'te ek adım yok.
Sıralar ve süreler gerçek prosedürlere yaklaşık, oyun temposuna göre ayarlandı (tahmin). Değiştirmek için `weapon/fn_wpnFeedSteps.sqf` ve `rocket/fn_rktPrepSteps.sqf` içindeki tablolar.

**Kaynak (FM 3-23.25, ABD Ordusu, 2006):** M136 AT4, M72 ve M141 BDM hazırlık adımları ve misfire bekleme süreleri bu kılavuzdan alındı (AT4: pim, omuz dayanağı, nişangah+menzil, horoz; M72: pim, tüpü uzat, kilidi dene; M141: iç tüp kilidi, ARMED kapağı). Kılavuzun yalnızca güdümsüz omuz silahlarını kapsadığını unutma; Javelin/Stinger/TOW/Igla adımları hâlâ tahmin.

## Özellik 10 – Koop yardımı (arkadaş silah hazırlığına yardım eder) ve MP uyumluluğu

**Kullanım:** yardım edeceğin arkadaşa bak, **ACE etkileşim tuşuna** (varsayılan sol Windows) bas > **Silah yardımı**. Arkadaşın durumuna göre altta:

- **MG besleme prosedürü:** arkadaşın elinde seçili kayışlı MG var ve besleme hazır değil.
- **Atış hazırlığı prosedürü:** arkadaşın fırlatıcısı yüklü ve hazır değil (güdümlü füzede pil / soğutma açılışı dahil).

Adımlar silaha ve başlığa özeldir, alfabetik listelenir (doğru sırayı **yardımcı** bilmelidir). Yardımcının çubuğu yürür; her adım `Yardımlı adım süre çarpanı` (0.7, ikili çalışma daha hızlı) ile kısalır. Adım arkadaşın makinesine gider ve **orada** sıra doğrulanır: yanlış sıra prosedürü sıfırlar, doğru adımlar birikir, son adımda silah hazır olur. Arkadaş kendi adımlarıyla da yardımcıyla da ilerleyebilir (aynı ilerleme).
Koşullar: aynı taraf, oyuncu, 4 m içinde, ikisi de yaşıyor ve bilinci açık. CBA: `TAC_assist_enabled`, `TAC_assist_speed`.

### MP / coop denetimi

| Konu | Durum |
|------|-------|
| Silah / optik / roket durumu, nem, zarlar | birimde **yerel**, ağa yayılmaz; ayarlar sunucudan senkron / `force` edilebilir |
| Hazırlık ilerlemesi (yardım için) | yalnızca küçük, değişince yayınlanan `TAC_pub_feed` / `TAC_pub_rkt` |
| Yardım adımı | yardımcıdan, durumun sahibinin makinesine **CBA hedefli olayı** (`TAC_assistStep`); doğrulama ve sonuç sahipte |
| Hasar (namlu yanığı, roket erken müdahale yok) | yalnızca yerel birime, sahibin makinesinde |
| UXO (patlamamış mühimmat) | sunucuda yaratılır (`enableSimulationGlobal` yalnızca sunucuda çalışır), herkese görünür |
| Fırlatıcı / silah bırakma-alma durumu | kapta herkese yayınlanan `TAC_rkt_stash` / `TAC_wpn_stash` |
| Dedicated sunucu / HC | sunucuda yalnızca olay dinleyicileri (UXO, namlu yanığı yönlendirmesi, yardım olayı); arayüz kodu `hasInterface` ile atlanır |
| Ses | `playSound3D` global: yakındaki herkes bakım seslerini duyar |

### Tek başına test

CBA'da silah bakımı **Test modu**nu aç: ACE self-menüsünde **Silah yardımı (test: kendi silahım)** çıkar. Yardımcı da hedef de sen olursun, adım yine olay yoluyla (gerçek koop yolu) uygulanır. Adımları yardımlı yoldan (kısaltılmış süreyle) uygula; kendi prosedür menünle karşılaştır. Gerçek iki kişilik testte (arkadaşın makinesi) aynı akış çalışır; tek kişilikte ağ gecikmesi / yerellik farkları test edilemez.

## Arıza sıklığı ve MG menüsü (0.26)

- **Optik buğu / kir modülü varsayılan olarak KAPALI.** CBA > Optik (buğu / kir) > "Optik buğu / kir sistemi aktif" ile açılır; kapalıyken lens kirlenmez, görüntü bozulmaz, "Optiği sil" menüsü çıkmaz.
- **Arızalar arası asgari atış** (`TAC_wpn_jamCooldown`, varsayılan 60): bu sistemden çıkan iki arıza arasında en az bu kadar atış geçer, kirli silahta peş peşe tutukluk zinciri olmaz. ACE'nin kendi ısı arızası bundan bağımsızdır (kaynağı test göstergesi yazar: "KAYNAK: ACE" ya da bizim sistem).
- **Test modu açık kalmışsa** (silah bakım `Test modu`, x20) kirlenme, yağ kaybı ve aşınma 20 kat hızlanır ve ~100 atışta silah tam kirli olup sık tutukluk yapar: normal oyunda KAPALI olmalı.
- **Vanilla `arifle_*` silahlar (MX, MX SW, Katiba, Mk20, SPAR...) artık hiçbir zaman MG / kayışlı sayılmaz** (0.26.1): ortak şarjör kümelerindeki (magazineWell) 100-200 mermilik tambur ve kutu şarjörler yüzünden tüfekler MG sanılıyor, her reload sonrası ilk mermide "besleme prosedürü" istenip ilk atışta besleme arızası çıkıyordu. Vanilla kayışlı MG'ler `LMG_*` / `MMG_*` adlıdır.
- **Kayışlı MG ölçütü sıkılaştı:** MG kategorisi + en büyük şarjör / kayış kapasitesi >= 75 + (ACE namlu değiştirme işareti veya profil M60 / M240 / M249 / PKM / MG3 ailesi) + adı tamburlu / MX SW değil. Tüfekler (60-70 mermilik tambur taşıyanlar dahil) besleme prosedürü menüsü görmez.

## Etkileşim kuralı: silah ELDE olmalı

Silah bakımı, MG besleme, roketatar ve optik menüleri **yalnızca ilgili silah elde seçiliyken** açılır; hem kendin için hem arkadaşına yardım ederken:

| Menü | Koşul |
|------|-------|
| Silah Bakımı (incele, temizle, yağla, arıza gider, parça değiştir) | elde seçili, takip edilen silah (tüfek / MG / tabanca); sırtta ya da seçili değilse menü yok |
| MG besleme prosedürü | elde seçili **kayışlı MG** |
| Optiği sil | elde seçili birincil silahta büyütmeli optik |
| Roketatar (incele, hazırlık, kurula, pil, mühimmat çıkar) | fırlatıcı elde seçili **ve** yüklü mühimmat (roket başlığı / füze) var |
| Arkadaşa yardım (Silah yardımı) | **arkadaşın** MG'si / fırlatıcısı elinde seçili (MG: yüklü kayışlı; fırlatıcı: yüklü mühimmat) |

Hazırlık adımları da (kendi ya da yardımlı) adım bitiminde silahın hâlâ elde olduğunu doğrular: silah değiştirilirse adım uygulanmaz. Sabit silahlarda kural zaten gunner koltuğu / silahın yanı.

## Özellik 9 – Roketatar / füze: ateşlenmeme ve doktrin

Yalnızca RPG-7 değil, **ikincil silah olan her fırlatıcı** (vanilla, RHS, CUP) kapsanır; tür config'ten / sınıf adından belirlenir:

| Kategori | Örnekler (sınıf alt dizesi) | Taban ateşlenmeme | Ateşlenmezse |
|----------|------------------------------|------------------:|--------------|
| Tek kullanımlık, eski / Doğu | M72, RPG-18/22/26/75, RShG | %2 | fırlatıcı güvenle çıkarılıp atılır |
| Tek kullanımlık, modern | M136/AT4, NLAW, APILAS | %1 | aynı |
| Panzerfaust (eski) | panzerfaust, pf60 | %5 | aynı |
| RPG-7 tipi (yeniden doldurulabilir) | RPG-7, RPG-32 | %2 | mühimmat atılır, tüp boşalır |
| Modern omuz atarı | SMAW, MAAWS/Carl Gustaf, Mk153, MRAWS | %0.8 | aynı |
| Güdümlü füze | Javelin, Titan, Stinger/FIM-92, Igla, Strela, Metis, TOW | %2.5 | aynı |
| Tanınmayan | mühimmatın yönlendirme alanlarına (manualControl, lock, maxControlRange) bakılır: güdümlü %2.5, değilse omuz atarı %2 | | |

**Bu taban oranlar tahmindir:** yayımlanmış tek bir sayı bulamadım. Eski / Doğu bloku mühimmatı ve eski silahlarda yüksek, modern sistemlerde düşük aldım. Beğenmediğini CBA `Ateşlenmeme tablosu` ayarıyla ez (`launch_RPG7_F=3, rhs_weap_rpg7=3`).

### Model

```
p = taban x ölçek x (1 + soğuk + 0.5 x ıslaklık + aşınma + 0.8 x nem/100 + sıcak)        üst sınır %50
soğuk = clamp((5 - sıcaklık °C) / 30, 0, 1)       ıslaklık = yağmur (0..1), sığ suda 1
aşınma = clamp(atış / 300, 0, 1)  (yeniden doldurulabilir ve güdümlü; tek kullanımlıkta yok)
nem = taşınan mühimmatın zamanla biriken nemi 0..100 (aşağıya bak; tek kullanımlıkta sızdırmaz tüp: etkisi yarım)
sıcak = clamp((sıcaklık - 35) / 15, 0, 1) x 0.3
```

- **Zar tetik çekilirken, bir yüklü mühimmat için bir kez atılır** (reload veya başarılı atışta sıfırlanır). Ateşlenmeme çıkarsa ACE'nin arıza sistemindeki mekanizmayla (`DefaultAction` dinleyicisi) **atış tamamen engellenir**: mermi hiç çıkmaz, ACE geri tepme alanı da oluşmaz, kuru tık sesi duyulur.
- **Doktrin:** tık sesinden sonra **bekle** (varsayılan 30 sn; gecikmeli ateşleme riski). Bekleme sırasında tetiğe tekrar basılırsa süre yeniden başlar. Süre dolunca ACE self-menü > **Roketatar > Ateşlenmeyen mühimmatı çıkar** görünür (8 sn); tek kullanımlıkta fırlatıcı çıkarılır, diğerlerinde mühimmat atılır.
- **Atış öncesi hazırlık** (`TAC_rkt_prepare`, açık): her yüklü mühimmat için ACE self-menü > Roketatar > **Atışa hazırla** yapılmadan fırlatıcı ateşlenmez; tetik yalnızca tık sesi verir (zar atılmaz, bekleme başlamaz). Süre türe göre: tek kullanımlık 3 sn (kapakları aç, tüpü uzat, pimleri çek), omuz atarı 5 sn (emniyet kapağı, itici / başlık kontrolü, horoz), güdümlü 6 sn (güç ver, sensörü başlat); silah bakımındaki süre çarpanıyla çarpılır. Reload, atış veya ateşlenmeyen mühimmatın çıkarılması hazırlığı sıfırlar. Yükleme sırası: yükle -> hazırla -> ateşle.
- **Hareket ve ses:** hazırlık ve mühimmat çıkarma sırasında fırlatıcının kendi yükleme hareketi tekrarlanır (silah bakımıyla aynı mekanizma), başlangıçta kapak / emniyet tıkı, bitişte sürgü sesi çalar (yakındakiler de duyar; `TAC_wpn_fx` ile kapatılır). Hareket yalnızca fırlatıcı elde seçiliyken oynar.
- **Oyuncuya bildirim yok:** tık sesi ve menü görünürlüğü dışında bilgi verilmez; durum "Fırlatıcıyı / mühimmatı incele" kartında okunur.

### Hedefte patlamama (dud) ve kalıcı patlamamış mühimmat

Güdümsüz roket (omuz atarı, tek kullanımlık) hedefe çarpıp **patlamayabilir** (`TAC_rkt_dudChance`, taban %1.5; nem, soğuk, sıcak aynı koşul çarpanıyla artırır). Roket havadayken izlenir; bir yüzeye çarpmadan hemen önce patlamadan silinir ve çarptığı noktada **kalıcı, donmuş bir patlamamış mühimmat (UXO)** yaratılır
(sunucuda, `enableSimulationGlobal false`; görev bitene veya Zeus silene kadar kalır). Güdümlü füzeler kapsam dışı. Roket çarpmadan uçarsa bir şey olmaz.
ACE'de bunun hazır bir karşılığı bulamadım: ACE'nin "Dud" kavramı yalnızca silahın hazneye aldığı kusurlu mermi arızasıdır (silah arıza türü), roketin hedefte patlamaması değil. Ayrıca ACE Explosives yalnızca elle kurulan patlayıcıları kapsar. (Tüm ACE'yi taramadım.)
UXO ile etkileşim (imha vb.) şimdilik yok; silmek için Zeus veya `deleteVehicle`.

### Güdümlü füze: pil ve soğutma (Javelin, Titan, Stinger, Igla...)

Yalnızca **güdümlü** kategori (tek kullanımlık NLAW hariç). Gerçek sistemlerin (Javelin CLU, Stinger BCU) mantığı, döngüsüz (tembel hesap):

1. **Atışa hazırla** (6 sn) sistemi açar: pil sayılmaya başlar, arayıcı **soğumaya** girer (`TAC_rkt_cooldown`, varsayılan 12 sn; > 25 °C sıcakta en fazla %50 uzar).
2. Soğuyana kadar tetik yalnızca tık sesi verir. Soğuduktan sonra **soğutucu** `TAC_rkt_coolantTime` (180 sn) dayanır; ateşlenmezse arayıcı **ısınır**: sistem kapanır, hazırlık sıfırlanır, yeniden "Atışa hazırla" (yeni soğuma) gerekir.
3. **Pil:** sistem açık kaldıkça boşalır (`TAC_rkt_batteryMinutes`, varsayılan 30 dk açık kalma = %100). Pil boşsa füze ateşlenmez; sistem de açılmaz. Sistem **açık kalır**: atış, reload ve mühimmat çıkarma güç / hazırlığı sıfırlamaz (yeni füze için yeniden güç ve hazırlık istenmez). Yalnızca soğutucu süresi bitince (arayıcı ısınır), pil boşalınca ya da fırlatıcı bırakılınca kapanır; geçen süre kadar pil düşülür.
4. **Pili değiştir:** ACE self-menü > Roketatar, yedek `TAC_MissileBattery` (Güdümlü Füze Pili) ister (5 sn). Pil %100 olur.
5. Oyuncuya bildirim yok: İncele kartında "Sistem: kapalı / açık, arayıcı soğuyor (~N sn) / hazır (soğutucu ~N sn) / arayıcı ısındı" ve pil "dolu / yarı / zayıf / boş" yazar; silahçı yüzdeyi görür.
CBA: `TAC_rkt_guided`, `TAC_rkt_cooldown`, `TAC_rkt_coolantTime`, `TAC_rkt_batteryMinutes`. Süreler gerçekten daha uzun / kısa olabilir; oyun temposuna göre ayarlandı (tahmin).
Test: `player addWeapon "launch_I_Titan_F"` (ya da CUP Javelin) + `player addItem "TAC_MissileBattery"`; hazırla, soğuma bitmeden ateş etmeyi dene (tık), bekle, ateşle; 180 sn bekleyip ısındığını gör.

### Hava koşulları ve mühimmat nemi (ılımlı)

Hava yalnızca atış anında değil, **zamanla** da mühimmatı etkiler. Tek bir 10 sn'lik PFH (fırlatıcı yoksa anında çıkar) taşınan roket / füze mühimmatının **nemini** (0-100) günceller:

| Durum | Nem değişimi |
|-------|--------------|
| Açıkta yağmur | + 0.2 x yağmur şiddeti / sn (şiddetli yağmurda ~8 dk'da tam nemli) |
| Sığ suda / yüzerken | + 1 / sn |
| Kuru hava, bina içi veya araçta | - 0.1 / sn (~17 dk'da tamamen kurur) |

Atış ihtimaline etkisi bilerek **ılımlı**: tam nemli mühimmat ihtimali yaklaşık **1.8 katına** çıkarır (tek kullanımlıkta 1.4); soğuk (< 5 °C) en fazla 2 kat, sıcak (> 35 °C) en fazla 1.3 kat; yağmurda atış anındaki ıslaklık 1.5 kat. Hepsi bir arada en kötü senaryoda ihtimal birkaç katına çıkar ama %2'lik bir RPG-7 %10'a dayanmaz.
**Araç, mühimmat sandığı ve depodaki eşyalar hava koşullarından etkilenmez** (nem yalnızca oyuncunun taşıdığı fırlatıcı mühimmatında birikir; oradan alınan fırlatıcının nemi en fazla %10 olur, yerden alınanın sıfırlanmaz). Silahın kir / yağ / aşınması ve optik durumu da zaten yalnızca atış / bakışta değişir.
Çare: ACE self-menü > Roketatar > **Mühimmatı kurula** (10 sn, Silah Bakım Kiti; nem %10'a iner). İncele kartında mühimmat "kuru / hafif nemli / nemli / ıslak" olarak okunur. Test modunda nem birikimi hızlanır.

### İncele kartı (config'ten, RHS / CUP / vanilla)

Tür, yüklü mühimmat adı, **başlık türü** (`warheadName`: HEAT, tandem, HE...), **silahlanma mesafesi** (`fuseDistance`), **patlama etki alanı** (`indirectHitRange`), **geri tepme alanı** (ACE `ace_overpressure_range` varsa), güdümlü ise uyarı, tüp durumu (yeni gibi / kullanılmış / yıpranmış) ve ateşlenmeme bekleme durumu.
Silahçı ayrıca taban ihtimali, atış sayısını ve ateşlenmeme sayısını görür.

### CBA ayarları (`... > TAC - Gerçekçilik Paketi > Roketatar / füze`)

| Ayar | Varsayılan |
|------|-----------|
| `TAC_rkt_enabled` | açık |
| `TAC_rkt_prepare` (atış öncesi hazırlık gerekli) | açık |
| `TAC_rkt_scale` (ateşlenmeme ölçeği) | 1 |
| `TAC_rkt_dudChance` (hedefte patlamama, %) | 1.5 |
| `TAC_rkt_waitTime` (bekleme, sn) | 30 (AT4 için 120, M72 için 70, M141 için 60 sn: FM 3-23.25 değerleri; ayar bunlara ölçek olur: 30 = kılavuz, 15 = yarısı) |
| `TAC_rkt_table` (`classname=yüzde, ...`) | boş |
| `TAC_rkt_testChance` (test: asgari ihtimal %) | 0 |
| `TAC_rkt_debug` (test göstergesi) | kapalı, kişisel |

### Fırlatıcıyı yere atmak / başkasının alması

Fırlatıcı yere / kutuya / araca / cesede konunca durumu (atış sayısı = tüp aşınması, yüklü mühimmatın zarı, ateşlenmeme ve bekleme, hazır işareti) kapta saklanır (`TAC_rkt_stash`, herkese yayınlanır) ve silahı alanla gider: ateşlenmeyen bir fırlatıcı başkasının eline geçince de ateşlenmez, "at, yenisini al" ile bedava yeni zar atılamaz. Aynı sınıftan yeni (arsenal, kayıtsız) fırlatıcı sıfırdan başlar.
Mühimmat nemi birime bağlıdır, taşınmaz. Sınırlar silah bakımındakiyle aynı: kap yok olursa durum kaybolur, ölü oyuncunun fırlatıcısı alana sıfırdan başlar.

### MP mantığı (roketatar)

Tamamen yerel oyuncuda: zar ve durum birimde, ağa bir şey yayınlanmaz, sunucuya yük sıfır, yapay zekâ için kod çalışmaz. Dinleyici yalnızca oyuncu birimine bağlıdır. Durum "birim + fırlatıcı sınıfı" başınadır; respawn'da sıfırlanır.

### Test adımları

1. CBA'da **Test: asgari ateşlenmeme ihtimali**'ni 100 yap, **Test göstergesi**ni aç. Debug konsolunda (yerel çalıştır) bir fırlatıcı ver:
   ```sqf
   player addWeapon "launch_RPG7_F"; player addSecondaryWeaponItem "RPG7_F";
   ```
   (ya da RHS `rhs_weap_rpg7`, `rhs_weap_m72a7`; CUP `CUP_launch_M72A6_Loaded`, `CUP_launch_Javelin`...).
2. Fırlatıcıyı elinde seç, önce ateş etmeyi dene: yalnızca tık (hazırlık yok). Sonra ACE menü > Roketatar > **Atışa hazırla** (çubuk, hareket), tekrar ateş et: kuru tık gelmeli, mermi çıkmamalı, ekranda `ATESLENMEYECEK` yazmalı. Tetiğe tekrar bas: bekleme yeniden başlar.
3. **Fırlatıcıyı / mühimmatı incele**: mühimmat bilgisi ve "Ateşlenmedi: bekle (~N sn)".
4. Süre dolunca **Ateşlenmeyen mühimmatı çıkar**: tek kullanımlıkta fırlatıcı gitmeli, RPG-7 tipinde tüp boşalmalı. Yeni mühimmat yükle (`player addMagazine "RPG7_F"`) ve zar yeniden atılmalı.
5. Test ihtimalini 0 yap: normal oranda (RPG-7 ~%2) ateş et. Soğuk (`setDate` ile kış gecesi) ve yağmurda ihtimal artmalı; `Test göstergesi` soğuk / ıslaklık / aşınma değerlerini yazar.
6. `call TAC_fnc_rktDebug` profil, durum ve dinleyici kimliğini döker (`TAC_rkt_actionId` -1 ise dinleyici bağlanmamış demektir: bana bildir).

> Kapsam dışı (şimdilik): gecikmeli ateşleme patlaması, araç / statik silah fırlatıcıları (ayrı silah sınıfları).

## Özellik 11 – Sabit silah / taret (DShK, M2, KORD, TOW, Metis...)

Aynı sistemler **sabit silahlara** (`StaticWeapon`) uygulanır; gunner ya da yanından geçen herkes **sabit silaha bakıp ACE etkileşim tuşuna** basarak kullanır (ACE etkileşim menüsü > **Sabit silah bakımı / hazırlığı**). Durum **araçta, herkese yayınlanan** bir değişkende tutulur (gunner ve yardımcı aynı durumu görür).

| Tür (otomatik) | Ölçüt | Neler uygulanır |
|----------------|-------|------------------|
| **Kayışlı MG** (DShK, M2, KORD, NSV, statik M240...) | ilk şarjör >= 50 mermi ve mühimmat simülasyonu kurşun | silaha özel **besleme prosedürü** (ağır statik MG'ler için daha uzun adımlar), kir / yağ / aşınma ve **arıza** (kişisel silahlarla aynı oranlar, MG x1.3, gerçek MRBS profili), **Silahı temizle / yağla**, **Arızayı gider (ayrıntılı)**; tutukluk varken tetik yalnızca tık verir |
| **Güdümlü** (TOW, Metis, Titan, Igla statik...) | roketatar profili "güdümlü" | silaha ve başlığa özel **atış hazırlığı prosedürü**, **pil ve soğutma** (arayıcı soğuma, soğutucu süresi, açık kaldıkça pil), **ateşlenmeme** zarı + bekleme, **Pili değiştir**, **Ateşlenmeyen mühimmatı çıkar** |

- Tetik, gunner'da ACE `DefaultAction` dinleyicisiyle kontrol edilir (kişisel silah sistemiyle aynı mekanizma); atış `FiredMan` olayıyla işlenir.
- Adımlar alfabetik listelenir, doğru sırayı oyuncu bilmelidir; yanlış sıra prosedürü sıfırlar. Adımı yapan kişi gunner de olabilir, yanındaki arkadaş da (durum araçta olduğu için ayrı bir yardım olayı gerekmez).
- **Silaha / kalibreye özel prosedürler (0.22):** besleme: M2 / .50 BMG (kayış, sürgü kolu 2 kez, boşluk ve zamanlama kontrolü), DShK / NSV / Kord / KPV (tırnağa oturt, gaz ayarı), bombaatarlar Mk19 / GMG / AGS (kutu, kolu 2 kez çek, emniyet); 7.62 statikler kişisel MG tablosundan. Atış hazırlığı: **TOW** (tüp kilidi, kablo ve optik bağlantı, gece nişangahı soğutma, güç), **Metis / Kornet / Konkurs / Fagot / Spike** (tüpü raya yerleştir, yönlendirme birimi, termal soğutma), **Igla / Stinger podları**, **SPG-9** gibi güdümsüz statik fırlatıcılar (namlu kilidi, mermi ve kama, emniyet + horoz; hazırlık ve ateşlenmeme uygulanır, pil / soğutma yok). Tür **mühimmattan** da çıkarılır: şarjör >= 50 mermi (bombaatar >= 20) ve simülasyon kurşun / bomba / topçu mermisi = kayışlı MG; roket / füze simülasyonu = fırlatıcı; şarjör bilgisi silah config'inde yoksa araçtaki taret şarjörü kullanılır.
- **Tanıma:** tüm tablolar artık silahın **classname'i + görünen adı** üzerinde alt dize arar (`TAC_fnc_wpnSearchKey`): RHS / CUP gibi modlarda anlaşılmaz classname'ler görünen adla da eşleşir.
- **Teşhis:** bir sabit silaha bakarak `call TAC_fnc_trtDebug`: araç sınıfı, silah, şarjör, mühimmat simülasyonu, atanan **tür**, besleme / hazırlık adımları ve durum. Kişisel silah için: `[currentWeapon player] call TAC_fnc_wpnFeedSteps` (MG) ya da `[secondaryWeapon player, secondaryWeaponMagazine player select 0] call TAC_fnc_rktPrepSteps` (fırlatıcı). Bir silah genel (aynı) adımları açıyorsa bu çıktıları ve silahın sınıf adını gönder, tabloya eklenir.
- Ayarlar: `TAC_trt_enabled`; diğerleri (`TAC_wpn_*`, `TAC_rkt_*`, `TAC_mg_feedStep`) ilgili modüllerle ortaktır.
- **Kapsam dışı (şimdilik):** araç taretleri (zırhlı araç, helikopter), sabit silahta optik buğusu, sabit silah namlu değiştirme / yanık (ACE sabit silahta namlu değiştirmeyi kendi destekliyorsa o çalışır), UXO (patlamamış mühimmat), mühimmat nemi.
- **Test:** `_s = createVehicle ["O_HMG_01_F", player modelToWorld [0,3,0], [], 0, "CAN_COLLIDE"]; player moveInGunner _s;` (DShK benzeri vanilla statik) ya da TOW için `"B_static_AT_F"` / RHS / CUP statik TOW. Önce ateş etmeyi dene (tık, hazırlık yok), ACE menüsünden (araçtan inmeden değil, aracın başında) prosedürü uygula, ateşle.
- **Bilinmeyenler:** ACE menüsünde `StaticWeapon` sınıfı, `FiredMan` olayının sabit silah gunner'ı için çalışması ve `DefaultAction` dinleyicisinin silah gunner koltuğunda tetiği yakalaması **oyunda doğrulanmadı**; çalışmazsa bana RPT'deki hatayı gönder.

## Yeni özellik ekleme

1. `addons/main/<özellik>/` klasörü aç; `fn_*.sqf` dosyalarını ve bir `CfgFunctions.hpp` ekle (`notebook/`, `nvg/` örnek). Envanter eşyası gerekiyorsa `CfgWeapons.hpp` de ekle.
2. `config.cpp` içindeki `CfgFunctions > TAC` bloğuna `#include "<özellik>\CfgFunctions.hpp"` satırını ekle (eşya varsa `CfgWeapons` bloğuna da).
3. Ayarlar için `XEH_preInit.sqf`'e, istemci kurulumu için `XEH_postInit.sqf`'e modülün giriş fonksiyonunu ekle.
4. Her modülün kendi `TAC_<özellik>_enabled` CBA ayarı olsun.
