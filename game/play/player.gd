## One family in the race: who they are and where their car is.
class_name Player
extends RefCounted

## Name shown on the turn sign
var name: String
## Path of their face photo, empty to use the color
var face: String
## Token color, also behind the photo
var color := Color.WHITE
## Where they leave from, an id of content/routes/partidas.json
var start_id := "martinez"
## The board of their route
var board: Board
## Index of the tile their car is on
var tile := 0
## How they left home, or null for normal traffic
var departure: Departure


## Their traffic level, one of DepartureRules.LEVELS
func traffic() -> String:
	return departure.level if departure != null else DepartureRules.NORMAL


## Tiles left to the house
func tiles_left() -> int:
	return board.size() - 1 - tile


## Whether they reached the house
func arrived() -> bool:
	return tile >= board.size() - 1
