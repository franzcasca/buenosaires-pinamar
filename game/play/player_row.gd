## One player's choices on the setup screen: name, face, route and where
## they leave from. Builds its own controls.
class_name PlayerRow
extends PanelContainer

## Height of the face button
const FACE_SIZE := 96.0

## Turn position of this player, from 0
var index := 0
## Chosen route id
var route_id := ""
## Chosen start place id
var start_id := ""

var _photos: Array[String] = []
## Index in _photos, or -1 for no photo
var _photo := -1
var _name_edit: LineEdit
var _face: FaceIcon


## Builds the row for the player at this turn position
func setup(p_index: int, route_names: Dictionary[String, String], starts: Array[StartPlace], photos: Array[String]) -> void:
	index = p_index
	_photos = photos
	_photo = index if index < photos.size() else -1
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	box.add_child(top)
	_face = FaceIcon.new()
	_face.custom_minimum_size = Vector2(FACE_SIZE, FACE_SIZE)
	_face.color = Faces.color(index)
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var face_button := Button.new()
	face_button.custom_minimum_size = Vector2(FACE_SIZE, FACE_SIZE)
	face_button.flat = true
	face_button.tooltip_text = "Cambiar la cara"
	face_button.add_child(_face)
	face_button.pressed.connect(next_face)
	top.add_child(face_button)
	_name_edit = LineEdit.new()
	_name_edit.text = "Jugador %d" % (index + 1)
	_name_edit.max_length = 14
	_name_edit.select_all_on_focus = true
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_edit.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_name_edit.text_changed.connect(func(_text: String) -> void: _show_face())
	top.add_child(_name_edit)

	box.add_child(_choice_row(route_names, func(id: String) -> void: route_id = id))
	route_id = route_names.keys()[index % route_names.size()] if not route_names.is_empty() else ""
	_press(box.get_child(1), route_id)
	var start_choice: Dictionary[String, String] = {}
	for place in starts:
		start_choice[place.id] = place.name
	box.add_child(_choice_row(start_choice, func(id: String) -> void: start_id = id))
	start_id = starts[0].id if not starts.is_empty() else ""
	_press(box.get_child(2), start_id)
	_show_face()


## The name typed, or the default one
func player_name() -> String:
	var typed := _name_edit.text.strip_edges()
	return typed if not typed.is_empty() else "Jugador %d" % (index + 1)


## Path of the chosen photo, or empty
func face_path() -> String:
	return _photos[_photo] if _photo >= 0 else ""


## Shows the next photo, then the color alone, then the first photo again
func next_face() -> void:
	_photo += 1
	if _photo >= _photos.size():
		_photo = -1
	_show_face()


## The player as chosen, on the board of their route
func to_player(boards: Dictionary[String, Board]) -> Player:
	var player := Player.new()
	player.name = player_name()
	player.face = face_path()
	player.color = Faces.color(index)
	player.start_id = start_id
	if boards.has(route_id):
		player.take_route(boards[route_id])
	return player


func _show_face() -> void:
	_face.photo = Faces.texture(face_path())
	_face.letter = player_name().left(1).to_upper()


## A row of toggle buttons, one per option (id to text); picking one calls
## on_pick with its id
func _choice_row(options: Dictionary[String, String], on_pick: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var group := ButtonGroup.new()
	for id: String in options:
		var button := Button.new()
		button.text = options[id]
		button.toggle_mode = true
		button.button_group = group
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 64
		button.set_meta("id", id)
		button.pressed.connect(on_pick.bind(id))
		row.add_child(button)
	return row


## Presses the button of this id in a choice row
func _press(row: Node, id: String) -> void:
	for button: Node in row.get_children():
		if button.get_meta("id", "") == id:
			(button as Button).button_pressed = true
