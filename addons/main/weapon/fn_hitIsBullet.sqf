/*
    Fonksiyon: TAC_fnc_hitIsBullet
    Çalışma yeri: Tüm makineler

    Mühimmat GERÇEK bir mermi mi (silah vurulunca düşürme / bozma için)? Simülasyon "shotBullet" olmalı ve ACE parçacık (fragmentasyon /
    spall) mermisi OLMAMALI: ACE frag el bombası / patlama parçalarını shotBullet olarak üretir (ACE_frag_tiny / small / medium / large / huge,
    ACE_frag_spall_*, "*_frag*"); bunlar silahı düşürmesin. Sonuç mühimmat sınıfı başına önbelleğe alınır.

    Parametreler:
        0: STRING - mühimmat sınıfı

    Dönüş: BOOL
*/

params [["_ammo", "", [""]]];

if (isNil "TAC_hit_bulletCache") then {TAC_hit_bulletCache = createHashMap};

private _result = TAC_hit_bulletCache get _ammo;

if (isNil "_result") then {
    private _name = toLower _ammo;

    _result = ((toLower (getText (configFile >> "CfgAmmo" >> _ammo >> "simulation"))) isEqualTo "shotbullet")
        && {(_name find "frag") < 0}
        && {(_name find "spall") < 0};

    TAC_hit_bulletCache set [_ammo, _result];
};

_result
