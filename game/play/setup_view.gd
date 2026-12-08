## Who plays: 1 to 4 players, each with a name, a face, a route and a start
## place. The train shows up greyed out with its cancelled stamp. "Arrancar"
## leaves the race in Match.next and opens the departure.
class_name SetupView
extends Control

## Scene the back button returns to
const MAIN_SCENE := "res://game/main.tscn"
## Scene of the departure, before the race
const DEPARTURE_SCENE := "res://game/play/departure_view.tscn"
## Train route file, shown but not playable
const TRAIN_PATH := "res://content/routes/tren.json"
## Fewest and most players
const MIN_PLAYERS := 1
const MAX_PLAYERS := 4

## Board of each route, by id
var boards: Dictionary[String, Board] = {}

var _route_names: Dictionary[String, String] = {}
var _starts: Array[StartPlace] = []
var _photos: Array[String] = []


func _ready() -> void:
	for route_id in BoardBuilder.route_ids():
		var board := BoardBuilder.load_board(route_id)
		if board != null:
			boards[route_id] = board
			_route_names[route_id] = board.route.name
	_starts = StartPlace.load_all()
	_photos = Faces.photos()
	(%Less as Button).pressed.connect(func() -> void: set_player_count(player_count() - 1))
	(%More as Button).pressed.connect(func() -> void: set_player_count(player_count() + 1))
	(%Back as Button).pressed.connect(func() -> void: get_tree().change_scene_to_file(MAIN_SCENE))
	(%Start as Button).pressed.connect(_on_start_pressed)
	_show_train()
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
		row.setup(rows.get_child_count() - 1, _route_names, _starts, _photos)
	(%Count as Label).text = str(count)
	(%Less as Button).disabled = count <= MIN_PLAYERS
	(%More as Button).disabled = count >= MAX_PLAYERS


## The players as chosen, in turn order
func chosen_players() -> Array[Player]:
	var players: Array[Player] = []
	for row: Node in %Rows.get_children():
		players.append((row as PlayerRow).to_player(boards))
	return players


## Day/month/year of an ISO date, like 1/4/2025
static func short_date(iso: String) -> String:
	var parts := iso.split("-")
	if parts.size() != 3:
		return iso
	return "%d/%d/%s" % [int(parts[2]), int(parts[1]), parts[0]]


func _show_train() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(TRAIN_PATH))
	if not data is Dictionary:
		%Train.visible = false
		return
	var train := data as Dictionary
	(%TrainName as Label).text = str(train.get("name", "Tren"))
	var dates: Variant = train.get("dates", {})
	if dates is Dictionary:
		(%TrainDates as Label).text = "Suspendido el %s, cancelado el %s" % [
			short_date(str((dates as Dictionary).get("suspended_from", ""))),
			short_date(str((dates as Dictionary).get("cancellation_reported", ""))),
		]


func _on_start_pressed() -> void:
	var players := chosen_players()
	for player in players:
		if player.board == null:
			push_error("No board for a player's route")
			return
	Match.next = Match.create(players)
	get_tree().change_scene_to_file(DEPARTURE_SCENE)
