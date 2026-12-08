## Who plays: 1 to 4 players, each with a name, a face and a start place,
## and the game mode for everyone (the full trip or the quick game). The
## route is picked later, at the fork. "Arrancar" leaves the race in
## Match.next and opens the departure.
class_name SetupView
extends Control

## Scene the back button returns to
const MAIN_SCENE := "res://game/main.tscn"
## Scene of the departure, before the race
const DEPARTURE_SCENE := "res://game/play/departure_view.tscn"
## Fewest and most players
const MIN_PLAYERS := 1
const MAX_PLAYERS := 4
## Text of each game mode button
const MODE_NAMES: Dictionary[String, String] = {
	BoardBuilder.FULL: "Viaje completo",
	BoardBuilder.QUICK: "Juego rápido",
}

## Chosen game mode, one of BoardBuilder.MODES
var mode := BoardBuilder.FULL

var _starts: Array[StartPlace] = []
var _photos: Array[String] = []


func _ready() -> void:
	_starts = StartPlace.load_all()
	_photos = Faces.photos()
	(%Less as Button).pressed.connect(func() -> void: set_player_count(player_count() - 1))
	(%More as Button).pressed.connect(func() -> void: set_player_count(player_count() + 1))
	(%Back as Button).pressed.connect(func() -> void: get_tree().change_scene_to_file(MAIN_SCENE))
	(%Start as Button).pressed.connect(_on_start_pressed)
	_build_modes()
	set_player_count(2)


## Number of players chosen
func player_count() -> int:
	return %Rows.get_child_count()


## Adds or takes away player rows, keeping the choices of the ones left
func set_player_count(count: int) -> void:
	count = clampi(count, MIN_PLAYERS, MAX_PLAYERS)
	var rows := %Rows
	while rows.get_child_count() > count:
		var last := rows.get_child(rows.get_child_count() - 1)
		rows.remove_child(last)
		last.queue_free()
	while rows.get_child_count() < count:
		var row := PlayerRow.new()
		rows.add_child(row)
		row.setup(rows.get_child_count() - 1, _starts, _photos)
	(%Count as Label).text = str(count)
	(%Less as Button).disabled = count <= MIN_PLAYERS
	(%More as Button).disabled = count >= MAX_PLAYERS


## Picks a game mode and presses its button
func set_mode(p_mode: String) -> void:
	if p_mode not in BoardBuilder.MODES:
		return
	mode = p_mode
	for button: Node in %Modes.get_children():
		(button as Button).set_pressed_no_signal(button.get_meta("mode", "") == mode)


## The players as chosen, in turn order
func chosen_players() -> Array[Player]:
	var players: Array[Player] = []
	for row: Node in %Rows.get_children():
		players.append((row as PlayerRow).to_player())
	return players


## The race as chosen: the players and the boards of the mode, or null (and
## reported) when the boards don't load
func make_race() -> Match:
	var boards := BoardBuilder.load_boards(InventedStops.DIRS, mode)
	if boards.is_empty():
		push_error("No boards for the race")
		return null
	return Match.create(chosen_players(), null, null, boards)


func _build_modes() -> void:
	var group := ButtonGroup.new()
	for id: String in BoardBuilder.MODES:
		var button := Button.new()
		button.text = MODE_NAMES.get(id, id)
		button.toggle_mode = true
		button.button_group = group
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 64
		button.set_meta("mode", id)
		button.pressed.connect(set_mode.bind(id))
		%Modes.add_child(button)
	set_mode(mode)


func _on_start_pressed() -> void:
	var race := make_race()
	if race == null:
		return
	Match.next = race
	get_tree().change_scene_to_file(DEPARTURE_SCENE)
