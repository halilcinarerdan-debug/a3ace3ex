/*
    Fonksiyon: TAC2_fnc_readyTick
    Çalışma yeri: İstemci (CBA PFH, 0.12 sn; yalnızca readyRefresh'in gerekli gördüğü zamanlarda)

    Duvar yakınlığı: göz hizasından silah yönünde (silah menzili + güvenlik payı) tek bir lineIntersectsSurfaces ışını.
    İnsan birimleri sayılmaz (düşmana yakın nişan alınca poza girilmesin; yüzey = duvar, araç, kaya).
    Histerezis: girişte kısa ışın (menzil + pay), tutarken uzun ışın (menzil + 2 x pay); çıkış için art arda 2 temiz ölçüm gerekir.
    Elle girilmiş poza dokunmaz (yalnızca geçerliliğini readyRefresh denetler); nişan alma (ADS / optik) her pozu bitirir.
    Dayanaklı / bipod'lu silahta ve nişan alırken otomatik giriş yoktur.
    Yüzey bir kez uzaklaşana kadar "bastırma" (sol tıkla çıkıldıysa) otomatik girişi engeller.

    Parametreler: CBA PFH: [args, handle]; args = [birim]
    Dönüş: yok
*/

params ["_args", "_handle"];

private _unit = _args select 0;

// Birim degisti / gecersiz: dongu kendini kapatir, yenisini readyRefresh (unit olayi) kurar
if (isNull _unit || {!(_unit isEqualTo (call CBA_fnc_currentUnit))} || {!TAC2_ready_enabled} || {!([_unit] call TAC2_fnc_readyCanUse)}) exitWith {
    [_handle] call CBA_fnc_removePerFrameHandler;
    missionNamespace setVariable ["TAC2_ready_pfh", -1];
    [_unit] call TAC2_fnc_readyRefresh;
};

private _mode = _unit getVariable ["TAC2_ready_mode", 0];
private _wasAuto = _unit getVariable ["TAC2_ready_auto", false];

// Nisan alma (ADS / optik): silah kalkar, poz biter. Otomatik pozda yuzey hala yakin oldugu icin bastirma konur (yoksa tekrar girer)
if (_mode > 0 && {cameraView isEqualTo "GUNNER"}) exitWith {
    [_unit, 0] call TAC2_fnc_readySet;
    if (_wasAuto) then {_unit setVariable ["TAC2_ready_suppress", true]};
};

// Elle girilen poz: izleyecek bir sey yok
if (_mode > 0 && {!_wasAuto}) exitWith {};

// Otomatik kapatildiysa ve otomatik poz kaldiysa kaldir
if (!TAC2_ready_auto) exitWith {
    if (_mode > 0) then {[_unit, 0] call TAC2_fnc_readySet};
    [_unit] call TAC2_fnc_readyRefresh;
};

private _reach = [_unit] call TAC2_fnc_readyReach;
private _len = _reach + (TAC2_ready_margin * ([1, 2] select (_mode > 0)));
private _from = eyePos _unit;
private _dir = _unit weaponDirection (currentWeapon _unit);
private _to = _from vectorAdd (_dir vectorMultiply _len);

private _res = lineIntersectsSurfaces [_from, _to, _unit, objNull, true, 3, "GEOM", "FIRE"];
private _hit = _res findIf {!((_x select 2) isKindOf "CAManBase")};

if (TAC2_ready_debug) then {
    diag_log format ["[TAC2][READY] menzil %1 | isin %2 | engel %3 | mod %4", _reach toFixed 2, _len toFixed 2, _hit >= 0, _mode];
};

if (_hit >= 0) then {
    _unit setVariable ["TAC2_ready_clear", 0];

    // Dayanakli / bipod'lu silah ve nisan alma sirasinda otomatik giris yok (dayanak yuzeye yaslanmak icin kurulur)
    if (_mode == 0 && {!(_unit getVariable ["TAC2_ready_suppress", false])} && {!isWeaponDeployed _unit} && {!(cameraView isEqualTo "GUNNER")}) then {
        private _pose = 1;

        switch (TAC2_ready_autoPose) do {
            case 1: {_pose = 2};
            case 2: {
                // Yuzey bakis hizasinin belirgin altindaysa yuksek hazir (namlu yukari), degilse alcak hazir
                private _hitZ = ((_res select _hit) select 0) select 2;
                _pose = if (_hitZ < ((_from select 2) - 0.5)) then {2} else {1};
            };
        };

        [_unit, _pose, true] call TAC2_fnc_readySet;
    };
} else {
    _unit setVariable ["TAC2_ready_suppress", false];

    if (_mode > 0) then {
        private _clear = (_unit getVariable ["TAC2_ready_clear", 0]) + 1;
        _unit setVariable ["TAC2_ready_clear", _clear];

        if (_clear >= 2) then {[_unit, 0] call TAC2_fnc_readySet};
    };
};
