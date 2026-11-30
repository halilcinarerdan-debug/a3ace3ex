/*
    Fonksiyon: TAC_fnc_dthOnAnim
    Çalışma yeri: İstemci (oyuncu biriminin "AnimStateChanged" olayı)

    Vanilla revive (ve ACE tıbbı) yaralıyı "bilinçsiz" animasyonuna sokar: animasyon adında "unconscious" geçer ve
    lifeState "INCAPACITATED" olur. Bunu yakalar:
      - bilinçsiz animasyonuna girdi ve lifeState INCAPACITATED -> ölüm / yaralı ekranı başlar ("incap")
      - bilinçsiz animasyonundan çıktı ve lifeState artık INCAPACITATED değil -> efekt yumuşakça söner
    Revive'den kalkınca (efekt ayarından bağımsız) tetik engeli taze kurulur (TAC_fnc_trigReassert).
    Olay tabanlıdır; ucuz erken çıkışlarla (metin kontrolü) çalışır.

    Parametreler (olay): [unit, anim]
    Dönüş: yok
*/

params ["_unit", "_anim"];

if !(_unit isEqualTo ACE_player) exitWith {};

private _unc = ((toLower _anim) find "unconscious") >= 0;

if (_unc) then {
    _unit setVariable ["TAC_wasUnconscious", true];

    // Baslatma yalnizca ayar aciksa; BITIRME ayardan bagimsiz (yerdeyken ayar kapatilirsa siyah ekran / kisik ses takili kalmasin)
    if (TAC_dth_enabled && {!(missionNamespace getVariable ["TAC_dth_active", false])} && {(lifeState _unit) isEqualTo "INCAPACITATED"}) then {
        ["incap"] call TAC_fnc_dthStart;
    };
} else {
    // Revive'den kalktik: vanilla revive eylemleri sifirlayabilir, tetik engelini (hazirlik / hasarli silah) taze kur (efekt ayarindan bagimsiz)
    if ((_unit getVariable ["TAC_wasUnconscious", false]) && {!((lifeState _unit) isEqualTo "INCAPACITATED")}) then {
        _unit setVariable ["TAC_wasUnconscious", false];

        {
            [{
                params ["_u"];
                [_u] call TAC_fnc_trigReassert;
            }, [_unit], _x] call CBA_fnc_waitAndExecute;
        } forEach [0.4, 2.5];
    };

    if ((missionNamespace getVariable ["TAC_dth_active", false]) && {(missionNamespace getVariable ["TAC_dth_reason", ""]) isEqualTo "incap"} && {!((lifeState _unit) isEqualTo "INCAPACITATED")}) then {
        [TAC_dth_reviveFade] call TAC_fnc_dthEnd;
    };
};
