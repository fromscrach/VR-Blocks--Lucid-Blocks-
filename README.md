# Lucid Blocks VR

A Windows PC VR mod for Lucid Blocks, developed with Steam version 5.2.0 and a Quest 3 connected through Virtual Desktop using VDXR.

## Install the prebuilt PCK

1. Download or clone this repository. Close Lucid Blocks, then in Steam right-click the game and choose **Manage → Browse local files**.
2. If switching from the loose version, back up and move its VR files out of the game folder. These are `override.cfg`, the mod files under `XRConfigs/` and `xr_injector/`, and the mod-owned files under `.godot/imported/`. Keep any pre-existing game files.
3. Copy the following files from the repository into the folder that contains `lucid-blocks.exe`. Create the `mods` and `xr_injector` folders if needed.

   | From this repository | Destination in the Steam game folder |
   | --- | --- |
   | [`lucid-blocks-vr.pck`](lucid-blocks-vr.pck) | `mods/lucid-blocks-vr.pck` |
   | [`packed-install/override.cfg`](packed-install/override.cfg) | `override.cfg` |
   | The three `.cfg` files in [`mod/XRConfigs/`](mod/XRConfigs/) | `XRConfigs/` |
   | [`mod/xr_injector/openxr_action_map.tres`](mod/xr_injector/openxr_action_map.tres) | `xr_injector/openxr_action_map.tres` |

4. For Quest via Virtual Desktop, select **VDXR** in Virtual Desktop Streamer. Connect the headset, keep it awake, and launch Lucid Blocks from Steam.

The game loads the PCK from `mods/`. The override and action map enable OpenXR during startup. The controller profiles stay loose so UGVR can save settings. If the game opens in flatscreen, check the file paths above and confirm that VDXR is active, then relaunch.

### Update an existing PCK install

Close the game and replace `mods/lucid-blocks-vr.pck`. The controller profiles are stored separately in `XRConfigs/`, so keep your existing copies if you want to preserve your bindings and settings.

## Loose-file install

For a loose-file installation, copy the contents of `mod/` beside `lucid-blocks.exe`, including the hidden `.godot/imported/` folder. Back up any pre-existing files before replacing them. Remove an existing `mods/lucid-blocks-vr.pck` before launching the loose version, since both builds provide the same game resources. Launch through Steam with VDXR active for Quest via Virtual Desktop.

## Rebuild the PCK

Run the following from the repository root with a Godot 4.6 editor executable available as `godot`. The output contains the PCK and its startup files.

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

## VR features

The game’s animated 2D hand and held-item sprites follow the right controller. The left controller displays a mirrored copy while tracked. The mod draws frames from the game’s sprite textures directly in 3D, so some native 2D shader effects may look different. If an animated sprite is unavailable, held items use the game’s item mesh or inventory icon, and empty hands use the VR hand models.

The right controller projects a 10-foot guide during play. With Mudra equipped, the guide extends to the first hookable hit or the hook’s full reach. Attacks, mining, block placement, target selection, and interactions all use the right controller. Projectile weapons launch along the guide subject to weapon spread and physics. Menu selection also uses the right controller. Ray targeting pauses when right-hand tracking is lost. The right controller pulses once when an attack starts and lightly repeats while a block is being mined.

In the crafting menu, hold the trigger over an item, move the pointer to a valid slot, and release to drop it. A short click also works for the game's usual pick-up and click-to-place behavior.

Eye height calibrates to the original game camera when you first enter gameplay. Look from your normal playing position as the world loads. Physical crouching still lowers your view after calibration.

The sky uses the native background renderer. Regular distance fog follows the game's settings, and VR volumetric fog runs at half the density the game calculates for the current biome.

The mod adjusts stereo rendering for the fractal materials used by Diffuse blocks, some flower heads, and Principality creatures.

The Hope Cube displays the game’s selected image on a 3D wall that fills the view, moves toward the headset, and fades over the original one-second animation.

## Flatscreen and removal

To switch to flatscreen, close the game and rename `override.cfg` to `override.cfg.disabled`. If you installed the PCK, also move `lucid-blocks-vr.pck` out of `mods/`. Restore both the override name and the PCK location when you want VR again.

To uninstall, remove the files listed in the PCK setup table or the loose files copied from `mod/`, depending on your installation. Restore any pre-existing files from your backup. Keep the game files and any unrelated content under `.godot/`.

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

## Credits

This package requires your own copy of Lucid Blocks. The bundled font and hand assets carry their license notices alongside the files.

The injector is based on Universal Godot Virtual Reality by teddybear082 and contributors. [UGVR project](https://github.com/teddybear082/UGVR) · [Upstream MIT license](LICENSE-UGVR)
