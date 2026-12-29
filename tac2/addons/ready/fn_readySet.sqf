/*
    Fonksiyon: TAC2_fnc_readySet
    Çalışma yeri: İstemci (birimin sahibi)

    Hazır pozisyonu değiştirir: durumu yazar, "sol tık = çıkış" gizli eylemini ekler / kaldırır ve jesti tüm makinelerde oynatır.
      - mod 0: normal, 1: alçak hazır (low ready), 2: yüksek hazır (high ready)
      - auto: pozisyonu duvar yakınlığı mı verdi (true) yoksa oyuncu tuşla mı girdi (false); otomatik poz duvardan uzaklaşınca kendiliğinden kalkar
    Poza giriş canUse'a bağlıdır; çıkış (mod 0) her zaman yapılır.
    Jest, remoteExecCall ile herkese gider; JIP kimliği birimin ağ kimliğidir (yeni gelen oyuncu da pozu görür, çıkışta kayıt silinir).

    Parametreler:
        0: OBJECT - birim (yerel olmalı)
        1: NUMBER - mod (0, 1, 2)
        2: BOOL   - (isteğe bağlı) otomatik mi, varsayılan false
        3: BOOL   - (isteğe bağlı) aynı modda bile yeniden oynat (silah değişti / yükleme bitti), varsayılan false

    Dönüş: BOOL - durum değişti ya da yeniden oynatıldı
*/

params [["_unit", objNull, [objNull]], ["_mode", 0, [0]], ["_auto", false, [false]], ["_force", false, [false]]];

if (isNull _unit || {!local _unit}) exitWith {false};

_mode = _mode max 0 min 2;

if (_mode > 0 && {!TAC2_ready_enabled || {!([_unit] call TAC2_fnc_readyCanUse)}}) exitWith {false};

private _old = _unit getVariable ["TAC2_ready_mode", 0];
if (_mode == _old && {!_force}) exitWith {false};

_unit setVariable ["TAC2_ready_mode", _mode, true];
_unit setVariable ["TAC2_ready_auto", _auto && {_mode > 0}];
_unit setVariable ["TAC2_ready_clear", 0];
_unit setVariable ["TAC2_ready_pistol", (currentWeapon _unit) isEqualTo (handgunWeapon _unit)];

// Sol tik = cikis: gizli (basliksiz) varsayilan eylem; yalnizca poz sirasinda var, ates tusunu tuketir
private _id = _unit getVariable ["TAC2_ready_actionId", -1];

if (_mode > 0 && {_id < 0}) then {
    _id = _unit addAction [
        "",
        {params ["_target"]; [_target] call TAC2_fnc_readyOnClick},
        [],
        9999,
        false,
        true,
        "DefaultAction",
        "(_target getVariable ['TAC2_ready_mode', 0]) > 0"
    ];
    _unit setVariable ["TAC2_ready_actionId", _id];
};

if (_mode == 0 && {_id >= 0}) then {
    _unit removeAction _id;
    _unit setVariable ["TAC2_ready_actionId", -1];
};

private _jip = "TAC2_ready_" + (netId _unit);
private _args = [_unit, _mode, TAC2_ready_exitMode];

if (_mode > 0) then {
    _args remoteExecCall ["TAC2_fnc_readyApply", 0, _jip];
} else {
    _args remoteExecCall ["TAC2_fnc_readyApply", 0];
    remoteExecCall ["", _jip];
};

if (TAC2_ready_debug) then {
    diag_log format ["[TAC2][READY] mod %1 -> %2 | otomatik %3 | silah %4", _old, _mode, _auto, currentWeapon _unit];
};

true
