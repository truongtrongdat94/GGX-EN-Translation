using System;
using Assets.GameUi.Externals;
using Assets.GameUi.Scenario;
using HarmonyLib;

namespace GGXQoL;

[HarmonyPatch]
static class UninterruptedVoicePatches
{
    static bool inScenario;

    internal static void Apply() => Harmony.CreateAndPatchAll(typeof(UninterruptedVoicePatches));

    [HarmonyPatch(typeof(ScenarioController), "Refresh", new Type[0])]
    [HarmonyPostfix]
    static void AfterRefresh() => inScenario = true;

    [HarmonyPatch(typeof(ScenarioController), nameof(ScenarioController.StartPlayVoices))]
    [HarmonyPostfix]
    static void AfterStartPlayVoices() => inScenario = true;

    [HarmonyPatch(typeof(ScenarioComponent), "OnDisable")]
    [HarmonyPostfix]
    static void AfterScenarioClosed(ScenarioComponent __instance)
    {
        if (!inScenario) return;
        inScenario = false;
        try
        {
            __instance.AudioManager?.StopVoice();
        }
        catch (Exception e)
        {
            Plugin.Logger.LogError(e);
        }
    }

    [HarmonyPatch(typeof(AudioManager), nameof(AudioManager.StopVoice))]
    [HarmonyPrefix]
    static bool BeforeStopVoice() => !inScenario;
}
