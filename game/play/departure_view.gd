## The departure, between the setup and the map (GDD, "Salida y tráfico").
## The phone goes round: each player picks in secret a day of the month and
## an hour. Then, with everyone looking, each one rolls the day and the hour,
## each with its card, and a last sign shows when everyone left and the
## traffic they found. With more than one player, the phone goes round again
## and each one bets in secret which car arrives first: the others see who
## already bet, not on whom. One big button moves everything forward.
class_name DepartureView
extends Control

## Scene of "Volver"
const SETUP_SCENE := "res://game/play/setup_view.tscn"
## Scene that plays the race
const GAME_SCENE := "res://game/play/game_view.tscn"
## Day and hour planned before anyone touches them
const DEFAULT_DAY := 13
const DEFAULT_HOUR := 9

## What the screen is showing
enum Stage { PASS, PICK, ROLL_DAY, ROLL_HOUR, ROLLED, SUMMARY, BET_PASS, BET, BET_DONE }

## The race about to start
var race: Match
## What the screen is showing now
var stage := Stage.PASS
## Index of the player the screen is about
var player := 0
## Day picked on the calendar
var picked_day := DEFAULT_DAY
## Hour picked
var picked_hour := DEFAULT_HOUR

## Day and hour each player planned, in turn order
var _plans: Array[Vector2i] = []
var _day_buttons: Dictionary[int, Button] = {}


func _ready() -> void:
	race = Match.next if Match.next != null else GameView.demo_match()
	Match.next = null
	_build_calendar()
	(%HourLess as Button).pressed.connect(func() -> void: pick(picked_day, posmod(picked_hour - 1, 24)))
	(%HourMore as Button).pressed.connect(func() -> void: pick(picked_day, posmod(picked_hour + 1, 24)))
	(%Back as Button).pressed.connect(func() -> void: ScreenFade.go(get_tree(), SETUP_SCENE))
	GoBack.attach(self, _on_go_back)
	(%Next as Button).pressed.connect(next)
	_show()


## Back goes to the setup only while "Volver" shows (before anyone picks);
## later it does nothing, so a choice is not lost by mistake
func _on_go_back() -> void:
	if (%Back as Control).visible:
		ScreenFade.go(get_tree(), SETUP_SCENE)


## The departure rules of the race
func rules() -> DepartureRules:
	return race.departures


## Picks a day and an hour on the calendar of the player choosing
func pick(day: int, hour: int) -> void:
	picked_day = clampi(day, 1, rules().days)
	picked_hour = posmod(hour, 24)
	if _day_buttons.has(picked_day):
		_day_buttons[picked_day].button_pressed = true
	(%Hour as Label).text = "%d h" % picked_hour
	(%Plan as Label).text = "Salen el %s a las %d h.\nTráfico: %s" % [
		rules().day_text(picked_day), picked_hour,
		rules().level_name(rules().traffic(picked_day, picked_hour))]


## Moves the screen forward: the big button
func next() -> void:
	match stage:
		Stage.PASS:
			stage = Stage.PICK
			pick(DEFAULT_DAY, DEFAULT_HOUR)
		Stage.PICK:
			_plans.append(Vector2i(picked_day, picked_hour))
			player += 1
			if player < race.players.size():
				stage = Stage.PASS
			else:
				player = 0
				stage = Stage.ROLL_DAY
		Stage.ROLL_DAY:
			var plan := _plans[player]
			race.players[player].departure = rules().roll(race.rng, plan.x, plan.y)
			stage = Stage.ROLL_HOUR
		Stage.ROLL_HOUR:
			stage = Stage.ROLLED
		Stage.ROLLED:
			player += 1
			if player < race.players.size():
				stage = Stage.ROLL_DAY
			else:
				player = 0
				stage = Stage.SUMMARY
		Stage.SUMMARY:
			if race.players.size() < 2:
				_start()
				return
			player = 0
			stage = Stage.BET_PASS
		Stage.BET_PASS:
			stage = Stage.BET
		Stage.BET:
			if race.players[player].bet < 0:
				return
			player += 1
			if player < race.players.size():
				stage = Stage.BET_PASS
			else:
				player = 0
				stage = Stage.BET_DONE
		Stage.BET_DONE:
			_start()
			return
	_show()


## The player on screen bets that this car arrives first. Until "Listo" the
## bet can change; the next screen hides it
func bet(car: int) -> void:
	if stage != Stage.BET:
		return
	race.players[player].bet = car
	_show_bet_choice()


func _start() -> void:
	Match.next = race
	ScreenFade.go(get_tree(), GAME_SCENE)


## When and with what traffic a player left, like "sábado 6 a las 14 h"
func when_text(departure: Departure) -> String:
	return "%s a las %d h" % [rules().day_text(departure.day), departure.hour]


