## One player's choices on the setup screen: who they are (a character from
## the list), their car, who rides with them (up to MAX_COMPANIONS) and
## where they leave from. The route is picked at the fork. Builds its own
## controls; the setup screen keeps anyone from riding in two cars and two
## players from taking the same car.
class_name PlayerRow
extends PanelContainer

## Someone was picked or dropped, as player or companion
signal changed

## Height of the face
const FACE_SIZE := 96.0
## Most companions in one car
const MAX_COMPANIONS := 4
## Text of the item that takes a companion out of the car
const NOBODY := "Nadie (sacar)"

## Turn position of this player, from 0
var index := 0
## Chosen start place id
var start_id := ""
## Id of the chosen character, empty when the list is empty
var character_id := ""
## Id of the chosen car in Cars, empty before one is picked
var car_id := ""

var _characters: Array[Character] = []
## Ids riding in the other cars
var _taken_by_others: Array[String] = []
var _who: OptionButton
var _face: FaceIcon
var _companions: HFlowContainer
var _add: Button
var _cars: HBoxContainer


## Builds the row for the player at this turn position
func setup(p_index: int, starts: Array[StartPlace], characters: Array[Character]) -> void:
	index = p_index
	_characters = characters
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
	top.add_child(_face)
	_who = _character_list(false)
	_who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_who.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_who.tooltip_text = "¿Quién sos?"
	_who.item_selected.connect(func(item: int) -> void: pick_character(str(_who.get_item_metadata(item))))
	top.add_child(_who)

	_cars = _car_row()
	box.add_child(_cars)

	var start_choice: Dictionary[String, String] = {}
	for place in starts:
		start_choice[place.id] = place.name
	var start_row := _choice_row(start_choice, func(id: String) -> void: start_id = id)
	box.add_child(start_row)
	start_id = starts[0].id if not starts.is_empty() else ""
	_press(start_row, start_id)

	var riders := HBoxContainer.new()
	riders.add_theme_constant_override("separation", 8)
	box.add_child(riders)
	var riders_label := Label.new()
	riders_label.text = "Con:"
	riders_label.add_theme_color_override("font_color", Color(0.13, 0.22, 0.36))
	riders.add_child(riders_label)
	_companions = HFlowContainer.new()
	_companions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_companions.add_theme_constant_override("h_separation", 8)
	_companions.add_theme_constant_override("v_separation", 8)
	riders.add_child(_companions)
	_add = Button.new()
	_add.text = "+ Acompañante"
	_add.custom_minimum_size.y = 64
	_add.pressed.connect(func() -> void: add_companion(""))
	_companions.add_child(_add)
	_show_face()


## The chosen character, or null
func character() -> Character:
	return Characters.find(_characters, character_id)


## Ids of the chosen companions, in order
func companion_ids() -> Array[String]:
	var ids: Array[String] = []
	for slot in _slots():
		ids.append(str(slot.get_item_metadata(slot.selected)))
	return ids


## Everyone in this car: the player and their companions
func used_ids() -> Array[String]:
	var ids := companion_ids()
	if not character_id.is_empty():
		ids.push_front(character_id)
	return ids


## Picks who this player is; someone riding along as a companion leaves that
## seat
func pick_character(id: String) -> void:
	if Characters.find(_characters, id) == null:
		return
	character_id = id
	for slot in _slots():
		if str(slot.get_item_metadata(slot.selected)) == id:
			_remove_slot(slot)
	_select(_who, id)
	_show_face()
	changed.emit()


## Adds a companion: this id, or the first one nobody has when empty. False
## when the car is full or there is nobody left to add.
func add_companion(id: String) -> bool:
	if _slots().size() >= MAX_COMPANIONS:
		return false
	var busy := used_ids()
	busy.append_array(_taken_by_others)
	if id.is_empty():
		for candidate in _characters:
			if candidate.id not in busy:
				id = candidate.id
				break
	if id.is_empty() or id in busy or Characters.find(_characters, id) == null:
		return false
	var slot := _character_list(true)
	slot.item_selected.connect(func(item: int) -> void: _on_slot_picked(slot, item))
	_companions.add_child(slot)
	_companions.move_child(_add, -1)
	_select(slot, id)
	changed.emit()
	return true


