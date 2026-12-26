# GGX-EN-Translation

1-click **BepInEx 6 (IL2CPP)** QoL bundle + extracted **`JP → EN`** translation dataset for **Muv-Luv Girls Garden X (PC)**.

## Contents

- **`install.bat`** + **`prebuilt/`**:
  - `GGXQoL.dll` — **Uncensor (`Demosaic`)** & **Continue Voice (`UninterruptedVoice`)** (source in `src/GGXQoL/`)
  - `MuvluvUnlockCG.dll` + `MuvluvUnlockCG.Core.dll` — **Full CG** local bypass for Character / Memory / Main / Event scenes
- **`ggx_en_from_vi.json`** (`21.17 MB`):
  - Extracted **`JP → EN`** dictionary:
    - `lines`: **100,404** dialogue pairs
    - `ui`: **24,625** UI/item strings
    - `names`: **810** character/speaker names

> **Note:** For the live English translation BepInEx plugin (`GGXEnPatch.dll`), please install it directly from the official upstream repo: **[sorakee/MLGG-EnTL](https://github.com/sorakee/MLGG-EnTL)**. `GGXEnPatch.dll` is intentionally **not** redistributed here.

## Quick Install (PC — 1 Click)

1. Double-click **`install.bat`** (place it next to `muv_luv_girlsgardenx_cl.exe`, or drag and drop the game folder onto `install.bat` and press **Enter**).
2. `install.ps1` automatically handles everything in 5 steps:
   1. Downloads & installs **BepInEx 6 (Unity.IL2CPP win-x64)** (if missing)
   2. Generates **`BepInEx\interop`** (if missing)
   3. Installs **`GGXQoL.dll`** (**Uncensor + Continue Voice**)
   4. Installs **`MuvluvUnlockCG`** (**Full CG**)
   5. Downloads & installs the latest **`GGXEnPatch`** (**English translation**) from [sorakee/MLGG-EnTL](https://github.com/sorakee/MLGG-EnTL)
3. Open `muv_luv_girlsgardenx_cl.exe` — on first launch `GGXEnPatch` automatically downloads the latest English text packs (including R18).
4. When the game updates, run `install.bat` again against the updated game folder.

## Credits & References

- **English Patch Plugin:** [sorakee/MLGG-EnTL](https://github.com/sorakee/MLGG-EnTL)
- **SceneFrame Data:** [testkubesail1/MuvluvSceneFrame](https://github.com/testkubesail1/MuvluvSceneFrame)
- **Full CG Plugin:** [MuvluvUnlockCG](https://github.com/truongtrongdat94/MuvluvUnlockCG)

## Disclaimer

Use at your own risk. Modifying the game client may violate the game's terms of service. All modifications are client-side only.
