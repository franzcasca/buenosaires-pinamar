## The race on the map. Before each turn a sign says whose turn it is, so the
## phone goes to the right hands; the die rolls, the car hops tile by tile with
## the camera behind it (a tap ends the move at once), a mandatory stop holds
## it, the fork holds it until its player picks a route (Ruta 2, Ruta 11, or
## the train, greyed out) and the first car at the house wins. Where the
## car stops it may draw a card: it shows over the map until "Seguir", then
## the car moves if the card says so. The turn panel shows the player's hand:
## touching a card shows it big, to play it ("Jugar") before rolling or go
## back ("Volver").
class_name GameView
extends Node2D

## Scene of the map under the cars
const MAP_SCENE := "res://game/map/map_view.tscn"
## Scene of "Jugar de nuevo"
const SETUP_SCENE := "res://game/play/setup_view.tscn"
## Scene of "Menú"
const MAIN_SCENE := "res://game/main.tscn"
## Seconds a hop from one tile to the next takes
const HOP_TIME := 0.25
## Screen pixels a hop covers at least: the camera comes closer for tiles
## that sit nearly on top of each other, so a hop never looks like a jump in
## place
const MIN_HOP_SCREEN := 48.0
## Seconds the die spins before showing its number
const ROLL_TIME := 0.6
## Seconds the number shows before the car moves
const SHOW_ROLL_TIME := 0.4
## Screen pixels between face bubbles sharing a tile
const SPREAD := 16.0
## Screen pixels between car pieces sharing a tile
const CAR_SPREAD := 30.0
## Screen pixels the turn panel takes at the bottom
const PANEL_HEIGHT := 440.0
## The button under a card's prompt, before its outcome shows
const REVEAL_TEXT := "Cruzar los dedos y ver qué pasa"
## Height of a small card of the hand in the turn panel
const HAND_CARD_HEIGHT := 84.0
## Side of a face to pick who a card goes against
const TARGET_FACE_SIZE := 88.0
## Screen pixels the fork panel takes at the bottom
const FORK_PANEL_HEIGHT := 580.0
## Side of the winner's face; smaller for a tie
const WIN_FACE_SIZE := 220.0
## Side of a companion's face on the turn sign
const COMPANION_FACE_SIZE := 36.0
## Tint of the urge to pee among the small cards of the hand
const URGE_COLOR := Color(1.0, 0.85, 0.3)
## Train route file, shown at the fork but not playable
const TRAIN_PATH := "res://content/routes/tren.json"
## Seconds a sign like "Enviado" stays on screen
const NOTICE_TIME := 3.0
## Sign once an idea is saved to go
const SENT_TEXT := "Enviado"
## Sign when the form answered wrong
const FAILED_TEXT := "Error de envío"
## Seconds the car stays in view after its move before the next turn; a tap
## skips it
const PAUSE_TIME := 4.0
## Seconds the camera takes to go to the next player's car, slow so it
## doesn't make anyone dizzy
const TURN_GLIDE_TIME := 1.2
## Seconds each die change shows before the die takes it, and after
const CHANGE_TIME := 0.5
## Said when a car finds the ghost road
const GHOST_FOUND_TEXT := "Al costado de la ruta se abre un camino de tierra que antes no estaba."
## Title of the cards of the ghost road
const GHOST_TITLE := "Camino fantasma"
## Color of the ghost road on the map: dirt seen through fog
const GHOST_COLOR := Color(0.62, 0.55, 0.47, 0.75)
## Seconds the ghost road takes to grow from its entry to its exit
const GHOST_GROW_TIME := 2.0
## Reason shown under each change to the die: traffic, gravel, the urge to pee
const DIE_STEP_NAMES: Array[String] = ["Tráfico", "Ripio", "Ganas de hacer pis"]
## Color of a change that takes from the die
const MINUS_COLOR := Color(0.85, 0.15, 0.15)
## Color of a change that adds to the die
const PLUS_COLOR := Color(0.15, 0.35, 0.9)
## Bursts of fireworks for the winners
const FIREWORKS := 10
## How much lighter the second shade of each winner's fireworks is
const FIREWORK_LIGHTER := 0.45
## Seconds the turn sign takes to fade in
const SIGN_FADE_TIME := 0.35

## The race being played
var race: Match
## Seconds of the pause after each move (the tests set 0)
var pause_time := PAUSE_TIME
var _pause_tween: Tween
## What comes after the pause, while it lasts
var _after_pause := Callable()
## The map under the cars
var map: MapView
## One car per player, in turn order
var tokens: Array[PlayerToken] = []
## File of the form ideas go to; without it there is no "Tengo una idea"
## (tests point it elsewhere)
var idea_path := IdeaConfig.PATH
## Where ideas go, or null when they are off
var ideas: IdeaConfig
## Sends the ideas; the game's own when not set (tests set a fake one)
var idea_sender: IdeaSender

## The turn being shown, or null
var _turn: MatchTurn
## Tiles of the turn still to hop
var _hops: Array[int] = []
var _roll_tween: Tween
## Zoom before the camera came closer for short hops, or 0 when it did not
var _zoom_before_hops := 0.0
## Whether the card of the turn being shown was already shown
var _card_seen := false
## Whether the second card of the turn (the bathroom) was already shown
var _extra_seen := false
## The card shown with only its prompt, until "Cruzar los dedos"; or null
var _prompt_of: MatchTurn
var _starts: Array[StartPlace] = []
## Picks the gravel signs, apart from the race's dice
var _sign_rng := RandomNumberGenerator.new()
## Player and tile the gravel sign was picked for, and the sign
var _sign_key := Vector2i(-1, -1)
var _sign := ""
## The hand card shown big, or null
var _hand_card: HandCard
## When the race started on this screen (Time.get_ticks_msec), to say how long
## it lasted
var _started_msec := 0
var _notice_tween: Tween
var _sign_tween: Tween
## The ghost road on the map, drawn only on the turns of whoever rides it
var _ghost_line := Line2D.new()
var _ghost_tween: Tween


