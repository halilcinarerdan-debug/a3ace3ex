/*
    Fonksiyon: TAC_fnc_recoilKickBack
    Çalışma yeri: İstemci

    Silahın config'teki "geri tepme" (kickBack: silah modelinin omuza / kameraya doğru geri gitme miktarı) üst değerini verir:
    silahın kendi "recoil" sınıfı ve tüm atış modlarının "recoil" sınıfları (CfgRecoils >> sınıf >> kickBack), en büyüğü.
    setUnitRecoilCoefficient bu geri gitmeyi de çarptığından, ağır silahlarda (örn. FN FAL) yüksek çarpan silah modelini kameranın içine
    sokar; TAC_fnc_recoilUpdate bu değerle çarpanı sınırlar. Silah başına bir kez okunur (önbellek).

    Parametreler:
        0: STRING - silah classname

    Dönüş: NUMBER - en büyük kickBack (0 = bilinmiyor)
*/

params [["_weapon", "", [""]]];

if (_weapon isEqualTo "") exitWith {0};

if (isNil "TAC_recoil_kbCache") then {TAC_recoil_kbCache = createHashMap};

private _result = TAC_recoil_kbCache get _weapon;

if (isNil "_result") then {
    private _cfg = configFile >> "CfgWeapons" >> _weapon;
    private _classes = [getText (_cfg >> "recoil")];

    {
        _classes pushBack (getText (_cfg >> _x >> "recoil"));
    } forEach (getArray (_cfg >> "modes"));

    _result = 0;

    {
        if !(_x isEqualTo "") then {
            {
                if (_x isEqualType 0) then {_result = _result max _x};
            } forEach (getArray (configFile >> "CfgRecoils" >> _x >> "kickBack"));
        };
    } forEach (_classes arrayIntersect _classes);

    TAC_recoil_kbCache set [_weapon, _result];
};

_result
