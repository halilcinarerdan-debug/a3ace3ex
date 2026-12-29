/*
    Fonksiyon: TAC2_fnc_readyOnClick
    Çalışma yeri: İstemci

    Poz sırasında sol tık (gizli "DefaultAction" eylemi): normale döner. Eylem ateş tuşunu tükettiği için o tıkla atış çıkmaz.
    Otomatik pozdan çıkıldıysa yüzey hâlâ yakındır: "bastırma" işareti konur, yüzey bir kez uzaklaşana kadar otomatik poz yeniden girmez.

    Parametreler:
        0: OBJECT - birim

    Dönüş: yok
*/

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith {};

private _auto = _unit getVariable ["TAC2_ready_auto", false];

[_unit, 0] call TAC2_fnc_readySet;

if (_auto) then {_unit setVariable ["TAC2_ready_suppress", true]};
