/*
    Fonksiyon: TAC_fnc_rktOnLoadout
    Çalışma yeri: İstemci (CBA "loadout" oyuncu olayı: [birim, yeni teçhizat, eski teçhizat])

    Fırlatıcı Take / Put OLMADAN değiştiyse (Zeus addWeapon / removeWeapon, arsenal, setUnitLoadout) birimdeki sınıfa bağlı durum
    bayat kalır ve yeni fırlatıcı "hazır" gibi ateşlenirdi:
      - fırlatıcı tamamen gitti: tüm roket durumları silinir
      - fırlatıcı sınıfı değişti: yeni sınıfın kalıntı durumu silinir (az önce Take ile devralındıysa dokunulmaz)
    Take / Put olayları bu olaydan önce ya da sonra gelebileceğinden silme 0.7 sn ertelenir ve o zaman yeniden kontrol edilir
    (yerdeki fırlatıcının kaydı Put'ta yazılır; erken silinirse hazırlık kalıcılığı kaybolurdu). Döngü yok.

    Parametreler: CBA "loadout": [birim, yeni teçhizat, eski teçhizat]
    Dönüş: yok
*/

params [["_unit", objNull, [objNull]], ["_newLoadout", [], [[]]], ["_oldLoadout", [], [[]]]];

if (isNull _unit || {!(_unit isEqualTo ACE_player)} || {!TAC_rkt_enabled}) exitWith {};

private _new = toLower (((_newLoadout param [1, []]) param [0, ""]));
private _old = toLower (((_oldLoadout param [1, []]) param [0, ""]));

if (_new isEqualTo _old) exitWith {};
if (isNil {_unit getVariable "TAC_rkt_state"}) exitWith {};

[{
    params ["_unit", "_new"];

    if (isNull _unit || {!(_unit isEqualTo ACE_player)}) exitWith {};

    private _all = _unit getVariable "TAC_rkt_state";
    if (isNil "_all") exitWith {};

    private _now = toLower (secondaryWeapon _unit);

    // Firlatici yok: butun durumlar bayat
    if (_now isEqualTo "") exitWith {
        _unit setVariable ["TAC_rkt_state", createHashMap];

        if (TAC_rkt_debug) then {systemChat "[TAC roket] firlatici yok: roket durumlari temizlendi"};
    };

    // Yeni sinifin kalinti durumu: Take az once devraldiysa dokunma
    private _stamp = _unit getVariable ["TAC_rkt_takeStamp", ["", -100]];

    if ((_stamp select 0) isEqualTo _now && {(time - (_stamp select 1)) < 5}) exitWith {};

    if !(isNil {_all get _now}) then {
        _all deleteAt _now;

        if (TAC_rkt_debug) then {systemChat format ["[TAC roket] firlatici Take disinda degisti (%1): kalinti durum silindi", _now]};
    };
}, [_unit, _new], 0.7] call CBA_fnc_waitAndExecute;
