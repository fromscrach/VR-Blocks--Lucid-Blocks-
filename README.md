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
| Right trigger | Attack or fire a projectile weapon. In menus, point at a button and pull the trigger to click. |
| Right grip | Use the available interaction, or mine when there is no use action |
| A | Jump |
| Tap Y | Inventory |
| Hold Y for about 0.65 seconds | Toggle the full UI. The hotbar and hearts remain visible in the compact HUD during gameplay. |
| Squeeze left grip + click left stick | Pause |
| Squeeze left grip + move left stick | D-pad |

The targeting line extends up to about 10 feet. It indicates controller aim for projectile weapons and headset targeting for tools, interaction, and empty hands. The VR sky uses the game’s native background renderer, with distance fog and volumetric fog disabled.

## Flatscreen and removal

Close the game and rename `override.cfg` to `override.cfg.disabled` to switch to flatscreen. Rename it back to re-enable VR. To remove the mod, remove the files you copied from `mod` and restore any pre-existing files from your backup. Keep other files in the game folder, including any pre-existing contents of `.godot`.

## Credits

This package requires your own copy of Lucid Blocks. The bundled font and hand assets carry their license notices alongside the files.

The injector is based on Universal Godot Virtual Reality by teddybear082 and contributors. [UGVR project](https://github.com/teddybear082/UGVR) · [Upstream MIT license](LICENSE-UGVR)
