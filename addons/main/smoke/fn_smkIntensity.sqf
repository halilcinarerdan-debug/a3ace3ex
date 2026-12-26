/*
    Fonksiyon: TAC_fnc_smkIntensity
    Çalışma yeri: İstemci

    Namlu dumanı yoğunluğu:
        taban = (mühimmat enerjisi / 2000 J) 0.35 - 2 arası   (5.56 ~0.85, tabanca ~0.35, .50 ~2)
        susturucu x0.4
        yoğunluk = taban x genel x (0.15 + 0.6 x seri x seriÇarpanı + 0.8 x ısı x ısıÇarpanı + 0.7 x kir x kirÇarpanı)
        seri  = min(1.5, seri atış sayacı / 8)
        ısı   = kendi silahımız: ACE namlu sıcaklığı / 200 °C (en çok 1.5); başkaları: ısı vekili / 40 (en çok 1.5)
        kir   = kendi silahımız: TAC bakım kiri (0..100) / 100, 1.2 kuvveti; başkaları 0
    Temiz, soğuk silahta tek atışta ~0.15 x taban (neredeyse görünmez); seri atışta, ısınınca, kirliyse belirgin. Silah sınıfı kullanılmaz:
    vanilla, CDLC (Contact, GM, SOG, CSLA, WS, SPE...) ve mod silahlarında aynı çalışır.

    Parametreler:
        0: OBJECT - atan, 1: STRING - silah, 2: STRING - mühimmat, 3: BOOL - kendi silahımız, 4: NUMBER - seri sayacı, 5: NUMBER - ısı vekili

    Dönüş: ARRAY - [yoğunluk, kir 0..1]
*/

params ["_unit", "_weapon", "_ammo", "_isSelf", "_n", "_h"];

private _energy = [_ammo] call TAC_fnc_recoilGetEnergy;
private _base = if (_energy < 0) then {1} else {((_energy / 2000) max 0.35) min 2};

private _suppressor = switch (_weapon) do {
    case (primaryWeapon _unit): {(primaryWeaponItems _unit) select 0};
    case (handgunWeapon _unit): {(handgunItems _unit) select 0};
    default {""};
};

if !(_suppressor isEqualTo "") then {_base = _base * 0.4};

private _burst = (_n / 8) min 1.5;
private _heat = 0;
private _dirt = 0;

if (_isSelf) then {
    _heat = ((_unit getVariable [format ["ace_overheating_%1_temp", _weapon], 0]) / 200) min 1.5;

    // ACE asiri isinma yoksa / sicaklik yoksa seri atis sayaci isi yerine gecer
    if (_heat <= 0) then {_heat = (_h / 40) min 1.5};

    private _all = _unit getVariable "TAC_wpn_state";
    private _state = if (isNil "_all") then {nil} else {_all get (toLower _weapon)};

    if (!isNil "_state") then {_dirt = (((_state select 0) / 100) max 0 min 1) ^ 1.2};
} else {
    _heat = (_h / 40) min 1.5;
};

private _intensity = _base * TAC_smk_scale * (0.15 + (0.6 * _burst * TAC_smk_burst) + (0.8 * _heat * TAC_smk_heat) + (0.7 * _dirt * TAC_smk_dirt));

[_intensity, _dirt]
