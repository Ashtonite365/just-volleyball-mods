# Advanced Reference — Just Volleyball Mods Public API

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
1. [Dependencies, Optional Dependencies & Overrides](#1-dependencies-optional-dependencies--overrides)
2. [Per-Mod File Access & Sandboxed Data](#2-per-mod-file-access--sandboxed-data)
3. [Resource Loader: Textures, Models, Courts & Sounds](#3-resource-loader-textures-models-courts--sounds)
4. [Menus & Movable Layout](#4-menus--movable-layout)
5. [Custom Canvas Drawing](#5-custom-canvas-drawing)
6. [Physics, Custom Shots & Hard Mid-Match Lock](#6-physics-custom-shots--hard-mid-match-lock)
7. [Lobby Sync, Config Sync, Resource Diff & Unmodded Players](#7-lobby-sync-config-sync-resource-diff--unmodded-players)
8. [Fault Isolation, Error Codes & Crash Blame](#8-fault-isolation-error-codes--crash-blame)
9. [Ball Telemetry (Read-Only Ball Speed, Velocity, Position & Altitude)](#9-ball-telemetry-read-only-ball-speed-velocity-position--altitude)

---

## 1. Dependencies, Optional Dependencies & Overrides

### `mod.json` Manifest Schema
```json
{
  "id": "my_mod",
  "name": "My Mod",
  "version": "1.2.0",
  "enabled": true,
  "priority": 10,
  "dependencies": {
    "core": ">=2.0.0, <3.0.0",
    "base_lib": "==1.4.0",
    "optional_via_flag": { "version": ">=1.0.0", "optional": true }
  },
  "optional_dependencies": {
    "shots": ">=1.0.0"
  },
  "overrides": [
    { "target": "base_lib", "scope": "assets" }
  ],
  "readable_paths": ["presets", "assets/public.json"]
}
```

### Version Constraints
Supported operators: exact (`"1.2.3"` or `"==1.2.3"`), lower/upper bounds (`">"`, `">="`, `"<"`, `"<="`), compound ranges (`">=1.0.0, <2.0.0"` or `">=1.0.0 <2.0.0"`), and wildcard (`"*"` or `""`).

### Resolution Rules
- **Required dependencies:** If any required dependency is missing, skipped, cyclic, or fails its version constraint, the mod is refused to load and is listed on the **Unavailable Dependencies** tab of the startup notice.
- **Optional dependencies:**
  - Missing: does **not** block loading and shows no missing-dependency error.
  - Present & matching version: loads your mod after the dependency when possible and grants read-only cross-mod file access.
  - Present & failing version constraint: logs a warning, does **not** block loading, and does **not** grant cross-mod file access.
- **Runtime checks:**
  - `has_mod(target_mod_id) -> bool`
  - `is_dependency_loaded(mod_handle, target_mod_id) -> bool`
- **Priority & Overrides:**
  - Higher `priority` loads later and wins ties.
  - `overrides` declares explicit load-after ordering for another mod (`scope`: `"all"`, `"assets"`, `"menu"`, `"hooks"`, `"sounds"`, `"textures"`).
  - Protected system targets (Core, moderation, profile lockdown, Ranked wall) can **never** be overridden.

---

## 2. Per-Mod File Access & Sandboxed Data

Core binds a non-spoofable handle token (`mod_handle`) to each script mod at load time via `_jv_set_mod_handle(handle)` (also stored on node metadata `jv_mod_handle`). Callers never supply a trusted mod ID string.

### Public Methods
- `read_mod_file(mod_handle: String, target_mod_id: String, rel_path: String) -> Dictionary`
  - Returns `{"ok": true, "content": "..."}` or `{"ok": false, "code": "JVM_ERR_API_DENIED", "error": "..."}`.
  - Read limit: 2 MB per call.
- `list_mod_files(mod_handle: String, target_mod_id: String, rel_dir: String = "") -> Dictionary`
  - Returns `{"ok": true, "files": [...], "dirs": [...]}` or `{"ok": false, "error": "..."}`.
- `state_get(mod, key)` / `state_set(mod, key, val)` — Persistent per-mod state stored separately from the player's Just Volleyball save file so removing a mod never pollutes game saves.

### Isolation Rules
- **Own folder:** A mod may always read/list relative paths inside its own folder.
- **Cross-mod access (read-only):** Allowed **only** when `target_mod_id` is a resolved, loaded required or optional dependency of the calling mod. Non-dependent mods are hard-denied.
- **Declared `readable_paths`:** If the target mod specifies `readable_paths` in its `mod.json`, dependents may read only those relative paths/subfolders.
- **Strict path safety:** Rejects `..`, leading slashes, backslashes, drive letters, colons, symlinks, and any path escaping the target mod's sandboxed folder. Protected targets (Core, saves, profiles, moderation) are always denied.

---

## 3. Resource Loader: Textures, Models, Courts & Sounds

Core provides native pack and asset services for script mods:
- **Packs & Cosmetics:** `packs_list(mod, kind)`, `packs_rescan(mod)`, `cosmetics_apply(mod)`, `court_env_load(mod, pack_id)`, `model_apply(mod, model_id)`.
- **Supported asset types:** Custom textures/skins, GLB character models, court environments & skies, accessories, UI packs, and custom sounds.
- **Audio & Sound Replacement:**
  - `audio_list(mod)`, `audio_buses(mod)`, `audio_play(mod, sound_id)`, `audio_play_at(mod, sound_id, pos)`.
  - `audio_apply_pack(mod, stage_id)` / `audio_bus_restore(mod, bus)` / `audio_mix_restore_all(mod)` for replacing game sounds with mod audio files.
  - `audio_bus_set(mod, bus, prop, value)` — Supports `"volume_db"`, `"mute"`, `"solo"`, and `"bypass_effects"` on local audio buses (bus `"mute"` is explicitly permitted).
- **Performance Tweaks:** Built into Core behind a user toggle in settings.

---

## 4. Menus & Movable Layout

Core maintains a menu-indexed layout table storing both the unmodified vanilla baseline and custom overrides side-by-side per menu ID:
- **Layout queries & edits:** `ui_controls_at(mod, pos)`, `ui_set_global_position(mod, handle, pos)`, `ui_restore(mod, handle)`.
- **Stable element IDs:** Saved layouts key elements by stable IDs per menu rather than fragile node paths, and apply changes only when a menu's layout is marked dirty (zero per-frame overhead while idle).
- **Modals:** `menu_modal_begin(mod)` / `menu_modal_end(mod)` cleanly hold the menu modal slot for custom overlays.
- **Creating UI:** `node_create(mod, class_name)` creates allowlisted Controls owned by your mod.

---

## 5. Custom Canvas Drawing

Mods that need custom shapes (circles, lines, trajectory previews, or court overlays) submit declarative draw commands on Core-managed canvas controls rather than needing unrestricted engine draw hooks. All draw nodes owned by a mod are automatically torn down if the mod is disabled or encounters an error.

---

## 6. Physics, Custom Shots & Hard Mid-Match Lock

### Physics & Player Constants APIs
- **Ball physics layers:** `goofy_params(mod)`, `goofy_layers(mod)`, `goofy_set_override(mod, params, priority, scope)`, `goofy_clear_override(mod)`, `goofy_pack_apply(mod, map, params, version)`.
- **Player physics layers:** `goofy_player_set_override(mod, params, priority, scope)`, `goofy_player_clear_override(mod)`.
- **Player constants:** `player_consts_get(mod)`, `player_consts_set(mod, name, value)`, `player_consts_reset(mod, name)`, `player_consts_locked(mod)`.

### Hard Mid-Match Lock
Whenever a match is in progress (`in_match == true`, online or offline/CPU match; practice excluded):
- **ALL** physics layer edits/clears, player constant edits, and custom-shot edits/toggles/duplicates/deletes/reloads are **hard-locked** at both the API layer and the in-game UI.
- Mutations return `ok: false` with a clear lock message. Changes are permitted only in the menu, in a lobby before match start, or in practice.

---

## 7. Lobby Sync, Config Sync, Resource Diff & Unmodded Players

### Unmodded-Player Protection & Host Auto-Kick
- Gameplay mods **never** affect gameplay whenever any unmodded player is present in the lobby or match.
- Modded lobby hosts can toggle **Auto-kick unmodded** via the lobby header toggle or `lobby_auto_kick_unmodded_set(true)` (`lobby_auto_kick_unmodded_get()`). When enabled, unmodded joiners are automatically kicked with reason `"Unmodded client"`.

### Host Gameplay Config Sync
- Each mod's config (`load_config(mod, category)`) is stored separately from the player's game save.
- Gameplay-affecting configs are synced from the **host** to all modded clients before match start so every client plays with identical rules (locked mid-match).

### Host-Diff Mod List (Host Model)
- Each modded player sends their installed mods and versions to the host.
- The host diffs each player against the **host's** mod list (missing mods and version mismatches) and broadcasts the per-player diff to everyone in the lobby.
- Query via `missing_mods_for(peer_id) -> PackedStringArray`.

### Host-Reconciled Resource Diff (Union Model)
- Unlike mods, resources (equipped models, textures, courts, sounds) diff each player against the **total union** of equipped resources across **all** players in the lobby.
- Every player reports their equipped and installed resource IDs to the host; the host computes the total union, calculates what each player is missing, and broadcasts the missing-resource map to every player (recomputing whenever players join, leave, or change equipped resources).
- While a missing-resource diff is active, Core's built-in resource transfer shares missing assets under transfer caps.
- Query via `lobby_resource_union() -> PackedStringArray` and `missing_resources_for(peer_id) -> PackedStringArray`.

---

## 8. Fault Isolation, Error Codes & Crash Blame

### Public Error Codes
| Error Code | Meaning | Behavior |
|---|---|---|
| `JVM_ERR_SCRIPT_LOAD` | A script mod failed to load or does not extend `Node` | Only the offending mod is disabled; an in-game notice names the mod and error code |
| `JVM_ERR_SCRIPT_RUNTIME` | A script mod threw a runtime error during a callback | Only the offending mod is disabled and its hooks/UI nodes are torn down cleanly |
| `JVM_ERR_API_DENIED` | A mod called a disallowed surface, unauthorized cross-mod file read, or locked mid-match write | The call returns `ok: false` with `code: "JVM_ERR_API_DENIED"` and a clear reason |

### Sanitized Crash Blame
If the game experiences an unhandled native crash while a script mod is executing, Core writes a small sanitized crash blame report (`mods/logs/crash_blame.json`) containing **only**: the exception code, Core & game version, the active script mod (if any), the last few public API calls made by script mods, and the list of loaded script mods and versions. On the next launch, Core shows a one-time notice naming the mod that was running and where the report was saved, then archives the file.

---

## 9. Ball Telemetry (Read-Only Ball Speed, Velocity, Position & Altitude)

Capability: `ball.telemetry` (read-only, this PC only). Declare it in `register_mod` to use these calls.

| API Call | Returns | Description |
|---|---|---|
| `ball_telemetry(mod)` | Array of Dictionaries | One Dictionary per ball in the scene. Empty array if the call is refused or no ball is present. |
| `ball_telemetry_get(mod, index)` | Dictionary | The Dictionary for one ball (`index` = its place in `ball_telemetry(mod)`), or an empty Dictionary if `index` is out of range. |

Each ball Dictionary holds plain values only:

| Key | Type | Meaning |
|---|---|---|
| `index` | int | The ball's place in the list |
| `position` | Vector3 | World position of the ball |
| `velocity` | Vector3 | World velocity of the ball |
| `speed` | float | Length of `velocity` (metres per second) |
| `altitude` | float | Height of the ball: `position.y` (metres) |
| `airborne` | bool | `true` while the ball is off the floor |

**Read-only, with no write path.** The Dictionaries are copies of numbers and vectors. They never contain a ball node or any handle, so a mod cannot use them to move the ball, change its velocity, or change ball physics.

**Where it works:** practice, offline play, modded lobbies, and regular / unmodded public lobbies. Ball physics, the trajectory solver, the landing marker, ball events and every ball write stay modded-only in public / unmodded lobbies, exactly as before. Nothing from any mod runs in Ranked except Vanilla+'s built-in translations and safe QoL features.

HUD example (speed and altitude of the first ball on a Label you created with `node_create`):

```gdscript
var api = Engine.get_singleton("JVModAPI")
api.register_mod("ball_hud", "1.0.0", ["ball.telemetry"])

func _process(_delta: float) -> void:
    var b: Dictionary = api.ball_telemetry_get("ball_hud", 0)
    if b.is_empty():
        hud_label.text = ""
        return
    hud_label.text = "Speed %.1f m/s   Altitude %.2f m" % [b["speed"], b["altitude"]]
```

