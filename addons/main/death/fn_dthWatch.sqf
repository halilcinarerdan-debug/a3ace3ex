/*
    Fonksiyon: TAC_fnc_dthWatch
    Çalışma yeri: İstemci (CBA PFH, 0.25 sn; yalnızca ölüm / yaralı efekti sürerken ya da sönerken)

    Ölüm / yaralı efektinin blur ve renk solması efektlerini gözler. Görüş / optik değişimi (nişan alma) oyunun ya da başka bir modun post-process
    efektlerini silmesine / sıfırlamasına yol açabiliyor:
      - efekt SÜRERKEN (TAC_dth_active): efektin bir geçişi (yavaş geliş) sürmüyorsa kapanmışı açar, ölü tutamağı yeniden yaratır
        ve hedef değeri tekrar yazar
      - efekt SÖNERKEN (dthEnd sonrası, TAC_dth_fadeUntil'e kadar): değeri sönme eğrisine göre (kalan süreye oranla) yeniden yazar
    Sönme bitince kendini kaldırır.

    Parametreler (CBA PFH): [_args, _handle]
    Dönüş: yok
*/

params [["_args", []], ["_handle", -1]];

private _now = time;
private _active = missionNamespace getVariable ["TAC_dth_active", false];
private _until = missionNamespace getVariable ["TAC_dth_fadeUntil", 0];

if (!_active && {_now >= _until}) exitWith {
    if (_handle isEqualType 0 && {_handle >= 0}) then {[_handle] call CBA_fnc_removePerFrameHandler};
    missionNamespace setVariable ["TAC_dth_watch", -1];

    // SON GARANTI: sonumlenme bitti, efektler kesinlikle notr + kapali, karartma gizli (zamanlayici sirasi / CBA zamani farki yuzunden
    // son bir gozlemci turu efekti artik degerle yeniden acmis olabilir: ekran "hafif gri" kalirdi)
    {
        private _h = missionNamespace getVariable [_x select 0, -1];

        if (_h >= 0) then {
            _h ppEffectAdjust (_x select 1);
            _h ppEffectCommit 0;
            _h ppEffectEnable false;
        };
    } forEach [
        ["TAC_dth_ppBlur", [0]],
        ["TAC_dth_ppColor", [1, 1, 0, [0, 0, 0, 0], [1, 1, 1, 0], [0.299, 0.587, 0.114, 0]]]
    ];

    private _ctrl = uiNamespace getVariable ["TAC_dth_ctrl", controlNull];

    if (!isNull _ctrl) then {
        _ctrl ctrlSetFade 1;
        _ctrl ctrlCommit 0;
    };
};

// TAKILI KALMA KORUMASI (DRO / baska respawn sistemleri: birim degisimi olayi gelmeyebilir, ayni birim "respawn" edilebilir): efekt suruyor
// ama oyuncu CANLI ve yarali degil 1.5 sn'den uzun suredir ise efekt sonumlenmeye alinir (olumde yeni beden: respawn suresi, yaralidan kalkis: kalkis suresi)
if (_active) then {
    private _u = ACE_player;

    if (!isNull _u && {alive _u} && {!((lifeState _u) isEqualTo "INCAPACITATED")}) then {
        private _since = missionNamespace getVariable ["TAC_dth_okSince", -1];

        if (_since < 0) then {
            missionNamespace setVariable ["TAC_dth_okSince", _now];
        } else {
            if ((_now - _since) > 1.5) then {
                missionNamespace setVariable ["TAC_dth_okSince", -1];

                [if ((missionNamespace getVariable ["TAC_dth_reason", ""]) isEqualTo "death") then {TAC_dth_respawnFade} else {TAC_dth_reviveFade}] call TAC_fnc_dthEnd;

                if (TAC_wpn_debug) then {systemChat "[TAC olum ekrani] takili efekt: oyuncu canli ve yarali degil, efekt sonduruluyor"};
            };
        };
    } else {
        missionNamespace setVariable ["TAC_dth_okSince", -1];
    };
};

private _frac = 1;

if (!_active) then {
    private _from = missionNamespace getVariable ["TAC_dth_fadeStart", _now];
    _frac = (((_until - _now) / ((_until - _from) max 0.01)) max 0) min 1;
};

// [degisken, tur, oncelik, hedef parametre]
{
    _x params ["_var", "_type", "_priority", "_params"];

    private _h = missionNamespace getVariable [_var, -1];

    // Efekt gelirken (gecis suruyor) dokunma: yavas gelis bozulmasin. Sonumlenmede egriye gore her zaman yaz.
    if (_h >= 0 && {!_active || {ppEffectCommitted _h}}) then {
        _h ppEffectEnable true;

        if !(ppEffectEnabled _h) then {
            ppEffectDestroy _h;
            _h = -1;
        };
    };

    if (_h < 0 && {_active || {_frac > 0.1}}) then {
        for "_i" from 0 to 100 do {
            _h = ppEffectCreate [_type, _priority + _i];
            if (_h >= 0) exitWith {};
        };

        if (_h >= 0) then {
            _h ppEffectEnable true;
            _h ppEffectForceInNVG true;
        };

        missionNamespace setVariable [_var, _h];
    };

    if (_h >= 0 && {_active || {_frac > 0.1}} && {!_active || {ppEffectCommitted _h}}) then {
        _h ppEffectAdjust _params;
        _h ppEffectCommit 0.3;
    };
} forEach [
    ["TAC_dth_ppBlur", "DynamicBlur", 470, [TAC_dth_blur * _frac]],
    ["TAC_dth_ppColor", "ColorCorrections", 650, [1, 1, 0, [0, 0, 0, 0], [1, 1, 1, (TAC_dth_gray / 100) * _frac], [0.299, 0.587, 0.114, 0]]]
];
