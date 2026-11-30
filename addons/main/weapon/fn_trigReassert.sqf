/*
    Fonksiyon: TAC_fnc_trigReassert
    Çalışma yeri: İstemci

    Tetik engelini (hasarlı silah, roketatar hazırlığı / ateşlenmeme) ve güvenlik ağını TAZE yeniden kurar:
      - roket dinleyicileri (Fired / Reloaded / Take / Put) kaldırılıp yeniden eklenir (TAC_fnc_rktAttach, zorla)
      - ACE "DefaultAction" gizli eylemi baştan kurulur ve silah / roket dinleyicileri yeniden eklenir (TAC_fnc_actionRegister)
    Neden: vanilla revive (kalkınca) ve respawn gibi sistemler birimin eylemlerini sıfırlayabilir; tetik engeli yok olur, güvenlik ağı
    atışı iptal eder ama mermi hiç düşmez ve roket "direkt" çıkmış görünür. Çağrı yerleri: respawn / birim değişimi (1 ve 4 sn sonra),
    revive'den kalkış (0.4 ve 2.5 sn sonra), fırlatıcı ele alınırken. Döngü yok.

    Parametreler:
        0: OBJECT - birim

    Dönüş: yok
*/

params [["_unit", objNull, [objNull]]];

if (!hasInterface || {isNull _unit} || {!(_unit isEqualTo ACE_player)} || {!alive _unit}) exitWith {};

[_unit, objNull, true] call TAC_fnc_rktAttach;
[_unit] call TAC_fnc_actionRegister;
