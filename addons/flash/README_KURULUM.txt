TAC namlu parlamasi dokusu (istege bagli ayri PBO: tac_flash)

1) assets\flash\seffaf\  (parlama tamamen yok)  ya da  assets\flash\kucuk_kivilcim\  (kucuk kivilcim deseni)
   icindeki iki PNG'yi .paa'ya cevir (Arma 3 Tools):
     ImageToPAA.exe muzzleflash_rifle_set01_front_ca.png muzzleflash_rifle_set01_front_ca.paa
     ImageToPAA.exe muzzleflash_rifle_set01_side_ca.png  muzzleflash_rifle_set01_side_ca.paa
   (ya da TexView 2 ile PNG'yi ac -> Save as .paa)
2) Iki .paa dosyasini bu klasore (addons\flash\) koy, PNG'leri koyma.
   ONEMLI: PBO onekini oyun KLASOR duzeyinde esler; PBO'da olmayan dosya vanilla'dan okunmayabilir ("Cannot load texture").
   Bu yuzden P:\a3\data_f\proxies\muzzle_flash\data\ icindeki TUM dosyalari (paa + rvmat, yaklasik 40 dosya) bu klasore kopyala,
   sonra yalnizca iki set01 .paa dosyasini bizimkilerle ustune yaz. Kopyalanan BI dosyalarini yayinlama (yalniz kendi kullanimin icin).
   PBO'nun icinde en az bu iki dosya olmali (PBO Manager ile ac, kontrol et): muzzleflash_rifle_set01_front_ca.paa, muzzleflash_rifle_set01_side_ca.paa.
   rvmat dosyalarini binarize etmeden paketle (Addon Builder'da binarize kapali ya da pboProject'te rvmat'lar oldugu gibi).
3) Bu klasoru Mikero pboProject / Addon Builder ile PBO'la (PBO oneki $PBOPREFIX$ dosyasindan gelir).
4) tac_flash.pbo'yu @TAC\addons\ icine, tac_main.pbo'nun yanina koy. Oyun, ayni yoldaki dosyayi bu PBO'dan almali;
   almazsa (oyun vanilla dosyayi tercih ediyorsa) parlama degismez: bunu oyunda denemek gerekir.
Yuklemezsen oyunun parlamasi aynen kalir (CBA ile acilip kapanmaz).