## Takes a companion out of the car. False when they are not in it.
func remove_companion(id: String) -> bool:
	for slot in _slots():
		if str(slot.get_item_metadata(slot.selected)) == id:
			_remove_slot(slot)
			changed.emit()
			return true
	return false


## Greys out, in every list of this row, whoever rides in another car or
## already sits in this one
func refresh(p_taken_by_others: Array[String]) -> void:
	_taken_by_others = p_taken_by_others
	var lists: Array[OptionButton] = [_who]
	lists.append_array(_slots())
	for list in lists:
		var mine := str(list.get_item_metadata(list.selected)) if list.selected >= 0 else ""
		var others := used_ids()
		others.erase(mine)
		for item in list.item_count:
			var id := str(list.get_item_metadata(item))
			list.set_item_disabled(item, not id.is_empty() and (id in p_taken_by_others or id in others))
	_add.visible = _slots().size() < MAX_COMPANIONS


## Picks this car. False when it is unknown or another player has it.
func pick_car(id: String) -> bool:
	var button := _car_button(id)
	if button == null or button.disabled:
		return false
	car_id = id
	button.set_pressed_no_signal(true)
	_face.color = player_color()
	changed.emit()
	return true


## Greys out the cars of the other players
func refresh_cars(taken_by_others: Array[String]) -> void:
	for button: Node in _cars.get_children():
		var taken := str(button.get_meta("id")) in taken_by_others
		(button as Button).disabled = taken
		(button as Button).modulate.a = 0.25 if taken else 1.0


## Color of the chosen car, or the one of this turn position without a car
func player_color() -> Color:
	return Cars.color(car_id) if not car_id.is_empty() else Faces.color(index)


## The name of the chosen character, or the default one
func player_name() -> String:
	var chosen := character()
	return chosen.name if chosen != null else "Jugador %d" % (index + 1)


## Path of the chosen character's photo, or empty
func face_path() -> String:
	var chosen := character()
	return chosen.face_path() if chosen != null else ""


## The player as chosen, without a route yet
func to_player() -> Player:
	var player := Player.new()
	player.name = player_name()
	player.face = face_path()
	player.color = player_color()
	player.car = car_id
	player.start_id = start_id
	player.character_id = character_id
	var chosen := character()
	player.feminine = chosen != null and chosen.feminine
	for id in companion_ids():
		player.companions.append(Characters.find(_characters, id))
	return player


func _show_face() -> void:
	_face.photo = Faces.texture(face_path())
	_face.letter = player_name().left(1).to_upper()


## The companion lists, in order
func _slots() -> Array[OptionButton]:
	var slots: Array[OptionButton] = []
	if _companions == null:
		return slots
	for child: Node in _companions.get_children():
		if child is OptionButton and not child.is_queued_for_deletion():
			slots.append(child as OptionButton)
	return slots


func _remove_slot(slot: OptionButton) -> void:
	_companions.remove_child(slot)
	slot.queue_free()


func _on_slot_picked(slot: OptionButton, item: int) -> void:
	var id := str(slot.get_item_metadata(item))
	if id.is_empty():
		_remove_slot(slot)
	changed.emit()


## A list with every character, plus "Nadie" first for a companion
func _character_list(with_nobody: bool) -> OptionButton:
	var list := OptionButton.new()
	list.custom_minimum_size.y = 64
	list.fit_to_longest_item = false
	if with_nobody:
		list.add_item(NOBODY)
		list.set_item_metadata(0, "")
	for entry in _characters:
		list.add_item(entry.name)
		list.set_item_metadata(list.item_count - 1, entry.id)
	return list


## One toggle button per car, with its picture
func _car_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var group := ButtonGroup.new()
	for id in Cars.IDS:
		var button := Button.new()
		button.icon = Cars.texture(id)
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.tooltip_text = Cars.NAMES[id]
		button.toggle_mode = true
		button.button_group = group
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 72
		button.set_meta("id", id)
		button.pressed.connect(func() -> void: pick_car(id))
		row.add_child(button)
	return row


## The button of this car, or null
func _car_button(id: String) -> Button:
	for button: Node in _cars.get_children():
		if str(button.get_meta("id")) == id:
			return button as Button
	return null


## Selects the item of this id in a list
func _select(list: OptionButton, id: String) -> void:
	for item in list.item_count:
		if str(list.get_item_metadata(item)) == id:
			list.select(item)
			return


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
