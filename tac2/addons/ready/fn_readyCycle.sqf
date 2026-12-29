/*
    Fonksiyon: TAC2_fnc_readyCycle
    Çalışma yeri: İstemci (CBA tuşu, varsayılan T)

    Tuş her basışta: normal -> alçak hazır -> yüksek hazır -> normal. Otomatik poz aktifken basış elle devralır
    (otomatik bayrağı kalkar, sıradaki poza geçilir). Kullanılamaz durumda (araç, roketatar vb.) false döner,
    tuş başka bağlamalara kalır.

    Parametreler: yok
    Dönüş: BOOL - tuş işlendi mi
*/

private _unit = call CBA_fnc_currentUnit;

if (isNull _unit || {!TAC2_ready_enabled} || {!([_unit] call TAC2_fnc_readyCanUse)}) exitWith {false};

private _mode = _unit getVariable ["TAC2_ready_mode", 0];
private _next = [1, 2, 0] select _mode;

// Elle giris: otomatik bayragi false, bastirma temizlenir
_unit setVariable ["TAC2_ready_suppress", false];
[_unit, _next, false, true] call TAC2_fnc_readySet;

[_unit] call TAC2_fnc_readyRefresh;

true