func _ready() -> void:
	_started_msec = Time.get_ticks_msec()
	race = Match.next if Match.next != null else demo_match()
	Match.next = null
	_starts = StartPlace.load_all()
	map = (load(MAP_SCENE) as PackedScene).instantiate() as MapView
	map.bottom_space = PANEL_HEIGHT
	map.show_walk = false
	map.on_back = ask_quit
	map.focus = func() -> Node2D: return tokens[race.current] if race.current < tokens.size() else null
	ideas = IdeaConfig.load_from(idea_path)
	if ideas != null:
		map.on_idea = open_idea
		(%IdeaPanel as IdeaPanel).sent.connect(send_idea)
	(%Notice as Control).visible = false
	for route_id in race.boards:
		map.boards.append(race.boards[route_id])
	add_child(map)
	move_child(map, 0)
	for player in race.players:
		var token := PlayerToken.new()
		token.setup(player)
		%Tokens.add_child(token)
		tokens.append(token)
	_ghost_line.visible = false
	_ghost_line.default_color = GHOST_COLOR
	_ghost_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_ghost_line.end_cap_mode = Line2D.LINE_CAP_ROUND
	add_child(_ghost_line)
	move_child(_ghost_line, %Tokens.get_index())
	(%RollButton as Button).pressed.connect(roll)
	(%SkipArea as Control).gui_input.connect(_on_skip_input)
	(%TurnFace as Control).gui_input.connect(_on_face_input)
	(%Again as Button).pressed.connect(func() -> void: get_tree().change_scene_to_file(SETUP_SCENE))
	(%Menu as Button).pressed.connect(func() -> void: get_tree().change_scene_to_file(MAIN_SCENE))
	(%DiaryButton as Button).pressed.connect(func() -> void: open_diary())
	(%DiaryBack as Button).pressed.connect(close_diary)
	(%DiaryPanel as Control).visible = false
	(%WinPanel as Control).visible = false
	(%DiePanel as Control).visible = false
	(%SkipArea as Control).visible = false
	(%CardPanel as Control).visible = false
	(%CardOk as Button).pressed.connect(close_card)
	(%HandPanel as Control).visible = false
	(%HandBack as Button).pressed.connect(close_hand)
	(%HandPlay as Button).pressed.connect(func() -> void: play_hand())
	(%PayButton as Button).pressed.connect(pay_with_money)
	(%QuitPanel as Control).visible = false
	(%KeepPlaying as Button).pressed.connect(func() -> void: (%QuitPanel as Control).visible = false)
	(%QuitToMenu as Button).pressed.connect(func() -> void: get_tree().change_scene_to_file(MAIN_SCENE))
	(%ForkPanel as Control).visible = false
	_show_train()
	_place_tokens()
	_sign_rng.randomize()
	_show_sign("")


## "Volver" or back: after the race, straight to the title (from the travel
## diary, back to the end first); during it, asks first, and back again
## closes the question. With the idea window open, it cancels the idea.
func ask_quit() -> void:
	var panel := %QuitPanel as Control
	var idea := %IdeaPanel as IdeaPanel
	if idea.visible:
		idea.cancel()
	elif (%DiaryPanel as Control).visible:
		close_diary()
	elif (%WinPanel as Control).visible:
		get_tree().change_scene_to_file(MAIN_SCENE)
	else:
		panel.visible = not panel.visible


## "Tengo una idea": the window, with the player of the turn as its author
func open_idea() -> void:
	var player := race.current_player()
	(%IdeaPanel as IdeaPanel).open(Characters.load_all(), player.character_id)


## "Enviar": the idea is saved on the phone at once and "Enviado" shows;
## it goes to the form behind, and "Error de envío" shows if the form
## answers wrong. The author goes by the character's name.
func send_idea(text: String, author_id: String) -> void:
	if idea_sender == null:
		idea_sender = IdeaSender.shared(get_tree(), ideas)
	if not idea_sender.failed.is_connected(_on_idea_failed):
		idea_sender.failed.connect(_on_idea_failed)
	var author := Characters.find(Characters.load_all(), author_id)
	idea_sender.add(text, author.name if author != null else author_id)
	show_notice(SENT_TEXT)


## A sign over the map for a few seconds
func show_notice(text: String) -> void:
	var notice := %Notice as Control
	(%NoticeText as Label).text = text
	notice.visible = true
	if _notice_tween != null:
		_notice_tween.kill()
	_notice_tween = create_tween()
	_notice_tween.tween_interval(NOTICE_TIME)
	_notice_tween.tween_callback(func() -> void: notice.visible = false)


func _on_idea_failed() -> void:
	show_notice(FAILED_TEXT)


## Two players in the full trip, for when the game opens without setup
static func demo_match() -> Match:
	var players: Array[Player] = []
	var names: Array[String] = ["Ana", "Beto"]
	for i in names.size():
		var player := Player.new()
		player.name = names[i]
		player.car = Cars.IDS[i]
		player.color = Cars.color(player.car)
		players.append(player)
	return Match.create(players, null, null, BoardBuilder.load_boards())


func _process(delta: float) -> void:
	if not _hops.is_empty():
		var token := tokens[_turn.player]
		if token.hop_to < 0:
			token.hop_to = _hops[0]
			_zoom_for_hop(token)
		token.hop += delta / HOP_TIME
		if token.hop >= 1.0:
			token.tile = int(_hops.pop_front())
			token.hop = 0.0
			token.hop_to = -1
			if _hops.is_empty():
				_hops_done()
	_place_tokens()
	if _ghost_line.visible:
		_ghost_line.width = map.style.line_width * 1.5 / camera().zoom.x


## The zoom at which the hop of this car from one tile to the next covers
## at least MIN_HOP_SCREEN, never farther than at_least
func hop_zoom(token: PlayerToken, from_tile: int, to_tile: int, at_least: float) -> float:
	var length := token_base(token, from_tile).distance_to(token_base(token, to_tile))
	if length <= 0.0:
		return camera().max_zoom
	return clampf(MIN_HOP_SCREEN / length, at_least, camera().max_zoom)


## Comes closer for a short hop and back for a long one, never farther than
## the zoom the move started at
func _zoom_for_hop(token: PlayerToken) -> void:
	if _zoom_before_hops <= 0.0:
		_zoom_before_hops = camera().zoom.x
	var to_zoom := hop_zoom(token, token.tile, token.hop_to, _zoom_before_hops)
	if not is_equal_approx(to_zoom, camera().zoom.x):
		camera().zoom_to(to_zoom, HOP_TIME)


## The map camera
func camera() -> MapCamera:
	return map.get_node("%Camera") as MapCamera


## Rolls for the player whose turn it is and moves their car
func roll() -> void:
	if race.is_over() or _turn != null or race.awaiting_route() or _hand_card != null:
		return
	show_turn(race.take_turn())


