## A race in progress: the players, whose turn it is and who won. Each turn
## rolls the die (with the hidden catch-up, the player's traffic and the
## gravel under the car), moves the car tile by tile and stops it at a
## mandatory stop, a toll or the fork. Where the car stops, a luck,
## misfortune or stop tile draws a card (CardRules) that may move it, make it
## lose a turn, roll again or give a hand card. A car reaches the house with
## steps to spare or not. The race ends with the round where the first car
## arrives: the players after it still play, and whoever else arrives ties.
## At the fork the player picks a route before the turn passes; they go on
## along it next turn. At a toll the player first rolls to pay (with the
## catch-up, without traffic): with the toll's value or more they roll again
## and move on in the same turn; with less, the car stays and the turn
## passes. Before rolling, a player may play one card of their hand, for
## their own car or against another.
class_name Match
extends RefCounted

## The race the game screen plays next, left by the setup screen
static var next: Match

## The ghost road of this race, or null (place_ghost picks one)
var ghost: GhostRoad

## Everyone in the race, in turn order
var players: Array[Player] = []
## The board of each route, by route id
var boards: Dictionary[String, Board] = {}
## Index of the player whose turn it is
var current := 0
## Indexes of the players who reached the house, in the order they did;
## more than one is a tie
var winners: Array[int] = []
## The hidden catch-up of the die
var catch_up: CatchUp
## The departure rules: how each player's traffic changes the die
var departures: DepartureRules
## The cards drawn on landing and dealt to the hands
var cards: CardRules
## Players who lost the turn that just went by, in order
var skipped: Array[int] = []
## The dice
var rng := RandomNumberGenerator.new()
## What a gravel tile adds to the die of a car on it
var gravel_change := -1
## Stop decks that may draw a second card too, to the deck of that card
## (like "nafta" to "baño")
var extra_decks: Dictionary[String, String] = {}
## Chance of that second card, by stop deck
var extra_chances: Dictionary[String, float] = {}
## Id of the hand card that is the urge to pee
var urge_card := "ganas"
## What the urge to pee adds to the die at first
var urge_change := -1
## Turns of the player after which the urge takes that much more
var urge_every := 3
## The most the urge takes from the die
var urge_max := -3
## Decks whose cards take the urge away (a bathroom)
var urge_relief: Array[String] = ["baño"]
## Turns of the player without the urge after a card of those decks
var relief_turns := 8
## Whether the current player already played a hand card this turn
var played := false
## Rounds started so far (the first is 1): at the end, how many it lasted
var rounds := 1
## Every turn played, in order: rolls, hand cards and routes picked at the
## fork, for the travel diary
var history: Array[MatchTurn] = []
## Times the first car changed, counted at the end of each round
var lead_changes := 0

var _over := false
## Who was first at the end of the last round, or -1 while tied
var _leader := -1


## A race for these players, all at the start, with the rules of content/.
## p_boards are the routes to pick from at the fork; empty takes the boards
## of the players who already have a route. A player without a route rides
## the shortest board until the fork.
static func create(p_players: Array[Player], p_catch_up: CatchUp = null, p_departures: DepartureRules = null, p_boards: Dictionary[String, Board] = {}, p_cards: CardRules = null) -> Match:
	var race := Match.new()
	race.players = p_players
	race.gravel_change = load_gravel_change()
	race.load_extra_decks()
	race.load_urge()
	race.catch_up = p_catch_up if p_catch_up != null else CatchUp.load_rules()
	race.departures = p_departures if p_departures != null else DepartureRules.load_rules()
	if p_cards == null:
		p_cards = CardRules.load_rules()
		p_cards.rest = load_card_rest()
	race.cards = p_cards
	race.rng.randomize()
	race.boards = p_boards.duplicate()
	if race.boards.is_empty():
		for player in p_players:
			if player.has_route():
				race.boards[player.route_id] = player.board
	var shortest := race.shortest_board()
	for player in p_players:
		player.tile = 0
		if not player.has_route():
			player.board = shortest
	return race


