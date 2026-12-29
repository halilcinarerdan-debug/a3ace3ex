/*
    Fonksiyon: TAC2_fnc_readyCanUse
    Çalışma yeri: İstemci

    Birim şu an hazır pozisyon alabilir mi? Hepsi aynı anda sağlanmalı:
      - hayatta, baygın / yaralı yatan değil
      - AYAKTA: araç, koltuk ve taret içinde DEĞİL (objectParent boş) - sürücü / yolcu / nişancı / FFV hiçbirinde
      - elindeki silah birincil silah ya da tabanca (roketatar, el bombası, dürbün, boş el hariç)
      - vanilla "silah indirik" durumunda değil (weaponLowered) - ikisi çakışmasın
      - yüzme, tırmanma, merdiven, siper atlama animasyonunda değil

    Parametreler:
        0: OBJECT - birim

    Dönüş: BOOL
*/

params [["_unit", objNull, [objNull]]];

if (isNull _unit || {!alive _unit}) exitWith {false};
if (!isNull objectParent _unit) exitWith {false};
if ((lifeState _unit) in ["INCAPACITATED", "DEAD", "UNCONSCIOUS"]) exitWith {false};

private _weapon = currentWeapon _unit;
if (_weapon isEqualTo "") exitWith {false};
if !(_weapon in [primaryWeapon _unit, handgunWeapon _unit]) exitWith {false};
if (weaponLowered _unit) exitWith {false};

private _anim = toLowerANSI (animationState _unit);
if ((_anim find "swim") >= 0 || {(_anim find "ladder") >= 0} || {(_anim find "climb") >= 0} || {(_anim find "vault") >= 0} || {(_anim find "dive") >= 0}) exitWith {false};

true
