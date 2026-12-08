## Headless smoke test: runs each scene for a number of frames, then quits
## cleanly, for verify to grep its log for errors:
##   godot --headless --path . res://tools/smoke/smoke.tscn -- 120
extends Node

## Scenes played, one after the other
const SCENES: Array[String] = ["res://game/main.tscn", "res://game/play/setup_view.tscn", "res://game/play/departure_view.tscn", "res://game/map/map_view.tscn", "res://game/play/game_view.tscn"]
## Frames played per scene when no number is given
const FRAMES := 120


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var frames := int(args[0]) if not args.is_empty() else FRAMES
	for path in SCENES:
		var scene := (load(path) as PackedScene).instantiate()
		add_child(scene)
		for _frame in frames:
			await get_tree().process_frame
		scene.queue_free()
		await get_tree().process_frame
	print("SMOKE OK")
	get_tree().quit()
