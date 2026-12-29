/*
    Fonksiyon: TAC2_fnc_readyInitSettings
    Çalışma yeri: Tüm makineler (XEH_preInit)

    TAC 2 hazır pozisyonları CBA ayarları. Hepsi istemci ayarıdır (her oyuncu kendisi için seçer).
    Tuş ataması CBA tuş ayarlarında ("TAC 2" kategorisi, varsayılan T); readyPostInit kaydeder.

    Parametreler: yok
    Dönüş: yok
*/

private _category = ["TAC 2 - Animasyon", "Hazır pozisyonlar"];

[
    "TAC2_ready_enabled",
    "CHECKBOX",
    ["Hazır pozisyonlar aktif", "Low ready / high ready pozisyonlarını açar (tüfek ve tabanca; roketatar, araç ve koltuklar hariç). Kapalıyken hiçbir şey çalışmaz. İstemci ayarı."],
    _category,
    true,
    false,
    {call TAC2_fnc_readyRefresh}
] call CBA_settings_fnc_init;

[
    "TAC2_ready_auto",
    "CHECKBOX",
    ["Duvara yaklaşınca otomatik", "Namlu (uzunluğuna göre) bir yüzeye yaklaşınca otomatik hazır pozisyona geçer, yüzeyden uzaklaşınca döner. Kapalıyken yalnızca tuşla girilir. İstemci ayarı."],
    _category,
    true,
    false,
    {call TAC2_fnc_readyRefresh}
] call CBA_settings_fnc_init;

[
    "TAC2_ready_autoPose",
    "LIST",
    ["Otomatik pozisyon", "Duvara yaklaşınca hangi poz alınsın. 'Yüzeye göre': yüzey bakış hizasının belirgin altındaysa yüksek hazır (namlu yukarı), değilse alçak hazır (namlu aşağı). İstemci ayarı."],
    _category,
    [[0, 1, 2], ["Alçak hazır (low ready)", "Yüksek hazır (high ready)", "Yüzeye göre"], 0],
    false
] call CBA_settings_fnc_init;

[
    "TAC2_ready_reachMul",
    "SLIDER",
    ["Namlu mesafesi çarpanı", "Otomatik tetik mesafesini ölçekler. Silah duvara gömülüyorsa artır, pozisyon çok erken devreye giriyorsa azalır. 1 = silah türü tablosu. İstemci ayarı."],
    _category,
    [0.5, 1.6, 1, 2],
    false
] call CBA_settings_fnc_init;

[
    "TAC2_ready_margin",
    "SLIDER",
    ["Güvenlik payı (m)", "Namlu ucundan ek mesafe: yüzey bu kadar kala poza girilir. Çıkış, histerezis için bunun iki katı mesafede olur. İstemci ayarı."],
    _category,
    [0, 0.6, 0.12, 2],
    false
] call CBA_settings_fnc_init;

[
    "TAC2_ready_exitMode",
    "LIST",
    ["Çıkış yöntemi", "Poz bırakılırken kolların nasıl serbest kalacağı. 'Jest': kısa çıkış jesti oynatılır (yumuşak, RTM gerekir). 'switchMove': mevcut harekete anlık sıfırlama (kol sıçraması olursa bunu dene). İstemci ayarı."],
    _category,
    [[0, 1], ["Jest", "switchMove"], 0],
    false
] call CBA_settings_fnc_init;

[
    "TAC2_ready_debug",
    "CHECKBOX",
    ["Teşhis günlüğü", "Poz değişimlerini ve mesafe ölçümünü RPT'ye yazar (diag_log). Normal oyunda kapalı olmalı. İstemci ayarı."],
    _category,
    false,
    false
] call CBA_settings_fnc_init;
