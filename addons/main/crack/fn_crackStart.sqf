/*
    Fonksiyon: TAC_fnc_crackStart
    Çalışma yeri: İstemci

    Şok dalgası efektini başlatır (debug konsolundan elle de çağrılabilir: [] call TAC_fnc_crackStart):
      - tam ekran bulanıklık (DynamicBlur PP efekti)
      - kenar kararması (vignette): ekran kenarlarında içe doğru yumuşakça (smoothstep) şeffaflaşan, üst
        üste binen katmanlar (ayardaki katman sayısı x 4 şerit; display 46 üzerinde kontroller).
        Orta bölge temiz kalır, köşeler doğal olarak daha koyudur. Kontroller ve blur PP efekti ilk
        tetiklemede bir kez kurulur, sonra kalıcıdır (her seferinde yaratıp silmek takılma yapar);
        efekt bitince yalnızca gizlenir / kapatılır.
      - tüm HUD'u gizler (showHUD false); orijinal HUD durumu (shownHUD) saklanır ve bitince geri yüklenir
    Süre: ilk ~%40 tam şiddet, kalan sönümlenir. Zamanlayıcılar bir "jeton" taşır: efekt arada
    yeniden tetiklenirse eski zamanlayıcılar geçersiz sayılır. Efekt sürerken yeni çağrı daha güçlü / uzun efekti
    EZMEZ (blur ve vignette = eski kalan ile yeninin büyüğü, bitiş = daha geç olan). Blur, TAC_fnc_crackWatch tarafından
    efekt boyunca 0.1 sn aralıkla (programa göre, sönümlenme dahil) yeniden uygulanır: görüş / optik geçişinde oyun ya da
    başka bir mod post-process'i silerse blur kaybolmaz.

    Parametreler (hepsi isteğe bağlı; sayı olmayan / yanlış gelen argüman yok sayılır):
        0: NUMBER - süre sn; verilmezse ayardaki süre
        1: NUMBER - şiddet çarpanı 0..1 (blur ve vignette ile çarpılır); verilmezse 1
        2: BOOL   - (isteğe bağlı) HUD gizlensin mi (varsayılan true)
        3: NUMBER - (isteğe bağlı) bulanıklık çarpanı (varsayılan 1; vurulma "tünel görüşü" 2.5)
        4: NUMBER - (isteğe bağlı) vignette (kenar kararması) çarpanı (varsayılan 1; üst sınır 0.98)
        5: BOOL   - (isteğe bağlı) bekleme süresi (TAC_crack_last) güncellensin mi (varsayılan true)
        6: NUMBER - (isteğe bağlı) MUTLAK vignette şiddeti 0..1; verilirse (>= 0) crack vignette ayarı ve çarpan yok sayılır
                    (vurulma vignette'i, crack ayarından bağımsız çalışsın diye; üst sınır 0.98)

    Dönüş: yok
*/

private _duration = -1;
private _power = 1;
private _hideHud = true;
private _blurMult = 1;
private _vigMult = 1;
private _setLast = true;
private _vigAbs = -1;

if (_this isEqualType 0) then {_duration = _this};

if (_this isEqualType []) then {
    if (count _this > 0 && {(_this select 0) isEqualType 0}) then {_duration = _this select 0};
    if (count _this > 1 && {(_this select 1) isEqualType 0}) then {_power = (_this select 1) max 0 min 1};
    if (count _this > 2 && {(_this select 2) isEqualType true}) then {_hideHud = _this select 2};
    if (count _this > 3 && {(_this select 3) isEqualType 0}) then {_blurMult = (_this select 3) max 0};
    if (count _this > 4 && {(_this select 4) isEqualType 0}) then {_vigMult = (_this select 4) max 0};
    if (count _this > 5 && {(_this select 5) isEqualType true}) then {_setLast = _this select 5};
    if (count _this > 6 && {(_this select 6) isEqualType 0}) then {_vigAbs = _this select 6};
};

if (_duration < 0) then {_duration = TAC_crack_duration};

private _token = (missionNamespace getVariable ["TAC_crack_token", 0]) + 1;
missionNamespace setVariable ["TAC_crack_token", _token];
if (_setLast) then {missionNamespace setVariable ["TAC_crack_last", time]};

