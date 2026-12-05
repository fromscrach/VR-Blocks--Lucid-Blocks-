# Lucid Blocks VR

A Windows PC VR mod for Lucid Blocks, developed with Steam version 5.2.0 and a Quest 3 connected through Virtual Desktop using VDXR.

## Install

1. Close Lucid Blocks. In Steam, right-click the game and choose **Manage → Browse local files**.
2. If you already have UGVR installed, back up your current `override.cfg`, `xr_injector`, and `XRConfigs` before replacing files.
3. Download or clone this repository. Copy **the contents of `mod`** into the folder that contains `lucid-blocks.exe`. Include the `.godot` folder, which contains the mod's imported assets. Check the resulting folder layout against the example below.

   ```text
   lucid-blocks.exe
   override.cfg
   xr_injector/
   XRConfigs/
   .godot/imported/
   ```

4. For Quest via Virtual Desktop, connect to your PC in the headset and select **VDXR** as the OpenXR runtime in Virtual Desktop Streamer.
5. With the headset connected and awake, launch Lucid Blocks from Steam.

If the game opens in flatscreen, check that `override.cfg` is next to the executable and that VDXR is active, then close and relaunch the game. If the menu or hands fail to load, check that `.godot/imported` copied with the mod.

## Quest Touch controls

| Control | Action |
| --- | --- |
| Left stick | Move relative to where you look |
| Right stick | Snap turn |
| Left stick click / right stick click | Previous / next hotbar slot |
| Right trigger | Use the available interaction, or mine when there is no use action. In menus, pull to click. In the inventory, hold to drag and release to drop. |
| Right grip | Attack or fire the equipped projectile weapon |
| A | Jump |
| Hold B for about 0.65 seconds | Escape |
| Tap Y | Inventory |
| Hold Y for about 0.65 seconds | Toggle the gameplay HUD. The hotbar and hearts remain visible in compact mode. Inventory and pause still open at full size. |
| Squeeze left grip + click left stick | Pause |
| Squeeze left grip + move left stick | D-pad |

The selected hotbar item follows your right controller during play. Blocks and items with meshes use their in-game models, and other items use their inventory icons. Both hand models are hidden while the item is visible and return when you select an empty slot.

The right controller projects a fixed 10-foot guide during play. Block placement and melee use its direction, and projectile weapons launch along it subject to weapon spread and projectile physics. Mining and other interactions use the headset's eye position. The right controller pulses once when an attack starts and lightly repeats while a block is being mined.

In the crafting menu, hold the trigger over an item, move the pointer to a valid slot, and release to drop it. A short click also works for the game's usual pick-up and click-to-place behavior.

Eye height calibrates to the original game camera when you first enter gameplay. Look from your normal playing position as the world loads. Physical crouching still lowers your view after calibration.

The sky uses the native background renderer. Regular distance fog follows the game's settings, and VR volumetric fog runs at half the density the game calculates for the current biome.

## Flatscreen and removal

Close the game and rename `override.cfg` to `override.cfg.disabled` to switch to flatscreen. Rename it back to re-enable VR. To remove the mod, remove the files you copied from `mod` and restore any pre-existing files from your backup. Keep other files in the game folder, including any pre-existing contents of `.godot`.

## Credits

This package requires your own copy of Lucid Blocks. The bundled font and hand assets carry their license notices alongside the files.

The injector is based on Universal Godot Virtual Reality by teddybear082 and contributors. [UGVR project](https://github.com/teddybear082/UGVR) · [Upstream MIT license](LICENSE-UGVR)
