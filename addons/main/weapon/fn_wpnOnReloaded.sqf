/*
    Fonksiyon: TAC_fnc_wpnOnReloaded
    Çalışma yeri: İstemci (oyuncunun "Reloaded" olayı)

    Her yeni şarjörde kapasite / mermi sayısı kaydedilir (gevşek şarjör bonusu). Makineli tüfeğe yeni şarjör / kayış takıldığında besleme kapağı adımı açılır: kayış yerleştirilip
    kapak kapatılana kadar ("Kayışı yerleştir ve kapağı kapat" eylemi) silah hazır sayılmaz; hazırlanmadan
    ilk atışta besleme arızası çıkar. Yalnızca kayışlı MG (TAC_fnc_wpnIsBeltFed) ve "Besleme kapağı adımı" ayarı açıkken.

    Parametreler: Reloaded olayı: [unit, weapon, ...]
    Dönüş: yok
*/

params ["_unit", "_weapon", "", ["_newMagazine", []]];

// Yuklenen sarjorun kapasitesi ve mermi sayisi (gevsek sarjor bonusu icin, TAC_fnc_wpnUnderload): durum indeksi 11
if (TAC_wpn_enabled && {_newMagazine isEqualType []} && {count _newMagazine >= 2}) then {
    private _cap = getNumber (configFile >> "CfgMagazines" >> (_newMagazine select 0) >> "count");

    if (_cap > 0) then {([_unit, _weapon] call TAC_fnc_wpnGetState) set [11, [_cap, _newMagazine select 1]]};
};

if (!TAC_wpn_enabled || {!TAC_mg_feedStep}) exitWith {};

if !([_weapon] call TAC_fnc_wpnIsBeltFed) exitWith {};

([_unit, _weapon] call TAC_fnc_wpnGetState) set [7, false];
([_unit, _weapon] call TAC_fnc_wpnGetState) set [8, 0];
[_unit, _weapon] call TAC_fnc_wpnPublish;

// Yeni kayis: parcalar katlanmis gorunur (R tusu)
[_unit] call TAC_fnc_wpnFeedHint;
