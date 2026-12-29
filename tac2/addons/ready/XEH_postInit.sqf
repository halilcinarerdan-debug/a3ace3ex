/*
    XEH_postInit.sqf (TAC 2 / ready)
    Oyuncu arayuzu ile ilgili her sey istemcide; sunucuda / headless client'ta yapacak is yok.
*/

if (!hasInterface) exitWith {};

call TAC2_fnc_readyPostInit;
