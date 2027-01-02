# SimCity 4 on netrunner

Vanilla-leaning SimCity 4 Deluxe (Steam, 1.1.641) under Proton. Mods are managed with
sc4pac, packaged in `packages/sc4pac` and enabled by `modules/features/simcity4.nix`.

## Already done (2026-12-28)

- sc4pac packaged and added to the netrunner config. Not active until a rebuild.
- sc4pac profile "SimCity 4" created, pointing at the game's Plugins folder.
- Core mods installed and their DLL checksums verified. The game itself has not been run yet.
- Autosave turned on, every 15 minutes.

| Installed | What it does |
|---|---|
| `memo:essential-fixes` | Maxis bug fixes; disables Save & Exit, which can corrupt saves |
| `simmaster07:sc4fix` | Engine bug patches |
| `aspct:scvk` | Vulkan renderer, borderless, higher FPS caps |
| `aspct:sc4-options-api` | Modern graphics and play options menus; skips the intro |
| `null-45:sc4-cpu-options` | Avoids the multi-core crashes |
| `null-45:startup-performance-optimization-dll` | Faster loading |
| `memo:lua-sandbox-dll` | Blocks unsafe Lua functions in mods |
| `null-45:sc4-autosave` | Autosave |
| `memo:submenus-dll` | Tidier build menus |
| `null-45:query-tool-ui-extensions-dll` | More detail in the query tool |
| `memo:region-thumbnail-fix-dll`, `memo:transparent-texture-fix-dll` | Visual fixes |

## 1. Rebuild

This also applies any other pending changes in the repo, including `flake.lock`.

```bash
nh os switch ~/nixos-config --hostname netrunner --ask
```

## 2. Set the Steam launch options

Steam > SimCity 4 Deluxe > Properties > General > Launch Options:

```
PROTON_FORCE_LARGE_ADDRESS_AWARE=1 %command%
```

This gives the game more memory, in place of the Windows 4GB patch.

## 3. First launch

Start the game from Steam and check:

- [ ] The region view opens and lists regions such as Timbuktu and San Francisco
- [ ] Graphic Options shows 2560x1440, Borderless and Vulkan
- [ ] A city loads, runs, saves, and loads again

If there are no regions, quit and copy the stock ones in (existing files are kept):

```bash
cp -rn ~/.local/share/Steam/steamapps/common/"SimCity 4 Deluxe"/Regions ~/.local/share/Steam/steamapps/compatdata/24780/pfx/drive_c/users/steamuser/Documents/"SimCity 4"/
```

## 4. If the UI is too small

Use these launch options instead. The game runs at 1080p and gamescope scales it to
1440p, so everything is about 33% larger and slightly softer. Not tested yet.

```
PROTON_FORCE_LARGE_ADDRESS_AWARE=1 gamescope -w 1920 -h 1080 -W 2560 -H 1440 -f -F fsr -- %command%
```

For an even larger UI use `-w 1600 -h 900`.

## 5. Add the Network Addon Mod

Only after step 3 works, so a problem is easy to trace. Close the game first.

1. Open **sc4pac GUI** and go to **Find Packages**.
2. Add `nam:network-addon-mod-core`: the traffic fixes and base networks, without the
   optional extras. For everything, pick `nam:network-addon-mod` instead.
3. **Dashboard** > **Update**. Choose version **current** and drive side **right**
   (it must match the game's own). Keep the defaults for the rest.
4. Start the game and repeat the checks in step 3.

## Day to day

- **Save** with the normal save button, then quit without saving.
- **Update mods:** sc4pac GUI > Dashboard > Update, with the game closed.
- **Add mods** a few at a time. Test after each batch.
- **Simtropolis** limits guests to 20 downloads a day. A free account token in the sc4pac
  settings lifts that.
- **Before removing** building mods, check that no city uses them.
- **Starting CAM** later needs a new region; it changes the whole simulation.

Back up the cities. They live in the Proton prefix, so deleting the prefix deletes them:

```bash
tar -C ~/.local/share/Steam/steamapps/compatdata/24780/pfx/drive_c/users/steamuser/Documents/"SimCity 4" -czf ~/simcity4-regions-$(date +%F).tar.gz Regions
```

## Troubleshooting

| Problem | Try |
|---|---|
| Black screen, or graphics glitches | Remove `aspct:scvk` in sc4pac and update; the game goes back to DirectX |
| "Can only use 2 GB" or "4GB patch not installed" | Ignore it while the launch option from step 2 is set: the check only reads a flag in the exe. `scvk.log` should show about 4095 MB of address space. The popup is off via `DoctorDialog=false` in `scvk.ini`, so other setup warnings appear only in `scvk.log` |
| Crashes at startup | Rename `Plugins` to `Plugins.off`. If the game then starts, a mod is the cause |
| Crashes after adding mods | Remove the last batch in sc4pac and update |
| Not sure a DLL loaded | Look for its `.log` file in the Plugins folder |
| Plugins folder looks broken | Run `sc4pac repair` in `~/.config/sc4pac/profiles/1` |

Folders:

- Plugins and Regions: `~/.local/share/Steam/steamapps/compatdata/24780/pfx/drive_c/users/steamuser/Documents/SimCity 4/`
- sc4pac profile: `~/.config/sc4pac/profiles/1`
- Download cache: `~/.cache/sc4pac`
