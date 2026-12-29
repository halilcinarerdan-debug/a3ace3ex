# TAC 2 / hazır pozisyonlar - tasarım

## Kapsam

Tüfek ve tabanca, ayakta oyuncu birimi. İki poz: **alçak hazır** (low ready, namlu aşağı) ve **yüksek hazır** (high ready, namlu yukarı, göğse çekili).
Giriş: **T** tuşu (döngü) ya da **duvar yakınlığı** (otomatik). Çıkış: **sol tık**, nişan alma, ya da otomatik poz için yüzeyden uzaklaşma.
Dışarıda: roketatar, el bombası, dürbün, boş el, **tüm araç koltukları** (sürücü, yolcu, nişancı, FFV, taret).

## Mimari kararlar

| Karar | Seçim | Gerekçe |
|---|---|---|
| Animasyon katmanı | **Jest** (`CfgGesturesMale`, kol maskeli, dongulu) | Duruş / hareket animasyonlarının ÜSTÜNE biner: ayakta, çömelik, yürüyüş, koşu için ayrı hareket üretmek gerekmez. Tam hareket (CfgMovesMaleSdr) onlarca RTM ister |
| Poz tutma | `looped = 1`; RTM **tek karelik statik poz** (Object Builder `static_pose`) | Döngü / zamanlayıcı yok; çıkış başka jestle ya da switchMove ile |
| Çıkış | CBA ayarı: kısa **çıkış jesti** ya da **switchMove(animationState)** | Tutulan jesti sonlandıran komutu doğrulayamadım; ikisi de ayarla seçilebilir, RTM'siz de çalışabilir |
| Sol tık | Gizli `addAction` (kısayol `DefaultAction`, öncelik 9999), **yalnızca poz sırasında** eklenir | Ana pakette ACE'nin yaptığı hile ile aynı (ateş tuşunu tüketir); ACE bağımlılığı yok; poz dışında hiçbir eylem yok |
| Duvar algılama | Göz hizasından silah yönünde **tek** `lineIntersectsSurfaces` (0.12 sn, yalnızca gerektiğinde) | Duvar algılamanın sürekli sorgu olmaktan başka yolu yok; döngü yalnızca özellik açık, oyuncu kullanabilir durumda ve (otomatik açık ya da poz tutuluyorsa) çalışır |
| Namlu uzunluğu | Silah modeli vermediği için **tahmin**: `TAC2_barrelReach` config'i > tabanca 0.70 > `Rifle_Short_Base_F` 0.80 > `Rifle_Long_Base_F` 1.20 > diğer 1.00; namlu aksesuarı +0.12; çarpan CBA'da | RHS / CUP / TMT silahları vanilla taban sınıflarından türer; tam değer isteyen mod `TAC2_barrelReach` yazabilir |
| Histerezis | Girişte kısa ışın, tutarken uzun ışın (2 x pay), çıkış için 2 temiz ölçüm | Titreme (flicker) yok |
| Çoklu oyuncu | Poz durumu birim değişkeni (global); jest `remoteExecCall` ile herkese + JIP kimliği = birim ağ kimliği | Komutun yerel / küresel etkisi doğrulanamadı: herkeste çağırmak her iki durumda doğru |
| Yapay zekâ | Etkilenmez | Yalnızca `CBA_fnc_currentUnit` |

## Devre dışı kalma koşulları (`readyCanUse`)

Hayatta değil, baygın / yaralı yatıyor, **araçta / koltukta** (`objectParent` boş değil), elindeki silah birincil ya da tabanca değil (roketatar,
el bombası, dürbün, boş), vanilla `weaponLowered`, yüzme / merdiven / tırmanma / siper atlama animasyonu. Bu koşullardan biri oluşursa poz kaldırılır
(CBA `weapon`, `vehicle`, `loadout`, `unit` olayları + izleme döngüsü).

## Çakışma matrisi

