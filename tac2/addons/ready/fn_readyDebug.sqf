/*
    Fonksiyon: TAC2_fnc_readyDebug
    Çalışma yeri: İstemci

    Teşhis: tek bakışta durum. Oyunda debug konsoluna  call TAC2_fnc_readyDebug  yaz.
    Doğrulama listesindeki (tac2\TASARIM.md) maddeleri denerken kullan: jest durumu, hareket durumu, silah menzili, kullanılabilirlik.

    Parametreler: yok
    Dönüş: STRING - rapor (aynı zamanda RPT'ye ve ekrana yazılır)
*/

private _unit = call CBA_fnc_currentUnit;
private _id = _unit getVariable ["TAC2_ready_actionId", -1];

private _txt = format [
    "TAC2 hazir pozisyon\nmod %1 (otomatik %2) | kullanilabilir %3\nsilah %4 | menzil %5 m\njest %6 | hareket %7\ngizli eylem %8 (listede %9) | izleme dongusu %10",
    _unit getVariable ["TAC2_ready_mode", 0],
    _unit getVariable ["TAC2_ready_auto", false],
    [_unit] call TAC2_fnc_readyCanUse,
    currentWeapon _unit,
    ([_unit] call TAC2_fnc_readyReach) toFixed 2,
    gestureState _unit,
    animationState _unit,
    _id,
    _id in (actionIDs _unit),
    missionNamespace getVariable ["TAC2_ready_pfh", -1]
];

diag_log _txt;
hint _txt;

_txt
