## A race in progress: the players, whose turn it is and who won. Each turn
## rolls the die (with the hidden catch-up, the player's traffic and the
## gravel under the car), moves
## the car tile by tile and stops it at a mandatory stop, a toll or the fork.
## A car reaches the house with steps to spare or not. The race ends with the
## round where the first car arrives: the players after it still play, and
## whoever else arrives ties. At the fork the player picks a route before
## the turn passes; they go on along it next turn. At a toll the player first rolls to pay (with the
## catch-up, without traffic): with the toll's value or more they roll again
## and move on in the same turn; with less, the car stays and the turn
## passes.
class_name Match
extends RefCounted

## The race the game screen plays next, left by the setup screen
static var next: Match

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
## The dice
var rng := RandomNumberGenerator.new()
## What a gravel tile adds to the die of a car on it
var gravel_change := -1

var _over := false


## A race for these players, all at the start, with the rules of content/.
## p_boards are the routes to pick from at the fork; empty takes the boards
## of the players who already have a route. A player without a route rides
## the shortest board until the fork.
static func create(p_players: Array[Player], p_catch_up: CatchUp = null, p_departures: DepartureRules = null, p_boards: Dictionary[String, Board] = {}) -> Match:
	var race := Match.new()
	race.players = p_players
	race.gravel_change = load_gravel_change()
	race.catch_up = p_catch_up if p_catch_up != null else CatchUp.load_rules()
	race.departures = p_departures if p_departures != null else DepartureRules.load_rules()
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


## The board with the fewest tiles, or null without boards
func shortest_board() -> Board:
	var best: Board = null
	for route_id in boards:
		if best == null or boards[route_id].size() < best.size():
			best = boards[route_id]
	return best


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
	player.take_route(board)
	_pass_turn()
	return true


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


## Everything added to the current player's die: traffic and gravel
func die_change() -> int:
	return traffic_change() + tile_change()


## What gravel adds to a die, from content/reglas.json ("tiles", "gravel_change")
static func load_gravel_change(path: String = CatchUp.RULES_PATH) -> int:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary and (data as Dictionary).get("tiles") is Dictionary:
		return int(((data as Dictionary)["tiles"] as Dictionary).get("gravel_change", -1))
	return -1


## Rolls for the current player and moves them, with the change of their
## traffic; the car always moves at least one tile. At a toll it first rolls
## to pay, and moves only if it pays. Nothing happens while the player at the
## fork has not picked a route.
func take_turn() -> MatchTurn:
	if awaiting_route():
		push_warning("Pick a route at the fork before rolling")
		var none := MatchTurn.new()
		none.player = current
		none.at_fork = true
		return none
	var tilt := catch_up.tilt(current, trip_left())
	var pay := 0
	var paid_with := 0
	if at_toll():
		var player := current_player()
		pay = player.board.tiles[player.tile].pay
		paid_with = catch_up.roll(rng, tilt)
		if paid_with < pay:
			var stuck := MatchTurn.new()
			stuck.player = current
			stuck.toll_pay = pay
			stuck.toll_roll = paid_with
			_pass_turn()
			return stuck
	var face := catch_up.roll(rng, tilt)
	var traffic := traffic_change()
	var gravel := tile_change()
	var steps := maxi(face + traffic + gravel, 1)
	var turn := move_current(steps)
	turn.roll = face
	turn.change = steps - face
	turn.traffic = traffic
	turn.gravel = gravel
	turn.toll_pay = pay
	turn.toll_roll = paid_with
	return turn


## Moves the current player this many tiles and passes the turn, unless the
## car stops at the fork without a route
func move_current(steps: int) -> MatchTurn:
	var turn := MatchTurn.new()
	turn.player = current
	turn.roll = steps
	if is_over():
		return turn
	var player := current_player()
	var last := player.board.size() - 1
	for step in steps:
		if player.tile >= last:
			break
		player.tile += 1
		turn.path.append(player.tile)
		var type := player.board.tiles[player.tile].type
		if type == BoardTile.MANDATORY_STOP or type == BoardTile.TOLL or (type == BoardTile.FORK and not player.has_route()):
			turn.held = step < steps - 1
			turn.at_fork = type == BoardTile.FORK
			break
	if player.arrived():
		winners.append(current)
		turn.won = true
	if not turn.at_fork:
		_pass_turn()
	return turn


## Gives the turn to the next player who is still on the road. Once someone
## has arrived, the race ends when the round does.
func _pass_turn() -> void:
	for i in players.size():
		current += 1
		if current >= players.size():
			current = 0
			if not winners.is_empty():
				_over = true
				return
		if current not in winners:
			return
