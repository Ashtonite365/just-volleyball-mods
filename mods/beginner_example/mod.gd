extends Node

const MOD_ID := "hello_volleyball"
var _handle := ""

# Core automatically passes a non-spoofable mod handle at load time.
func _jv_set_mod_handle(h: String) -> void:
	_handle = h

func _ready() -> void:
	var api = Engine.get_singleton("JVModAPI")
	if api == null:
		return
	api.register_mod(MOD_ID, "1.0.0", ["gate.mode", "events.rally"])
	api.subscribe(MOD_ID, "rally_event")

	# Read our own mod data file safely via Core
	var res: Dictionary = api.read_mod_file(_handle, MOD_ID, "data/greetings.txt")
	if res.get("ok", false):
		print("[hello_volleyball] ", String(res["content"]).strip_edges())

	# Optional dependency check: never required, cleanly detected if installed
	if api.is_dependency_loaded(_handle, "shots"):
		print("[hello_volleyball] Optional 'shots' mod is loaded!")
	else:
		print("[hello_volleyball] Running standalone (optional 'shots' not installed).")
