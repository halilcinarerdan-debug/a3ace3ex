/*
    Fonksiyon: TAC_fnc_wpnUnderload
    Çalışma yeri: İstemci

    Şarjör "gevşek" yüklenmiş mi? Kutu şarjörü tam kapasitesine (30 yerine 28 - 29) doldurmamak yayın şarjör ağzına bindirdiği yükü azaltır
    ve besleme arızasını azaltır (gerçek uygulama). Yükleme anında kaydedilen [kapasite, mermi sayısı] (durum indeksi 11) kullanılır.
        eksik = kapasite - yüklenen;   birim = max(1, yuvarla(kapasite / 30))  (bantlı çift şarjör 60 = 2 mermi / birim, 100'lük = 3)
        seviye = eksik / birim;        seviye 0..2 aralığında bonus: seviye <= 1 -> seviye x B,  1 - 2 -> (1 + (seviye - 1) x 0.6) x B
        B = "Gevşek şarjör: arıza azalması" (%, varsayılan 12) -> 1 mermi eksik ~%12, 2 mermi eksik ~%19 daha az arıza ihtimali
    Daha fazla eksik (yarım şarjör) bonus vermez. Kayışlı MG ve kapasitesi 10 - 100 dışındaki şarjörlerde bonus yok.
    Taşınan şarjörün kapasitesi config'ten okunur (RHS / CUP / vanilla / bantlı şarjör sınıfları fark etmez).

    Parametreler:
        0: ARRAY  - silah durumu (TAC_fnc_wpnGetState)
        1: STRING - silah classname

    Dönüş: ARRAY - [bonus oranı 0..1 (arıza ihtimali bu kadar azalır), kapasite, yüklenen]; bonus yoksa [0, 0, 0]
*/

params [["_state", [], [[]]], ["_weapon", "", [""]]];

if (!TAC_wpn_underload || {TAC_wpn_underloadBonus <= 0}) exitWith {[0, 0, 0]};

private _load = _state param [11, []];
if (count _load < 2) exitWith {[0, 0, 0]};

_load params ["_cap", "_count"];

if (_cap < 10 || {_cap > 100} || {_count <= 0}) exitWith {[0, 0, 0]};
if ([_weapon] call TAC_fnc_wpnIsBeltFed) exitWith {[0, 0, 0]};

private _missing = _cap - _count;
if (_missing <= 0) exitWith {[0, _cap, _count]};

private _level = _missing / (1 max (round (_cap / 30)));
if (_level > 2.01) exitWith {[0, _cap, _count]};

private _bonus = (TAC_wpn_underloadBonus / 100) * ([_level, 1 + ((_level - 1) * 0.6)] select (_level > 1));

[_bonus min 0.6, _cap, _count]
