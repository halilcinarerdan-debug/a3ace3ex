/*
    Fonksiyon: TAC_fnc_smkOnFired
    Çalışma yeri: İstemci (kendi "Fired" ve yakındaki "FiredNear" olayları)

    Bir atışta namlu dumanını hesaplar ve çizer. Birim başına (yerel değişkenlerle) iki sayaç tutulur:
      TAC_smk_n: seri atış sayacı (2.5 sn'de yarıya yakın söner, her atış +1)
      TAC_smk_h: yavaş birikimli "ısı vekili" (25 sn zaman sabiti; yalnızca başkalarının silahında ısı yerine kullanılır)
    Yoğunluk TAC_fnc_smkIntensity'de, çizim TAC_fnc_smkEmit'te. Atış başına maliyet: birkaç aritmetik; duman çok zayıfsa çizilmez.
    Yalnızca yaya birimin kurşun atışı (el bombası / roket / araç silahı değil).

    Parametreler:
        0: OBJECT - atan
        1: STRING - silah
        2: STRING - mühimmat
        3: BOOL   - kendi atışımız mı

    Dönüş: yok
*/

params ["_unit", "_weapon", "_ammo", "_isSelf"];

// Namlu parlamasi (gece isik / gunduz kivilcim): duman ayarindan bagimsiz
if (TAC_flash_style > 0 && {_ammo isKindOf "BulletBase"} && {isNull objectParent _unit}) then {
    [_unit, _weapon, _isSelf] call TAC_fnc_smkFlash;
};

if (!TAC_smk_enabled || {TAC_smk_scale <= 0}) exitWith {};
if (!(_ammo isKindOf "BulletBase") || {!isNull objectParent _unit}) exitWith {};
if (!_isSelf && {!TAC_smk_others || {(_unit distance (positionCameraToWorld [0, 0, 0])) > TAC_smk_range}}) exitWith {};

private _now = time;
private _dt = (_now - (_unit getVariable ["TAC_smk_t", _now])) max 0;
private _n = ((_unit getVariable ["TAC_smk_n", 0]) * (exp (-_dt / 2.5))) + 1;
private _h = ((_unit getVariable ["TAC_smk_h", 0]) * (exp (-_dt / 25))) + 1;

_unit setVariable ["TAC_smk_n", _n];
_unit setVariable ["TAC_smk_h", _h];
_unit setVariable ["TAC_smk_t", _now];

// Cizim hizi siniri (seri atista fazla parcacik olmasin)
if (_now < (_unit getVariable ["TAC_smk_next", 0])) exitWith {};

([_unit, _weapon, _ammo, _isSelf, _n, _h] call TAC_fnc_smkIntensity) params ["_intensity", "_dirt"];

if (_intensity < 0.12) exitWith {};

_unit setVariable ["TAC_smk_next", _now + 0.06];
[_unit, _weapon, _intensity, _dirt] call TAC_fnc_smkEmit;
