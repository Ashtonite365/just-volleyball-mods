> **This does not affect regular online play.** Gameplay mods are automatically disabled in Ranked and unmodded/official public lobbies.

# Just Volleyball Mods — Public Documentation

> **IMPORTANT — THIS DOES NOT AFFECT REGULAR ONLINE PLAY**
>
> Just Volleyball Mods is built to respect online fair play and Just Volleyball's Terms of Service:
> - **Ranked is completely locked out:** Full Core blocks Ranked outright. Only Vanilla+ can access Ranked, and Vanilla+ blocks every other DLL and every script mod—so nothing can run in Ranked other than built-in translations and safe QoL features like keybinds.
> - **No regular online gameplay mods:** Gameplay mods are automatically disabled in regular or unmodded public lobbies and never affect gameplay when an unmodded player is in the lobby. Modded lobby hosts can optionally enable auto-kick for unmodded players who join so modded sessions stay cleanly separated.
> - **Moderation is completely blocked off:** Not a single mod is able to access, touch, bypass, or alter game moderation—ever.
> - **Progression stays untouched:** Mods cannot change your XP, level, or stats.
> - **Where mods work:** Gameplay mods run only in offline play, practice, and private lobbies where every player is modded.

---

## Documentation Map

| Guide | Who It's For | What's Inside |
|---|---|---|
| **[Beginner Guide](BEGINNER-GUIDE.md)** | New modders & friends making small script mods | Folder layout, `mod.json` basics (required + optional dependencies & version ranges), starter API calls, and runnable examples |
| **[Advanced Reference](ADVANCED-REFERENCE.md)** | Experienced modders | Exhaustive reference of every public API surface, lifecycle/hook order, dependency-scoped file reading, overrides & priority, menu layout, custom canvas drawing, physics/shots & mid-match lock, lobby/config/resource sync, and error codes |
| **[What Works Where](WHAT-WORKS-WHERE.md)** | Players & mod authors | Full matrix comparing Full Core, Vanilla+, Dev Build, Ranked, Unmodded Public Lobbies, Private Modded Lobbies, and Offline/Practice, plus the staged unsigned-mod rollout policy |
| **[Standalone Example Mod](../beginner-example-mod/README.md)** | Anyone getting started | Copy-pasteable standalone `mod.json` + `mod.gd` outside Core showing registration, events, optional dependencies, and safe file reading |

---

## Topic Jump Links

