/*
    Fonksiyon: TAC_fnc_crackReassert
    Çalışma yeri: İstemci (CBA oyuncu olayları: görüş / optik / silah değişimi)

    Optiğe geçince / çıkınca oyun ya da başka bir mod (LPVO dürbün modları vb.) post-process efektlerini
    silebilir veya sıfırlayabilir: bulanıklık kaybolur ve geri gelmez. Bu işlev:
      - efekt SÜRÜYORSA: blur gözlemcisini (TAC_fnc_crackWatch) hemen bir kez çalıştırır; gözlemci zaten efekt boyunca
        0.1 sn aralıkla bulanıklığı programa göre (sönümlenme dahil) yeniden uygular, kapanmışsa açar, tutamak ölüyse yeniden yaratır
        (eski sürümdeki "sil-yarat + sabit 0 / 0.15 / 0.5 sn penceresi" ve sönme aşamasında hiçbir şey yapmama sorunu böylece biter)
      - efekt sürmüyorsa: efekti "kirli" işaretler; bir sonraki tetiklemede (TAC_fnc_crackStart) efekt yeniden
        yaratılır (böylece optik kullanıldıktan sonraki şok dalgasında da bulanıklık çalışır)
    Döngü yoktur (gözlemci yalnızca efekt sürerken vardır).

    Parametreler: yok
    Dönüş: yok
*/

if !(missionNamespace getVariable ["TAC_crack_active", false]) exitWith {
    missionNamespace setVariable ["TAC_crack_ppDirty", true];
};

[[], -1] call TAC_fnc_crackWatch;
