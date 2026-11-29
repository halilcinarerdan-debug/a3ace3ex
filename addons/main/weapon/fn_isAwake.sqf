/*
    Fonksiyon: TAC_fnc_isAwake
    Çalışma yeri: İstemci

    Birim canlı ve BİLİNCİ YERİNDE mi? ACE tıbbı yüklü değilken (vanilla revive) "ACE_isUnconscious" hiç konmaz; yerde yaralı
    yalnızca lifeState "INCAPACITATED" olur. Bakım çubuğu, menüler ve yardım bu işlevle yerdeki oyuncuya kapatılır.

    Parametreler:
        0: OBJECT - birim

    Dönüş: BOOL
*/

params [["_unit", objNull, [objNull]]];

alive _unit
&& {!((lifeState _unit) in ["INCAPACITATED", "DEAD", "DEAD-RESPAWN", "DEAD-SWITCHING"])}
&& {!(_unit getVariable ["ACE_isUnconscious", false])}
