TAC namlu parlamasi dokusu (istege bagli ayri PBO: tac_flash)

1) assets\flash\seffaf\  (parlama tamamen yok)  ya da  assets\flash\kucuk_kivilcim\  (kucuk kivilcim deseni)
   icindeki iki PNG'yi .paa'ya cevir (Arma 3 Tools):
     ImageToPAA.exe muzzleflash_rifle_set01_front_ca.png muzzleflash_rifle_set01_front_ca.paa
     ImageToPAA.exe muzzleflash_rifle_set01_side_ca.png  muzzleflash_rifle_set01_side_ca.paa
   (ya da TexView 2 ile PNG'yi ac -> Save as .paa)
2) Iki .paa dosyasini bu klasore (addons\flash\) koy, PNG'leri koyma.
3) Bu klasoru Mikero pboProject / Addon Builder ile PBO'la (PBO oneki $PBOPREFIX$ dosyasindan gelir).
4) tac_flash.pbo'yu @TAC\addons\ icine, tac_main.pbo'nun yanina koy. Oyun, ayni yoldaki dosyayi bu PBO'dan almali;
   almazsa (oyun vanilla dosyayi tercih ediyorsa) parlama degismez: bunu oyunda denemek gerekir.
Yuklemezsen oyunun parlamasi aynen kalir (CBA ile acilip kapanmaz).
