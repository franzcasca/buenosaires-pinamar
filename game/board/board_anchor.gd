## A stop that takes a tile of its own: a real one chosen in
## content/boards/tablero.json, or an invented one from content/paradas.
class_name BoardAnchor
extends RefCounted

## Unique within its route, like "atalaya"
var id: String
## Name shown in the game
var name: String
## Distance on the real road
var km: float
## Region number, from the route
var region: int
## One of BoardTile.TYPES
var type: String
## One of BoardTile.WHEELS, or empty
var wheel: String
## Least roll that pays it, when it is a toll
var pay: int
## Filler tiles between the stop before it and this one, in the full game
var fill: int
## Stretch of its tile: BoardBuilder.TRUNK, a route id or BoardBuilder.TAIL
var segment: String
## Whether passing it rolls the traffic of the car again ("traffic" in
## the layout)
var resort: bool
## Whether it comes from content/paradas
var invented: bool
## Whether it is a real place that only names a filler tile ("places" in
## the route file): it takes a free filler tile, never one of a stop
var place: bool


## Why this anchor can't go on the board, or an empty string if it can
func check() -> String:
	if name.is_empty():
		return "no name"
	if id.is_empty():
		return "no id"
	if type not in BoardTile.TYPES:
		return "unknown type '%s'" % type
	if type in BoardTile.TYPES_WITH_WHEEL and wheel not in BoardTile.WHEELS:
		return "type '%s' needs a wheel (%s)" % [type, ", ".join(PackedStringArray(BoardTile.WHEELS))]
	if not wheel.is_empty() and type not in BoardTile.TYPES_WITH_WHEEL:
		return "type '%s' has no wheel" % type
	if type == BoardTile.TOLL and (pay < 1 or pay > 6):
		return "a toll needs 'pay', from 1 to 6"
	if pay != 0 and type != BoardTile.TOLL:
		return "only a toll has 'pay'"
	return ""
