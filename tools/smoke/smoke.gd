## Headless smoke test: runs the main scene for a number of frames, then quits
## cleanly, for verify to grep its log for errors:
##   godot --headless --path . res://tools/smoke/smoke.tscn -- 120
extends Node

const MAIN := "res://game/main.tscn"
## Frames played when no number is given
const FRAMES := 120


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var frames := int(args[0]) if not args.is_empty() else FRAMES
	var main := (load(MAIN) as PackedScene).instantiate()
	add_child(main)
	for _frame in frames:
		await get_tree().process_frame
	main.queue_free()
	await get_tree().process_frame
	print("SMOKE OK")
	get_tree().quit()
