/*
    Fonksiyon: TAC2_fnc_readyReach
    Çalışma yeri: İstemci

    Elindeki silahın göz hizasından namlu ucuna menzilini (metre) verir; otomatik pozun mesafe eşiği.
    Silah modeli namlu uzunluğunu doğrudan vermediği için TAHMİN edilir (sonuç silah sınıfı başına önbelleklenir):
      1. silah config'inde "TAC2_barrelReach" varsa (m) o kullanılır (modlar / yamalar tam değer verebilir)
      2. tabanca (type 2): 0.70
      3. vanilla taban sınıfa göre: Rifle_Short_Base_F (SMG / karabina) 0.80, Rifle_Long_Base_F (uzun tüfek / MG / keskin nişancı) 1.20,
         diğer tüfekler 1.00
      4. namlu ucu aksesuarı (susturucu / flaş / fren) varsa +0.12
    Sonuç "Namlu mesafesi çarpanı" ayarıyla çarpılır.

    Parametreler:
        0: OBJECT - birim

    Dönüş: NUMBER - metre
*/

params [["_unit", objNull, [objNull]]];

private _weapon = currentWeapon _unit;
if (_weapon isEqualTo "") exitWith {0.8};

if (isNil "TAC2_ready_reachCache") then {TAC2_ready_reachCache = createHashMap};

private _base = TAC2_ready_reachCache getOrDefault [_weapon, -1];

if (_base < 0) then {
    private _cfg = configFile >> "CfgWeapons" >> _weapon;

    if (isNumber (_cfg >> "TAC2_barrelReach")) then {
        _base = getNumber (_cfg >> "TAC2_barrelReach");
    } else {
        if (getNumber (_cfg >> "type") == 2) then {
            _base = 0.7;
        } else {
            _base = 1;

            if (_weapon isKindOf ["Rifle_Short_Base_F", configFile >> "CfgWeapons"]) then {_base = 0.8};
            if (_weapon isKindOf ["Rifle_Long_Base_F", configFile >> "CfgWeapons"]) then {_base = 1.2};
        };
    };

    TAC2_ready_reachCache set [_weapon, _base];
};

// Namlu ucu aksesuari (slot tipi 101): susturucu / flas gizleyici / fren
private _muzzleItem = if (_weapon isEqualTo (primaryWeapon _unit)) then {(primaryWeaponItems _unit) param [0, ""]} else {(handgunItems _unit) param [0, ""]};
private _extra = if (_muzzleItem isEqualTo "") then {0} else {0.12};

(_base + _extra) * TAC2_ready_reachMul
