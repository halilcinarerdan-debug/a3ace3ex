/*
    Fonksiyon: TAC_fnc_optRefresh
    Çalışma yeri: İstemci (CBA "cameraView", "visionMode", "weapon", "turret", "vehicle" ve "unit" oyuncu olayları çağırır)

    Optikten bakış başladı mı / bitti mi? Başladıysa izleme döngüsünü başlatır, bittiyse durdurur.
    Döngü yalnızca optikten bakarken vardır; bakmıyorken sıfır maliyet.

    Parametreler: yok
    Dönüş: yok
*/

if ([ACE_player] call TAC_fnc_optActive) then {
    call TAC_fnc_optStart;

    // Gorus / optik gecisinde oyun ya da baska mod post-process efektlerini silebilir ya da sifirlayabilir:
    // hemen ve 0.15 / 0.5 sn sonra bir kez daha uygula (tutamak olduyse optApply yeniden yaratir). Dongu yok.
    private _again = {
        if !([ACE_player] call TAC_fnc_optActive) exitWith {};

        [[], -1] call TAC_fnc_optTick;
    };

    call _again;
    [_again, [], 0.15] call CBA_fnc_waitAndExecute;
    [_again, [], 0.5] call CBA_fnc_waitAndExecute;
} else {
    call TAC_fnc_optStop;
};
