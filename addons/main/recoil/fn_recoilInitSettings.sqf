/*
    Fonksiyon: TAC_fnc_recoilInitSettings
    Çalışma yeri: TÜM makineler (XEH_preInit.sqf çağırır)

    Dinamik recoil ayarlarını CBA_settings_fnc_init ile kaydeder. Her kalibre için ayrı ayar
    yerine 5 KATEGORİ vardır; kategori, mermi kinetik enerjisinden (Joule) belirlenir:

        1 Tabanca / PDW          enerji <  t1
        2 Hafif (5.56 / 5.45)    t1 <= enerji < t2
        3 Orta (7.62x39 / 6.5)   t2 <= enerji < t3
        4 Ağır (7.62x51 / 54R)   t3 <= enerji < t4
        5 Aşırı (.338 / .50)     enerji >= t4

    Her kategori için bir çarpan vardır. Çarpan, silahın MEVCUT recoil'inin (config + ACE + A3RO)
    ÜSTÜNE biner (setUnitRecoilCoefficient). Son çarpan "Maksimum çarpan" ile sınırlanır:
    silah ekrana/kameraya girmesin diye tavan.

    Parametreler: yok
    Dönüş: yok
*/

private _category = ["TAC - Gerçekçilik Paketi", "Recoil"];
private _refresh = {call TAC_fnc_recoilRefresh};

[
    "TAC_recoil_enabled",
    "CHECKBOX",
    ["Dinamik recoil aktif", "Kalibre/enerji kategorisine göre recoil çarpanı uygular."],
    _category,
    true,
    true,
    _refresh
] call CBA_settings_fnc_init;

[
    "TAC_recoil_scale",
    "SLIDER",
    ["Genel ölçek", "Tüm kategori çarpanlarına uygulanan ek ölçek. 1 = olduğu gibi."],
    _category,
    [0.1, 5, 1.27, 2],
    true,
    _refresh
] call CBA_settings_fnc_init;

[
    "TAC_recoil_maxCoef",
    "SLIDER",
    ["Maksimum çarpan (tavan)", "Hiçbir silah bu çarpanı aşamaz. Silah ekrana/kameraya giriyorsa düşür."],
    _category,
    [1, 20, 3, 2],
    true,
    _refresh
] call CBA_settings_fnc_init;

[
    "TAC_recoil_boost",
    "SLIDER",
    ["Recoil güçlendirme (tavandan SONRA çarpan)", "Kategori çarpanı ve 'Maksimum çarpan' (tavan) uygulandıktan SONRA tüm silahların (tabanca hariç, aşağıdaki seçeneğe göre) çarpanı bu sayıyla çarpılır; yani tavana takılmadan recoil'i genel olarak artırır. 1 = değişmez. Üst sınır 'Sert tavan'dır."],
    _category,
    [0.5, 30, 1.5, 2],
    true,
    _refresh
] call CBA_settings_fnc_init;

[
    "TAC_recoil_heavyMax",
    "SLIDER",
    ["Ağır kalibre geri tepme sınırı (kameraya girme)", "Ağır kalibre (kategori 4: 7.62x51 / 7.62x54R, kategori 5: .338 / .50) silahların toplam recoil çarpanı bu değeri geçmesin. Çarpan silahın geri gitme hareketini de büyüttüğünden ağır silahlarda (örn. Western Sahara FN FAL) model kameranın içine girebilir; girerse değeri düşür (1 = taban recoil). 0 = sınır yok."],
    _category,
    [0, 5, 1.6, 2],
    true,
    _refresh
] call CBA_settings_fnc_init;

[
    "TAC_recoil_hardCap",
    "SLIDER",
    ["Sert tavan (en yüksek toplam çarpan)", "Güçlendirmeden sonra bile hiçbir silah bu çarpanı aşamaz. Çok yüksek çarpanlarda silah / nişan 'kilitlenebilir' (kamera yukarıda takılır, kontrol zorlaşır); varsayılan 4 güvenlidir. Kilitlenme görürsen düşür."],
    _category,
    [1, 100, 4, 1],
    true,
    _refresh
] call CBA_settings_fnc_init;

// Guclendirmenin hangi kategorilere uygulanacagi (varsayilan: yalniz 5.56 ve 7.62 ailesi)
private _boostCats = [
    ["TAC_recoil_boostC1", "Güçlendirme: Tabanca kalibreli SMG / PDW (kategori 1)", true],
    ["TAC_recoil_boostC2", "Güçlendirme: Hafif 5.56 / 5.45, AR (kategori 2)", true],
    ["TAC_recoil_boostC3", "Güçlendirme: Orta 7.62x39 / 6.5, AK (kategori 3)", true],
    ["TAC_recoil_boostC4", "Güçlendirme: Ağır 7.62x51 / 7.62x54R (kategori 4)", false],
    ["TAC_recoil_boostC5", "Güçlendirme: Aşırı .338 / .50 (kategori 5, yüksek kalibre)", false]
];

{
    _x params ["_name", "_title", "_default"];

    [
        _name,
        "CHECKBOX",
        [_title, "Açıksa 'Recoil güçlendirme' çarpanı bu kategorideki silahlara da uygulanır. Kapalıysa bu kategori güçlendirilmez (yalnızca kendi kategori çarpanı geçerli)."],
        _category,
        _default,
        true,
        _refresh
    ] call CBA_settings_fnc_init;
} forEach _boostCats;

