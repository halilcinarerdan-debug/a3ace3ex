/*
    Fonksiyon: TAC2_fnc_readyPostInit
    Çalışma yeri: İstemci (XEH_postInit.sqf)

    - CBA tuşu: "TAC 2" > "Hazır pozisyon (döngü)", varsayılan T (yeniden atanabilir)
    - CBA oyuncu olayları (unit, weapon, vehicle, loadout): izleme döngüsünü açıp kapatır; döngü yoktur sürekli çalışan hiçbir şey yok
    - "Reloaded": yükleme jesti pozu geçici ezer, yükleme bitince poz yeniden oynatılır
    - Birim değişiminde eski birimin pozu kaldırılır

    Parametreler: yok
    Dönüş: yok
*/

["TAC 2", "TAC2_ready_cycle", ["Hazır pozisyon (döngü)", "Normal -> alçak hazır -> yüksek hazır -> normal. Sol tık normale döner. Araçta ve roketatarla çalışmaz."], {
    call TAC2_fnc_readyCycle
}, {false}, [20, [false, false, false]]] call CBA_fnc_addKeybind;

["unit", {
    params ["_newUnit", "_oldUnit"];

    if (!isNull _oldUnit) then {
        [_oldUnit, 0] call TAC2_fnc_readySet;
        private _eh = _oldUnit getVariable ["TAC2_ready_ehReloaded", -1];
        if (_eh >= 0) then {_oldUnit removeEventHandler ["Reloaded", _eh]; _oldUnit setVariable ["TAC2_ready_ehReloaded", -1]};
    };

    if (!isNull _newUnit && {(_newUnit getVariable ["TAC2_ready_ehReloaded", -1]) < 0}) then {
        _newUnit setVariable ["TAC2_ready_ehReloaded", _newUnit addEventHandler ["Reloaded", {
            params ["_unit"];
            private _mode = _unit getVariable ["TAC2_ready_mode", 0];
            if (_mode > 0) then {[_unit, _mode, _unit getVariable ["TAC2_ready_auto", false], true] call TAC2_fnc_readySet};
        }]];
    };

    [_newUnit] call TAC2_fnc_readyRefresh;
}, true] call CBA_fnc_addPlayerEventHandler;

{
    [_x, {call TAC2_fnc_readyRefresh}] call CBA_fnc_addPlayerEventHandler;
} forEach ["weapon", "vehicle", "loadout"];

diag_log "[TAC2][READY] hazir";