## Picks the ghost road of the race with the rules of content/reglas.json;
## it may be none
func place_ghost(p_rules: Dictionary = GhostRoad.rules()) -> void:
	ghost = GhostRoad.pick(boards, rng, p_rules)


## Whether player who is riding the ghost road now
func in_ghost(who: int = current) -> bool:
	return ghost != null and ghost.riding(who)


## A turn on the ghost road: one tile without the die, a card of its own on
## each tile, the engine dying on the middle one (a lost turn), and out to
## the exit, on its route, after the last one. Then the road is gone.
func _ghost_turn() -> MatchTurn:
	var player := current_player()
	var turn := _new_turn(current)
	ghost.step += 1
	turn.ghost_step = ghost.step
	if ghost.step > ghost.tiles:
		player.take_route(boards[ghost.exit_route])
		player.tile = ghost.exit
		ghost.gone = true
		turn.path.append(player.tile)
	else:
		turn.path.append(player.tile)
		if cards != null:
			var no_move: Array[String] = [TileCard.MOVE]
			_draw(turn, current, [ghost.deck] as Array[String], no_move)
		if ghost.step == ghost.middle():
			player.lost_turns += 1
			turn.engine_off = true
	if not turn.roll_again:
		_pass_turn()
	return turn


## The board with the fewest tiles, or null without boards
func shortest_board() -> Board:
	var best: Board = null
	for route_id in boards:
		if best == null or boards[route_id].size() < best.size():
			best = boards[route_id]
	return best


## Players whose bet on who arrives first came true, in turn order; a bet
## on any of those who tied counts
func bet_winners() -> Array[int]:
	var right: Array[int] = []
	for i in players.size():
		if players[i].bet in winners:
			right.append(i)
	return right


## Whether the race is over: someone reached the house and the round ended
func is_over() -> bool:
	return _over


## The player whose turn it is
func current_player() -> Player:
	return players[current]


## Whether the player whose turn it is has to pay the toll their car is on
func at_toll() -> bool:
	var player := current_player()
	return not is_over() and player.board.tiles[player.tile].type == BoardTile.TOLL


## Whether the player whose turn it is stopped at the fork and has to pick a
## route before the turn passes
func awaiting_route() -> bool:
	var player := current_player()
	return not is_over() and not player.has_route() and player.board.tiles[player.tile].type == BoardTile.FORK


## Puts the player at the fork on a route and passes the turn. False (and
## nothing changes) when nobody is waiting at the fork or there is no such
## route.
func choose_route(route_id: String) -> bool:
	if not awaiting_route() or not boards.has(route_id):
		return false
	var player := current_player()
	var board := boards[route_id]
	var fork := board.fork_tile()
	if fork == null or fork.index != player.tile:
		push_error("Route '%s' has no fork at tile %d" % [route_id, player.tile])
		return false
	var picked := _new_turn(current)
	picked.route_picked = route_id
	player.take_route(board)
	_pass_turn()
	return true


## A turn of player who, from where their car is now, kept in history
func _new_turn(who: int) -> MatchTurn:
	var turn := MatchTurn.new()
	turn.player = who
	turn.at_round = rounds
	turn.from_tile = players[who].tile
	turn.route_id = players[who].route_id
	history.append(turn)
	return turn


## Part of the trip each player has left, in turn order, counted in tiles of
## the shortest board (the catch-up distance). Before picking a route a car
## rides the shortest board, so it counts the shortest way.
func trip_left() -> Array[float]:
	var short_board := shortest_board()
	var shortest := short_board.size() - 1 if short_board != null else 1
	var left: Array[float] = []
	for player in players:
		left.append(float(player.tiles_left()) / (player.board.size() - 1) * shortest)
	return left


## What traffic adds to the current player's die, in the region of the tile
## their car is on
func traffic_change() -> int:
	var player := current_player()
	var region := player.board.tiles[player.tile].region
	return departures.die_change(player.traffic(), player.board.route.id, region)


## What the tile the current player's car is on adds to their die: gravel
func tile_change() -> int:
	var player := current_player()
	return gravel_change if player.board.tiles[player.tile].type == BoardTile.GRAVEL else 0


