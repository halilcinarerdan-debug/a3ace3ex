// ----------------------------------------------------------------------------
//  TAC 2 - Hazir pozisyonlari: jest (CfgGesturesMale) + eylem esleme (CfgMovesBasic)
//
//  DIKKAT: Bu dosyadaki ozelliklerin bir kismi dokumantasyondan DOGRULANAMADI (BI wiki ve
//  Object Builder belgelerine bu oturumdan erisilemedi, hafizadan yazildi). Oyunda dogrulanacaklar
//  tac2/TASARIM.md "Dogrulama listesi" bolumunde. Degistirilmesi gereken her sey bu dosyada:
//    - TAC2_RTM_DIR   : RTM klasoru (PBO ici yol)
//    - mask           : kol maskesi (vanilla "handsWeapon" varsayildi)
//    - speed / looped : tutma davranisi
//    - IK egrileri    : sol / sag el IK (tuvfek: iki el, tabanca: sol el serbest)
//
//  RTM dosyalari anim\ altina Blender betigiyle (tools\blender\tac2_ready_poses.py) uretilir.
//  Dosya adlari betikteki POSES tablosuyla BIREBIR ayni olmali.
// ----------------------------------------------------------------------------

#define TAC2_RTM_DIR z\tac2\addons\ready\anim

class CfgMovesBasic
{
    class ManActions
    {
        TAC2_ReadyLowRifle = "TAC2_ReadyLowRifle";
        TAC2_ReadyHighRifle = "TAC2_ReadyHighRifle";
        TAC2_ReadyLowPistol = "TAC2_ReadyLowPistol";
        TAC2_ReadyHighPistol = "TAC2_ReadyHighPistol";
        TAC2_ReadyExit = "TAC2_ReadyExit";
    };

    class Actions
    {
        // Tum silah eylem kumeleri NoActions'tan turedigi icin tek yerde tanimlamak yeterli olmali (dogrulanacak)
        class NoActions
        {
            TAC2_ReadyLowRifle[] = {"TAC2_ReadyLowRifle", "Gesture"};
            TAC2_ReadyHighRifle[] = {"TAC2_ReadyHighRifle", "Gesture"};
            TAC2_ReadyLowPistol[] = {"TAC2_ReadyLowPistol", "Gesture"};
            TAC2_ReadyHighPistol[] = {"TAC2_ReadyHighPistol", "Gesture"};
            TAC2_ReadyExit[] = {"TAC2_ReadyExit", "Gesture"};
        };
    };
};

class CfgGesturesMale
{
    class Default;

    class States
    {
        class Default;

        // Tutulan pozisyonlar: dongulu (looped = 1); ilk ve son kare ayni poz
        class TAC2_ReadyLowRifle: Default
        {
            file = "TAC2_RTM_DIR\ready_low_rifle.rtm";
            looped = 1;
            speed = -2;
            mask = "handsWeapon";
            leftHandIKCurve[] = {1};
            rightHandIKCurve[] = {1};
        };

        class TAC2_ReadyHighRifle: TAC2_ReadyLowRifle
        {
            file = "TAC2_RTM_DIR\ready_high_rifle.rtm";
        };

        class TAC2_ReadyLowPistol: TAC2_ReadyLowRifle
        {
            file = "TAC2_RTM_DIR\ready_low_pistol.rtm";
            leftHandIKCurve[] = {0};
        };

        class TAC2_ReadyHighPistol: TAC2_ReadyLowRifle
        {
            file = "TAC2_RTM_DIR\ready_high_pistol.rtm";
            leftHandIKCurve[] = {0};
        };

        // Cikis: kisa, dongusuz jest. Tutulan jesti "playActionNow" eskisini iptal ettigi icin sonlandirir.
        // RTM'i tutulan pozlarin kol kemiklerini ETKILEMEYEN notr bir poz olmali (betik: ready_exit)
        class TAC2_ReadyExit: Default
        {
            file = "TAC2_RTM_DIR\ready_exit.rtm";
            looped = 0;
            speed = -0.3;
            mask = "handsWeapon";
            leftHandIKCurve[] = {1};
            rightHandIKCurve[] = {1};
        };
    };
};