// Birlestirme: surerken yeni cagri (vurulma tuneli surerken yakindan kursun gecmesi gibi) daha guclu / uzun efekti EZMEZ:
// blur ve vignette = eski kalan siddet ile yeninin buyugu, bitis = ikisinin daha gec olani
private _now = time;
private _prevEnd = missionNamespace getVariable ["TAC_crack_endTime", 0];
private _prevBlur = 0;
private _prevVig = 0;
private _prevFadeStart = missionNamespace getVariable ["TAC_crack_fadeStart", 0];
private _prevLive = (missionNamespace getVariable ["TAC_crack_active", false]) && {_now < _prevEnd};

if ((missionNamespace getVariable ["TAC_crack_active", false]) && {_now < _prevEnd}) then {
    private _fs = missionNamespace getVariable ["TAC_crack_fadeStart", _prevEnd];
    private _frac = if (_now < _fs) then {1} else {(((_prevEnd - _now) / ((_prevEnd - _fs) max 0.01)) max 0) min 1};

    _prevBlur = (missionNamespace getVariable ["TAC_crack_blurPeak", 0]) * _frac;
    _prevVig = (missionNamespace getVariable ["TAC_crack_vigPeak", 0]) * _frac;
    _duration = (_prevEnd max (_now + _duration)) - _now;
};

// --- HUD ---------------------------------------------------------------------
// Zaten gizliyse (önceki efekt sürüyor) tekrar kaydetme: orijinal durum bozulmasın.
if (_hideHud && {TAC_crack_hideHud} && {!(missionNamespace getVariable ["TAC_crack_hudHidden", false])}) then {
    missionNamespace setVariable ["TAC_crack_hudSaved", shownHUD];
    missionNamespace setVariable ["TAC_crack_hudHidden", true];
    showHUD false;
};

// --- Bulaniklik --------------------------------------------------------------
// PP efekti ilk tetiklemede bir kez yaratilir ve kalici tutulur (her seferinde yarat/yok et
// shader yuklemesi yuzunden takilma yapar); bitince yalnizca kapatilir.
// Oncelik 450'den baslar (ACE'nin kullandigi aralik); doluysa ppEffectCreate -1 doner, bir sonrakini dene.
private _blur = missionNamespace getVariable ["TAC_crack_ppBlur", -1];

// Optik / gorus degisince oyun veya baska bir mod (LPVO dürbünleri vb.) post-process efektlerini silebilir:
// "kirli" isaretliyse eski efekt silinir ve yeniden yaratilir (yalnizca optik kullanildiktan sonraki ilk tetiklemede).
if (missionNamespace getVariable ["TAC_crack_ppDirty", false] && {_blur >= 0}) then {
    ppEffectDestroy _blur;
    _blur = -1;
};

if (_blur < 0) then {
    missionNamespace setVariable ["TAC_crack_ppDirty", false];
    for "_i" from 0 to 100 do {
        _blur = ppEffectCreate ["DynamicBlur", 450 + _i];
        if (_blur >= 0) exitWith {};
    };
    missionNamespace setVariable ["TAC_crack_ppBlur", _blur];
};

private _blurValue = (TAC_crack_blur * _power * _blurMult) max _prevBlur;

if (_blur >= 0 && {_blurValue > 0}) then {
    _blur ppEffectEnable true;
    _blur ppEffectForceInNVG true;
    _blur ppEffectAdjust [_blurValue];
    _blur ppEffectCommit 0.1;
};

// --- Vignette ----------------------------------------------------------------
// Kenar kararmasi, 3 bicim (CBA "Vignette bicimi", TAC_crack_vigStyle):
//   0 KATMANLAR (varsayilan): ust uste binen dikdortgen katmanlar; katman j kenardan (j+1) adim derinlige uzanir (4 serit). Bir piksel
//     kendisinden derin tum katmanlarla kaplanir: opaklik kenara dogru BIRIKIR, dikis / halka kenari / ince cizgi olmaz, kose dogal olarak
//     daha koyudur. Dosya gerekmez. Maliyet ~0.5 x katman sayisi tam ekran alfa karisimi (32 katman ~17 ekran: orta seviye kartta ~0.4-0.8 ms @1080p).
//   1 HALKALAR: ic ice cakismayan halkalar (toplam dolgu ~0.8 ekran, cok hafif) ama sinir birlesimlerinde ince cizgi olabilir.
//   2 DOKU: tek RscPicture (vignette_ca.paa); en hizli ve en yumusak, ama dosya .paa'ya cevrilmis ve pakette olmali. Dosya yoksa KATMANLAR'a duser.
// Kontroller ilk tetiklemede bir kez kurulur ve kalici tutulur (her seferinde yaratip silmek takilma yapar); bitince yalnizca gizlenir (fade 1).
// Katman sayisi / bicim / ekran cozunurlugu degisirse ya da kontroller silinmisse yeniden kurulur. Tam siddet asamasinda ayni siddetle
// yeni cagri geldiyse kontrollere HIC dokunulmaz (sik isabette komut yagmuru olmasin).
private _display = findDisplay 46;
private _vignette = ((if (_vigAbs >= 0) then {_vigAbs * _power} else {TAC_crack_vignette * _power * _vigMult}) max _prevVig) min 0.98;
private _layers = round TAC_crack_layers;
private _style = TAC_crack_vigStyle;

