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

## Quick Install (PC)

1. Run `install.bat` (place it next to `muv_luv_girlsgardenx_cl.exe`, or drag and drop the game folder onto `install.bat` and press **Enter**).
2. The script automatically downloads **BepInEx 6** (if missing), generates `BepInEx\interop`, and installs `GGXQoL.dll` and `MuvluvUnlockCG`.
3. To enable in-game English text, follow the instructions at **[sorakee/MLGG-EnTL](https://github.com/sorakee/MLGG-EnTL)**.
4. When the game updates, run `install.bat` again against the updated game folder.

## Credits & References

- **English Patch Plugin:** [sorakee/MLGG-EnTL](https://github.com/sorakee/MLGG-EnTL)
- **SceneFrame Data:** [testkubesail1/MuvluvSceneFrame](https://github.com/testkubesail1/MuvluvSceneFrame)
- **Full CG Plugin:** [MuvluvUnlockCG](https://github.com/truongtrongdat94/MuvluvUnlockCG)

## Disclaimer

Use at your own risk. Modifying the game client may violate the game's terms of service. All modifications are client-side only.
