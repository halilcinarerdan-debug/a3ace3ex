/*
    Fonksiyon: TAC_fnc_smkFlash
    Çalışma yeri: İstemci (smkOnFired çağırır)

    Namlu parlaması (oyunun kendi sarı bulutu ve ışığı config'te kapatıldı; bu işlev yerine TAC_flash_style'a göre çizer).
      1 Kıvılcım + gece ışığı:
        - Kıvılcım: çok hızlı (0.05 - 0.12 sn), küçük (1.5 - 3 cm), turuncu-beyaz, 2 - 4 adet. İhtimal = (0.06 + 0.54 x (1 - sunOrMoon))
          x aparat x TAC_flash_sparks x (1 + 0.6 x seri atış payı): gündüz nadir, akşama / geceye doğru artar, uzun seri atışta biraz daha sık.
        - Gece ışığı: yerel kısa (0.05 sn) sıcak-beyaz ışık, şiddet = (1 - sunOrMoon) x aparat x TAC_flash_light.
      2 Klasik küçük gaz bulutu: tek, küçük, şeffaf gri (sarı değil).
      Aparat: susturucu ışık x0.08 / kıvılcım x0.05; alev gizleyici x0.35 / x0.4; namlu freni ışık x1.1.

    Parametreler:
        0: OBJECT - atan, 1: STRING - silah, 2: BOOL - kendi atışımız mı

    Dönüş: yok
*/

params ["_unit", "_weapon", "_isSelf"];

if (!_isSelf && {(_unit distance (positionCameraToWorld [0, 0, 0])) > TAC_smk_range}) exitWith {};

private _type = [_unit, _weapon] call TAC_fnc_smkMuzzle;
private _flashF = [1, 1.1, 0.35, 0.08] select _type;
private _sparkF = [1, 1, 0.4, 0.05] select _type;
private _day = sunOrMoon;

private _dir = _unit weaponDirection _weapon;
private _origin = (_unit modelToWorldVisual (_unit selectionPosition "RightHand")) vectorAdd (_dir vectorMultiply 0.5);

// Klasik kucuk gaz bulutu
if (TAC_flash_style == 2) exitWith {
    private _fp = (_unit isEqualTo ACE_player) && {cameraView isEqualTo "INTERNAL"};
    private _o = (_unit modelToWorldVisual (_unit selectionPosition "RightHand")) vectorAdd (_dir vectorMultiply (if (_fp) then {0.9} else {0.5}));
    private _s = if (_fp) then {0.5} else {1};

    drop [
        "\A3\data_f\cl_basic", "", "Billboard", 1, 0.35, _o, _dir vectorMultiply 1.5,
        random 2, 1.25, 1, 0.12,
        [0.08 * _s, 0.3 * _s],
        [[0.88, 0.88, 0.88, 0.07 * _flashF], [0.88, 0.88, 0.88, 0.03 * _flashF], [0.88, 0.88, 0.88, 0]],
        [1], 0.1, 0.05, "", "", objNull
    ];
};

// Gece: kisa yerel isik
private _bright = (1 - _day) * _flashF * TAC_flash_light;

if (_bright > 0.04) then {
    private _l = "#lightpoint" createVehicleLocal _origin;
    _l setLightBrightness (0.5 * _bright);
    _l setLightColor [1, 0.86, 0.62];
    _l setLightAmbient [1, 0.7, 0.4];
    _l setLightAttenuation [0.2, 0, 0, 6, 0, 10];
    _l setLightDayLight false;
    [{deleteVehicle (_this select 0)}, [_l], 0.05] call CBA_fnc_waitAndExecute;
};

// Seri atis payi (3 sn'de soner)
private _now = time;
private _n = ((_unit getVariable ["TAC_fl_n", 0]) * (exp (-((_now - (_unit getVariable ["TAC_fl_t", _now])) max 0) / 3))) + 1;
_unit setVariable ["TAC_fl_n", _n];
_unit setVariable ["TAC_fl_t", _now];

// Kivilcim: gunduz nadir, geceye / uzun seri atisa dogru artar
private _chance = (0.06 + (0.54 * (1 - _day))) * _sparkF * TAC_flash_sparks * (1 + (0.6 * ((_n / 12) min 1)));

if ((random 1) < _chance) then {
    for "_k" from 1 to (2 + floor (random 3)) do {
        private _size = 0.015 + (random 0.015);
        private _vel = [
            ((_dir select 0) * (8 + (random 10))) + ((random 3) - 1.5),
            ((_dir select 1) * (8 + (random 10))) + ((random 3) - 1.5),
            ((_dir select 2) * (8 + (random 10))) + ((random 2.4) - 1.2)
        ];

        drop [
            "\A3\data_f\cl_basic", "", "Billboard", 1, 0.05 + (random 0.07), _origin, _vel,
            0, 1.3, 1, 0.2,
            [_size, _size * 0.4],
            [[1, 0.9, 0.65, 1], [1, 0.62, 0.28, 0.8], [0.8, 0.3, 0.1, 0]],
            [1], 0, 0, "", "", objNull
        ];
    };
};
