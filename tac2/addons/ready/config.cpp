class CfgPatches
{
    class tac2_ready
    {
        name = "TAC 2 - Hazir Pozisyonlari";
        author = "TAC";
        url = "";
        units[] = {};
        weapons[] = {};
        magazines[] = {};
        requiredVersion = 0.1;
        requiredAddons[] = {"cba_main", "A3_Anims_F", "A3_Anims_F_Config_Sdr"};
        version = 0.1;
        versionStr = "0.1.0";
        versionAr[] = {0,1,0};
    };
};

class CfgFunctions
{
    class TAC2
    {
        tag = "TAC2";

        class ready
        {
            file = "z\tac2\addons\ready";

            class readyInitSettings {};
            class readyPostInit {};
            class readyCanUse {};
            class readyReach {};
            class readySet {};
            class readyApply {};
            class readyCycle {};
            class readyOnClick {};
            class readyRefresh {};
            class readyTick {};
            class readyDebug {};
        };
    };
};

// remoteExec beyaz listesi (mission "mode = 1" ise bile poz jesti herkese gidebilsin)
class CfgRemoteExec
{
    class Functions
    {
        class TAC2_fnc_readyApply
        {
            allowedTargets = 0;
            jip = 1;
        };
    };
};

// Animasyon tanimlari (jest + eylem esleme). Dosya yollari ve ad listesi: CfgMoves.hpp
#include "CfgMoves.hpp"

class Extended_PreInit_EventHandlers
{
    class tac2_ready
    {
        init = "call compile preprocessFileLineNumbers '\z\tac2\addons\ready\XEH_preInit.sqf'";
    };
};

class Extended_PostInit_EventHandlers
{
    class tac2_ready
    {
        init = "call compile preprocessFileLineNumbers '\z\tac2\addons\ready\XEH_postInit.sqf'";
    };
};
