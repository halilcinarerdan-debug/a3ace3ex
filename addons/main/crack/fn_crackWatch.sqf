/*
    Fonksiyon: TAC_fnc_crackWatch
    Çalışma yeri: İstemci (CBA PFH, 0.1 sn; yalnızca efekt sürerken. TAC_fnc_crackReassert de doğrudan çağırabilir)

    Efekt sürerken bulanıklığı programa göre (TAC_crack_blurPeak, TAC_crack_fadeStart, TAC_crack_endTime) her 0.1 sn'de
    yeniden uygular: ilk %40 tepe değer, sonra bitişe kadar doğrusal sönüm. Görüş / optik / silah geçişinde oyun ya da başka bir mod
    (LPVO dürbünleri vb.) post-process efektlerini silebilir veya sıfırlayabilir; bu işlev efekt kapanmışsa açar, tutamak ölüysa
    yeniden yaratır, değeri tekrar yazar. Efekt bitince (TAC_crack_active = false) kendini kaldırır.

    Parametreler (CBA PFH): [_args, _handle]; doğrudan çağrıda [[], -1]
    Dönüş: yok
*/

params [["_args", []], ["_handle", -1]];

if !(missionNamespace getVariable ["TAC_crack_active", false]) exitWith {
    if (_handle isEqualType 0 && {_handle >= 0}) then {[_handle] call CBA_fnc_removePerFrameHandler};
    missionNamespace setVariable ["TAC_crack_watch", -1];
};

private _now = time;
private _end = missionNamespace getVariable ["TAC_crack_endTime", 0];

if (_now >= _end) exitWith {};

private _peak = missionNamespace getVariable ["TAC_crack_blurPeak", 0];

if (_peak <= 0) exitWith {};

private _fs = missionNamespace getVariable ["TAC_crack_fadeStart", _end];
private _value = if (_now < _fs) then {_peak} else {_peak * ((((_end - _now) / ((_end - _fs) max 0.01)) max 0) min 1)};

if (_value <= 0.01) exitWith {};

private _blur = missionNamespace getVariable ["TAC_crack_ppBlur", -1];

if (_blur >= 0) then {
    _blur ppEffectEnable true;

    // Acilmiyorsa tutamak olu (silinmis): yeniden yarat
    if !(ppEffectEnabled _blur) then {
        ppEffectDestroy _blur;
        _blur = -1;
    };
};

if (_blur < 0) then {
    for "_i" from 0 to 100 do {
        _blur = ppEffectCreate ["DynamicBlur", 450 + _i];
        if (_blur >= 0) exitWith {};
    };

    if (_blur >= 0) then {
        _blur ppEffectEnable true;
        _blur ppEffectForceInNVG true;
    };

    missionNamespace setVariable ["TAC_crack_ppBlur", _blur];
    missionNamespace setVariable ["TAC_crack_ppDirty", false];

    if (TAC_crack_debug) then {
        systemChat format ["[TAC crack] blur tutamagi gecersizdi, yeniden yaratildi (handle %1, deger %2)", _blur, (round (_value * 100)) / 100];
    };
};

if (_blur >= 0) then {
    _blur ppEffectAdjust [_value];
    _blur ppEffectCommit 0.12;
};
