## Headless smoke test: runs each scene for a number of frames and checks
## the cards of content, then quits cleanly, for verify to grep its log for
## errors:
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
	_check_cards()
	print("SMOKE OK")
	get_tree().quit()


## Fails the smoke test (an ERROR in its log) for each wrong row or text of
## the cards the game carries, the family's ones included when they are
## here (not the ones downloaded on this computer, which come and go)
func _check_cards() -> void:
	var rules := CardRules.load_rules(CardRules.BUILT)
	var tile_cards := 0
	for deck_name in rules.decks:
		tile_cards += rules.decks[deck_name].size()
	print("Cards: %d tile cards, %d hand cards" % [tile_cards, rules.hand.size()])
	for problem in rules.problems():
		push_error(problem)