## Shows a card of the current player's hand big: what it does, "Jugar"
## when it can be played now (or why not) and "Volver"
func open_hand(card: HandCard) -> void:
	if _turn != null or race.is_over():
		return
	_hand_card = card
	(%HandName as Label).text = card.name
	(%HandText as Label).text = card.text
	var note := hand_note(card)
	(%HandNote as Label).text = note
	(%HandNote as Label).visible = not note.is_empty()
	var urge := card == race.current_player().urge
	(%HandPlay as Button).visible = (card.target == HandCard.SELF or urge) and race.can_play(card)
	(%HandPlay as Button).text = "Parada técnica" if urge else "Jugar"
	(%HandBack as Button).visible = true
	_clear(%Targets)
	(%Targets as Control).visible = card.target == HandCard.OTHER and note.is_empty()
	if (%Targets as Control).visible:
		var can := race.targets(card)
		for i in race.players.size():
			if i != race.current and not i in race.winners:
				%Targets.add_child(_target_option(i, i in can))
		(%HandNote as Label).text = "¿A quién?" if not can.is_empty() else "No hay a quién."
		if card.effect == HandCard.TO_STOP and can.size() < race.players.size() - 1 - race.winners.size():
			(%HandNote as Label).text += " En gris, los que tienen un peaje o la bifurcación antes de la próxima parada."
		(%HandNote as Label).visible = true
	(%HandPanel as Control).visible = true
	(%RollButton as Button).disabled = true
	(%PayButton as Button).disabled = true


## Closes the card shown big without playing it
func close_hand() -> void:
	_hand_card = null
	(%HandPanel as Control).visible = false
	(%RollButton as Button).disabled = race.is_over()
	(%PayButton as Button).disabled = race.is_over()


## A player to play a card on: their face and a button with their name,
## grey when the card can't go to them
func _target_option(index: int, can: bool) -> Control:
	var player := race.players[index]
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	var face := FaceIcon.new()
	face.custom_minimum_size = Vector2(TARGET_FACE_SIZE, TARGET_FACE_SIZE)
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.color = player.color
	face.photo = Faces.texture(player.face)
	face.letter = player.name.left(1).to_upper()
	if not can:
		face.modulate = Color(1, 1, 1, 0.35)
	column.add_child(face)
	var button := Button.new()
	button.text = player.name
	button.disabled = not can
	button.custom_minimum_size = Vector2(TARGET_FACE_SIZE + 20, 56)
	button.set_meta("player", index)
	button.pressed.connect(func() -> void: play_hand(index))
	column.add_child(button)
	return column


## Removes every child of a node
static func _clear(node: Node) -> void:
	for child: Node in node.get_children():
		node.remove_child(child)
		child.queue_free()


## Whether someone has a card too many and has to drop one; if so asks
## them which, and calls then once nobody has to
func _ask_drop(then: Callable) -> void:
	var who := -1
	for i in race.players.size():
		if race.must_drop(i):
			who = i
			break
	if who < 0:
		then.call()
		return
	var player := race.players[who]
	(%SkipArea as Control).visible = false
	(%HandName as Label).text = "¿Qué carta deja %s?" % player.name
	(%HandText as Label).text = "Se guardan hasta %d: una se va." % Player.HAND_SIZE
	(%HandNote as Label).visible = false
	(%HandPlay as Button).visible = false
	(%HandBack as Button).visible = false
	_clear(%Targets)
	(%Targets as Control).visible = true
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for card in player.hand:
		var button := Button.new()
		button.text = card.name
		button.custom_minimum_size.y = 64
		button.pressed.connect(func() -> void: drop(who, card, then))
		column.add_child(button)
	%Targets.add_child(column)
	(%HandPanel as Control).visible = true


## Drops a card of a player's hand and goes on (then) once nobody has one
## too many
func drop(who: int, card: HandCard, then: Callable) -> void:
	if not race.drop_card(who, card):
		return
	(%HandPanel as Control).visible = false
	_ask_drop(then)


## Pays the toll the current car is at with a money card of the hand, then
## rolls to move on
func pay_with_money() -> void:
	var money := race.toll_money()
	if money == null or race.is_over() or _turn != null or _hand_card != null:
		return
	show_turn(race.take_turn(money))


## Plays the hand card shown big, on player target for one against another
## car, and shows what it did. False when it can't be played.
func play_hand(target: int = -1) -> bool:
	if _hand_card == null:
		return false
	var played := race.play_card(_hand_card, target)
	if played == null:
		return false
	close_hand()
	_card_seen = false
	_extra_seen = false
	_turn = played
	_zoom_before_hops = 0.0
	(%RollButton as Button).disabled = true
	_set_hand_disabled(true)
	(%SkipArea as Control).visible = true
	var token := tokens[played.player]
	%Tokens.move_child(token, -1)
	camera().follow(token)
	_hops = played.path.duplicate()
	if _hops.is_empty():
		_hops_done()
	return true


## Why a hand card can't be played now, or what it is for; empty when it
## can be played
func hand_note(card: HandCard) -> String:
	if card.target == HandCard.HELD:
		if card.effect == HandCard.PAY_TOLL:
			return "Se usa en un peaje: \"%s\"." % pay_text(card)
		return "Se usa sola cuando hace falta."
	if race.played:
		return "Ya jugaste una carta en este turno."
	if race.awaiting_route():
		return "Primero hay que elegir por dónde seguir."
	if card.target == HandCard.SELF and not race.can_play(card):
		return "En el peaje no: primero hay que pagar."
	return ""


## The button that pays a toll with a money card, like "Pagar con la plata
## de Tomi"
static func pay_text(card: HandCard) -> String:
	return "Pagar con la %s%s" % [card.name.left(1).to_lower(), card.name.substr(1)]


## The current player's hand in the turn panel, with the urge to pee first,
## in its own color; hidden when there are none. Equal cards go together
## with how many ("Conozco un atajo ×2"). The ones that can be played now
## are big buttons; the rest are small and flat. All open to be read.
func _show_hand(player: Player) -> void:
	var row := %HandRow
	for child: Node in row.get_children():
		row.remove_child(child)
		child.queue_free()
	var shown: Array[HandCard] = []
	var counts: Array[int] = []
	if player.urge != null:
		shown.append(player.urge)
		counts.append(1)
	for card in player.hand:
		var at := -1
		for i in shown.size():
			if shown[i] != player.urge and shown[i].name == card.name:
				at = i
		if at >= 0:
			counts[at] += 1
		else:
			shown.append(card)
			counts.append(1)
	row.visible = not shown.is_empty()
	for i in shown.size():
		var card := shown[i]
		var usable := card != player.urge and hand_note(card).is_empty()
		var button := Button.new()
		button.text = card.name + (" ×%d" % counts[i] if counts[i] > 1 else "")
		button.custom_minimum_size.y = HAND_CARD_HEIGHT if usable else HAND_CARD_HEIGHT * 0.5
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.add_theme_font_size_override("font_size", 20 if usable else 16)
		button.flat = not usable
		if card == player.urge:
			button.self_modulate = URGE_COLOR
		button.pressed.connect(open_hand.bind(card))
		row.add_child(button)


