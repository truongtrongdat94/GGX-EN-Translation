using System;
using BepInEx;
using BepInEx.Configuration;
using BepInEx.Logging;
using BepInEx.Unity.IL2CPP;

namespace GGXQoL;

[BepInPlugin(Guid, "GGX QoL", Version)]
public class Plugin : BasePlugin
{
    public const string Guid = "ggx.qol";
    public const string Version = "1.0.0";

    internal static ManualLogSource Logger;
    internal static ConfigEntry<bool> Demosaic;
    internal static ConfigEntry<bool> UninterruptedVoice;

    public override void Load()
    {
        Logger = Log;
        Demosaic = Config.Bind("QoL", "Demosaic", true, "Remove mosaic overlay in 18+ scenes (client-side only).");
        UninterruptedVoice = Config.Bind("QoL", "UninterruptedVoice", true, "Keep voice lines playing when advancing dialogue.");

        if (Demosaic.Value) TryApply("Demosaic", DemosaicPatches.Apply);
        if (UninterruptedVoice.Value) TryApply("UninterruptedVoice", UninterruptedVoicePatches.Apply);

        Logger.LogInfo($"GGX QoL {Version} loaded (Demosaic={Demosaic.Value}, UninterruptedVoice={UninterruptedVoice.Value}).");
    }

    static void TryApply(string name, Action apply)
    {
        try
        {
            apply();
        }
        catch (Exception e)
        {
            Logger.LogWarning($"Could not enable {name}: {e.Message}");
        }
    }
}
