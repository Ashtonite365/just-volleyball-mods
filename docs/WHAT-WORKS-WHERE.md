# What Works Where — Just Volleyball Mods

> **IMPORTANT — THIS DOES NOT AFFECT REGULAR ONLINE PLAY**
>
> Just Volleyball Mods is built to respect online fair play and Just Volleyball's Terms of Service:
> - **Ranked is completely locked out:** Full Core blocks Ranked outright. Only Vanilla+ can access Ranked, and Vanilla+ blocks every other DLL and every script mod—so nothing can run in Ranked other than built-in translations and safe QoL features like keybinds.
> - **No regular online gameplay mods:** Gameplay mods are automatically disabled in regular or unmodded public lobbies and never affect gameplay when an unmodded player is in the lobby. Modded lobby hosts can optionally enable auto-kick for unmodded players who join so modded sessions stay cleanly separated.
> - **Moderation is completely blocked off:** Not a single mod is able to access, touch, bypass, or alter game moderation—ever.
> - **Progression stays untouched:** Mods cannot change your XP, level, or stats.
> - **Where mods work:** Gameplay mods run only in offline play, practice, and private lobbies where every player is modded.

---

## Contents
- [What Works Where Matrix](#what-works-where-matrix)
- [Unmodded Players & Auto-Kick](#unmodded-players--auto-kick)
- [Hard Mid-Match Lock](#hard-mid-match-lock)
- [Staged Unsigned-Mod Rollout Policy](#staged-unsigned-mod-rollout-policy)

---

## What Works Where Matrix

| Mode / Context | Full Core (Modded) | Vanilla+ (`jvcore_qol`) | Dev Build (`JVM_CORE_DEV`) |
|---|---|---|---|
| **Ranked** | **Blocked outright** (Ranked cannot be entered) | **Allowed** — ONLY built-in translations and safe QoL features like keybinds run; every other DLL and every script mod is blocked | **Blocked outright** |
| **Regular / Unmodded Public Lobbies & Quick Play** | Gameplay mods **OFF**; local display/audio/cosmetic packs only | Built-in translations & safe QoL features like keybinds only | **Blocked at the network send boundary** (Public option disabled/unclickable; cannot search, host, or join public lobbies) |
| **Private / Friends-Only Lobby WITH an Unmodded Player** | Gameplay mods **OFF automatically** (zero gameplay effect while any unmodded player is present) | Built-in translations & safe QoL features like keybinds only | Gameplay mods **OFF automatically** while any unmodded player is present |
| **Private / Friends-Only All-Modded Lobby** | **All gameplay, cosmetic, audio, and UI mods ON** (host syncs gameplay configs before match start) | Built-in translations & safe QoL features like keybinds only | **All gameplay, cosmetic, audio, and UI mods ON** (friends-only / private / LAN) |
| **Offline Play & Practice** | **All gameplay, cosmetic, audio, and UI mods ON** | Built-in translations & safe QoL features like keybinds only | **All gameplay, cosmetic, audio, and UI mods ON** |
| **Moderation / XP / Level / Stats** | **Always blocked off** (no mod can ever touch them) | **Always blocked off** | **Always blocked off** |

---

## Read-Only Ball Telemetry

- Script mods and other mods can **read** live ball data (speed, velocity, position, altitude, airborne) in regular / unmodded public lobbies as well as in practice and modded lobbies, using `ball_telemetry(mod)` / `ball_telemetry_get(mod, index)` (capability `ball.telemetry`).
- This access is **read-only**: it returns plain value copies with no ball node or handle, so there is no write path to the ball. Ball physics, the trajectory solver, the landing marker, ball events and every ball write stay **off** in regular / unmodded public lobbies.
- **Ranked is unchanged:** only Vanilla+'s built-in translations and safe QoL features run there.
- Unsigned script mods currently load on the **Dev Build** only (see the rollout policy below).

---

## Unmodded Players & Auto-Kick

- Whenever **any** unmodded player is present in a lobby or match, gameplay mods are automatically disabled so unmodded players are never affected.
- In a modded custom lobby, the host can turn on the **Auto-kick unmodded** toggle. When enabled, any unmodded player who joins is automatically kicked with the reason `"Unmodded client"`, keeping custom modded lobbies cleanly separated.

---

## Hard Mid-Match Lock

- All physics settings (ball physics layers, player physics layers, player constants) and custom-shot changes (adding, editing, duplicating, deleting, toggling, or reloading shots) are **hard-locked whenever a match is in progress**.
- Edits are allowed only in the main menu, in a lobby before match start, or in practice.

---

## Staged Unsigned-Mod Rollout Policy

1. **Now / at launch:** Unsigned script mods are restricted to the **Dev Build** only. Production Full Core loads only signed first-party modules.
2. **Later (once Core's in-game blocking and allowlist are 100% verified):** Unsigned script mods may be enabled in production behind Core's strict allowlist and player approval prompt.
3. **Never in production:** Unsigned native DLLs will **never** be allowed in production.