func _set_hand_disabled(disabled: bool) -> void:
	for child: Node in %HandRow.get_children():
		(child as Button).disabled = disabled


## Shows a turn already played on the race: at a toll, first the roll to
## pay; then the die, then the car hopping
func show_turn(turn: MatchTurn) -> void:
	_turn = turn
	_zoom_before_hops = 0.0
	(%RollButton as Button).disabled = true
	(%PayButton as Button).disabled = true
	_set_hand_disabled(true)
	(%SkipArea as Control).visible = true
	(%DiePanel as Control).visible = true
	(%DieChange as Control).visible = false
	(%DieWhy as Control).visible = false
	var note := %DieNote as Label
	note.visible = turn.toll_pay > 0
	var token := tokens[turn.player]
	%Tokens.move_child(token, -1)
	camera().follow(token)
	_roll_tween = create_tween()
	if turn.ghost_step > 0:
		(%DiePanel as Control).visible = false
		_roll_tween.tween_interval(SHOW_ROLL_TIME)
		_roll_tween.tween_callback(_start_hops)
		return
	if turn.toll_card != null:
		note.text = "Paga con la %s%s" % [turn.toll_card.name.left(1).to_lower(), turn.toll_card.name.substr(1)]
		_roll_tween.tween_interval(SHOW_ROLL_TIME * 2)
	elif turn.toll_pay > 0:
		note.text = "Peaje: %d o más" % turn.toll_pay
		_spin_die(turn.toll_roll)
		if turn.stuck_at_toll():
			_roll_tween.tween_callback(func() -> void: note.text = "No le alcanza")
			_roll_tween.tween_interval(SHOW_ROLL_TIME)
			_roll_tween.tween_callback(_start_hops)
			return
		_roll_tween.tween_callback(func() -> void: note.text = "¡Pagó! Avanza")
		_roll_tween.tween_interval(SHOW_ROLL_TIME)
	_spin_die(turn.roll)
	_add_changes(turn)
	_roll_tween.tween_callback(_start_hops)


## The changes to the die, one by one: traffic, gravel, the urge to pee.
## Empty when the roll counts as it came.
static func die_steps(turn: MatchTurn) -> Array[int]:
	var steps: Array[int] = []
	var parts: Array[int] = [turn.traffic, turn.gravel, turn.urge]
	for part in parts:
		if part != 0:
			steps.append(part)
	if steps.is_empty() and turn.change != 0:
		steps.append(turn.change)
	return steps


## Why each change of die_steps happens, in the same order, like "Tráfico"
static func die_step_names(turn: MatchTurn) -> Array[String]:
	var names: Array[String] = []
	var parts: Array[int] = [turn.traffic, turn.gravel, turn.urge]
	for i in parts.size():
		if parts[i] != 0:
			names.append(DIE_STEP_NAMES[i])
	if names.is_empty() and turn.change != 0:
		names.append(DIE_STEP_NAMES[0])
	return names


## Adds to the roll tween each change to the die, in red or blue under its
## reason, and the die taking it, so a 4 with −1 and +2 reads 4, 3, 5
func _add_changes(turn: MatchTurn) -> void:
	var steps := die_steps(turn)
	var names := die_step_names(turn)
	if steps.is_empty():
		return
	var total := turn.roll
	for i in steps.size():
		total += steps[i]
		var value := turn.roll + turn.change if i == steps.size() - 1 else maxi(total, 1)
		_roll_tween.tween_callback(_show_change.bind(steps[i], names[i]))
		_roll_tween.tween_interval(CHANGE_TIME)
		_roll_tween.tween_callback(func() -> void: (%DieNumber as Label).text = str(value))
		_roll_tween.tween_interval(CHANGE_TIME)


func _show_change(step: int, why: String) -> void:
	var color := MINUS_COLOR if step < 0 else PLUS_COLOR
	var label := %DieChange as Label
	label.text = signed(step)
	label.add_theme_color_override("font_color", color)
	label.visible = true
	var reason := %DieWhy as Label
	reason.text = why
	reason.add_theme_color_override("font_color", color)
	reason.visible = true


## Adds to the roll tween a die that spins and stops on this face
func _spin_die(face: int) -> void:
	var die := %DieNumber as Label
	var spins := 6
	for i in spins:
		_roll_tween.tween_callback(func() -> void: die.text = str(randi_range(1, 6))).set_delay(ROLL_TIME / spins)
	_roll_tween.tween_callback(func() -> void: die.text = str(face))
	_roll_tween.tween_interval(SHOW_ROLL_TIME)


## Ends the move shown at once: the car jumps to where it stops (or, when
## it drew a card, to where it drew it, and the card shows)
func finish_move() -> void:
	if _after_pause.is_valid():
		end_pause()
		return
	if _turn == null or (%CardPanel as Control).visible or (%HandPanel as Control).visible:
		return
	if _roll_tween != null:
		_roll_tween.kill()
	var token := tokens[_turn.player]
	var path := _turn.card_path if _card_seen else shown_path(_turn)
	if not path.is_empty():
		token.tile = path[path.size() - 1]
	token.hop = 0.0
	token.hop_to = -1
	_hops.clear()
	_hops_done()


## Closes the card and moves the car as it says; a second card drawn at the
## same stop (the bathroom) shows first
func close_card() -> void:
	if _turn == null or not (%CardPanel as Control).visible:
		return
	if _prompt_of != null:
		_reveal(_prompt_of)
		return
	if _turn.extra != null and not _extra_seen:
		_extra_seen = true
		_show_card(_turn, _turn.extra)
		return
	(%CardPanel as Control).visible = false
	(%SkipArea as Control).visible = true
	_hops = _turn.card_path.duplicate()
	if _hops.is_empty():
		_hops_done()


## After the car hops its path: the card it drew, if any and not shown yet,
## or the end of the move
func _hops_done() -> void:
	if _turn.card != null and not _card_seen:
		_show_card(_turn)
	elif race.is_over():
		_end_move()
	else:
		_ask_drop(_end_move)


## The card the car drew, over the map, until "Seguir"; drawn is the second
## card of the same stop when it is not the turn itself
func _show_card(turn: MatchTurn, drawn: MatchTurn = turn) -> void:
	_card_seen = true
	(%SkipArea as Control).visible = false
	var player := race.players[turn.player]
	var tile := player.board.tiles[turn.path[turn.path.size() - 1]]
	var title := %CardTitle as Label
	title.text = card_title(tile) if drawn == turn else drawn.deck.left(1).to_upper() + drawn.deck.substr(1)
	if turn.ghost_step > 0:
		title.text = GHOST_TITLE
	title.add_theme_color_override("font_color", map.style.tile_color(tile.type).darkened(0.25))
	(%CardPanel as Control).visible = true
	if drawn.card_prompt.is_empty():
		_reveal(drawn)
		return
	_prompt_of = drawn
	(%CardText as Label).text = drawn.card_prompt
	(%CardEffect as Label).visible = false
	(%CardOk as Button).text = REVEAL_TEXT


