using System;
using Assets.CustomRendererFeatures;
using HarmonyLib;
using Il2CppInterop.Runtime;
using UnityEngine;

namespace GGXQoL;

[HarmonyPatch]
static class DemosaicPatches
{
    const string NeutralKeyword = "GGX_QOL_NO_MOSAIC";

    internal static void Apply()
    {
        Harmony.CreateAndPatchAll(typeof(DemosaicPatches));
        try
        {
            foreach (var obj in Resources.FindObjectsOfTypeAll(Il2CppType.Of<MosaicRendererFeature>()))
                Neutralize(obj.TryCast<MosaicRendererFeature>());
        }
        catch (Exception e)
        {
            Plugin.Logger.LogError(e);
        }
    }

    [HarmonyPatch(typeof(MosaicRendererFeature), nameof(MosaicRendererFeature.Create))]
    [HarmonyPostfix]
    static void AfterCreate(MosaicRendererFeature __instance)
    {
        try
        {
            Neutralize(__instance);
        }
        catch (Exception e)
        {
            Plugin.Logger.LogError(e);
        }
    }

    static void Neutralize(MosaicRendererFeature feature)
    {
        var settings = feature?.passSettings;
        if (settings == null) return;
        var keyword = settings.Keyword;
        if (keyword == NeutralKeyword) return;
        settings.Keyword = NeutralKeyword;
        Plugin.Logger.LogInfo($"Demosaic: mosaic keyword \"{keyword}\" turned off.");
    }
}
