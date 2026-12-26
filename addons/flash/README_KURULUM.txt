TAC namlu parlamasi dokusu (istege bagli ayri PBO: tac_flash)

NEDEN TUM DOSYALAR GEREKLI: PBO onegi (a3\data_f\proxies\muzzle_flash\data) klasor duzeyinde eslenir; PBO'da olmayan dosya
oyunun orijinalinden okunmaz ("Cannot load texture ... muzzleflash_rocket_set01_ca.paa" bunu gosterdi). Bu yuzden orijinal
klasorun TUM dosyalari (paa + rvmat) PBO'da olmali; yalniz iki set01 .paa bizimkilerle degistirilir.

1) Bos bir klasor ac (P: disinda, ornek D:\TAC_flash_src). Icine:
   - $PBOPREFIX$ dosyasi (icinde: a3\data_f\proxies\muzzle_flash\data)   [addons\flash\$PBOPREFIX$]
   - config.cpp                                                             [addons\flash\config.cpp]
   - P:\a3\data_f\proxies\muzzle_flash\data\ icindeki TUM dosyalari OLDUGU GIBI kopyala (alt klasor acma; binarize / DeRap YAPMA)
2) assets\flash\seffaf\ (parlama yok)  ya da  kucuk_kivilcim\ (kucuk kivilcim) icindeki iki PNG'yi .paa'ya cevir (ImageToPAA / TexView 2),
   cikan iki .paa ile kopyalanan ayni adli iki dosyanin USTUNE yaz:
     muzzleflash_rifle_set01_front_ca.paa , muzzleflash_rifle_set01_side_ca.paa
3) Paketle (ham, binarize yok):
   - Python varsa:   python tools\make_pbo.py D:\TAC_flash_src D:\cikti\tac_flash.pbo
   - ya da Addon Builder: Binarize KAPALI, "List of files to copy directly" = *.paa;*.rvmat;*.cpp, Addon prefix = a3\data_f\proxies\muzzle_flash\data
   (Mikero pboProject binarize edilmis orijinal dosyalari reddeder / bozuk kopyalarda hata verir: kullanma.)
4) tac_flash.pbo'yu @TAC\addons\ icine, tac_main.pbo'nun yanina koy. Yuklemezsen oyunun parlamasi aynen kalir.
   Kopyalanan BI dosyalarini yayinlama (yalniz kendi kullanimin icin).
