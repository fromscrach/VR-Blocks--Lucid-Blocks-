# Lucid Blocks VR

A Windows PC VR mod for Lucid Blocks, developed with Steam version 5.2.0 and a Quest 3 connected through Virtual Desktop using VDXR.

## Compatibility baseline

Recorded on **December 5, 2026**. These are the versions observed on the working PC and in the game's VR log. They provide a baseline for comparing later builds.

| Component | Recorded version or build |
| --- | --- |
| Lucid Blocks for Windows | **5.2.0**, Steam app ID `3495730`, build ID `26206996`. [Steam store page](https://store.steampowered.com/app/3495730/Lucid_Blocks/) |
| Lucid Blocks Windows depot | Depot `3495731`, manifest `8928890096935710417` |
| Godot runtime included with Lucid Blocks | `4.6.stable.double.custom_build`, 64-bit Windows export with double-precision coordinates, using Forward+ |
| GodotSteam included with Lucid Blocks | `4.17.1` |
| Steam client for Windows | 64-bit package build `1794536281` |
| Virtual Desktop Streamer for Windows | `1.34.25.0`. [Virtual Desktop](https://www.vrdesktop.net/) |
| Virtual Desktop OpenXR runtime | **VDXR**, reported as `VirtualDesktopXR 1.1.0`. The game log reports an OpenXR `1.1.54` instance. |
| Headset and controllers | Meta Quest 3 with Touch Plus controllers. The Quest OS and headset-side Virtual Desktop app versions were unavailable from the PC records. |
| Windows | Windows 11 **24H2**, OS build `26100.9711` |
| Graphics | AMD Radeon RX 9070 with Adrenalin `26.9.1`, Windows driver `32.0.31041.3013`, and Vulkan `1.4.349` as reported by the game |

The repository includes the modified UGVR injector, its profile, and Godot's imported mod assets. Install Lucid Blocks and your OpenXR runtime separately. The game supplies its own Godot and GodotSteam binaries. The Quest 3 setup above uses VDXR and runs without SteamVR.

### Checking a newer build

- To identify the Steam build, open `steamapps/appmanifest_3495730.acf` in the Steam library and check `buildid` and `InstalledDepots`.
- To confirm the engine and OpenXR runtime, launch once and check the startup lines in `%APPDATA%\lucid blocks\logs\godot.log`.
- The recorded `lucid-blocks.exe` SHA-256 is `cb6ea42754ba9075f4fc2141aec39a13159da7ddf835f13334d367e9fbc4a558`. From the game folder, use `Get-FileHash .\lucid-blocks.exe -Algorithm SHA256` in PowerShell to compare the executable.
- After a game update, check that the title menu and crafting drag work, that movement follows the headset, and that projectiles, melee, and block placement follow the right-hand guide. The mod hooks into the game's player, inventory, and environment nodes, so a game update can change those behaviors even if VR still starts.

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

## PCK install

The PCK distribution uses the game's built-in `mods` loader. Extract the whole packed distribution beside `lucid-blocks.exe`. It contains `mods/lucid-blocks-vr.pck`, `override.cfg`, `XRConfigs/`, and `xr_injector/openxr_action_map.tres`. The override enables OpenXR during startup, and the action map is available before the game mounts mod packs. The profiles remain loose so UGVR can save changes.

When switching from the loose install, back up its `xr_injector` folder and replace it with the folder from the packed distribution. For a clean loose install, leave `mods/lucid-blocks-vr.pck` out of the game directory. The two distributions use the same in-game resource paths.

To build the packed distribution from this repository, run the following from the repository root with a Godot 4.6 editor executable available as `godot`. Set the output directory to a separate folder for the packed install.

```powershell
godot --headless --path tools/pck-builder --script res://build.gd -- "$PWD/mod" "$PWD/dist"
```

## Game source reference

The developer's guide documents the player and item architecture this mod uses. The public C++ extension is a useful reference for terrain and block APIs. The VR mod uses the copy shipped with the game. [Lucid Blocks modding guide](https://github.com/kiwijuice56/lucid-blocks-gdblocks#mod-outline)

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

The game’s original animated hand follows your right controller. It mirrors the active idle, attack, and interact sprites, including the selected item when the sprite contains it. If a sprite is unavailable, the mod uses the held item's in-game mesh or inventory icon.

The right controller projects a fixed 10-foot guide during play. Block placement and melee use its direction, and projectile weapons launch along it subject to weapon spread and projectile physics. Mining and other interactions use the headset's eye position. The right controller pulses once when an attack starts and lightly repeats while a block is being mined.

In the crafting menu, hold the trigger over an item, move the pointer to a valid slot, and release to drop it. A short click also works for the game's usual pick-up and click-to-place behavior.

Eye height calibrates to the original game camera when you first enter gameplay. Look from your normal playing position as the world loads. Physical crouching still lowers your view after calibration.

The sky uses the native background renderer. Regular distance fog follows the game's settings, and VR volumetric fog runs at half the density the game calculates for the current biome.

## Flatscreen and removal

Close the game and rename `override.cfg` to `override.cfg.disabled` to switch to flatscreen. Rename it back to re-enable VR. To remove the mod, remove the files you copied from `mod` and restore any pre-existing files from your backup. Keep other files in the game folder, including any pre-existing contents of `.godot`.

## Credits

This package requires your own copy of Lucid Blocks. The bundled font and hand assets carry their license notices alongside the files.

The injector is based on Universal Godot Virtual Reality by teddybear082 and contributors. [UGVR project](https://github.com/teddybear082/UGVR) · [Upstream MIT license](LICENSE-UGVR)