## What the card shown says and does, after its prompt if it has one
func _reveal(drawn: MatchTurn) -> void:
	_prompt_of = null
	(%CardText as Label).text = drawn.card_text
	var effect := card_effect_text(drawn)
	(%CardEffect as Label).text = effect
	(%CardEffect as Label).visible = not effect.is_empty()
	(%CardOk as Button).text = "Seguir"


## The title of the card drawn on a tile: the stop's name, or "Suerte" or
## "Desgracia" (also on a filler tile named after a place)
static func card_title(tile: BoardTile) -> String:
	if not tile.name.is_empty() and not tile.place:
		return tile.name
	return "Suerte" if tile.type == BoardTile.LUCK else "Desgracia"


## What the card of a turn did, in a short line, and whether it took the
## urge to pee away; empty when it did nothing
static func card_effect_text(turn: MatchTurn) -> String:
	if turn.card == null:
		return ""
	var effect := _card_effect(turn)
	if turn.relieved:
		effect = ("%s Se fueron las ganas de hacer pis." % effect).strip_edges()
	return effect


static func _card_effect(turn: MatchTurn) -> String:
	match turn.card.effect:
		TileCard.URGE:
			if turn.urged == null:
				return ""
			return "%s: resta al dado hasta la parada técnica." % turn.urged.name
		TileCard.MOVE:
			var moved := turn.card_path.size()
			if moved == 0:
				return "No se mueve."
			return ("Avanza %d." if turn.card.value > 0 else "Vuelve %d.") % moved
		TileCard.LOSE_TURN:
			if turn.guarded != null:
				return "%s: no pierde el turno." % turn.guarded.name
			return "Pierde el próximo turno."
		TileCard.ROLL_AGAIN:
			return "¡Tira de nuevo!"
		TileCard.CARD:
			if turn.gained == null:
				return ""
			if turn.hand_full:
				return "Gana la carta %s: tiene una de más y deja una." % turn.gained.name
			return "Gana la carta %s." % turn.gained.name
	return ""


## Where a car rests on its tile, before spreading cars that share it
func token_base(token: PlayerToken, at_tile: int) -> Vector2:
	if at_tile < 0 and race.ghost != null:
		return ghost_point(-at_tile)
	if at_tile == 0:
		var place := StartPlace.find(_starts, token.player.start_id)
		if place != null:
			return map.layout.projection.to_map(place.pos)
	var b := map.board_index(token.player.board.route.id)
	return map.layout.tile_position(b, at_tile)


## The traffic of the player whose turn it is and what it does to the die
## where their car is, like "Tráfico cargado: −1 al dado", and the gravel
## under it, like "Tráfico normal. Ripio: −1 al dado"
func traffic_text() -> String:
	var level := race.current_player().traffic()
	var text := "Tráfico %s" % race.departures.level_name(level)
	var change := race.traffic_change()
	if change != 0:
		text = "%s: %s al dado" % [text, signed(change)]
	elif level != DepartureRules.NORMAL:
		text = "%s, ya sin efecto" % text
	var gravel := race.tile_change()
	if gravel != 0:
		text += ". Ripio: %s al dado" % signed(gravel)
	var urge := race.urge_change_of()
	if urge != 0:
		text += ". Ganas de hacer pis: %s al dado" % signed(urge)
	return text


## The road-work sign over the gravel the car of the player whose turn it
## is stands on, like "«Pronto se pavimenta.»", the same one while it
## stays on that tile; empty off the gravel or without signs
func gravel_sign_text() -> String:
	if race.tile_change() == 0:
		return ""
	var key := Vector2i(race.current, race.current_player().tile)
	if key != _sign_key:
		_sign_key = key
		var text := race.cards.gravel_sign(_sign_rng)
		_sign = "«%s»" % text if not text.is_empty() else ""
	return _sign


## Names joined for a sentence, like "Ana, Beto y Caro"
static func and_list(names: Array[String]) -> String:
	if names.size() < 2:
		return "".join(PackedStringArray(names))
	return "%s y %s" % [", ".join(PackedStringArray(names.slice(0, -1))), names[-1]]


## Fades a sign in from clear, so a new one doesn't pop up all at once
func _fade_in(panel: Control) -> void:
	if _sign_tween != null:
		_sign_tween.kill()
	panel.modulate.a = 0.0
	_sign_tween = create_tween()
	_sign_tween.tween_property(panel, "modulate:a", 1.0, SIGN_FADE_TIME)


## A change to the die with its sign, like "+1" or "−1"
static func signed(change: int) -> String:
	return ("+%d" if change > 0 else "−%d") % absi(change)


func _start_hops() -> void:
	(%DiePanel as Control).visible = false
	_hops = shown_path(_turn)
	if _hops.is_empty():
		_hops_done()


## The end of a move: the car stays in view for the pause (a tap skips it),
## then what happened and the next turn
func _end_move() -> void:
	var turn := _turn
	if turn.ghost_found:
		_grow_ghost()
	_turn = null
	_card_seen = false
	_extra_seen = false
	if pause_time <= 0.0:
		_after_move(turn)
		return
	_after_pause = _after_move.bind(turn)
	(%SkipArea as Control).visible = true
	_pause_tween = create_tween()
	_pause_tween.tween_interval(pause_time)
	_pause_tween.tween_callback(end_pause)


## Ends the pause after a move now, if there is one
func end_pause() -> void:
	if not _after_pause.is_valid():
		return
	if _pause_tween != null:
		_pause_tween.kill()
	var then := _after_pause
	_after_pause = Callable()
	then.call()


