## A race in progress: the players, whose turn it is and who won. Each turn
## rolls the die (with the hidden catch-up and the player's traffic), moves the car tile by tile, stops
## it at a mandatory stop and ends the race when someone reaches the house,
## with steps to spare or not.
class_name Match
extends RefCounted

## The race the game screen plays next, left by the setup screen
static var next: Match

## Everyone in the race, in turn order
var players: Array[Player] = []
## Index of the player whose turn it is
var current := 0
## Index of the winner, or -1 while racing
var winner := -1
## The hidden catch-up of the die
var catch_up: CatchUp
## The departure rules: how each player's traffic changes the die
var departures: DepartureRules
## The dice
var rng := RandomNumberGenerator.new()


## A race for these players, all at the start, with the rules of content/
static func create(p_players: Array[Player], p_catch_up: CatchUp = null, p_departures: DepartureRules = null) -> Match:
	var race := Match.new()
	race.players = p_players
	race.catch_up = p_catch_up if p_catch_up != null else CatchUp.load_rules()
	race.departures = p_departures if p_departures != null else DepartureRules.load_rules()
	race.rng.randomize()
	for player in p_players:
		player.tile = 0
	return race


## Whether someone reached the house
func is_over() -> bool:
	return winner >= 0


## The player whose turn it is
func current_player() -> Player:
	return players[current]


## Part of the trip each player has left, in turn order, counted in tiles of
## the shortest board in the race (the catch-up distance)
func trip_left() -> Array[float]:
	var shortest := 1 << 30
	for player in players:
		shortest = mini(shortest, player.board.size() - 1)
	var left: Array[float] = []
	for player in players:
		left.append(float(player.tiles_left()) / (player.board.size() - 1) * shortest)
	return left


## What traffic adds to the current player's die, in the region of the tile
## their car is on
func die_change() -> int:
	var player := current_player()
	var region := player.board.tiles[player.tile].region
	return departures.die_change(player.traffic(), player.board.route.id, region)


## Rolls for the current player and moves them, with the change of their
## traffic; the car always moves at least one tile
func take_turn() -> MatchTurn:
	var tilt := catch_up.tilt(current, trip_left())
	var face := catch_up.roll(rng, tilt)
	var steps := maxi(face + die_change(), 1)
	var turn := move_current(steps)
	turn.roll = face
	turn.change = steps - face
	return turn


## Moves the current player this many tiles and passes the turn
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
		if player.board.tiles[player.tile].type == BoardTile.MANDATORY_STOP:
			turn.held = step < steps - 1
			break
	if player.arrived():
		winner = current
		turn.won = true
		return turn
	current = (current + 1) % players.size()
	return turn
