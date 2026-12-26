/*
    Fonksiyon: TAC_fnc_smkFlash
    Çalışma yeri: İstemci (smkOnFired çağırır)

    Namlu kıvılcımı. Oyunun kendi parlaması / duman bulutu / ışığı DEĞİŞTİRİLMEZ; yalnızca ek olarak küçük, çok hızlı kıvılcımlar çizilir.
      - Parça: 2 - 4 adet, çok hızlı (0.05 - 0.12 sn), küçük (1.5 - 3 cm), turuncu-beyaz.
      - İhtimal = (0.06 + 0.54 x (1 - sunOrMoon)) x aparat x TAC_flash_sparks x (1 + 0.6 x seri atış payı):
        gündüz nadir, akşama / geceye doğru artar, uzun seri atışta biraz daha sık.
      - Aparat: susturucu x0.05, alev gizleyici x0.4.

    Parametreler:
        0: OBJECT - atan, 1: STRING - silah, 2: BOOL - kendi atışımız mı

    Dönüş: yok
*/

params ["_unit", "_weapon", "_isSelf"];

if (!_isSelf && {(_unit distance (positionCameraToWorld [0, 0, 0])) > TAC_smk_range}) exitWith {};

private _type = [_unit, _weapon] call TAC_fnc_smkMuzzle;
private _sparkF = [1, 1, 0.4, 0.05] select _type;
private _day = sunOrMoon;

private _dir = _unit weaponDirection _weapon;
private _origin = (_unit modelToWorldVisual (_unit selectionPosition "RightHand")) vectorAdd (_dir vectorMultiply 0.5);

// Seri atis payi (3 sn'de soner)
private _now = time;
private _n = ((_unit getVariable ["TAC_fl_n", 0]) * (exp (-((_now - (_unit getVariable ["TAC_fl_t", _now])) max 0) / 3))) + 1;
_unit setVariable ["TAC_fl_n", _n];
_unit setVariable ["TAC_fl_t", _now];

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
