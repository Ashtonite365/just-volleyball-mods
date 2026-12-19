# Beginner Guide — Making Your First Just Volleyball Mod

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
- [1. What You Need](#1-what-you-need)
- [2. Mod Folder Structure](#2-mod-folder-structure)
- [3. Writing `mod.json` (Dependencies & Versions)](#3-writing-modjson-dependencies--versions)
- [4. Common API Calls](#4-common-api-calls)
- [5. Starter Script Example](#5-starter-script-example)
- [6. Showing Ball Speed & Altitude (Read-Only)](#6-showing-ball-speed--altitude-read-only)
- [7. Where to Go Next](#7-where-to-go-next)

---

## 1. What You Need

Script mods are written in standard GDScript (`mod.gd`) paired with a small manifest (`mod.json`).
At launch, unsigned script mods run in the **Dev Build** so you can build and test safely with friends in private/friends-only lobbies or offline practice. (See [What Works Where](WHAT-WORKS-WHERE.md#staged-unsigned-mod-rollout-policy).)

---

## 2. Mod Folder Structure

Place your mod in its own folder under `mods/api_mods/<your_mod_id>/`:

```text
mods/api_mods/hello_volleyball/
├── mod.json          # Mod name, version, and dependencies
├── mod.gd            # Your mod script (must extend Node)
└── data/
    └── greetings.txt # Optional data files your mod reads through Core
```

---

## 3. Writing `mod.json` (Dependencies & Versions)

Every mod has a `mod.json` describing its ID, display name, version, and any other mods it depends on:

```json
{
  "id": "hello_volleyball",
  "name": "Hello Volleyball",
  "version": "1.0.0",
  "enabled": true,
  "dependencies": {
    "core": ">=2.0.0"
  },
  "optional_dependencies": {
    "shots": ">=1.0.0"
  },
  "readable_paths": ["data"]
}
```

- **`dependencies` (required):** If a required dependency is missing or its version doesn't match (supports exact `"1.2.0"`, lower/upper bounds `">=1.0.0"`, `"<2.0.0"`, or ranges `">=1.0.0, <2.0.0"`), Core refuses to load your mod and automatically shows the missing dependency on the **Unavailable Dependencies** tab of the startup notice.
- **`optional_dependencies`:** If an optional dependency is missing, your mod still loads normally. If it IS installed and matches the version range, Core loads your mod after it and lets you read its files! (You can also mark an entry inside `dependencies` as `{ "version": ">=1.0.0", "optional": true }`.)
- **`readable_paths` (optional):** Lists which subfolders/files inside your mod folder other dependent mods are allowed to read (read-only).

---

## 4. Common API Calls

All mod interactions go through the `JVModAPI` singleton:

- `var api = Engine.get_singleton("JVModAPI")`
- `api.register_mod(id, version, caps)` — Register your mod and declare the capabilities you need (for example `["gate.mode", "events.rally"]`).
- `api.is_open("gameplay")` / `api.get_mode()` — Check whether gameplay changes are allowed in the current mode.
- `api.subscribe(id, "rally_event")` — Listen for game events such as rallies, matches, or lobby changes.
- `api.has_mod("shots")` / `api.is_dependency_loaded(mod_handle, "shots")` — Check if an optional dependency is active.
- `api.read_mod_file(mod_handle, target_mod_id, rel_path)` — Safely read a file from your own folder or a declared dependency's folder.
- `api.load_config(id, category)` & `api.state_get / state_set` — Store your mod's settings separately from the player's game save.

---

## 5. Starter Script Example

See the complete, runnable standalone example in **[beginner-example-mod](../beginner-example-mod/README.md)**. Here is the core pattern:

```gdscript
extends Node

const MOD_ID := "hello_volleyball"
var _handle := ""

# Core calls this automatically at load time with your non-spoofable handle
func _jv_set_mod_handle(h: String) -> void:
    _handle = h

func _ready() -> void:
    var api = Engine.get_singleton("JVModAPI")
    if api == null:
        return
    api.register_mod(MOD_ID, "1.0.0", ["gate.mode", "events.rally"])
    api.subscribe(MOD_ID, "rally_event")

    # Read a file from our own mod folder safely
    var f: Dictionary = api.read_mod_file(_handle, MOD_ID, "data/greetings.txt")
    if f.get("ok", false):
        print("[hello_volleyball] Loaded greeting: ", f["content"].strip_edges())

    # Check if an optional dependency is installed before reading from it
    if api.is_dependency_loaded(_handle, "shots"):
        print("[hello_volleyball] Optional 'shots' integration active!")
```

---

## 6. Showing Ball Speed & Altitude (Read-Only)

`ball_telemetry_get(mod, index)` gives you live ball data as plain numbers, and it also works in regular / unmodded public lobbies. It is read-only: there is no way to change the ball through it. Declare the `ball.telemetry` capability when you register.

```gdscript
api.register_mod(MOD_ID, "1.0.0", ["ball.telemetry"])

func _process(_delta: float) -> void:
    var b: Dictionary = api.ball_telemetry_get(MOD_ID, 0)   # first ball in the scene
    if not b.is_empty():
        print("speed ", b["speed"], " m/s, altitude ", b["altitude"], " m")
```

`ball_telemetry(mod)` returns the same Dictionary for every ball. Each Dictionary has `index`, `position`, `velocity`, `speed`, `altitude` and `airborne`. See [Ball Telemetry](ADVANCED-REFERENCE.md#9-ball-telemetry-read-only-ball-speed-velocity-position--altitude).

---

## 7. Where to Go Next

- Ready for every public API surface, overrides, custom canvas drawing, physics/shot locking, and lobby sync? Jump to the **[Advanced Reference](ADVANCED-REFERENCE.md)**.
- Want to look up a single function fast? Use the **[Alphabetical A–Z API Call Index](README.md#alphabetical-az-api-call-index)**.
