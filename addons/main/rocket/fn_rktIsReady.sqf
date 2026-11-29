/*
    Fonksiyon: TAC_fnc_rktIsReady
    Çalışma yeri: İstemci

    Fırlatıcı GERÇEKTEN atışa hazır mı? Durumdaki hazır işareti (indeks 5) tek başına yetmez: sınıfa bağlı olduğundan
    fırlatıcı Take / Put olmadan değişmişse (Zeus, arsenal, setUnitLoadout) ya da başka bir başlık yüklenmişse bayat kalabilir.
    Hazırlık anında kaydedilen imza [fırlatıcı, yüklü mühimmat] (indeks 11) şimdikiyle eşleşmiyorsa hazırlık geçersizdir:
    işaret ve prosedür ilerlemesi sıfırlanır. Tüp boşken (mühimmat yok) imza bakılmaz.
    Bu işlev atış ÖNCESİ engelde kullanılır; atıştan sonraki güvenlik ağı ham işarete bakar (silah sınıfı atışta
    "_used" sınıfına dönmüş olabilir).

    Parametreler:
        0: OBJECT - birim
        1: STRING - fırlatıcı classname (birimin ikincil silahı)

    Dönüş: BOOL
*/

params [["_unit", objNull, [objNull]], ["_weapon", "", [""]]];

private _state = [_unit, _weapon] call TAC_fnc_rktGetState;

if !(_state select 5) exitWith {false};

private _mag = toLower ((secondaryWeaponMagazine _unit) param [0, ""]);

if (_mag isEqualTo "") exitWith {true};
if ((_state param [11, []]) isEqualTo [toLower _weapon, _mag]) exitWith {true};

// Imza uymuyor: bu firlatici / baslik icin hazirlik yapilmamis
_state set [5, false];
_state set [10, 0];
[_unit, _weapon] call TAC_fnc_rktPublish;

if (TAC_rkt_debug) then {systemChat format ["[TAC roket] hazirlik imzasi uymadi (%1 / %2): hazirlik gecersiz", _weapon, _mag]};

false
