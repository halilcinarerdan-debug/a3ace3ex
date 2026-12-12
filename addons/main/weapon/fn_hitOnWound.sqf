/*
    Fonksiyon: TAC_fnc_hitOnWound
    Çalışma yeri: İstemci (isabet alan oyuncu; ACE "ace_medical_woundReceived" ya da vanilla HandleDamage)

    Oyuncuya mermi isabet edince:
      1) Vignette + bulanıklık (TAC_hit_tunnel, TAC_hit_vignette): ekran kenarları kararır, bulanıklık artar (crack altyapısı). Ekranın tamamen
         kararması yalnızca ölümde / yere düşmede olur (death modülü, TAC_fnc_dthStart).
      2) Silah isabeti (TAC_hit_enabled): isabet KOL / EL ise ve elde birincil silah ya da tabanca varsa
         TAC_hit_weaponChance ihtimalle silah hasar görür ve elden düşer (TAC_fnc_hitDisable).
    Yalnızca mermi (simülasyon shotBullet) sayılır; patlama / düşme vb. etkilemez. Aynı isabetin birden çok
    yara kaydı için 0.25 sn kilit vardır.

    Parametreler: [unit, hasarlar ([[hasar, bölge, ...]] ya da bölge adı), atıcı, mühimmat]
    Dönüş: yok
*/

params ["_unit", ["_damages", []], ["_shooter", objNull], ["_ammo", ""]];

if (!hasInterface || {!(_unit isEqualTo ACE_player)} || {!alive _unit}) exitWith {};

if (TAC_wpn_debug) then {
    systemChat format ["[TAC isabet] yara olayi geldi | muhimmat %1 | hasarlar %2", _ammo, _damages];
};

if !(_ammo isEqualType "") exitWith {};
if !((toLower (getText (configFile >> "CfgAmmo" >> _ammo >> "simulation"))) isEqualTo "shotbullet") exitWith {
    if (TAC_wpn_debug) then {systemChat "[TAC isabet] yara atlandi: mermi turu kursun degil"};
};

if (time < (_unit getVariable ["TAC_hit_lock", 0])) exitWith {};
_unit setVariable ["TAC_hit_lock", time + 0.25];

// Hasar toplami ve kol isabeti
private _total = 0;
private _arm = false;

// Hangi bolgeler silahi vurur (CBA "Silah isabeti: hangi bolge"): 0 kol / el, 1 kol + govde, 2 hepsi
private _zones = [
    ["leftarm", "rightarm", "hands", "hand_l", "hand_r"],
    ["leftarm", "rightarm", "hands", "hand_l", "hand_r", "body", "torso"],
    ["leftarm", "rightarm", "hands", "hand_l", "hand_r", "body", "torso", "head", "leftleg", "rightleg"],
    ["hands", "hand_l", "hand_r"]
] select (TAC_hit_zone max 0 min 3);

// ACE tibbinda el ayri bolge degil: "yalnizca el" kol sayilir
if (TAC_hit_zone == 3 && {!isNil "ace_medical_fnc_addDamageToUnit"}) then {_zones = _zones + ["leftarm", "rightarm"]};

if (_damages isEqualType "") then {
    _arm = (toLower _damages) in _zones;
} else {
    {
        if (_x isEqualType [] && {count _x > 1}) then {
            private _part = _x select 1;
            if (_part isEqualType "" && {(toLower _part) in _zones}) then {_arm = true};
            if ((_x select 0) isEqualType 0) then {_total = _total + (_x select 0)};
        };
    } forEach _damages;
};

// 1) Tunel gorusu (yaralanma ekrani)
if (TAC_hit_tunnel) then {
    // crack altyapisi: vignette + bulaniklik (HUD gizlenmez, crack bekleme suresi etkilenmez)
    // Toplam sure ayarin 1.7 kati (ilk %40 tam siddet, kalani sonumlenme); crack ile cakisirsa daha guclu / uzun olan korunur
    [TAC_hit_tunnelTime * 1.7, 1, false, TAC_hit_tunnelBlur, 1, false, TAC_hit_vignette / 100] call TAC_fnc_crackStart;
};

// 2) Silah isabeti: yalnizca GERCEK mermi (ACE frag / spall parcaciklari silahi dusurmez; vignette / tunel yine gelir)
if !([_ammo] call TAC_fnc_hitIsBullet) exitWith {};

if (!TAC_hit_enabled || {TAC_hit_detect == 1} || {!_arm} || {!TAC_hit_unusable && {!TAC_hit_drop}}) exitWith {};
if (time < (_unit getVariable ["TAC_hit_next", 0])) exitWith {};

private _weapon = currentWeapon _unit;

if (_weapon isEqualTo "" || {!(_weapon in [primaryWeapon _unit, handgunWeapon _unit])}) exitWith {};
if (([_weapon] call TAC_fnc_wpnCategory) isEqualTo []) exitWith {};
if ((random 100) >= TAC_hit_weaponChance) exitWith {};

_unit setVariable ["TAC_hit_next", time + 3];
[_unit, _weapon] call TAC_fnc_hitDisable;