## What the urge to pee adds to the die of player who (the current one by
## default): urge_change, and that much more every urge_every of their
## turns, down to urge_max; 0 without the urge
func urge_change_of(who: int = current) -> int:
	var player := players[who]
	if player.urge == null:
		return 0
	var more := floori(float(maxi(player.urge_turns, 1) - 1) / maxi(urge_every, 1))
	return maxi(urge_change * (1 + more), urge_max)


## Everything added to the current player's die: traffic, gravel and the
## urge to pee
func die_change() -> int:
	return traffic_change() + tile_change() + urge_change_of()


## What gravel adds to a die, from content/reglas.json ("tiles", "gravel_change")
static func load_gravel_change(path: String = CatchUp.RULES_PATH) -> int:
	return int(_tile_rules(path).get("gravel_change", -1))


## How many draws a card rests before it can come out again, from
## content/reglas.json ("decks", "rest")
static func load_card_rest(path: String = CatchUp.RULES_PATH) -> int:
	return maxi(int(_rules_part(path, "decks").get("rest", 0)), 0)


## Reads the stops that may draw a second card from content/reglas.json
## ("tiles", "extra_decks": stop deck to {"deck", "chance"})
func load_extra_decks(path: String = CatchUp.RULES_PATH) -> void:
	extra_decks.clear()
	extra_chances.clear()
	var extras: Variant = _tile_rules(path).get("extra_decks")
	if not extras is Dictionary:
		return
	for deck: Variant in extras:
		var entry: Variant = (extras as Dictionary)[deck]
		if not entry is Dictionary or str((entry as Dictionary).get("deck", "")).is_empty():
			push_warning("Extra deck '%s' skipped: needs a 'deck'" % deck)
			continue
		extra_decks[str(deck)] = str((entry as Dictionary)["deck"])
		extra_chances[str(deck)] = clampf(float((entry as Dictionary).get("chance", 0.0)), 0.0, 1.0)


## Reads the urge to pee from content/reglas.json ("urge": card, change,
## every, max, relieved_by)
func load_urge(path: String = CatchUp.RULES_PATH) -> void:
	var urge := _rules_part(path, "urge")
	urge_card = str(urge.get("card", urge_card))
	urge_change = int(urge.get("change", urge_change))
	urge_every = maxi(int(urge.get("every", urge_every)), 1)
	urge_max = int(urge.get("max", urge_max))
	relief_turns = maxi(int(urge.get("relief_turns", relief_turns)), 0)
	var relief: Variant = urge.get("relieved_by")
	if relief is Array:
		urge_relief.clear()
		for deck: Variant in relief:
			urge_relief.append(str(deck))


## The "tiles" part of content/reglas.json, empty when it is missing
static func _tile_rules(path: String) -> Dictionary:
	return _rules_part(path, "tiles")


## A part of content/reglas.json, empty when it is missing
static func _rules_part(path: String, part: String) -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary and (data as Dictionary).get(part) is Dictionary:
		return (data as Dictionary)[part]
	return {}


## Rolls for the current player and moves them, with the change of their
## traffic; the car always moves at least one tile. At a toll it first rolls
## to pay, and moves only if it pays (and when it can't, says why). money, a
## card of the player's hand that pays a toll, pays it without rolling and
## is used up. Nothing happens while the player at the fork has not picked a
## route.
func take_turn(money: HandCard = null) -> MatchTurn:
	if awaiting_route():
		push_warning("Pick a route at the fork before rolling")
		var none := MatchTurn.new()
		none.player = current
		none.at_fork = true
		return none
	if in_ghost():
		return _ghost_turn()
	var tilt := catch_up.tilt(current, trip_left())
	var pay := 0
	var paid_with := 0
	if money != null and not can_pay_with(money):
		push_warning("Card '%s' can't pay here" % money.name)
		money = null
	if at_toll():
		var player := current_player()
		pay = player.board.tiles[player.tile].pay
		if money != null:
			player.hand.erase(money)
		else:
			paid_with = catch_up.roll(rng, tilt)
		if money == null and paid_with < pay:
			var stuck := _new_turn(current)
			stuck.toll_pay = pay
			stuck.toll_roll = paid_with
			if cards != null:
				stuck.toll_fail = cards.toll_fail(rng)
			_pass_turn()
			return stuck
	var face := catch_up.roll(rng, tilt)
	var traffic := traffic_change()
	var gravel := tile_change()
	var urge := urge_change_of()
	var steps := maxi(face + traffic + gravel + urge, 1)
	var turn := move_current(steps)
	turn.roll = face
	turn.change = steps - face
	turn.traffic = traffic
	turn.gravel = gravel
	turn.urge = urge
	turn.toll_pay = pay
	turn.toll_roll = paid_with
	turn.toll_card = money
	return turn


