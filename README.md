# ZurgPassive

**A Stray (UE4.27) UE4SS Lua mod that makes every Zurg harmless — they can no longer detect, collide with, or grab the cat, while both Zurg-related achievements stay obtainable.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Game](https://img.shields.io/badge/Game-Stray%20(PC)-black)](https://store.steampowered.com/app/1332010/)
[![Engine](https://img.shields.io/badge/Engine-UE%204.27.2-lightgrey)]()

---

## What it does

Zurgs still spawn, still walk their patrol routes on the ground, still animate, and still die to UV lamps exactly as before. They simply can never lock on to, touch, or grab the player cat.

Nothing on disk is modified. Everything is applied at runtime through the UE4SS Lua VM, and it is fully reversible with one key press.

| Behaviour | Vanilla | With ZurgPassive |
|---|---|---|
| Zurg detects / chases the cat | yes | state forced to `None`, hive never arms itself |
| Zurg body contacts the cat | yes | Pawn collision channel = `Ignore` |
| Zurg can grab / kill the cat | yes | grab chain has no contact source |
| Zurg walks on the floor normally | yes | **unchanged** |
| Zurg dies to UV lamps | yes | **unchanged** |
| Zurg visible / animated | yes | **unchanged** |

It does **not** delete Zurgs, teleport them, stop their animation, or touch health / death logic.

## Download

Grab a build from [**Releases**](../../releases/latest):

| Package | Size | When to use |
|---|---|---|
| `ZurgPassive-<ver>-full.zip` | ~8.4 MB | Recommended. Bundles UE4SS 4.0.0-39 plus installers and docs |
| `ZurgPassive-<ver>.zip` | ~13 KB | You already have UE4SS installed — Lua script, `mods.txt`, docs only |

Neither package contains a single game file.

> **Licensing note:** the mod itself is MIT (see [LICENSE](LICENSE)). The full package redistributes **UE4SS**, which is MIT and belongs to its own authors — its license text is reproduced in [`docs/UE4SS-LICENSE.txt`](docs/UE4SS-LICENSE.txt).

## Requirements

- **Stray**, PC build, Unreal Engine **4.27.2**, project `Hk_project`
- **UE4SS 4.0.0-39 (experimental)** — [UE4SS-RE/RE-UE4SS](https://github.com/UE4SS-RE/RE-UE4SS), release tag `experimental-latest`
- An **unpacked `Stray-Win64-Shipping.exe`** — read the next section, this one is mandatory

### ⚠ The executable must be unpacked

The retail Steam build ships its shipping executable wrapped in **SteamStub**. Measured on the retail file: the `.text` section has an entropy of **8.000** (i.e. fully encrypted) and a SteamStub `.bind` section is present.

UE4SS locates engine structures by pattern-scanning the executable image. When the code section is ciphertext on disk, **every scan fails** — the log ends with `Scan failed` for all signatures and the Lua VM never starts.

This is not a bug in this mod, and no UE4SS build avoids it. Both v3.0.1 and v4.0.0-39 were tested here: both fail on the wrapped executable, both succeed on an unpacked one (entropy drops to ~6.7 and `GUObjectArray` resolves on the first attempt).

**So: run this mod against an unpacked copy of the shipping executable.** This repository distributes **no game files** — you supply your own and keep the original backed up. Do not touch `steam_api64.dll`; Steamworks and achievements go through it.

If your copy is already unpacked (GOG builds, some regional builds), skip this step.

## Installation

```
<Stray> = your install root, e.g. D:\SteamLibrary\steamapps\common\Stray
<Win64> = <Stray>\Hk_project\Binaries\Win64
```

1. **Install UE4SS** so these land in `<Win64>`:

   ```
   <Win64>\dwmapi.dll
   <Win64>\ue4ss\UE4SS.dll
   <Win64>\ue4ss\UE4SS-settings.ini
   <Win64>\ue4ss\Mods\
   ```

2. **Force the engine version** in `<Win64>\ue4ss\UE4SS-settings.ini`:

   ```ini
   [EngineVersionOverride]
   MajorVersion = 4
   MinorVersion = 27
   ```

   Leaving this blank is the number one cause of a mod that silently does nothing.

3. **Drop the mod in** so you end up with:

   ```
   <Win64>\ue4ss\Mods\ZurgPassive\scripts\main.lua
   ```

4. **Enable it** — append to `<Win64>\ue4ss\Mods\mods.txt`:

   ```
   ZurgPassive : 1
   ```

   Or overwrite `mods.txt` with the one in this repo.

5. **Verify** — launch the game and open `<Win64>\ue4ss\UE4SS.log`:

   ```
   [ZurgPassive]  ZurgPassive v3.1.0 loaded
   ```

   Then, in a Zurg area:

   ```
   [ZurgPassive] Zurg class detected: BP_ZurgPawnSlave_C
   [ZurgPassive] ACTIVE -- the cat can no longer be grabbed
   ```

   No such lines means it is not loading — recheck steps 1 and 2.

### From this repository (no build step)

It is plain Lua. Copy `mod/ZurgPassive/` into `<Win64>\ue4ss\Mods\`, then follow steps 2–4.

## Keys

| Key | Action |
|---|---|
| `F7` | Enable / disable the mod live |
| `F9` | Additionally freeze Zurg actor tick — stronger, but scripted chase segments expect the Zurg to keep moving, so leave it off unless you need it |

## Achievements

Both Zurg-related achievements stay obtainable — this was a hard design constraint, not an afterthought.

- **Catch Me If You Can** — finish the sewer chase without being caught. The grab chain is severed at the collision layer, so the condition holds. (Suppressing Zurg aggression is in fact the standard way people earn this one.)
- **Pacifist** — kill no Zurgs. This mod never touches health, damage, death handling or actor destruction, and UV lamps still kill Zurgs exactly as before.

`steam_api64.dll` is never touched, so stat and achievement submission are unaffected.

## How it works

Two writes per Zurg, re-applied every 3 seconds:

1. `RootComponent:SetCollisionResponseToChannel(ECC_Pawn, Ignore)`
   Kills contact generation between the Zurg and any Pawn, so grab and attack traces have nothing to originate from. World-static collision is untouched, which is why the Zurg keeps standing on the ground instead of being dropped out of the world and destroyed by the engine.
2. `m_initialSwarmState = 14` (`EZurgState::ZurgState_None`)
   Enum field, `uint8` underneath. Stops the swarm from self-arming into `Chasing` / `Attacking`.

**What it deliberately does NOT do:** write `LockedOnThisTarget` (`0x0520`) or `AttackTargetActor` (`0x06D8`). Those are `TObjectPtr` (`FObjectPtrProperty`) on UE4.27, and UE4SS 4.0.0-39 supports that property type incompletely — reading or writing them through the Lua bindings hard-crashes the process (reproduced twice during development, crash dumps on record). This mod contains **zero** object-pointer access as a result.

Field names and offsets were obtained from a live property dump of the running game, not from guesswork:

| Class | Field | Type | Offset |
|---|---|---|---|
| `BP_ZurgPawn_Leader_C` | `LockedOnThisTarget` | ObjectProperty | `0x0520` |
| `ZurgPawnLeader` | `m_initialSwarmState` | EnumProperty | `0x02E8` |
| `ZurgPawnLeader` | `m_currentState` | EnumProperty | `0x0378` |
| `ZurgPawnLeader` | `m_cachedPlayerCatPawn` | ObjectProperty | `0x0338` |
| `BP_ZurgPawnSlave_C` | `AttackTargetActor` | ObjectProperty | `0x06D8` |

Grab chain: `LockedOnThisTarget → Chasing → Attacking → Grabbing`. The `EZurgState` enum has 16 values; `ZurgState_None` is `14`.

## Repository layout

```
mod/ZurgPassive/scripts/main.lua   the entire mod
mods.txt                           drop-in replacement for UE4SS's mods.txt
installer/                         Windows .bat installers (auto-locate the game)
docs/nexus-description.bbcode      Nexus Mods description body (BBCode)
docs/nexus-upload-guide.md         Nexus upload checklist (Chinese)
docs/UE4SS-LICENSE.txt             UE4SS MIT license text
README_CN.md                       中文说明
```

## Uninstall

Delete `<Win64>\ue4ss\Mods\ZurgPassive\`, remove the `ZurgPassive : 1` line from `mods.txt`.
To remove UE4SS entirely, delete `<Win64>\ue4ss\` and `<Win64>\dwmapi.dll`, then restore your backup of `Stray-Win64-Shipping.exe`.

## Known issues

- **Zurg does not move at all** in some areas — that is the `F9` hard freeze. Keep it off for scripted chases.
- Other UE4SS mods for Stray are essentially nonexistent because of the DRM situation described above; if you hit a conflict it is nearly always `mods.txt` ordering.
- Crash on load with this mod enabled: set `ZurgPassive : 0`, then open an issue with the last 20 lines of `UE4SS.log`.

## Credits

- **UE4SS** — Narknon and the RE-UE4SS contributors (MIT). Bundled in the full package only, unmodified apart from the engine-version override.
- **Steamless** — atom0s, for the unpacking tooling used during development. Not redistributed here.
- Field/offset research and the Lua implementation — **WorkBuddy AI**.

## License

[MIT](LICENSE). Reuse, modify and redistribute with credit.

This project distributes no game files and never will. Adding any to a fork would be a license violation and would be taken down.
