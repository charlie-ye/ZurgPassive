# Changelog

## 3.1.0 — current

- Poll interval raised 1.5 s → 3 s, safety-net scan 6 s → 15 s (lower runtime cost,
  same behaviour in practice)
- Logging de-duplicated: the safety-net scan only reports when the instance count
  changes, no more per-actor spam
- One-shot `ACTIVE` confirmation line on the first Zurg handled, so users can tell
  at a glance whether the mod engaged
- Comments and version string cleaned up for public release

## 3.0.0

- **Crash fix.** Removed all object-pointer field access. Writing
  `LockedOnThisTarget` / `AttackTargetActor` (`TObjectPtr` on UE4.27) through the
  UE4SS Lua bindings hard-crashes the process; two crash dumps were captured before
  the cause was confirmed.
- Rewritten around two verified-safe operations instead: Pawn collision channel set
  to `Ignore`, and `m_initialSwarmState = 14` (`ZurgState_None`).
- `F7` enable/disable and `F9` hard-freeze keybinds.

## 2.0.0

- First version built on real data: field names and offsets taken from a live
  property dump of the running game (`LockedOnThisTarget` @0x0520,
  `m_initialSwarmState` @0x02E8, `m_currentState` @0x0378,
  `m_cachedPlayerCatPawn` @0x0338, `AttackTargetActor` @0x06D8).
- Full `EZurgState` enum extracted; `ZurgState_None` confirmed as 14.
- Superseded — this approach is what crashed the game.

## 1.0.0

- Initial attempt using guessed field names. Never worked; kept only as history.
- During this phase the shipping executable was confirmed to be SteamStub-wrapped
  (`.text` entropy 8.000, `.bind` section present), which is why UE4SS signature
  scanning fails on the retail build and why an unpacked executable is required.