func _after_move(turn: MatchTurn) -> void:
	(%SkipArea as Control).visible = false
	(%DiePanel as Control).visible = false
	camera().stop_following()
	if _zoom_before_hops > 0.0:
		camera().zoom_to(_zoom_before_hops, MapCamera.GLIDE_TIME)
	var player := race.players[turn.player]
	if race.is_over():
		_show_winners()
		return
	if turn.played != null:
		_end_play(turn)
		return
	if turn.won:
		_show_sign("¡%s llegó a la casa! Los demás terminan la ronda: si alguno llega, empatan." % player.name)
		return
	var tile := player.board.tiles[player.tile]
	if turn.stuck_at_toll():
		var why := (" " + turn.toll_fail) if not turn.toll_fail.is_empty() else ""
		_show_sign("%s sacó %d en el %s: necesita %d o más.%s Sigue ahí." % [player.name, turn.toll_roll, tile.name, turn.toll_pay, why])
		return
	if turn.ghost_step > 0:
		_show_sign(ghost_text(turn))
		return
	var said := "%s sacó %d" % [player.name, turn.roll]
	if turn.toll_pay > 0:
		said = "%s pagó el peaje con un %d y sacó %d" % [player.name, turn.toll_roll, turn.roll]
	if turn.toll_card != null:
		said = "%s pagó el peaje con la %s%s y sacó %d" % [player.name, turn.toll_card.name.left(1).to_lower(), turn.toll_card.name.substr(1), turn.roll]
	if turn.change != 0:
		var why: Array[String] = []
		if turn.traffic != 0:
			why.append("el tráfico")
		if turn.gravel != 0:
			why.append("el ripio")
		if turn.urge != 0:
			why.append("las ganas de hacer pis")
		if why.is_empty():
			why.append("el tráfico")
		said += ", %s por %s: avanza %d" % [signed(turn.change), and_list(why), turn.path.size()]
	if tile.type == BoardTile.MANDATORY_STOP:
		said += " y se frena en %s: parada obligatoria." % tile.name
	elif tile.type == BoardTile.TOLL:
		said += " y frena en el %s: para pasar necesita %d o más." % [tile.name, tile.pay]
	elif turn.at_fork:
		said += " y frena en %s, donde se abre el camino." % tile.name
	elif not tile.name.is_empty():
		said += " y está en %s." % tile.name
	else:
		said += "."
	var effect := card_effect_text(turn)
	if not effect.is_empty():
		said += " " + effect
	if turn.ghost_found:
		said += " " + GHOST_FOUND_TEXT
	if turn.extra != null:
		var extra := card_effect_text(turn.extra)
		if turn.lost_turn and turn.extra.lost_turn:
			said = said.trim_suffix(effect) + "Pierde los próximos 2 turnos."
		elif not extra.is_empty() and extra != effect:
			said += " En el baño: " + extra.left(1).to_lower() + extra.substr(1)
	var news := TravelDiary.traffic_news(race, turn)
	if not news.is_empty():
		said += " " + news
	if turn.at_fork:
		_show_fork(said)
	else:
		_show_sign(said)


## The tiles the car of a turn hops through on the map. On the ghost road,
## whose tiles are on no board, tile k of it is -k.
func shown_path(turn: MatchTurn) -> Array[int]:
	if turn.ghost_step > 0 and race.ghost != null and turn.ghost_step <= race.ghost.tiles:
		return [-turn.ghost_step] as Array[int]
	return turn.path.duplicate()


## Where tile k of the ghost road is on the map, evenly between its entry
## and its exit
func ghost_point(step: int) -> Vector2:
	var ghost := race.ghost
	var from := map.layout.tile_position(map.board_index(ghost.entry_route), ghost.entry)
	var to := map.layout.tile_position(map.board_index(ghost.exit_route), ghost.exit)
	return from.lerp(to, float(step) / (ghost.tiles + 1))


## Draws the ghost road from its entry to its exit, done
func _ghost_points(done: float) -> void:
	var from := ghost_point(0)
	_ghost_line.points = PackedVector2Array([from, from.lerp(ghost_point(race.ghost.tiles + 1), done)])


## The ghost road appears: it grows from the entry to the exit, fading in
func _grow_ghost() -> void:
	if _ghost_tween != null:
		_ghost_tween.kill()
	_ghost_line.visible = true
	_ghost_line.modulate.a = 0.0
	_ghost_points(0.0)
	_ghost_tween = create_tween().set_parallel()
	_ghost_tween.tween_property(_ghost_line, "modulate:a", 1.0, GHOST_GROW_TIME)
	_ghost_tween.tween_method(_ghost_points, 0.0, 1.0, GHOST_GROW_TIME)


## Shows the ghost road only on the turns of whoever rides it, fading in;
## gone once they come out
func _show_ghost() -> void:
	var riding := race.in_ghost()
	if riding and not _ghost_line.visible:
		_ghost_points(1.0)
		_fade_ghost(0.0, 1.0)
	elif not riding and _ghost_line.visible:
		_fade_ghost(_ghost_line.modulate.a, 0.0)


func _fade_ghost(from: float, to: float) -> void:
	if _ghost_tween != null:
		_ghost_tween.kill()
	_ghost_line.visible = true
	_ghost_line.modulate.a = from
	_ghost_tween = create_tween()
	_ghost_tween.tween_property(_ghost_line, "modulate:a", to, SIGN_FADE_TIME * 2)
	if to <= 0.0:
		_ghost_tween.tween_callback(func() -> void: _ghost_line.visible = false)


## What a turn on the ghost road did, for the sign
func ghost_text(turn: MatchTurn) -> String:
	var player := race.players[turn.player]
	if race.ghost != null and turn.ghost_step > race.ghost.tiles:
		return "%s sale del camino de tierra. Atrás, la niebla se lo traga." % player.name
	var said := "En la niebla, %s avanza un casillero." % player.name
	if turn.engine_off:
		said += " El motor se apaga solo y no arranca: espera un turno."
	var effect := card_effect_text(turn)
	return said + (" " + effect if not effect.is_empty() and not turn.engine_off else "")


## After a hand card did its part: what it did and, unless it ended the
## turn, the same player's sign again, to roll
func _end_play(turn: MatchTurn) -> void:
	if turn.pit_stop:
		_show_sign("%s hace una parada técnica: %s. Esperan ahí este turno y se van las ganas." % [race.players[turn.by].name, turn.played.name])
		return
	var said := "%s jugó %s. %s" % [race.players[turn.by].name, turn.played.name, play_effect_text(turn)]
	if turn.won:
		said += " ¡%s llegó a la casa!" % race.players[turn.player].name
	if race.awaiting_route():
		_show_fork(said)
	else:
		_show_sign(said, false)


## What a hand card did, in a short line
func play_effect_text(turn: MatchTurn) -> String:
	var target := race.players[turn.player]
	match turn.played.effect:
		HandCard.MOVE:
			if turn.path.is_empty():
				return "No se mueve."
			return ("Avanza %d." if turn.played.value > 0 else "Vuelve %d.") % turn.path.size()
		HandCard.LOSE_TURN:
			if turn.guarded != null:
				return "%s: %s no pierde el turno." % [turn.guarded.name, target.name]
			return "%s pierde el próximo turno." % target.name
		HandCard.TO_STOP:
			var tile := target.board.tiles[turn.path[-1] if not turn.path.is_empty() else target.tile]
			var said := "%s va a %s." % [target.name, tile.name if not tile.name.is_empty() else "la parada"]
			var effect := card_effect_text(turn)
			return said + (" " + effect if not effect.is_empty() else "")
		HandCard.GIVE_URGE:
			if turn.urged == null:
				return ""
			return "A %s le toca: %s. %s al dado hasta que pare." % [target.name, turn.urged.name, signed(race.urge_change_of(turn.player))]
	return ""


