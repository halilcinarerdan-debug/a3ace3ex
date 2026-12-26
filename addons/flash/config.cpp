// ============================================================================
//  TAC - Namlu parlamasi doku degistirme (ISTEGE BAGLI, ayri PBO: tac_flash)
//  Vanilla parlama proxy'lerinin kullandigi iki dokuyu AYNI YOLDA degistirir:
//    a3\data_f\proxies\muzzle_flash\data\muzzleflash_rifle_set01_front_ca.paa
//    a3\data_f\proxies\muzzle_flash\data\muzzleflash_rifle_set01_side_ca.paa
//  Bu klasore (PBO kokune) ayni adlarla iki .paa koy (assets\flash\ altindaki PNG'lerden cevir), sonra PBO'la.
//  PBO oneki: $PBOPREFIX$ dosyasi (a3\data_f\proxies\muzzle_flash\data). Yuklemezsen oyunun parlamasi aynen kalir.
//  NOT: ASCII tut (Mikero rapify).
// ============================================================================

class CfgPatches
{
    class tac_flash
    {
        name = "TAC - Namlu parlamasi dokusu";
        author = "TAC";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.0;
        requiredAddons[] = {"A3_Data_F"};
    };
};
