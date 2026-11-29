/*
    Fonksiyon: TAC_fnc_optApply
    Çalışma yeri: İstemci

    Lens durumunu ekrana yansıtır: seviye = min(1, (buğu + 0.6 x kir) / 100).
      - bulanıklık = "En fazla bulanıklık" x seviye^1.3        (DynamicBlur)
      - kontrast düşüşü = 0.3 x pus ayarı x seviye, hafif aydınlanma (ColorCorrections).
        Renk doygunluğu DEĞİŞMEZ: ColorCorrections'ın "nötr" değeri [1,1,0,[0,0,0,0],[1,1,1,1],[0,0,0,0]]
        (son dizi gri ağırlıkları; [0.299,0.587,0.114,0] verilirse görüntü siyah-beyaz olur).
    PP efektleri ilk kullanımda bir kez yaratılır ve kalıcı tutulur (yaratıp yok etmek takılma yapar); her uygulamada
    tutamak doğrulanır (oyun / başka mod efekti silmişse yeniden yaratılır, NVG'de de görünsün diye ForceInNVG).
    Seviye %5'in altına inince kapatılır (histerezis: açıkken %3). Efekt öncelikleri 480 ve 620'den başlar, doluysa bir sonrakine geçilir.

    Parametreler:
        0: NUMBER - buğu 0..100
        1: NUMBER - kir 0..100

    Dönüş: yok
*/

params [["_fog", 0, [0]], ["_dirt", 0, [0]]];

private _level = ((_fog + (0.6 * _dirt)) / 100) min 1;

// Histerezis: acikken %3'e kadar surer, kapaliyken %5'te acilir (esikte titreme olmasin)
private _threshold = if (missionNamespace getVariable ["TAC_opt_on", false]) then {0.03} else {0.05};

if (_level < _threshold) exitWith {
    call TAC_fnc_optClearEffects;
};

// Tutamak dogrulama: gorus / optik degisince oyun ya da baska mod efekti SILEBILIR (tutamak olu kalir, hicbir sey
// uygulanmaz ve efekt bir daha gelmez). Her uygulamada once acmayi dene; acilmiyorsa tutamak olu: yeniden yarat.
private _ensure = {
    params ["_var", "_type", "_priority"];

    private _handle = missionNamespace getVariable [_var, -1];

    if (_handle >= 0) then {
        _handle ppEffectEnable true;

        if !(ppEffectEnabled _handle) then {
            ppEffectDestroy _handle;
            _handle = -1;
        };
    };

    if (_handle < 0) then {
        for "_i" from 0 to 100 do {
            _handle = ppEffectCreate [_type, _priority + _i];
            if (_handle >= 0) exitWith {};
        };

        if (_handle >= 0) then {
            _handle ppEffectEnable true;
            _handle ppEffectForceInNVG true;   // NVG acikken de gorunsun
        };

        missionNamespace setVariable [_var, _handle];
    };

    _handle
};

private _blur = ["TAC_opt_ppBlur", "DynamicBlur", 480] call _ensure;
private _color = ["TAC_opt_ppColor", "ColorCorrections", 620] call _ensure;

private _blurValue = TAC_opt_blurMax * (_level ^ 1.3);

if (_blur >= 0) then {
    _blur ppEffectEnable (_blurValue > 0);
    _blur ppEffectAdjust [_blurValue];
    _blur ppEffectCommit 0.5;
};

if (_color >= 0) then {
    _color ppEffectEnable (TAC_opt_haze > 0);
    _color ppEffectAdjust [1, 1 - (0.3 * TAC_opt_haze * _level), 0.04 * TAC_opt_haze * _level, [0, 0, 0, 0], [1, 1, 1, 1], [0, 0, 0, 0]];
    _color ppEffectCommit 0.5;
};

missionNamespace setVariable ["TAC_opt_on", true];