// DOKU yalnizca secildiyse ve dosya varsa (oturumda bir kez loadFile ile bakilir; yoksa KATMANLAR). Secilmediyse dosyaya HIC dokunulmaz.
private _useTexture = false;

if (_style == 2) then {
    private _texOk = missionNamespace getVariable ["TAC_crack_texOk", -1];

    if (_texOk < 0) then {
        _texOk = [0, 1] select !((loadFile "\z\tac\addons\main\data\vignette_ca.paa") isEqualTo "");
        missionNamespace setVariable ["TAC_crack_texOk", _texOk];

        diag_log format ["[TAC][CRACK] vignette dokusu (vignette_ca.paa): %1", ["BULUNAMADI: katmanlar moduna dusuldu", "bulundu"] select _texOk];
    };

    _useTexture = _texOk == 1;
};

if (!isNull _display && {_vignette > 0} && {_useTexture}) then {
    private _pic = missionNamespace getVariable ["TAC_crack_vigPic", controlNull];

    if (isNull _pic) then {
        _pic = _display ctrlCreate ["RscPicture", -1];
        _pic ctrlSetText "\z\tac\addons\main\data\vignette_ca.paa";
        _pic ctrlSetPosition [safeZoneX, safeZoneY, safeZoneW, safeZoneH];
        _pic ctrlSetFade 1;
        _pic ctrlCommit 0;

        missionNamespace setVariable ["TAC_crack_vigPic", _pic];
        missionNamespace setVariable ["TAC_crack_vigApplied", -1];
    };

    private _appliedPic = missionNamespace getVariable ["TAC_crack_vigApplied", -1];
    private _holdingPic = _appliedPic >= 0 && {_prevLive} && {_now < _prevFadeStart} && {(abs (_appliedPic - _vignette)) < 0.03};

    if (!_holdingPic) then {
        _pic ctrlSetPosition [safeZoneX, safeZoneY, safeZoneW, safeZoneH];
        _pic ctrlSetFade (1 - _vignette);
        _pic ctrlCommit 0.15;

        missionNamespace setVariable ["TAC_crack_vigApplied", _vignette];
    };
};

