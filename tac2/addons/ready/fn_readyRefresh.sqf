/*
    Fonksiyon: TAC2_fnc_readyRefresh
    Çalışma yeri: İstemci

    İzleme döngüsünü gerektiği kadar açar / kapatır ve geçersiz kalan pozu kaldırır. Döngü (0.12 sn) yalnızca şu durumda vardır:
    özellik açık, birim kullanabilir durumda ve (otomatik duvar algılama açık VEYA bir poz tutuluyor). Aksi halde hiç döngü yok.
    Çağrı yerleri (CBA oyuncu olayları): birim / silah / araç / teçhizat değişimi, ayar değişimi, tuş.

    Parametreler:
        0: OBJECT - (isteğe bağlı) birim; verilmezse mevcut oyuncu birimi

    Dönüş: yok
*/

params [["_unit", objNull, [objNull]]];

if (isNull _unit) then {_unit = call CBA_fnc_currentUnit};
if (isNull _unit) exitWith {};

private _can = TAC2_ready_enabled && {[_unit] call TAC2_fnc_readyCanUse};
private _mode = _unit getVariable ["TAC2_ready_mode", 0];

// Poz tutuluyor ama artik kullanilamiyor (arac, silah degisti vb.): kaldir
if (_mode > 0 && {!_can}) then {
    [_unit, 0] call TAC2_fnc_readySet;
    _mode = 0;
};

// Silah degisti ama hala kullanilabilir: tufek / tabanca varyantini yeniden oynat
if (_mode > 0 && {_can}) then {
    private _pistol = (currentWeapon _unit) isEqualTo (handgunWeapon _unit);

    if (_pistol isNotEqualTo (_unit getVariable ["TAC2_ready_pistol", false])) then {
        _unit setVariable ["TAC2_ready_pistol", _pistol];
        [_unit, _mode, _unit getVariable ["TAC2_ready_auto", false], true] call TAC2_fnc_readySet;
    };
};

private _need = _can && {TAC2_ready_auto || {_mode > 0}};
private _pfh = missionNamespace getVariable ["TAC2_ready_pfh", -1];

if (_need && {_pfh < 0}) then {
    missionNamespace setVariable ["TAC2_ready_pfh", [TAC2_fnc_readyTick, 0.12, _unit] call CBA_fnc_addPerFrameHandler];
};

if (!_need && {_pfh >= 0}) then {
    [_pfh] call CBA_fnc_removePerFrameHandler;
    missionNamespace setVariable ["TAC2_ready_pfh", -1];
};