## The first card of the current player's hand that pays the toll their car
## is at, or null
func toll_money() -> HandCard:
	if not at_toll():
		return null
	for card in current_player().hand:
		if card.effect == HandCard.PAY_TOLL:
			return card
	return null


## Whether this card of the current player's hand pays the toll their car is
## at
func can_pay_with(card: HandCard) -> bool:
	return at_toll() and card.effect == HandCard.PAY_TOLL and card in current_player().hand


## Whether a player has more cards than fit in a hand and has to drop one
func must_drop(who: int) -> bool:
	return players[who].hand.size() > Player.HAND_SIZE


## Drops a card from a player's hand. False (and nothing changes) when the
## card is not in it.
func drop_card(who: int, card: HandCard) -> bool:
	if not card in players[who].hand:
		return false
	players[who].hand.erase(card)
	return true


## Whether the current player can play this card of their hand now, on
## player target for a card against another car: one card a turn, before
## rolling. A held card works by itself, and a card that moves the player's
## own car can't skip the toll it is at.
func can_play(card: HandCard, target: int = -1) -> bool:
	var player := current_player()
	if is_over() or played or awaiting_route() or in_ghost():
		return false
	if card == player.urge and card != null:
		return true
	if not card in player.hand:
		return false
	match card.target:
		HandCard.SELF:
			return not (card.effect == HandCard.MOVE and at_toll())
		HandCard.OTHER:
			return target in targets(card)
	return false


## The players a card against another car can be played on: the others
## still on the road. A car sent to a stop needs one ahead of it, with no
## toll or fork before it.
func targets(card: HandCard) -> Array[int]:
	var found: Array[int] = []
	for i in players.size():
		if i == current or i in winners:
			continue
		if card.effect == HandCard.TO_STOP and stop_ahead(i) < 0:
			continue
		if card.effect == HandCard.GIVE_URGE and not can_get_urge(i):
			continue
		found.append(i)
	return found


## The closest stop (a stop or mandatory stop) ahead of a player's car, or
## -1 when a toll, the fork or the house comes first
func stop_ahead(who: int) -> int:
	var player := players[who]
	for index in range(player.tile + 1, player.board.size()):
		var type := player.board.tiles[index].type
		if type in BoardTile.TYPES_WITH_WHEEL:
			return index
		if type == BoardTile.TOLL or type == BoardTile.FORK or type == BoardTile.FINISH:
			return -1
	return -1


## Plays a card of the current player's hand, on target for one against
## another car, and uses it up; then the player still rolls. Returns what
## happened to the car it was played on (player is that car's index), or
## null when it can't be played. A card that moves a car draws no card
## where it stops, except the one that sends a car to a stop; that one never
## rolls again there.
func play_card(card: HandCard, target: int = -1) -> MatchTurn:
	if not can_play(card, target):
		return null
	var who := current if card.target == HandCard.SELF or card == current_player().urge else target
	current_player().hand.erase(card)
	played = true
	var turn := _new_turn(who)
	turn.by = current
	turn.played = card
	if card == current_player().urge:
		current_player().urge = null
		current_player().urge_turns = 0
		turn.pit_stop = true
		_pass_turn()
		return turn
	match card.effect:
		HandCard.MOVE:
			if card.value > 0:
				_walk(card.value, turn.path, turn, who)
			else:
				_walk_back(-card.value, turn.path, who)
		HandCard.LOSE_TURN:
			turn.guarded = players[who].take_guard(card.cause)
			if turn.guarded == null:
				players[who].lost_turns += 1
				turn.lost_turn = true
		HandCard.TO_STOP:
			var stop := stop_ahead(who)
			_walk(stop - players[who].tile, turn.path, turn, who)
			var skip: Array[String] = [TileCard.ROLL_AGAIN]
			_land(turn, who, skip)
		HandCard.GIVE_URGE:
			turn.urged = _give_urge(who, CardRules.pick_companion(players[who], rng))
	if players[who].arrived() and not who in winners:
		winners.append(who)
		turn.won = true
		if who == current:
			_pass_turn()
	return turn


