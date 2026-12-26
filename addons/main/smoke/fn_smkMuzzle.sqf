/*
    Fonksiyon: TAC_fnc_smkMuzzle
    Çalışma yeri: İstemci

    Silahın namlu aparatının türünü bulur (sınıf adı kullanılmaz, config'den): 0 yok, 1 namlu freni / kompansatör, 2 alev gizleyici, 3 susturucu.
    Susturucu: ItemInfo >> soundTypeIndex = 1 (ya da adında snds / supp / silenc); alev gizleyici: adında flash / hider / fh.
    Sonuç sınıf başına önbelleğe alınır.

    Parametreler:
        0: OBJECT - birim, 1: STRING - silah

    Dönüş: NUMBER - 0..3
*/

params ["_unit", "_weapon"];

private _muz = switch (_weapon) do {
    case (primaryWeapon _unit): {(primaryWeaponItems _unit) select 0};
    case (handgunWeapon _unit): {(handgunItems _unit) select 0};
    default {""};
};

if (_muz isEqualTo "") exitWith {0};

if (isNil "TAC_smk_muzCache") then {TAC_smk_muzCache = createHashMap};

private _type = TAC_smk_muzCache getOrDefault [_muz, -1];

if (_type < 0) then {
    private _n = toLower _muz;
    private _snd = getNumber (configFile >> "CfgWeapons" >> _muz >> "ItemInfo" >> "soundTypeIndex");

    _type = if (_snd == 1 || {_n find "snds" >= 0} || {_n find "supp" >= 0} || {_n find "silenc" >= 0}) then {
        3
    } else {
        if ((_n find "flash" >= 0) || {_n find "hider" >= 0} || {_n find "_fh" >= 0}) then {2} else {1}
    };

    TAC_smk_muzCache set [_muz, _type];
};

_type
