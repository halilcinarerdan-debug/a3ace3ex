/*
    Fonksiyon: TAC_fnc_smkAttach
    Çalışma yeri: İstemci

    Oyuncu birimine "Fired" (kendi atışı) ve "FiredNear" (yakındaki başkalarının atışı; bu makinede oyuncuya bağlı olduğundan
    uzaktaki birimler için ağ trafiği gerekmez) dinleyicilerini bağlar, eskisinden kaldırır.

    Parametreler:
        0: OBJECT - yeni birim
        1: OBJECT - eski birim (olmayabilir)

    Dönüş: yok
*/

params [["_newUnit", objNull, [objNull]], ["_oldUnit", objNull, [objNull]]];

if (!isNull _oldUnit) then {
    {
        _x params ["_event", "_var"];
        private _id = _oldUnit getVariable [_var, -1];

        if (_id >= 0) then {_oldUnit removeEventHandler [_event, _id]};
        _oldUnit setVariable [_var, -1];
    } forEach [["Fired", "TAC_smk_ehFired"], ["FiredNear", "TAC_smk_ehNear"]];
};

if (isNull _newUnit || {(_newUnit getVariable ["TAC_smk_ehFired", -1]) >= 0}) exitWith {};

// Fired: [unit, weapon, muzzle, mode, ammo, magazine, projectile, gunner]
_newUnit setVariable ["TAC_smk_ehFired", _newUnit addEventHandler ["Fired", {
    params ["_unit", "_weapon", "", "", "_ammo"];
    [_unit, _weapon, _ammo, true] call TAC_fnc_smkOnFired;
}]];

// FiredNear: [unit, firer, distance, weapon, muzzle, mode, ammo, gunner]
_newUnit setVariable ["TAC_smk_ehNear", _newUnit addEventHandler ["FiredNear", {
    params ["_unit", "_firer", "", "_weapon", "", "", "_ammo"];

    if (_firer isEqualTo _unit) exitWith {};

    [_firer, _weapon, _ammo, false] call TAC_fnc_smkOnFired;
}]];
