// ============================================================================
//  TAC - Realism Pack (tek PBO: tac_main)
//  Yeni ozellik eklemek icin:
//    1) addons\main\<ozellik>\ klasoru ac (fn_*.sqf + CfgFunctions.hpp)
//    2) asagidaki CfgFunctions icine #include satiri ekle
//    3) XEH_preInit.sqf / XEH_postInit.sqf icine modulun giris fonksiyonunu ekle
//  NOT: config.cpp'yi ASCII tut (Mikero rapify icin en guvenlisi).
// ============================================================================

class CfgPatches
{
    class tac_main
    {
        name = "TAC - Realism Pack";
        author = "TAC";
        url = "";
        units[] = {};
        weapons[] = {"TAC_NVGBattery", "TAC_NVGBattery_Lithium", "TAC_NVGBattery_p75", "TAC_NVGBattery_p50", "TAC_NVGBattery_p25", "TAC_NVGBattery_p10", "TAC_NVGBattery_Lithium_p75", "TAC_NVGBattery_Lithium_p50", "TAC_NVGBattery_Lithium_p25", "TAC_NVGBattery_Lithium_p10", "TAC_NVGBattery_Dead", "TAC_WeaponCleaningKit", "TAC_WeaponOil", "TAC_WeaponSpareParts", "TAC_HeatGlove", "TAC_MissileBattery"};
        magazines[] = {"TAC_SpareBarrel_Light", "TAC_SpareBarrel_Heavy"};
        requiredVersion = 0.1;
        requiredAddons[] = {"cba_main", "ace_main", "ace_common", "ace_interact_menu", "ace_overheating", "A3_Data_F", "A3_Weapons_F"};
        version = 0.48;
        versionStr = "0.48.1";
        versionAr[] = {0,48,1};
    };
};

// ----------------------------------------------------------------------------
//  Not Defteri - Gelismis mod: duz metin editoru (Notepad gibi)
//  Kendi basina duran, vanilla sinifa bagimli olmayan iki sinif:
//    TAC_RscNotepadEdit : cok satirli yazi kutusu (style 16 = ST_MULTI)
//    TAC_NotepadDialog  : bos diyalog, kontroller scriptte (ctrlCreate) kurulur
// ----------------------------------------------------------------------------
class TAC_RscNotepadEdit
{
    idc = -1;
    type = 2;
    style = 16;
    x = 0;
    y = 0;
    w = 0.3;
    h = 0.1;
    font = "PuristaMedium";
    sizeEx = 0.04;
    lineSpacing = 1;
    shadow = 0;
    colorBackground[] = {0.08,0.08,0.08,1};
    colorText[] = {0.92,0.92,0.92,1};
    colorSelection[] = {0.25,0.45,0.85,1};
    colorDisabled[] = {1,1,1,0.25};
    autocomplete = "";
    text = "";
    canModify = 1;
};

class TAC_NotepadDialog
{
    idd = 91700;
    movingEnable = 0;
    enableSimulation = 1;
    class controlsBackground {};
    class controls {};
};

class CfgFunctions
{
    class TAC
    {
        tag = "TAC";

        // 1. Taktiksel Not Defteri
        #include "notebook\CfgFunctions.hpp"

        // 2. Gelismis NVG Pili
        #include "nvg\CfgFunctions.hpp"

        // 3. Kaliberye gore dinamik recoil
        #include "recoil\CfgFunctions.hpp"

        // 4. Baski altinda artan sway
        #include "stress\CfgFunctions.hpp"

        // 5. Mermi yakin gecis (crack) + ekran efekti + HUD
        #include "crack\CfgFunctions.hpp"

        // 6. Silah bakim ve ariza
        #include "weapon\CfgFunctions.hpp"

        // 7. Makineli tufek: gercekci yedek namlu + sicak namlu yanigi
        #include "mg\CfgFunctions.hpp"

        // 9. Roketatar / fuze: ateslenmeme, bekleme, muhimmat cikarma
        #include "rocket\CfgFunctions.hpp"

        // 10. Koop yardimi (arkadasin silah hazirligina yardim)
        #include "assist\CfgFunctions.hpp"

        // 12. Olum / yarali ekrani
        #include "death\CfgFunctions.hpp"

        // 13. Namlu dumani (seri atis / isi / kir)
        #include "smoke\CfgFunctions.hpp"

        // 11. Sabit silah / taret (DShK, M2, KORD, TOW...)
        #include "turret\CfgFunctions.hpp"
    };
};

// Namlu gaz bulutu (RifleAssaultCloud1 -> type RifleAssaultCloud2): varsayilan 0.33 -> 1.8 m'ye buyuyen gri duman, omur 0.8 sn.
// Namlu isigi (turuncu) bu bulutu aydinlatinca gunduz dev sari bir perde gibi gorunuyor. Daha kucuk, daha seffaf, daha kisa omurlu.
// Taban sinif Default (orijinal tanimla ayni, "base class" uyarisi cikmasin diye bildirilir).
class CfgCloudlets
{
    class Default;

    class RifleAssaultCloud2: Default
    {
        lifeTime = 0.45;
        size[] = {0.2, 0.85};
        color[] = {{0.9, 0.9, 0.9, 0.035}, {0.9, 0.9, 0.9, 0.016}, {0.9, 0.9, 0.9, 0.005}, {0.9, 0.9, 0.9, 0.001}};
    };
};

// Envanter esyalari. CBA_MiscItem: CBA'nin genel esya taban sinifi (cba_main).
class CfgWeapons
{
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;

    // Namlu isigi (dinamik isik): varsayilan 0.05 sn / 0.2 siddet / turuncu-sari [0.937, 0.631, 0.259] idi; gunduz asiri sari ve parlak.
    // Daha kisa, daha az siddetli ve daha beyaz-sicak. Kendi fireLight degerini tanimlayan mod silahlari (RHS vb.) bundan etkilenmez.
    // Gece parlama TAC_flash_light ile betikten eklenir (gunduz / gece ayrimi config'te yapilamaz).
    class Default
    {
        fireLightDuration = 0.03;
        fireLightIntensity = 0.1;
        fireLightDiffuse[] = {0.95, 0.85, 0.7};
    };

    // 2. Gelismis NVG Pili
    #include "nvg\CfgWeapons.hpp"

    // 6. Silah bakim malzemeleri
    #include "weapon\CfgWeapons.hpp"

    // 7. Makineli tufek: yedek namlu atamalari + isi eldiveni
    #include "mg\CfgWeapons.hpp"


    // 9. Roketatar: gudumlu fuze pili
    #include "rocket\CfgWeapons.hpp"
};

// 7. Makineli tufek: gercekci yedek namlu agirliklari (ACE_SpareBarrel yamasi dahil)
class CfgMagazines
{
    #include "mg\CfgMagazines.hpp"
};

// CBA XEH: tum makinelerde (sunucu, istemci, HC) mod yuklenince calisir.
class Extended_PreInit_EventHandlers
{
    class tac_main
    {
        init = "call compile preprocessFileLineNumbers '\z\tac\addons\main\XEH_preInit.sqf'";
    };
};

class Extended_PostInit_EventHandlers
{
    class tac_main
    {
        init = "call compile preprocessFileLineNumbers '\z\tac\addons\main\XEH_postInit.sqf'";
    };
};