// Atis sarsintisi: silahin kendi recoil'i cok dusuk / sifir olsa bile (baska mod recoil'i kisiyorsa carpan 0 x N = 0 kalir)
// her atista kamera sarsilir; guclendirme kategori kutulariyla ayni kategorilere uygulanir
[
    "TAC_recoil_kick",
    "CHECKBOX",
    ["Atış sarsıntısı (kamera)", "Açıksa güçlendirme kategorilerindeki silahlarla (tabanca ve yüksek kalibre varsayılan olarak hariç) her atışta kamera sarsılır. Silahın kendi recoil'i çok düşük ya da sıfırsa da çalışır (recoil çarpanı 0'ı çarpınca 0 kalır). İstemci ayarı."],
    _category,
    true,
    false
] call CBA_settings_fnc_init;

[
    "TAC_recoil_kickPower",
    "SLIDER",
    ["Atış sarsıntısı: güç", "Kamera sarsıntısının gücü (kategoriye göre x0.7 - x2 ölçeklenir; SMG 0.7, AR 1, AK 1.3, ağır 1.6, aşırı 2). Üst sınır yoktur: yüksek değerlerde nişan almak zorlaşır. İstemci ayarı."],
    _category,
    [0, 60, 0.8, 1],
    false
] call CBA_settings_fnc_init;

[
    "TAC_recoil_kickTime",
    "SLIDER",
    ["Atış sarsıntısı: süre (sn)", "Her atışın sarsıntısının süresi. Seri atışta üst üste biner. İstemci ayarı."],
    _category,
    [0.05, 2, 0.4, 2],
    false
] call CBA_settings_fnc_init;

[
    "TAC_recoil_kickFreq",
    "SLIDER",
    ["Atış sarsıntısı: sıklık", "Sarsıntı frekansı (düşük = yavaş, ağır sallanma; yüksek = hızlı titreme). İstemci ayarı."],
    _category,
    [1, 80, 22, 0],
    false
] call CBA_settings_fnc_init;

[
    "TAC_recoil_skipPistols",
    "CHECKBOX",
    ["Tabancalara dokunma", "Açıksa elde TABANCA (el silahı) varken recoil değişmez (çarpan 1). Tabanca kalibreli SMG / PDW'ler tabanca sayılmaz, normal uygulanır."],
    _category,
    true,
    true,
    _refresh
] call CBA_settings_fnc_init;

// Kategori sınırları (Joule). Sıra karışırsa kodda otomatik sıralanır.
private _thresholds = [
    ["TAC_recoil_t1", "Sınır 1: Tabanca/PDW <-> Hafif (J)", 1000],
    ["TAC_recoil_t2", "Sınır 2: Hafif <-> Orta (J)", 1950],
    ["TAC_recoil_t3", "Sınır 3: Orta <-> Ağır (J)", 3000],
    ["TAC_recoil_t4", "Sınır 4: Ağır <-> Aşırı (J)", 5500]
];

{
    _x params ["_name", "_title", "_default"];

    [
        _name,
        "SLIDER",
        [_title, "Mermi kinetik enerjisi eşiği (Joule). Örnek: 5.56 ~1700, 7.62x39 ~2100, 7.62x51 ~3300, .338 ~6500."],
        _category,
        [100, 20000, _default, 0],
        true,
        _refresh
    ] call CBA_settings_fnc_init;
} forEach _thresholds;

// Kategori çarpanları. Varsayılanlar bilerek yüksek: geri tepme hissi belirgin ama tavan korur.
private _multipliers = [
    ["TAC_recoil_m1", "Çarpan 1: Tabanca / PDW", 1.2],
    ["TAC_recoil_m2", "Çarpan 2: Hafif (5.56 / 5.45)", 1.5],
    ["TAC_recoil_m3", "Çarpan 3: Orta (7.62x39 / 6.5)", 1.9],
    ["TAC_recoil_m4", "Çarpan 4: Ağır (7.62x51 / 7.62x54R)", 1.96],
    ["TAC_recoil_m5", "Çarpan 5: Aşırı (.338 / .50)", 2.9]
];

{
    _x params ["_name", "_title", "_default"];

    [
        _name,
        "SLIDER",
        [_title, "Bu kategorideki silahların mevcut recoil'i bu sayıyla çarpılır. 1 = değişmez."],
        _category,
        [0.1, 12, _default, 2],
        true,
        _refresh
    ] call CBA_settings_fnc_init;
} forEach _multipliers;

[
    "TAC_recoil_overrides",
    "EDITBOX",
    ["Kategori istisnaları (mühimmat=kategori, ...)", "Yanlış sınıflanan mühimmatı elle ata. Kategori 1-5, 0 = bu mühimmatta recoil değişmesin. Örn: B_762x51_Ball=4, rhs_ammo_556x45_M855A1_Ball=2"],
    _category,
    "",
    true,
    {
        params ["_value"];
        [_value] call TAC_fnc_recoilParseOverrides;
        call TAC_fnc_recoilRefresh;
    }
] call CBA_settings_fnc_init;

[
    "TAC_recoil_debug",
    "CHECKBOX",
    ["Test göstergesi", "Silah/mühimmat değiştikçe ekranda enerji, kategori ve çarpanı gösterir. (Kişisel tercih)"],
    _category,
    false,
    false
] call CBA_settings_fnc_init;
