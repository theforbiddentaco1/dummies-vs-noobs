# Dummies vs. Noobs modular client scripts

This repository contains the modular Lua files used by `MainLoader.lua`. The modules are stored together in the repository root; there is no `src/` directory.

## File layout

```text
MainLoader.lua
Theme.lua
Core.lua
Visuals.lua
AntiBlind.lua
MercyYourself.lua
AutoPlace.lua
BeamAndHealing.lua
WeaponMods.lua
BolterCoins.lua
AutoRefill.lua
Hitboxes.lua
KillAura.lua
AutoQTE.lua
Kaboom.lua
AutoParry.lua
UI.lua
Shop.lua
source-map.json
README.md
```

## Setup

1. Put all `.lua` files in the root of one GitHub repository, keeping the filenames unchanged.
2. Open `MainLoader.lua` and set `BASE_URL` to the raw-content URL for that repository's root. The URL should end in `/main` (or the branch name you use), not `/src`.
3. Run `MainLoader.lua` in an environment that supports `loadstring`, `setfenv`, and `game:HttpGet`.
4. To update the script, commit the changed module(s) and run the loader again.

The loader downloads each file from `BASE_URL .. "/" .. fileName`. `Theme.lua` is loaded first, `Core.lua` creates the shared settings and GUI, feature modules load next, and `UI.lua` loads last.

## Modules

| File | Responsibility |
| --- | --- |
| `Theme.lua` | Shared colors, typography, sizing, and UI styling helpers. |
| `Core.lua` | Shared services, configuration defaults, GUI containers, and tab setup. |
| `Visuals.lua` | Regular and mechanical unit visual settings. |
| `AntiBlind.lua` | Anti-blind behavior. |
| `MercyYourself.lua` | Mercy-yourself behavior. |
| `AutoPlace.lua` | Automatic placement behavior. |
| `BeamAndHealing.lua` | Healing and death-beam behavior. |
| `WeaponMods.lua` | Weapon profile attributes and ammo handling. |
| `BolterCoins.lua` | Watches locally owned `Coin` parts and processes removals through the Bolter coin remote. |
| `AutoRefill.lua` | Watches for a `PROXY` tool with sellable charges and requests a refill when Ammo is at or below the configured threshold. |
| `Hitboxes.lua` | Hitbox adjustments. |
| `KillAura.lua` | Kill-aura behavior and controls. |
| `AutoQTE.lua` | Automatic QTE behavior. |
| `Kaboom.lua` | Kaboom behavior. |
| `AutoParry.lua` | Auto-parry and related tracking behavior. |
| `UI.lua` | Visible controls, keybind handling, utility controls, and window dragging. |
| `Shop.lua` | Armoury purchases, modifier purchases, and spawn-kit teleports. |
| `source-map.json` | Original source line ranges used when the project was split. |

## Bolter Coins option

The **Utilities** page has a **Coins** toggle and a multiplier field displayed as `[2]` by default.

- Coins is enabled by default (`CONFIG.BolterCoins = true`).
- Change the multiplier field to choose how many times `VerifyCoinHit` is fired for each qualifying coin removal. For example, `[2]` fires twice.
- The accepted multiplier range is 1–100.
- A qualifying part is a `BasePart` named `Coin` whose `Owner` attribute matches the local player's `UserId`.
- The module looks for a `Bolter` tool in the character or Backpack and a `RemoteEvent` named `VerifyCoinHit` beneath that tool.
- If the remote is temporarily unavailable, the removal is retried every 0.1 seconds for up to 30 attempts.

Use the **Coins** GUI toggle to turn the feature off or back on. The default multiplier is 2.

## Auto Refill

The **Utilities** page contains an **Auto Refill** toggle. It is enabled by default (`CONFIG.AutoRefill = true`).

The watcher checks the current character and Backpack repeatedly, so it resolves the current tool again after character changes or respawns instead of keeping a stale tool reference. It requests `PROXY.SellCharges:FireServer()` only when all of these conditions are met:

- A `Tool` named `PROXY` is found in the current character or Backpack.
- The tool's `ChargesToSell` value (or `ChargesToSell` attribute) is greater than 0.
- `LocalPlayer.leaderstats.Ammo` is at or below 98.8.
- The `SellCharges` child is a `RemoteEvent`.

The watcher checks approximately every 0.12 seconds and applies a 0.3-second firing cooldown. Use the **Auto Refill** GUI toggle to disable or re-enable it.

## Shared settings and feature toggles

`Core.lua` defines the shared `CONFIG` defaults and exposes the corresponding `...Enabled` variables to the feature modules. Keep shared variable names stable when changing a module. `UI.lua` loads after the feature modules so controls can call their functions and update those shared values.

The GUI's `General`, `Fixes`, `Shop`, and `Utilities` pages are built from `Core.lua`, `UI.lua`, and `Shop.lua`. Utilities contains Delete Fog, the Auto Refill control, Coins and its multiplier, Auto Mercy Kill, spawn-kit teleports, and the keybind reference. The keybind reference remains at the bottom of the page. Shop action rows use transparent backgrounds so the controls sit more lightly over the GUI background.

## Shop page

The **Shop** page includes an item search field at the top. Search matches both armoury item names and modifier names; matching a base item also shows its associated modifier section and upgrades. For example, searching `Jetpack` shows Jetpack and its Terminal Velocity and Aerorig upgrades.

Shop prices are displayed in the `$` format (for example, `Jetpack - $20`). Armoury and modifier purchases retain the existing two-click confirmation flow.

The modifier list includes these Akimbo upgrades:

| Base tool | Upgrade | Price |
| --- | --- | ---: |
| Akimbo | Gunslingers | $15 |
| Akimbo | Voltaic Impact | $15 |

## Maintenance notes

- Keep the module filenames and their order in `MainLoader.lua` in sync.
- Add new shared defaults to `CONFIG` in `Core.lua`; add their GUI controls in `UI.lua`.
- Put feature-specific logic in its own module where practical.
- `source-map.json` refers to line ranges from the original monolithic source. Newly added functionality does not have an original-source line range.
- Test changes only in an experience and environment you are authorized to use.

## Compatibility

Ordinary Roblox client scripts do not provide this `loadstring` + `game:HttpGet` workflow by default. The loader assumes an environment that supports `loadstring`, `setfenv`, and `game:HttpGet`. For a normal Roblox Studio project, use `ModuleScript` objects and `require()` instead.

Client-side remote calls are still subject to the experience's server-side validation. This modular client does not change server authority or guarantee that a remote request will be accepted.
