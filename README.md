# Roblox script modular split

This bundle splits the uploaded `dvn(20261127-095721).lua` into feature files while preserving the existing GUI and its toggle callbacks.

## File layout

```text
MainLoader.lua
src/
  Core.lua
  Visuals.lua
  AntiBlind.lua
  MercyYourself.lua
  AutoPlace.lua
  BeamAndHealing.lua
  WeaponMods.lua
  Hitboxes.lua
  KillAura.lua
  AutoQTE.lua
  Kaboom.lua
  AutoParry.lua
  UI.lua
```

## Setup

1. Create **one public GitHub repository** for these files (one repo is simpler than one repo per feature).
2. Upload the `src` folder exactly as shown, preserving every filename.
3. Open `MainLoader.lua` and replace `YOUR_USERNAME` and `YOUR_REPOSITORY` in `BASE_URL`.
4. Run `MainLoader.lua` in the same environment you used for the original script.
5. When changing a feature, edit only its matching file, commit it, and rerun the loader.

The URL format used by the loader is:

`https://raw.githubusercontent.com/USERNAME/REPOSITORY/main/src/FILENAME.lua`

## How the split works

The original script used many top-level `local` variables that were referenced by other distant sections. A plain line-by-line split would break those references. In these files, top-level declarations are placed in one shared environment through `setfenv`; locals inside functions and callbacks remain local. This keeps the original variable names and GUI callbacks working across files.

`Core.lua` is loaded first to create services, configuration, state, and the GUI containers. Feature logic loads next. `UI.lua` loads last so the GUI is created after its feature functions are available.

The existing GUI toggles still control the existing `...Enabled` flags. The feature code is loaded once at startup; toggling a feature does not download the file again. This preserves the original behavior rather than rewriting every feature into a separate Start/Stop lifecycle.

## Recommended maintenance

- Keep one file per feature. Avoid editing `Core.lua` unless changing shared state or GUI setup.
- Keep shared variable names stable. A name created at top level in one file is available to the other files through the shared environment.
- Do not add another top-level variable with an existing name; that would overwrite the shared value.
- Test one module change at a time in a private experience or an environment you are authorized to test.

## Compatibility note

Ordinary Roblox client scripts do not provide this `loadstring` + `game:HttpGet` workflow by default. The loader assumes an environment that supports `loadstring`, `setfenv`, and `game:HttpGet`. For a normal Roblox Studio project, use `ModuleScript` objects and `require()` instead.

The module split preserves the original script's behavior; it does not validate the game's remote-event protocol or make client-side changes authoritative on the server.
