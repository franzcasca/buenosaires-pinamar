## One family in the race: who they are and where their car is.
class_name Player
extends RefCounted

## Name shown on the turn sign
var name: String
## Id of who they are in content/personajes.json, empty without one
var character_id := ""
## Who rides with them; they only show in texts and faces
var companions: Array[Character] = []
## Path of their face photo, empty to use the color
var face: String
## Id of their car piece in Cars, empty to show the face bubble only
var car := ""
## Token color, also behind the photo
var color := Color.WHITE
## Where they leave from, an id of content/routes/partidas.json
var start_id := "martinez"
## Their route, like "ruta2", empty until they pick one at the fork
var route_id := ""
## The board of their route; before picking one, the shortest board (the
## trunk is the same on every board)
var board: Board
## Index of the tile their car is on
var tile := 0
## How they left home, or null for normal traffic
var departure: Departure


## Puts them on the board of a route, on the same tile
func take_route(p_board: Board) -> void:
	board = p_board
	route_id = p_board.route.id


## Whether they picked their route
func has_route() -> bool:
	return not route_id.is_empty()


## Their traffic level, one of DepartureRules.LEVELS
func traffic() -> String:
	return departure.level if departure != null else DepartureRules.NORMAL


## Tiles left to the house
func tiles_left() -> int:
	return board.size() - 1 - tile


## Whether they reached the house
func arrived() -> bool:
	return tile >= board.size() - 1