- [How Dependencies Work (required, optional, version constraints, overrides)](ADVANCED-REFERENCE.md#1-dependencies-optional-dependencies--overrides)
- [How File Read/Write Works (own folder + dependency-scoped cross-mod access)](ADVANCED-REFERENCE.md#2-per-mod-file-access--sandboxed-data)
- [How the Resource Loader Engine Works (textures, GLB models, sounds, courts)](ADVANCED-REFERENCE.md#3-resource-loader-textures-models-courts--sounds)
- [Menus & Movable Layout](ADVANCED-REFERENCE.md#4-menus--movable-layout)
- [Custom Canvas Drawing](ADVANCED-REFERENCE.md#5-custom-canvas-drawing)
- [Physics, Custom Shots & Mid-Match Lock](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock)
- [Lobby Sync, Config Sync, Resource Union Diff & Unmodded-Player Rules](ADVANCED-REFERENCE.md#7-lobby-sync-config-sync-resource-diff--unmodded-players)
- [Error Codes & Sanitized Crash Blame](ADVANCED-REFERENCE.md#8-fault-isolation-error-codes--crash-blame)
- [What Works Where (Full Core vs Vanilla+ vs Ranked)](WHAT-WORKS-WHERE.md#what-works-where-matrix)

---

## Alphabetical A–Z API Call Index

Every public method exposed on the `JVModAPI` singleton, in alphabetical order:

| API Call | Summary | Full Section |
|---|---|---|
| `audio_apply_pack(mod, stage_id)` | Apply a staged audio replacement pack to game sounds | [Audio & Sounds](ADVANCED-REFERENCE.md#3-resource-loader-textures-models-courts--sounds) |
| `audio_bus_restore(mod, bus)` | Restore an audio bus to its stock volume/mute state | [Audio & Sounds](ADVANCED-REFERENCE.md#3-resource-loader-textures-models-courts--sounds) |
| `audio_bus_set(mod, bus, prop, value)` | Set a local audio bus property (`volume_db`, `mute`, `solo`, `bypass_effects`) | [Audio & Sounds](ADVANCED-REFERENCE.md#3-resource-loader-textures-models-courts--sounds) |
| `audio_buses(mod)` | List available local audio bus names | [Audio & Sounds](ADVANCED-REFERENCE.md#3-resource-loader-textures-models-courts--sounds) |
| `audio_list(mod)` | List native and mod-registered sound IDs | [Audio & Sounds](ADVANCED-REFERENCE.md#3-resource-loader-textures-models-courts--sounds) |
| `audio_play(mod, sound_id)` | Play a sound by ID locally | [Audio & Sounds](ADVANCED-REFERENCE.md#3-resource-loader-textures-models-courts--sounds) |
| `audio_play_at(mod, sound_id, pos)` | Play a positional 3D sound at world position `pos` | [Audio & Sounds](ADVANCED-REFERENCE.md#3-resource-loader-textures-models-courts--sounds) |
| `ball_telemetry(mod)` | Read-only live ball data for every ball (`index`, `position`, `velocity`, `speed`, `altitude`, `airborne`) | [Ball Telemetry](ADVANCED-REFERENCE.md#9-ball-telemetry-read-only-ball-speed-velocity-position--altitude) |
| `ball_telemetry_get(mod, index)` | Read-only live data for one ball, or an empty Dictionary if out of range | [Ball Telemetry](ADVANCED-REFERENCE.md#9-ball-telemetry-read-only-ball-speed-velocity-position--altitude) |
| `cosmetics_apply(mod)` | Re-apply active cosmetic/resource selections | [Resource Loader](ADVANCED-REFERENCE.md#3-resource-loader-textures-models-courts--sounds) |
| `court_env_load(mod, pack_id)` | Load a court environment pack by ID | [Resource Loader](ADVANCED-REFERENCE.md#3-resource-loader-textures-models-courts--sounds) |
| `game_access_declare(mod, spec)` | Declare allowlisted game properties/signals/methods a mod reads | [Beginner Guide](BEGINNER-GUIDE.md#4-common-api-calls) |
| `game_method_call(mod, handle, method, args)` | Call an allowlisted method on a declared game handle | [Advanced Reference](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `game_prop_read(mod, handle, prop)` | Read an allowlisted property on a declared game handle | [Advanced Reference](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `game_prop_write(mod, handle, prop, val)` | Write an allowlisted property (gated by lobby & mid-match rules) | [Advanced Reference](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `game_signal_events(mod, handle, sig)` | Poll queued events from a watched game signal | [Beginner Guide](BEGINNER-GUIDE.md#4-common-api-calls) |
| `game_signal_watch(mod, handle, sig)` | Subscribe to an allowlisted game signal on a handle | [Beginner Guide](BEGINNER-GUIDE.md#4-common-api-calls) |
| `get_mode()` | Return current session mode (`menu`, `practice`, `offline`, `LAN`, `private`, `friends`, `public`, `ranked`) | [What Works Where](WHAT-WORKS-WHERE.md#what-works-where-matrix) |
| `get_status()` | Return structured Core gate & session status dictionary | [Lobby Sync](ADVANCED-REFERENCE.md#7-lobby-sync-config-sync-resource-diff--unmodded-players) |
| `goofy_clear_override(mod)` | Clear your mod's ball-physics override layer (locked mid-match) | [Physics & Mid-Match Lock](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `goofy_layers(mod)` | Inspect active physics override layers | [Physics & Mid-Match Lock](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `goofy_pack_apply(mod, map, params, ver)` | Apply a court pack's physics layer (locked mid-match) | [Physics & Mid-Match Lock](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `goofy_params(mod)` | Read effective ball/player physics parameter values | [Physics & Mid-Match Lock](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `goofy_player_clear_override(mod)` | Clear your mod's player-physics override layer (locked mid-match) | [Physics & Mid-Match Lock](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `goofy_player_set_override(mod, params, prio, scope)` | Set a player-physics override layer (locked mid-match) | [Physics & Mid-Match Lock](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `goofy_set_override(mod, params, prio, scope)` | Set a ball-physics override layer (locked mid-match) | [Physics & Mid-Match Lock](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `has_mod(target_mod_id)` | Check whether a mod is currently loaded (ideal before using an optional dependency) | [Optional Dependencies](ADVANCED-REFERENCE.md#1-dependencies-optional-dependencies--overrides) |
| `is_dependency_loaded(mod_handle, target_mod_id)` | Check whether a declared required/optional dependency is active for your mod | [Optional Dependencies](ADVANCED-REFERENCE.md#1-dependencies-optional-dependencies--overrides) |
| `is_open(access)` | Check whether an access tier (`gameplay`, `cosmetic`, `local_ui`) is currently open | [Beginner Guide](BEGINNER-GUIDE.md#4-common-api-calls) |
| `list_mod_files(mod_handle, target_mod_id, rel_dir)` | List files/subfolders inside your own mod folder or a declared dependency's folder | [Per-Mod File Access](ADVANCED-REFERENCE.md#2-per-mod-file-access--sandboxed-data) |
| `load_config(mod, category)` | Load your mod's scoped config dictionary (stored separate from game saves) | [Config Sync](ADVANCED-REFERENCE.md#7-lobby-sync-config-sync-resource-diff--unmodded-players) |
| `lobby_auto_kick_unmodded_get()` | Check whether the host's auto-kick-unmodded lobby option is enabled | [Unmodded-Player Rules](ADVANCED-REFERENCE.md#7-lobby-sync-config-sync-resource-diff--unmodded-players) |
| `lobby_auto_kick_unmodded_set(on)` | Toggle host auto-kick for unmodded joiners (`"Unmodded client"`) | [Unmodded-Player Rules](ADVANCED-REFERENCE.md#7-lobby-sync-config-sync-resource-diff--unmodded-players) |
| `lobby_resource_union()` | Return the host-reconciled total union of equipped resources across the lobby | [Resource Union Diff](ADVANCED-REFERENCE.md#7-lobby-sync-config-sync-resource-diff--unmodded-players) |
| `menu_modal_begin(mod)` / `menu_modal_end(mod)` | Hold/release the menu modal slot while your custom overlay is open | [Menus & Layout](ADVANCED-REFERENCE.md#4-menus--movable-layout) |
| `missing_mods_for(peer_id)` | Return mods `peer_id` is missing compared to the host | [Host-Diff Mod List](ADVANCED-REFERENCE.md#7-lobby-sync-config-sync-resource-diff--unmodded-players) |
| `missing_resources_for(peer_id)` | Return resources `peer_id` is missing from the lobby's total union | [Resource Union Diff](ADVANCED-REFERENCE.md#7-lobby-sync-config-sync-resource-diff--unmodded-players) |
| `model_apply(mod, model_id)` | Apply a loaded GLB character model pack by ID | [Resource Loader](ADVANCED-REFERENCE.md#3-resource-loader-textures-models-courts--sounds) |
| `node_create(mod, class_name)` | Create an allowlisted UI/scene node owned by your mod | [Menus & Layout](ADVANCED-REFERENCE.md#4-menus--movable-layout) |
| `node_find_by_script_class(mod, cls)` | Find game node handles matching a script class | [Beginner Guide](BEGINNER-GUIDE.md#4-common-api-calls) |
| `node_scene_root(mod)` | Get handle to the current scene root | [Beginner Guide](BEGINNER-GUIDE.md#4-common-api-calls) |
| `packs_list(mod, kind)` | List installed resource packs by kind (`stage`, `ball`, `skin`, `model`, `ui`, `sound`) | [Resource Loader](ADVANCED-REFERENCE.md#3-resource-loader-textures-models-courts--sounds) |
| `packs_rescan(mod)` | Rescan resource packs on disk | [Resource Loader](ADVANCED-REFERENCE.md#3-resource-loader-textures-models-courts--sounds) |
| `player_consts_get(mod)` | Read effective player physics constants | [Physics & Mid-Match Lock](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `player_consts_locked(mod)` | Check whether player constants are currently mid-match locked | [Physics & Mid-Match Lock](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `player_consts_reset(mod, name)` | Reset a player constant to stock (locked mid-match) | [Physics & Mid-Match Lock](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `player_consts_set(mod, name, value)` | Set a player constant (locked mid-match) | [Physics & Mid-Match Lock](ADVANCED-REFERENCE.md#6-physics-custom-shots--hard-mid-match-lock) |
| `read_mod_file(mod_handle, target_mod_id, rel_path)` | Read a file inside your own mod folder or a declared dependency's folder (read-only) | [Per-Mod File Access](ADVANCED-REFERENCE.md#2-per-mod-file-access--sandboxed-data) |
| `register_mod(name, version, caps)` | Register your mod and declare the capabilities it uses | [Beginner Guide](BEGINNER-GUIDE.md#4-common-api-calls) |
| `state_get(mod, key)` / `state_set(mod, key, val)` | Read/write persistent per-mod state (stored separately from game saves) | [Per-Mod File Access](ADVANCED-REFERENCE.md#2-per-mod-file-access--sandboxed-data) |
| `subscribe(mod, event_name)` | Subscribe to Core events (`access_changed`, `scene_changed`, `rally_event`, `match_event`, `lobby_event`) | [Beginner Guide](BEGINNER-GUIDE.md#4-common-api-calls) |
| `ui_controls_at(mod, pos)` | Find menu controls under screen coordinate `pos` | [Menus & Layout](ADVANCED-REFERENCE.md#4-menus--movable-layout) |
| `ui_restore(mod, handle)` | Restore a moved/edited menu control to its vanilla baseline | [Menus & Layout](ADVANCED-REFERENCE.md#4-menus--movable-layout) |
| `ui_set_global_position(mod, handle, pos)` | Move a menu control cleanly within the menu-indexed layout | [Menus & Layout](ADVANCED-REFERENCE.md#4-menus--movable-layout) |
