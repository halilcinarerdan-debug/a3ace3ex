/*
    Fonksiyon: TAC_fnc_smkInitSettings
    Çalışma yeri: Tüm makineler (XEH_preInit)

    CBA ayarları - namlu dumanı (hepsi istemci ayarıdır: duman yalnızca görüntüdür, her oyuncu kendi ekranında seçer).
    Duman şiddeti: mühimmat enerjisi x genel çarpan x (taban + seri atış x seri çarpanı + namlu ısısı x ısı çarpanı + silah kiri x kir çarpanı).
    Sürekli döngü yoktur (atış olayı tabanlı).
*/

private _category = ["TAC - Gerçekçilik Paketi", "Namlu dumanı"];

[
    "TAC_smk_enabled",
    "CHECKBOX",
    ["Namlu dumanı aktif", "Atışta namlu ucunda duman tütmesi: seri atışta, ısınmış ya da kirli silahta artar. Vanilla / CDLC / mod silahlarında çalışır (silah sınıfı fark etmez). İstemci ayarı."],
    _category,
    true,
    false
] call CBA_settings_fnc_init;

[
    "TAC_smk_scale",
    "SLIDER",
    ["Genel duman çarpanı", "Tüm duman şiddetinin genel çarpanı. 1 = varsayılan (temiz soğuk silahta tek atışta neredeyse görünmez, seri atışta belirgin). 0 = duman yok, 2 = iki kat. İstemci ayarı."],
    _category,
    [0, 3, 1, 2],
    false
] call CBA_settings_fnc_init;

[
    "TAC_smk_opacity",
    "SLIDER",
    ["Duman opaklığı", "Duman parçacıklarının koyuluğu / saydamsızlığı. 1 = varsayılan, duman çok saydam görünüyorsa artır (en çok 4), çok belirginse azalt. İstemci ayarı."],
    _category,
    [0.2, 4, 1, 2],
    false
] call CBA_settings_fnc_init;

[
    "TAC_smk_life",
    "SLIDER",
    ["Duman süresi çarpanı", "Duman parçacıklarının havada kalma süresinin çarpanı. 1 = varsayılan (yoğunluğa göre yaklaşık 1.7 - 4.9 sn), 2 = iki kat uzun. İstemci ayarı."],
    _category,
    [0.3, 4, 1, 2],
    false
] call CBA_settings_fnc_init;

[
    "TAC_smk_burst",
    "SLIDER",
    ["Seri atış etkisi", "Birkaç saniye içinde art arda atışta duman katsayısının artma oranı (8 atış ~ tam etki). 0 = seri atış etkisiz. İstemci ayarı."],
    _category,
    [0, 3, 1, 2],
    false
] call CBA_settings_fnc_init;

[
    "TAC_smk_heat",
    "SLIDER",
    ["Namlu ısısı etkisi", "Isınmış namlu daha çok duman verir. Kendi silahında ACE namlu sıcaklığı kullanılır (ACE aşırı ısınma yoksa seri atış sayacı); diğer birimlerde yavaş birikimli atış sayacı. İstemci ayarı."],
    _category,
    [0, 3, 1, 2],
    false
] call CBA_settings_fnc_init;

[
    "TAC_smk_dirt",
    "SLIDER",
    ["Silah kiri etkisi", "Kirli silah (TAC bakım sistemi) daha koyu ve daha çok duman verir. Yalnızca kendi silahında. İstemci ayarı."],
    _category,
    [0, 3, 1, 2],
    false
] call CBA_settings_fnc_init;

[
    "TAC_smk_others",
    "CHECKBOX",
    ["Diğer birimlerin silahlarında da", "Açıksa yakınındaki arkadaşların ve yapay zekânın atışlarında da duman görünür (FiredNear ile; ek ağ trafiği yok). İstemci ayarı."],
    _category,
    true,
    false
] call CBA_settings_fnc_init;

[
    "TAC_smk_range",
    "SLIDER",
    ["Diğer birimler: görünme mesafesi (m)", "Başkalarının atışında duman yalnızca bu mesafeden yakındaysa çizilir (performans). İstemci ayarı."],
    _category,
    [10, 150, 50, 0],
    false
] call CBA_settings_fnc_init;

[
    "TAC_flash_style",
    "LIST",
    ["Namlu parlaması biçimi", "Oyunun kendi sarı parlama bulutu ve ışığı TAC tarafından kaldırıldı (config). Burada yerine ne görüneceği seçilir. Kıvılcım: çok hızlı küçük kıvılcımlar (gündüz nadir, geceye doğru ve uzun seri atışta artar) + gece kısa ışık. Klasik bulut: küçük, şeffaf gri gaz bulutu. Kapalı: hiçbir şey. İstemci ayarı."],
    _category,
    [[0, 1, 2], ["Kapalı", "Kıvılcım + gece ışığı", "Klasik küçük gaz bulutu"], 1],
    false
] call CBA_settings_fnc_init;

[
    "TAC_flash_sparks",
    "SLIDER",
    ["Kıvılcım çarpanı", "Kıvılcım görülme sıklığı çarpanı. 1 = varsayılan (gündüz nadir, geceye doğru artar, uzun seri atışta biraz daha sık). 0 = kıvılcım yok. İstemci ayarı."],
    _category,
    [0, 3, 1, 2],
    false
] call CBA_settings_fnc_init;

[
    "TAC_flash_light",
    "SLIDER",
    ["Gece parlama ışığı çarpanı", "Gece atışta namlu ucundaki kısa ışığın şiddeti. 1 = varsayılan. 0 = ışık yok. İstemci ayarı."],
    _category,
    [0, 3, 1, 2],
    false
] call CBA_settings_fnc_init;
