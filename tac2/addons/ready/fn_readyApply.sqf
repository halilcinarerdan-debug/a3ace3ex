/*
    Fonksiyon: TAC2_fnc_readyApply
    Çalışma yeri: Tüm istemciler (readySet'ten remoteExecCall)

    Hazır pozisyon jestini oynatır / bırakır. Bir komutun yerel mi küresel mi etki ettiği doğrulanamadığı için
    herkeste çağrılır: yerel olmayan birimde komut sessizce etkisiz kalır, küresel ise tekrar zararsızdır.
      - mod 1 / 2: tüfek ya da tabanca varyantı (TAC2_ReadyLowRifle ... TAC2_ReadyHighPistol), dongulu jest
      - mod 0: cikis; yontem 0 = kisa cikis jesti (TAC2_ReadyExit), yontem 1 = mevcut harekete switchMove (yalnizca yerel birim)
    Arac icinde / olu birimde hicbir sey yapmaz.

    Parametreler:
        0: OBJECT - birim
        1: NUMBER - mod (0, 1, 2)
        2: NUMBER - çıkış yöntemi (0 jest, 1 switchMove)

    Dönüş: yok
*/

params [["_unit", objNull, [objNull]], ["_mode", 0, [0]], ["_exitMode", 0, [0]]];

if (isNull _unit || {!alive _unit} || {!isNull objectParent _unit}) exitWith {};

if (_mode <= 0) exitWith {
    if (_exitMode == 1) then {
        if (local _unit) then {_unit switchMove (animationState _unit)};
    } else {
        _unit playActionNow "TAC2_ReadyExit";
    };
};

private _pistol = (currentWeapon _unit) isEqualTo (handgunWeapon _unit);
private _action = format ["TAC2_Ready%1%2", ["", "Low", "High"] select (_mode min 2), ["Rifle", "Pistol"] select _pistol];

_unit playActionNow _action;
