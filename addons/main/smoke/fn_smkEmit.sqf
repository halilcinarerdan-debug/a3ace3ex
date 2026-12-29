/*
    Fonksiyon: TAC_fnc_smkEmit
    Çalışma yeri: İstemci

    Namlu ucunda yerel duman parçacığı çizer (drop): konum = elin yakını + silah yönünde 0.55 m. Yoğunluğa göre parça sayısı (2 - 5),
    boyut, ömür ve saydamlık büyür; kirli silahta renk koyulaşır; sıcak / yoğun dumanda biraz daha yukarı yükselir. Rüzgâr sürükler.
    Parçacıklar yalnızca bu makinede görünür (ağ yok), ömürleri yoğunluğa göre 1.7 - 4.9 sn, TAC_smk_life ile çarpılır.

    Parametreler:
        0: OBJECT - atan, 1: STRING - silah, 2: NUMBER - yoğunluk, 3: NUMBER - kir 0..1

    Dönüş: yok
*/

params ["_unit", "_weapon", "_intensity", "_dirt"];

private _dir = _unit weaponDirection _weapon;
// Birinci sahis: duman kameranin onunde gorusu kapatmasin (daha ileride dogar, daha kucuk ve saydam)
private _fp = (_unit isEqualTo ACE_player) && {cameraView isEqualTo "INTERNAL"};
private _origin = (_unit modelToWorldVisual (_unit selectionPosition "RightHand")) vectorAdd (_dir vectorMultiply (if (_fp) then {1.1} else {0.55}));

private _i = _intensity min 1.6;
// Opaklik arttikca parca sayisi da artar (ust uste binen parcalar gercek yogunlugu verir; tek parcanin alfasi 1'de doyar)
private _count = (2 + (floor (_intensity min 3)) + (floor (((TAC_smk_opacity - 1) max 0) * 1.5))) min 12;
private _life = (0.9 + (1.0 * _i)) * 1.9 * TAC_smk_life;
private _size = (0.12 + (0.28 * _i)) * (if (_fp) then {0.55} else {1});
// Alfa 1'in uzerine cikabilir; ust sinir 4
private _alpha = (((0.9 + (0.6 * (_intensity min 1.5))) * TAC_smk_opacity) min 4) * (if (_fp) then {0.6} else {1});
private _grey = 0.82 - (0.45 * _dirt);
private _color = [_grey, _grey * 0.98, _grey * 0.95];
private _wind = wind;

for "_k" from 1 to _count do {
    private _pos = _origin vectorAdd [(random 0.04) - 0.02, (random 0.04) - 0.02, (random 0.04) - 0.02];
    private _vel = [
        ((_dir select 0) * (0.5 + (random 0.7))) + ((_wind select 0) * 0.15),
        ((_dir select 1) * (0.5 + (random 0.7))) + ((_wind select 1) * 0.15),
        ((_dir select 2) * 0.4) + 0.18 + (0.12 * _i)
    ];

    drop [
        "\A3\data_f\cl_basic", "", "Billboard", 1, _life, _pos, _vel,
        random 2, 1.25, 1, 0.12,
        [_size * 0.4, _size * 2.4, _size * 3.2],
        [_color + [_alpha * 0.25], _color + [_alpha], _color + [0]],
        [1, 0.8], 0.15, 0.12, "", "", objNull
    ];
};
