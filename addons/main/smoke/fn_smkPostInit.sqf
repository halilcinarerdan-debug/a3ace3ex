/*
    Fonksiyon: TAC_fnc_smkPostInit
    Çalışma yeri: İstemci (XEH_postInit.sqf çağırır)

    CBA "unit" oyuncu olayı: birim değişince (respawn dahil) atış dinleyicilerini yeniden bağlar. Döngü yok.

    Parametreler: yok
    Dönüş: yok
*/

["unit", {
    params ["_newUnit", "_oldUnit"];
    [_newUnit, _oldUnit] call TAC_fnc_smkAttach;
}, true] call CBA_fnc_addPlayerEventHandler;

diag_log "[TAC][SMK] hazir";