## Moves the current player this many tiles; where the car stops, a luck,
## misfortune or stop tile draws a card for them and does what it says. Then
## the turn passes, unless the car stops at the fork without a route or the
## card rolls again.
func move_current(steps: int) -> MatchTurn:
	if is_over():
		var none := MatchTurn.new()
		none.player = current
		return none
	var turn := _new_turn(current)
	turn.roll = steps
	var player := current_player()
	_walk(steps, turn.path, turn)
	if not turn.at_fork and not player.arrived():
		_land(turn)
	if ghost != null and ghost.found_at(player.route_id, player.tile):
		ghost.who = current
		turn.ghost_found = true
	if player.arrived():
		winners.append(current)
		turn.won = true
	if not turn.at_fork and not turn.roll_again:
		_pass_turn()
	return turn


## Moves the car of player who (the current one by default) forward up to
## steps tiles, adding each to path. A mandatory stop, a toll or the fork
## without a route holds it.
func _walk(steps: int, path: Array[int], turn: MatchTurn, who: int = current) -> void:
	var player := players[who]
	var last := player.board.size() - 1
	for step in steps:
		if player.tile >= last:
			break
		player.tile += 1
		path.append(player.tile)
		if player.board.tiles[player.tile].resort:
			_resort(turn, who)
		var type := player.board.tiles[player.tile].type
		if type == BoardTile.MANDATORY_STOP or type == BoardTile.TOLL or (type == BoardTile.FORK and not player.has_route()):
			turn.held = step < steps - 1
			turn.at_fork = type == BoardTile.FORK
			break


## Rolls the traffic of player who again, at a stop marked "traffic" in the
## board, and keeps in turn what it was and what it is now
func _resort(turn: MatchTurn, who: int) -> void:
	var player := players[who]
	var before := player.traffic()
	player.level = departures.resort(before, rng)
	if turn.traffic_from.is_empty():
		turn.traffic_from = before
	turn.traffic_to = player.level


## Moves the car of player who back up to steps tiles, adding each to path.
## It never goes back onto a toll or the fork, nor behind them.
func _walk_back(steps: int, path: Array[int], who: int = current) -> void:
	var player := players[who]
	for _step in steps:
		if player.tile <= 0:
			break
		var type := player.board.tiles[player.tile - 1].type
		if type == BoardTile.TOLL or type == BoardTile.FORK:
			break
		player.tile -= 1
		path.append(player.tile)


## Draws the card of the tile the car of player who stopped on, if it has
## one, and does what it says; cards with an effect in skip are left out. A
## stop with an extra deck (the bathroom at a gas station) may draw a second
## card, which never moves the car.
func _land(turn: MatchTurn, who: int = current, skip: Array[String] = []) -> void:
	var player := players[who]
	var tile := player.board.tiles[player.tile]
	var deck := tile.deck()
	if deck.is_empty() or cards == null:
		return
	var decks: Array[String] = [deck]
	if deck == CardRules.MISFORTUNE and player.traffic() == DepartureRules.JAMMED \
			and departures.die_change(DepartureRules.JAMMED, player.board.route.id, tile.region) != 0:
		decks.append(CardRules.JAMMED)
	if not can_get_urge(who):
		skip = skip.duplicate()
		skip.append(TileCard.URGE)
	_draw(turn, who, decks, skip)
	var extra: String = extra_decks.get(deck, "")
	if extra.is_empty() or rng.randf() >= extra_chances.get(deck, 0.0):
		return
	var second := MatchTurn.new()
	second.player = who
	second.deck = extra
	var no_move := skip.duplicate()
	no_move.append(TileCard.MOVE)
	var extra_decks_drawn: Array[String] = [extra]
	if _draw(second, who, extra_decks_drawn, no_move):
		turn.extra = second
		turn.roll_again = turn.roll_again or second.roll_again