| Çakışma | Önlem | Kalan risk |
|---|---|---|
| **Araç / koltuk / FFV** | `objectParent` kontrolü, `vehicle` olayı pozu kaldırır, araçta jest hiç oynatılmaz | araca binerken jest kalıntısı |
| **Roketatar / el bombası / dürbün** | `currentWeapon` yalnızca birincil / tabanca | - |
| **Ana paketin tetik engeli** (ACE `DefaultAction` listesi) | Bizim eylem öncelik 9999: poz sırasında tık önce bize gelir | iki gizli eylemin sıralaması **doğrulanmalı** (liste madde 4) |
| **Yükleme (R)** | yükleme jesti pozu ezer, `Reloaded` olayı yükleme bitince pozu yeniden oynatır | yükleme animasyonu sırasında poz kısa süre görünmez |
| **Arıza giderme / bakım jesti** (ana paket, ACE) | aynı sorun: jest pozu ezer | bitince poz geri **gelmez** (durum "poz var", görüntü yok); kullanıcı tuşa basar. Gerekirse `Reloaded` benzeri kanca eklenir |
| **ACE silah emniyeti (safe mode)** | `weaponLowered` ise poz alınmaz | ACE'nin indirik görseli bu bayrağı doğuruyorsa çalışır; **doğrulanmalı** (liste madde 6) |
| **Bipod / dayanak (`isWeaponDeployed`)** | otomatik giriş yok; elle T ile girince jest dayanağı bozar (BI: jest silah dayanağını çözer) | beklenen davranış |
| **Nişan alma (ADS / optik)** | `cameraView == GUNNER` pozu bitirir, otomatik pozda bastırma konur | - |
| **Silah değişimi** | `weapon` olayı: tüfek <-> tabanca varyantı değişir ya da (roketatar) poz kalkar | - |
| **Respawn / birim değişimi / Zeus kontrolü** | `unit` olayı eski birimin pozunu kaldırır, yenisi için izlemeyi kurar | - |
| **Diğer animasyon / duruş modları** (WW2 stance, vb.) | aynı `playActionNow` kanalını paylaşırlar, ikisi birden aktif olamaz | modpack başına denenmeli |
| **Mission `CfgRemoteExec` mode = 1** | `TAC2_fnc_readyApply` mod config'inde beyaz listeye eklendi | bazı sunucu kuralları yine engelleyebilir |
| **T tuşu başka bağlamayla çakışması** | CBA tuş ataması yeniden atanabilir, çakışmayı CBA gösterir | modpack'te T zaten başka bir şeye atanmış olabilir |
| **Çömelik / yatış** | tek temel duruşla üretilen RTM yalnızca o duruşa tam uyar | bilinen sınır (aşağıda) |

## Performans

Sürekli çalışan hiçbir şey yok: izleme döngüsü yalnızca (özellik açık + oyuncu kullanabilir + otomatik açık ya da poz tutuluyor) iken var.
Döngü başına: bir `lineIntersectsSurfaces` (en çok 3 sonuç), birkaç `getVariable`. Silah menzili silah sınıfı başına önbelleklenir.
Araca binince, silah değişince ve ayar kapanınca döngü silinir. Sunucuda ve headless client'ta hiçbir şey çalışmaz.

## Bilinen sınırlar

- **Çömelik / yatış / hareket farkı**: jest, o an oynayan duruşun üstüne kol kemiklerini sabit bir poza çeker. İlk sürümde tek temel durusla üretilen
  RTM çömelik / yatışta kusurlu görünebilir. Çözüm: duruş başına ayrı RTM ve `animationState`'e göre seçim (sonraki sürüm).
- Poz görünümü kamera dışından (3. şahıs, başkalarının gözünden) birinci şahıstan farklı olabilir; iki taraf da denenmeli.

## Doğrulama listesi (oyunda denenecek, belge doğrulaması yapılamadı)

BI wiki (403) ve Object Builder belgelerine (ağ izin listesi) bu oturumdan erişilemedi. Aşağıdakiler hafızadan yazıldı ve ilk oyun içi denemenin
sırasıdır. Her biri tek bir yerde değiştirilebilir:

1. **Eylem eşleme**: `CfgMovesBasic >> Actions >> NoActions` altına eklenen `TAC2_Ready...[] = {"..","Gesture"}` ile `playActionNow "TAC2_ReadyLowRifle"` çalışıyor mu? (`CfgMoves.hpp`) Çalışmazsa diğer eylem kümelerine de ekle.
2. **Maske**: `mask = "handsWeapon"` var mı, kolları mı sürüyor? (`CfgMoves.hpp`; teşhis: `call TAC2_fnc_readyDebug` jest durumunu yazar)
3. **Tutma**: `looped = 1` + `speed = -2` poz tutuyor mu, çıkış jesti (`TAC2_ReadyExit`) tutulan jesti sonlandırıyor mu? Sıçrama olursa CBA "Çıkış yöntemi" = switchMove.
4. **Sol tık**: gizli `addAction` (`DefaultAction`) ateşi gerçekten tüketiyor mu, ana paketin ACE eylemiyle sıralaması doğru mu?
5. **Çoklu oyuncu**: iki istemcide poz diğerinde görünüyor mu, JIP ile girince görünüyor mu? Görünüyorsa ve `remoteExecCall` gereksizse `fn_readySet.sqf` içinden kaldırılabilir.
6. **ACE emniyet**: ACE safe mode `weaponLowered` bayrağını doğuruyor mu?
7. **Namlu menzili**: `TAC2_ready_debug` açıkken tipik silahlarda (MX, MXC, SPMG, tabanca) duvar mesafesinde giriş doğru zamanda mı? Değilse çarpan / `TAC2_barrelReach`.
8. **`handsWeapon` + IK**: sol el IK eğrileri (`leftHandIKCurve`) tüfekte el silaha yapışık mı, tabancada serbest mi?
