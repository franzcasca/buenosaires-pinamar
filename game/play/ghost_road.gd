## The ghost road (GDD, "Camino fantasma"): a dirt road nobody sees until a
## car lands on its entry. It joins two plain tiles of the routes' own
## stretches (after the fork, before the shared tail), on the same route or
## the other one. Only the first car that finds it rides it: one tile a
## turn, the engine dies in the middle one, and it is gone once the car
## comes out.
class_name GhostRoad
extends RefCounted

## Rules file
const RULES_PATH := "res://content/reglas.json"

## Route of the entry tile
var entry_route: String
## Index of the entry tile on its board
var entry: int
## Route of the exit tile
var exit_route: String
## Index of the exit tile on its board
var exit: int
## Tiles of the ghost road itself, between the entry and the exit
var tiles := 3
## List of cards drawn on each of its tiles (content/tarjetas.csv)
var deck := "fantasma"
## Player who found it, -1 until someone lands on the entry
var who := -1
## Tile of the ghost road the car is on, from 1 to tiles; 0 before going in
var step := 0
## Whether the car came out and the road is gone
var gone := false


## The rules of content/reglas.json, "ghost": chance (of a ghost road in a
## game), tiles, skip_min and skip_max (tiles of the routes it skips, counted
## in what is left to the house), deck
static func rules(path: String = RULES_PATH) -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary and (data as Dictionary).get("ghost") is Dictionary:
		return (data as Dictionary)["ghost"]
	return {}


## A ghost road between two plain tiles of these boards, picked at random
## with these rules, or null when the dice say no or nothing fits
static func pick(boards: Dictionary[String, Board], rng: RandomNumberGenerator, p_rules: Dictionary = rules()) -> GhostRoad:
	if rng.randf() >= float(p_rules.get("chance", 1.0)):
		return null
	var skip_min := int(p_rules.get("skip_min", 30))
	var skip_max := int(p_rules.get("skip_max", 35))
	var pairs: Array[Array] = []
	for from_route in boards:
		for from_tile in _plain(boards[from_route]):
			var left := boards[from_route].size() - 1 - from_tile
			for to_route in boards:
				for to_tile in _plain(boards[to_route]):
					var skip := left - (boards[to_route].size() - 1 - to_tile)
					if skip >= skip_min and skip <= skip_max:
						pairs.append([from_route, from_tile, to_route, to_tile])
	if pairs.is_empty():
		return null
	var pair: Array = pairs[rng.randi_range(0, pairs.size() - 1)]
	var road := GhostRoad.new()
	road.entry_route = pair[0]
	road.entry = pair[1]
	road.exit_route = pair[2]
	road.exit = pair[3]
	road.tiles = maxi(int(p_rules.get("tiles", 3)), 1)
	road.deck = str(p_rules.get("deck", "fantasma"))
	return road


## The tile where the engine dies
func middle() -> int:
	return ceili(tiles / 2.0)


## Whether player who is riding it now
func riding(p_who: int) -> bool:
	return p_who == who and not gone


## Whether a car on this route and tile finds it now
func found_at(route_id: String, tile: int) -> bool:
	return who < 0 and not gone and route_id == entry_route and tile == entry


## Plain tiles of a board's own stretch: no card, no gravel, no stop
static func _plain(board: Board) -> Array[int]:
	var found: Array[int] = []
	for tile in board.tiles:
		if tile.segment == board.route.id and tile.type == BoardTile.ROAD:
			found.append(tile.index)
	return found