## The sign for the player whose turn it is, under what just happened and,
## with_skipped, who lost the turns that just went by
func _show_sign(said: String, with_skipped: bool = true) -> void:
	var player := race.current_player()
	if race.awaiting_route():
		_show_fork(said)
		return
	var skipped: Array[int] = []
	if with_skipped:
		skipped = race.skipped
	for index in skipped:
		said += ("\n" if not said.is_empty() else "") + "%s pierde este turno." % race.players[index].name
	_fade_in(%TurnPanel as Control)
	_show_ghost()
	(%Said as Label).text = said
	(%Said as Label).visible = not said.is_empty()
	(%TurnLabel as Label).text = "Le toca a %s" % player.name
	(%Traffic as Label).text = traffic_text()
	var road_sign := gravel_sign_text()
	(%GravelSign as Label).text = road_sign
	(%GravelSign as Label).visible = not road_sign.is_empty()
	var toll := %Toll as Label
	toll.visible = race.at_toll()
	if toll.visible:
		var tile := player.board.tiles[player.tile]
		toll.text = "En el %s: necesita %d o más para pasar" % [tile.name, tile.pay]
	(%RollButton as Button).text = "Tirar para pagar" if toll.visible else "Tirar el dado"
	var money := race.toll_money()
	(%PayButton as Button).visible = money != null
	(%PayButton as Button).disabled = false
	if money != null:
		(%PayButton as Button).text = pay_text(money)
	_show_companions(player)
	_show_hand(player)
	var face := %TurnFace as FaceIcon
	face.color = player.color
	face.photo = Faces.texture(player.face)
	face.letter = player.name.left(1).to_upper()
	(%RollButton as Button).disabled = false
	var token := tokens[race.current]
	%Tokens.move_child(token, -1)
	var zoom := _zoom_before_hops if _zoom_before_hops > 0.0 else camera().zoom.x
	_zoom_before_hops = 0.0
	camera().glide_to(token_base(token, token.tile), maxf(zoom, map.style.mid_zoom * 1.5), TURN_GLIDE_TIME)


## Who rides with this player, small faces and their names, under the turn
## sign; hidden when they travel alone
func _show_companions(player: Player) -> void:
	var row := %CompanionRow
	for child: Node in row.get_children():
		row.remove_child(child)
		child.queue_free()
	row.visible = not player.companions.is_empty()
	var names: Array[String] = []
	for companion in player.companions:
		names.append(companion.name)
		var face := FaceIcon.new()
		face.custom_minimum_size = Vector2(COMPANION_FACE_SIZE, COMPANION_FACE_SIZE)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.color = player.color
		face.photo = Faces.texture(companion.face_path())
		face.letter = companion.name.left(1).to_upper()
		row.add_child(face)
	var label := Label.new()
	label.text = "con %s" % and_list(names)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color(0.3, 0.3, 0.3))
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(label)


## The end of the race: the face and name of whoever reached the house, or
## of everyone who tied by arriving in the same round
func _show_winners() -> void:
	(%TurnPanel as Control).visible = false
	(%ForkPanel as Control).visible = false
	(%WinPanel as Control).visible = true
	var names: Array[String] = []
	var faces := %WinFaces
	for child: Node in faces.get_children():
		faces.remove_child(child)
		child.queue_free()
	var side := WIN_FACE_SIZE if race.winners.size() == 1 else WIN_FACE_SIZE * 0.6
	for index in race.winners:
		var player := race.players[index]
		names.append(player.name)
		var face := FaceIcon.new()
		face.custom_minimum_size = Vector2(side, side)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.color = player.color
		face.photo = Faces.texture(player.face)
		face.letter = player.name.left(1).to_upper()
		faces.add_child(face)
	if names.size() == 1:
		(%WinLabel as Label).text = "¡Ganó %s!" % names[0]
		(%Arrived as Label).text = CardRules.agree("Llegó {primero|primera} a la casa.", race.players[race.winners[0]].feminine)
	else:
		(%WinLabel as Label).text = "¡Empate!"
		(%Arrived as Label).text = "%s llegaron a la casa en la misma ronda." % and_list(names)
	var bets := bets_text(race)
	(%Bets as Label).text = bets
	(%Bets as Control).visible = not bets.is_empty()
	var minutes := roundi((Time.get_ticks_msec() - _started_msec) / 60000.0)
	(%Stats as Label).text = stats_text(minutes, race.rounds, race.lead_changes)
	_fireworks()


## Colors of the fireworks, in turn: each winner's color, then the same a
## bit lighter, so one winner still gets two shades
func firework_colors() -> Array[Color]:
	var colors: Array[Color] = []
	for index in race.winners:
		colors.append(race.players[index].color)
	for index in race.winners:
		colors.append(race.players[index].color.lightened(FIREWORK_LIGHTER))
	if colors.is_empty():
		colors.append(Color.WHITE)
	return colors


## Bursts of sparks in the winners' colors over the top of the screen, one
## after another
func _fireworks() -> void:
	var size := get_viewport().get_visible_rect().size
	var colors := firework_colors()
	var tween := create_tween()
	for i in FIREWORKS:
		var at := Vector2(randf_range(0.15, 0.85) * size.x, randf_range(0.08, 0.4) * size.y)
		tween.tween_callback(_burst.bind(at, colors[i % colors.size()]))
		tween.tween_interval(randf_range(0.25, 0.6))


func _burst(at: Vector2, color: Color) -> void:
	var burst := CPUParticles2D.new()
	burst.position = at
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.amount = 70
	burst.lifetime = 1.4
	burst.spread = 180.0
	burst.initial_velocity_min = 180.0
	burst.initial_velocity_max = 360.0
	burst.gravity = Vector2(0.0, 260.0)
	burst.damping_min = 60.0
	burst.damping_max = 90.0
	burst.scale_amount_min = 5.0
	burst.scale_amount_max = 8.0
	burst.color = color
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	burst.color_ramp = fade
	burst.finished.connect(burst.queue_free)
	(%WinPanel as Control).get_parent().add_child(burst)
	burst.emitting = true


## Players in the order their diaries show: who arrived, in the order they
## did, then the rest in turn order
func diary_order() -> Array[int]:
	var order: Array[int] = race.winners.duplicate()
	for i in race.players.size():
		if not i in order:
			order.append(i)
	return order


