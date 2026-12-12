class weapon
{
    file = "z\tac\addons\main\weapon";

    class wpnInitSettings {};
    class wpnPostInit {};
    class wpnAttach {};
    class actionRegister {};
    class actionEnsure {};
    class trigReassert {};
    class isAwake {};

    // Isabet etkileri
    class hitInitSettings {};
    class hitInit {};
    class hitPostInit {};
    class hitOnWound {};
    class hitOnSuppressed {};
    class hitProjectile {};
    class hitTrackTick {};
    class hitSegDist {};
    class hitWeaponSeg {};
    class hitWeaponHit {};
    class hitDisable {};
    class hitIsBullet {};
    class hitBrokenTake {};
    class hitTest {};
    class wpnBrokenCheck {};
    class wpnBrokenDo {};

    // Durum ve hesap
    class wpnCategory {};
    class wpnSearchKey {};
    class wpnIsBeltFed {};
    class wpnGetState {};
    class wpnEnvFactor {};
    class wpnJamChance {};
    class wpnUnderload {};
    class wpnProfile {};
    class wpnParseMrbsTable {};
    class wpnParseMgTable {};
    class wpnTargetWeapon {};
    class wpnIsArmorer {};

    // Atis
    class wpnOnFired {};
    class wpnOnReloaded {};
    class wpnFeedStep {};
    class wpnFeedApply {};
    class wpnFeedHint {};
    class wpnPublish {};
    class wpnOnPut {};
    class stashPush {};
    class stashPop {};
    class wpnOnTake {};

    // Bakim eylemleri (ACE self-menu)
    class wpnRun {};
    class wpnFeedSteps {};
    class wpnFilterSteps {};
    class wpnFx {};
    class wpnGesture {};
    class wpnConsume {};
    class wpnHasItem {};
    class wpnClean {};
    class wpnLube {};
    class wpnClearJam {};
    class wpnReplaceParts {};
    class wpnInspect {};

    // Teshis (debug konsolu: call TAC_fnc_wpnDebug)
    class wpnDebug {};
    class wpnScan {};
};