func _show() -> void:
	var p := race.players[player]
	var title := %Title as Label
	var body := %Body as Label
	var next_button := %Next as Button
	(%Picker as Control).visible = stage == Stage.PICK
	(%Summary as Control).visible = stage in [Stage.SUMMARY, Stage.BET_PASS, Stage.BET, Stage.BET_DONE]
	(%FaceHolder as Control).visible = stage not in [Stage.SUMMARY, Stage.BET, Stage.BET_DONE]
	next_button.disabled = false
	(%Back as Control).visible = stage == Stage.PASS and player == 0
	body.visible = stage != Stage.PICK and stage != Stage.SUMMARY
	_show_face(%Face as FaceIcon, p)
	match stage:
		Stage.PASS:
			title.text = "Pasale el celu a %s" % p.name
			body.text = "Que nadie más mire: vas a elegir cuándo salen de viaje."
			next_button.text = "Soy %s" % p.name
		Stage.PICK:
			title.text = "%s, ¿cuándo salen?" % p.name
			next_button.text = "Listo"
		Stage.ROLL_DAY:
			title.text = "La salida de %s" % p.name
			var plan := _plans[player]
			body.text = "Planearon salir el %s a las %d h." % [rules().day_text(plan.x), plan.y]
			next_button.text = "Tirar el día"
		Stage.ROLL_HOUR:
			var departure := p.departure
			body.text += "\n\n%s\nSalen el %s." % [_card_text(departure.day_card), rules().day_text(
				clampi(departure.planned_day + (departure.day_card.shift if departure.day_card != null else 0), 1, rules().days))]
			next_button.text = "Tirar la hora"
		Stage.ROLLED:
			var departure := p.departure
			body.text += "\n\n%s\nSalen el %s.\nTráfico %s." % [_card_text(departure.hour_card),
				when_text(departure), rules().level_name(departure.level)]
			next_button.text = "Siguiente" if player < race.players.size() - 1 else "Ver todos"
		Stage.SUMMARY:
			title.text = "Así salen"
			_show_summary()
			next_button.text = "A apostar" if race.players.size() > 1 else "Al mapa"
		Stage.BET_PASS:
			title.text = "Pasale el celu a %s" % p.name
			body.text = "Que nadie más mire: vas a apostar qué auto llega primero."
			_show_bet_status()
			next_button.text = "Soy %s" % p.name
		Stage.BET:
			title.text = "%s, ¿quién llega primero?" % p.name
			_show_bets()
			_show_bet_choice()
			next_button.text = "Listo"
		Stage.BET_DONE:
			title.text = "Ya apostaron todos"
			body.text = "Quién acertó se ve al llegar."
			_show_bet_status()
			next_button.text = "A jugar"


func _show_face(face: FaceIcon, p: Player) -> void:
	face.color = p.color
	face.photo = Faces.texture(p.face)
	face.letter = p.name.left(1).to_upper()


static func _card_text(card: DepartureCard) -> String:
	return card.text if card != null else ""


func _show_summary() -> void:
	var box := _clear_summary()
	for p in race.players:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		var face := FaceIcon.new()
		face.custom_minimum_size = Vector2(80, 80)
		_show_face(face, p)
		row.add_child(face)
		var text := Label.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.add_theme_color_override("font_color", Color(0.13, 0.22, 0.36))
		text.text = "%s\n%s, tráfico %s" % [p.name, when_text(p.departure), rules().level_name(p.departure.level)]
		row.add_child(text)
		box.add_child(row)


func _clear_summary() -> Node:
	var box := %Summary
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
	return box


## Who already bet and who is missing, never on whom
func _show_bet_status() -> void:
	var box := _clear_summary()
	for p in race.players:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		var face := FaceIcon.new()
		face.custom_minimum_size = Vector2(64, 64)
		_show_face(face, p)
		row.add_child(face)
		var text := Label.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.add_theme_color_override("font_color", Color(0.13, 0.22, 0.36))
		text.text = "%s: %s" % [p.name, "ya apostó" if p.bet >= 0 else "falta apostar"]
		row.add_child(text)
		box.add_child(row)


## One big button per car, with its face inside on the right, to bet on it;
## the one picked stays pressed
func _show_bets() -> void:
	var box := _clear_summary()
	var group := ButtonGroup.new()
	for i in race.players.size():
		var p := race.players[i]
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, 96)
		button.text = p.name
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(bet.bind(i))
		# Full rect, so the face stays inside the button on any width
		var holder := HBoxContainer.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.alignment = BoxContainer.ALIGNMENT_END
		holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		holder.offset_right = -8
		var face := FaceIcon.new()
		face.custom_minimum_size = Vector2(80, 80)
		face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_show_face(face, p)
		holder.add_child(face)
		button.add_child(holder)
		box.add_child(button)


## Says on whom the player on screen is betting, and lets "Listo" go once
## there is a bet
func _show_bet_choice() -> void:
	var car := race.players[player].bet
	var body := %Body as Label
	var buttons := (%Summary as Node).get_children()
	if car >= 0 and car < buttons.size():
		(buttons[car] as Button).set_pressed_no_signal(true)
		body.text = "Apostás por %s. Podés cambiarla hasta tocar Listo." % race.players[car].name
	else:
		body.text = "Tocá el auto que creés que llega primero."
	(%Next as Button).disabled = car < 0


## The calendar: weekday initials, blanks up to the 1st, one button per day;
## the long weekend and the holidays in red
func _build_calendar() -> void:
	(%Month as Label).text = rules().month_name.capitalize()
	var grid := %Calendar
	for day_name in rules().weekdays:
		var head := Label.new()
		head.text = day_name.left(1).to_upper()
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		head.add_theme_color_override("font_color", Color(0.13, 0.22, 0.36))
		grid.add_child(head)
	for i in rules().weekday(1):
		var blank := Control.new()
		blank.mouse_filter = Control.MOUSE_FILTER_IGNORE
		grid.add_child(blank)
	var group := ButtonGroup.new()
	for day in range(1, rules().days + 1):
		var button := Button.new()
		button.text = str(day)
		button.toggle_mode = true
		button.button_group = group
		button.custom_minimum_size = Vector2(84, 60)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if rules().special_kinds.has(day):
			button.add_theme_color_override("font_color", Color(0.78, 0.15, 0.15))
			button.add_theme_color_override("font_pressed_color", Color(0.78, 0.15, 0.15))
		button.pressed.connect(func() -> void: pick(day, picked_hour))
		grid.add_child(button)
		_day_buttons[day] = button