## The travel diary over the end of the race: a tab per car, the first one
## that arrived open (or player who)
func open_diary(who: int = -1) -> void:
	var order := diary_order()
	if who < 0:
		who = order[0]
	_clear(%DiaryTabs)
	var group := ButtonGroup.new()
	for index in order:
		var tab := Button.new()
		tab.text = race.players[index].name
		tab.toggle_mode = true
		tab.button_group = group
		tab.button_pressed = index == who
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.y = 64
		tab.set_meta("player", index)
		tab.pressed.connect(open_diary.bind(index))
		%DiaryTabs.add_child(tab)
	(%DiaryText as Label).text = diary_text(who)
	(%DiaryScroll as ScrollContainer).scroll_vertical = 0
	(%DiaryPanel as Control).visible = true


## Back from the travel diary to the end of the race
func close_diary() -> void:
	(%DiaryPanel as Control).visible = false


## The travel diary of player who, a paragraph per line
func diary_text(who: int) -> String:
	return "\n\n".join(PackedStringArray(TravelDiary.lines(race, who, _starts)))


## Who guessed at the departure the car that arrived first, like "Ana y
## Beto acertaron la apuesta."; empty when nobody bet
static func bets_text(p_race: Match) -> String:
	if p_race.players.all(func(p: Player) -> bool: return p.bet < 0):
		return ""
	var names: Array[String] = []
	for i in p_race.bet_winners():
		names.append(p_race.players[i].name)
	if names.is_empty():
		return "Nadie acertó la apuesta."
	if names.size() == 1:
		return "%s acertó la apuesta." % names[0]
	return "%s acertaron la apuesta." % and_list(names)


## How long the race lasted and how often the first car changed, to write
## down after a match and tune the rules
static func stats_text(minutes: int, rounds: int, changes: int) -> String:
	var lasted := "menos de un minuto" if minutes < 1 else ("1 minuto" if minutes == 1 else "%d minutos" % minutes)
	var round_text := "1 ronda" if rounds == 1 else "%d rondas" % rounds
	var change_text := "El primero no cambió nunca."
	if changes == 1:
		change_text = "El primero cambió 1 vez."
	elif changes > 1:
		change_text = "El primero cambió %d veces." % changes
	return "Duró %s y %s. %s" % [lasted, round_text, change_text]


## Puts every car on its tile, spreading the ones that share a spot. A hop
## goes from where the car rests, spread or not, to where it will rest, so
## it never jumps back to the middle of its tile first; the cars it leaves or
## joins slide along.
func _place_tokens() -> void:
	if map == null or map.layout == null:
		return
	var leaving: Array[int] = []
	var landing: Array[int] = []
	var along := 0.0
	for token in tokens:
		leaving.append(token.tile)
		landing.append(token.hop_to if token.hop_to >= 0 else token.tile)
		if token.hop_to >= 0:
			along = token.hop
	var from := _rest_points(leaving)
	var to := _rest_points(landing)
	for i in tokens.size():
		tokens[i].position = from[i].lerp(to[i], along)


## Where each car rests with its car on these tiles, spreading the ones that
## share a spot
func _rest_points(at_tiles: Array[int]) -> Array[Vector2]:
	var zoom := camera().zoom.x
	var bases: Array[Vector2] = []
	for i in tokens.size():
		bases.append(token_base(tokens[i], at_tiles[i]))
	var points: Array[Vector2] = []
	for i in tokens.size():
		var together: Array[int] = []
		for j in tokens.size():
			if bases[j].distance_to(bases[i]) * zoom < 2.0:
				together.append(j)
		var offset := Vector2.ZERO
		if together.size() > 1:
			var angle := TAU * together.find(i) / together.size() - PI / 2.0
			var spread := CAR_SPREAD if PlayerToken.show_car else SPREAD
			offset = Vector2.from_angle(angle) * spread / zoom
		points.append(bases[i] + offset)
	return points


## "9" switches every piece between the car and the face bubble, while the
## final look is decided
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode == KEY_9:
		toggle_pieces()
		get_viewport().set_input_as_handled()


## Switches every piece between the car and the face bubble
func toggle_pieces() -> void:
	PlayerToken.show_car = not PlayerToken.show_car
	_place_tokens()


func _on_skip_input(event: InputEvent) -> void:
	if _is_press(event):
		finish_move()


## Tapping the face of the player whose turn it is goes to their car, like
## the button that follows the car
func _on_face_input(event: InputEvent) -> void:
	if _is_press(event):
		map.go_to_car()


static func _is_press(event: InputEvent) -> bool:
	return (event is InputEventMouseButton and (event as InputEventMouseButton).pressed) \
		or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed)


## Puts the player at the fork on a route, closes the choice and shows the
## sign of the next player. False when the route can't be picked.
func pick_route(route_id: String) -> bool:
	var player := race.current_player()
	if not race.choose_route(route_id):
		return false
	(%ForkPanel as Control).visible = false
	(%TurnPanel as Control).visible = true
	map.bottom_space = PANEL_HEIGHT
	if race.is_over():
		_show_winners()
		return true
	_show_sign("%s sigue por la %s." % [player.name, player.board.route.name])
	return true


## The text of a route's button at the fork: its name, the tiles to the
## house from the fork and what it is like
static func route_option_text(board: Board) -> String:
	var fork := board.fork_tile()
	var left := board.size() - 1 - (fork.index if fork != null else 0)
	var text := "%s: %d casilleros hasta la casa" % [board.route.name, left]
	if not board.description.is_empty():
		text += "\n%s" % board.description
	return text


## Day/month/year of an ISO date, like 1/4/2025
static func short_date(iso: String) -> String:
	var parts := iso.split("-")
	if parts.size() != 3:
		return iso
	return "%d/%d/%s" % [int(parts[2]), int(parts[1]), parts[0]]


## The choice at the fork for the player whose turn it is: one button per
## route and the train, greyed out, with the whole trip in view
func _show_fork(said: String) -> void:
	var player := race.current_player()
	(%TurnPanel as Control).visible = false
	(%ForkPanel as Control).visible = true
	_fade_in(%ForkPanel as Control)
	(%ForkSaid as Label).text = said
	(%ForkTitle as Label).text = "¿Por dónde sigue %s?" % player.name
	var options := %ForkOptions
	for child: Node in options.get_children():
		options.remove_child(child)
		child.queue_free()
	for route_id in race.boards:
		var button := Button.new()
		button.text = route_option_text(race.boards[route_id])
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size.y = 96
		button.add_theme_font_size_override("font_size", 24)
		button.set_meta("route", route_id)
		button.pressed.connect(pick_route.bind(route_id))
		options.add_child(button)
	map.bottom_space = FORK_PANEL_HEIGHT
	map.fit_all(true)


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
