/*
    Fonksiyon: TAC_fnc_wpnOnPut
    Çalışma yeri: İstemci (oyuncunun "Put" olayı)

    Oyuncu bir silahı yere / kutuya / araca / cesede koyunca silahın TÜM durumu saklanır (TAC_fnc_stashPush):
      - bakım durumu: kir / yağ / aşınma / arıza geçmişi / besleme (MG) hazırlığı ve ilerlemesi
      - ACE namlu sıcaklığı (ve bırakma anı)
    Silahı alan (aynı oyuncu ya da başkası) hepsini devralır; sıcaklık geçen süreye göre ACE'nin soğuma
    hesabıyla soğutulur. Oyuncu o sınıftan başka silah taşımıyorsa kendi kayıtları silinir (at-yenisini-al hilesi yok).
    Hiç takip edilmemiş (ateş edilmemiş / incelenmemiş) silahta yalnızca sıcaklık varsa o saklanır.

    Parametreler: Put olayı: [unit, container, item]
    Dönüş: yok
*/

params ["_unit", "_container", "_item"];

if (!(TAC_wpn_enabled || {TAC_hit_enabled && {TAC_hit_unusable}}) || {([_item] call TAC_fnc_wpnCategory) isEqualTo []}) exitWith {};

private _key = toLower _item;
private _all = _unit getVariable "TAC_wpn_state";
private _state = if (isNil "_all") then {nil} else {_all get _key};
private _temp = _unit getVariable [format ["ace_overheating_%1_temp", _item], -1000];

if (isNil "_state" && {_temp < -999}) exitWith {};

private _payload = [
    if (isNil "_state") then {[]} else {_state},
    [],   // (eski optik durumu yuvasi: yuk bicimi degismesin diye bos tutulur)
    [_temp, if (isNil "CBA_missionTime") then {0} else {CBA_missionTime}]
];

[_container, "w:" + _key, _payload, getPosATL _unit] call TAC_fnc_stashPush;

if (TAC_wpn_debug) then {
    systemChat format ["[TAC silah] BIRAKILDI %1 | kaydedilen: bakim %2 | namlu sicakligi %3", _item, !isNil "_state", round _temp];
};

// Ayni siniftan baska silah tasimiyorsa kendi kayitlarini sil.
if (({(toLower _x) isEqualTo _key} count (weapons _unit)) == 0) then {
    if (!isNil "_all") then {_all deleteAt _key};
};