## Draws a card from these decks for the car of player who and does what it
## says, keeping it in into; false when there was no card to draw
func _draw(into: MatchTurn, who: int, decks: Array[String], skip: Array[String]) -> bool:
	var player := players[who]
	var tilt := catch_up.tilt(who, trip_left())
	var card := cards.draw(decks, rng, catch_up, tilt, skip)
	if card == null:
		return false
	var companion := CardRules.pick_companion(player, rng)
	into.card = card
	into.card_text = CardRules.say(card.text, player, rng, companion)
	into.card_prompt = CardRules.say(card.prompt, player, rng, companion)
	if decks.any(func(deck: String) -> bool: return deck in urge_relief):
		into.relieved = player.urge != null
		player.urge = null
		player.urge_turns = 0
		player.relief_turns = relief_turns
	match card.effect:
		TileCard.MOVE:
			var steps := card.roll_value(rng)
			if steps > 0:
				_walk(steps, into.card_path, into, who)
			else:
				_walk_back(-steps, into.card_path, who)
		TileCard.LOSE_TURN:
			into.guarded = player.take_guard(card.cause)
			if into.guarded == null:
				player.lost_turns += 1
				into.lost_turn = true
		TileCard.ROLL_AGAIN:
			into.roll_again = true
		TileCard.CARD:
			var gained := cards.deal(rng, catch_up, tilt, card.card)
			if gained != null:
				into.gained = gained.dealt(CardRules.say(gained.name, player, rng, companion))
				into.hand_full = not player.take_card(into.gained)
		TileCard.URGE:
			into.urged = _give_urge(who, companion)
		TileCard.TRAFFIC:
			var before := player.traffic()
			player.level = departures.shift(before, card.value)
			if into.traffic_from.is_empty():
				into.traffic_from = before
			into.traffic_to = player.level
	return true


## Whether the car of player who can get the urge to pee: not when it
## already has it, nor for relief_turns of theirs after a bathroom
func can_get_urge(who: int) -> bool:
	var player := players[who]
	return player.urge == null and player.relief_turns <= 0 and cards != null and cards.hand.has(urge_card)


## Gives the urge to pee to the car of player who, named after companion;
## null (and nothing changes) when it can't get it
func _give_urge(who: int, companion: Character) -> HandCard:
	var player := players[who]
	if not can_get_urge(who):
		return null
	var urge := cards.hand[urge_card]
	player.urge = urge.dealt(CardRules.say(urge.name, player, rng, companion))
	player.urge_turns = 0
	return player.urge


## Gives the turn to the next player who is still on the road; one who lost
## a turn skips it (and lands in skipped). Once someone has arrived, the race
## ends when the round does.
func _pass_turn() -> void:
	skipped.clear()
	played = false
	for i in players.size() * 2 + 1:
		current += 1
		if current >= players.size():
			current = 0
			_check_leader()
			if not winners.is_empty():
				_over = true
				return
			rounds += 1
		if current in winners:
			continue
		if players[current].urge != null:
			players[current].urge_turns += 1
		players[current].relief_turns = maxi(players[current].relief_turns - 1, 0)
		if players[current].lost_turns > 0:
			players[current].lost_turns -= 1
			skipped.append(current)
			continue
		return


## At the end of a round: counts a change if someone else is now first on
## their own. A tie for first keeps the last one.
func _check_leader() -> void:
	var left := trip_left()
	var best := 0
	for i in left.size():
		if left[i] < left[best]:
			best = i
	for i in left.size():
		if i != best and is_equal_approx(left[i], left[best]):
			return
	if best == _leader:
		return
	if _leader >= 0:
		lead_changes += 1
	_leader = best