if (!isNull _display && {_vignette > 0} && {!_useTexture}) then {
    private _rings = _style == 1;
    private _controls = missionNamespace getVariable ["TAC_crack_ctrls", []];
    private _key = [_layers, safeZoneW, safeZoneH, _rings];
    private _rebuilt = false;

    if (
        !((missionNamespace getVariable ["TAC_crack_ctrlsKey", []]) isEqualTo _key)
        || {count _controls != (_layers * 4)}
        || {(_controls findIf {isNull _x}) >= 0}
    ) then {
        {ctrlDelete _x} forEach _controls;
        _controls = [];

        // Kenardan icerye derinlik: genislikte %20, yukseklikte %32 (her yan). Orta bolge temiz.
        private _stepX = (safeZoneW * 0.20) / _layers;
        private _stepY = (safeZoneH * 0.32) / _layers;

        for "_j" from 0 to (_layers - 1) do {
            private _strips = if (_rings) then {
                private _left = safeZoneX + (_j * _stepX);
                private _top = safeZoneY + (_j * _stepY);
                private _w = safeZoneW - (2 * _j * _stepX);
                private _h = safeZoneH - (2 * _j * _stepY);

                [
                    [_left, _top, _w, _stepY],                                       // ust
                    [_left, _top + _h - _stepY, _w, _stepY],                         // alt
                    [_left, _top + _stepY, _stepX, _h - (2 * _stepY)],               // sol
                    [_left + _w - _stepX, _top + _stepY, _stepX, _h - (2 * _stepY)]  // sag
                ]
            } else {
                private _dx = (_j + 1) * _stepX;
                private _dy = (_j + 1) * _stepY;

                [
                    [safeZoneX, safeZoneY, safeZoneW, _dy],
                    [safeZoneX, safeZoneY + safeZoneH - _dy, safeZoneW, _dy],
                    [safeZoneX, safeZoneY, _dx, safeZoneH],
                    [safeZoneX + safeZoneW - _dx, safeZoneY, _dx, safeZoneH]
                ]
            };

            {
                private _control = _display ctrlCreate ["RscText", -1];
                _control ctrlSetPosition _x;
                _control ctrlSetFade 1;
                _control ctrlCommit 0;
                _controls pushBack _control;
            } forEach _strips;
        };

        missionNamespace setVariable ["TAC_crack_ctrls", _controls];
        missionNamespace setVariable ["TAC_crack_ctrlsKey", _key];
        missionNamespace setVariable ["TAC_crack_vigApplied", -1];
        _rebuilt = true;
    };

    private _applied = missionNamespace getVariable ["TAC_crack_vigApplied", -1];
    private _holding = !_rebuilt && {_applied >= 0} && {_prevLive} && {_now < _prevFadeStart} && {(abs (_applied - _vignette)) < 0.03};

    if (!_holding) then {
        for "_j" from 0 to (_layers - 1) do {
            // Halka: bandin orta noktasindaki alfa. Katman: birikimli alfa (toplam tam olarak hedef profil olsun)
            private _alpha = if (_rings) then {
                private _t = (_j + 0.5) / _layers;
                _vignette * (((1 - _t) ^ 2) * (1 + (2 * _t)))
            } else {
                private _t0 = _j / _layers;
                private _t1 = (_j + 1) / _layers;
                private _a0 = _vignette * (((1 - _t0) ^ 2) * (1 + (2 * _t0)));
                private _a1 = _vignette * (((1 - _t1) ^ 2) * (1 + (2 * _t1)));

                1 - ((1 - _a0) / (1 - _a1))
            };

            for "_k" from 0 to 3 do {
                private _control = _controls select ((_j * 4) + _k);
                _control ctrlSetBackgroundColor [0, 0, 0, _alpha];
                _control ctrlSetFade 0;
                _control ctrlCommit 0.15;
            };
        };

        missionNamespace setVariable ["TAC_crack_vigApplied", _vignette];
    };
};

// Efekt programi: blur'u TAC_fnc_crackWatch bu programa gore her 0.1 sn'de yeniden uygular (gorus / optik gecisinde silinse de gelir)
missionNamespace setVariable ["TAC_crack_blurPeak", _blurValue];
missionNamespace setVariable ["TAC_crack_vigPeak", _vignette];
missionNamespace setVariable ["TAC_crack_fadeStart", _now + (_duration * 0.4)];
missionNamespace setVariable ["TAC_crack_endTime", _now + _duration];
missionNamespace setVariable ["TAC_crack_active", true];

if ((missionNamespace getVariable ["TAC_crack_watch", -1]) < 0) then {
    missionNamespace setVariable ["TAC_crack_watch", [TAC_fnc_crackWatch, 0.1] call CBA_fnc_addPerFrameHandler];
};

if (TAC_crack_debug) then {
    systemChat format [
        "[TAC crack] efekt basladi | sure %1 sn | siddet %2 | blur handle %3 (deger %4) | vignette kontrol %5 (katman %6) | display46 %7",
        (round (_duration * 10)) / 10,
        (round (_power * 100)) / 100,
        _blur,
        (round (_blurValue * 100)) / 100,
        count (missionNamespace getVariable ["TAC_crack_ctrls", []]),
        _layers,
        !isNull _display
    ];
};

// --- Zamanlayicilar ----------------------------------------------------------
// ~%40'tan sonra sonumlenmeye basla, sure sonunda temizle.
[{
    params ["_token", "_fadeTime"];
    if (_token != (missionNamespace getVariable ["TAC_crack_token", 0])) exitWith {};

    // Blur'un sonumlenmesini TAC_fnc_crackWatch surer (program: TAC_crack_fadeStart .. TAC_crack_endTime); burada yalnizca vignette
    missionNamespace setVariable ["TAC_crack_vigApplied", -1];

    private _pic = missionNamespace getVariable ["TAC_crack_vigPic", controlNull];

    if (!isNull _pic) then {
        _pic ctrlSetFade 1;
        _pic ctrlCommit _fadeTime;
    };

    {
        _x ctrlSetFade 1;
        _x ctrlCommit _fadeTime;
    } forEach (missionNamespace getVariable ["TAC_crack_ctrls", []]);
}, [_token, _duration * 0.6], _duration * 0.4] call CBA_fnc_waitAndExecute;

[{
    params ["_token"];
    [_token] call TAC_fnc_crackEnd;
}, [_token], _duration] call CBA_fnc_waitAndExecute;
