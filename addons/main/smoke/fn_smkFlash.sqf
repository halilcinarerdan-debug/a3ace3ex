/*
    Fonksiyon: TAC_fnc_smkFlash
    Çalışma yeri: İstemci (smkOnFired çağırır)

    Gerçekçi namlu parlaması: yapay doku yok. Gece kısa (0.05 sn) sıcak-beyaz yerel ışık, gündüz / akşam seyrek küçük kıvılcımlar.
      - Işık: şiddet = (1 - sunOrMoon) x aparat çarpanı x TAC_flash_light. Gündüz yok.
      - Kıvılcım ihtimali = (0.12 + 0.38 x sqrt(sunOrMoon)) x aparat x TAC_flash_sparks (gece nadir, gündüz / akşam daha sık);
        parça: 1-3 adet, küçük (2-3 cm), 0.10 - 0.22 sn, turuncu-beyaz (abartılı sarı değil).
      - Aparat: susturucu ışık x0.08 / kıvılcım x0.05; alev gizleyici x0.35 / x0.4; namlu freni ışık x1.1.
    Not: silah modelinin kendi parlama dokusu config'te, betikle gizlenemez.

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

// Gunduz / aksam: nadir kucuk kivilcimlar
private _chance = (0.12 + (0.38 * (sqrt _day))) * _sparkF * TAC_flash_sparks;

if ((random 1) < _chance) then {
    for "_k" from 1 to (1 + floor (random 3)) do {
        private _size = 0.02 + (random 0.012);
        private _vel = [
            ((_dir select 0) * (5 + (random 7))) + ((random 2) - 1),
            ((_dir select 1) * (5 + (random 7))) + ((random 2) - 1),
            ((_dir select 2) * (5 + (random 7))) + ((random 1.6) - 0.8)
        ];

        drop [
            "\A3\data_f\cl_basic", "", "Billboard", 1, 0.10 + (random 0.12), _origin, _vel,
            0, 1.3, 1, 0.2,
            [_size, _size * 0.5],
            [[1, 0.88, 0.62, 1], [1, 0.62, 0.28, 0.8], [0.8, 0.3, 0.1, 0]],
            [1], 0, 0, "", "", objNull
        ];
    };
};
