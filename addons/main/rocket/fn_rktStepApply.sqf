/*
    Fonksiyon: TAC_fnc_rktStepApply
    Çalışma yeri: İstemci (durumun sahibi; kendi adımı bitince VEYA arkadaşının yardım adımı gelince)

    Bir hazırlık adımının sonucunu uygular: adım sıradaki doğruysa ilerleme +1 ve son adımda hazırlık tamamlanır
    (TAC_fnc_rktPrepDone); değilse HATALI SIRA: ilerleme sıfırlanır (kısa mesaj). Sonuç herkese yayınlanır.
    Fırlatıcı / mühimmat değişmişse hiçbir şey yapmaz.

    Parametreler:
        0: OBJECT - fırlatıcının sahibi (yerel birim)
        1: NUMBER - adımın prosedürdeki sıra numarası

    Dönüş: yok
*/

params [["_unit", objNull, [objNull]], ["_index", 0, [0]]];

// Durum sahibinin makinesinde calis: yerel birim ya da Zeus ile KONTROL ETTIGIMIZ birim (sunucuda yerel AI olsa bile durum burada tutulur)
if !(local _unit || {_unit isEqualTo ACE_player}) exitWith {};

private _weapon = secondaryWeapon _unit;
// Fırlatıcı sahibinin ELİNDE seçili ve yüklü olmalı (yardım olayı geldiğinde de)
if (_weapon isEqualTo "" || {(_unit ammo _weapon) < 1} || {!((currentWeapon _unit) isEqualTo _weapon)}) exitWith {};

private _mags = secondaryWeaponMagazine _unit;
private _magazine = if (_mags isEqualTo []) then {currentMagazine _unit} else {_mags select 0};
private _count = count ([_weapon, _magazine] call TAC_fnc_rktPrepSteps);

private _state = [_unit, _weapon] call TAC_fnc_rktGetState;
private _progress = _state param [10, 0];

if (_state select 5) exitWith {};

// Gecmis bir adim (arkadas ayni adimi az once bitirdi / cift tiklama): yok say, prosedur sifirlanmasin
if (_index < _progress) exitWith {};

if (_index != _progress) exitWith {
    _state set [10, 0];
    [_unit, _weapon] call TAC_fnc_rktPublish;

    if (_unit isEqualTo ACE_player) then {
        ["Hatalı sıra: prosedür baştan başlamalı."] call ace_common_fnc_displayTextStructured;
    };

    [_unit] call TAC_fnc_rktHint;
};

if ((_progress + 1) >= _count) then {
    [_unit, _weapon] call TAC_fnc_rktPrepDone;
} else {
    _state set [10, _progress + 1];
};

[_unit, _weapon] call TAC_fnc_rktPublish;

// Parca gorseli (yalnizca oyuncunun kendisi; destekli firlaticida): yapilan / sifirlanan adimi gosterir
[_unit] call TAC_fnc_rktHint;
