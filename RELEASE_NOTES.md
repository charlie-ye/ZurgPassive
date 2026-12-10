## ZurgPassive v3.1.0

Zurgs can no longer detect, collide with, or grab the cat. Achievements stay intact.

### Assets

| File | Size | Contents |
|---|---|---|
| `ZurgPassive-3.1.0-full.zip` | 8.4 MB | **Recommended.** UE4SS 4.0.0-39 (MIT) + mod + `安装到Stray.bat` + `卸载.bat` + docs |
| `ZurgPassive-3.1.0.zip` | 13 KB | UE4SS already installed? Script, `mods.txt` and docs only |

Neither archive contains a single game file. The mod itself is MIT.

### What changed in 3.1.0

- Poll interval 1.5 s → 3 s, safety-net scan 6 s → 15 s (lower runtime cost, same behaviour)
- Log de-duplication: the scan only reports when the instance count changes
- One-shot `ACTIVE` confirmation line on the first Zurg handled
- Comments and version string cleaned up for public release

### Install in short

```
<Win64> = <Stray>\Hk_project\Binaries\Win64
```

1. UE4SS into `<Win64>` (`dwmapi.dll` + `ue4ss\`)
2. `<Win64>\ue4ss\UE4SS-settings.ini` → `[EngineVersionOverride]` `MajorVersion = 4`, `MinorVersion = 27`
3. `ZurgPassive\` → `<Win64>\ue4ss\Mods\`
4. `mods.txt` → add `ZurgPassive : 1`
5. Launch, then check `<Win64>\ue4ss\UE4SS.log` for `ZurgPassive v3.1.0 loaded`

Keys: `F7` toggle, `F9` freeze Zurg tick.

### ⚠ Requirement: unpacked executable

The retail Steam build's shipping executable is SteamStub-wrapped (`.text` entropy 8.000, `.bind` present). UE4SS signature scanning cannot work against ciphertext, so **the mod requires an unpacked `Stray-Win64-Shipping.exe`**. No UE4SS build avoids this — v3.0.1 and v4.0.0-39 were both tested. This release ships no game files; supply your own and keep the original backed up. Leave `steam_api64.dll` untouched so achievements keep working.

### Achievements

- **Catch Me If You Can** — grab chain severed at the collision layer, condition holds by construction
- **Pacifist** — health, damage, death and destruction logic untouched; UV lamps still kill Zurgs

### Under the hood

Two writes per Zurg every 3 s: `SetCollisionResponseToChannel(ECC_Pawn, Ignore)` and `m_initialSwarmState = 14` (`ZurgState_None`). Zero object-pointer access — `TObjectPtr` writes through UE4SS 4.0 on UE4.27 hard-crash the process (reproduced twice during development).

Full technical notes, field offsets and the enum dump reference are in the [README](https://github.com/charlie-ye/ZurgPassive#readme).
