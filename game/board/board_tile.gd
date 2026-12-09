## One square of the board, on the real road.
class_name BoardTile
extends RefCounted

## Where the players start
const START := "start"
## The house: the first to land here wins
const FINISH := "finish"
## Nothing happens
const ROAD := "road"
## Spins the wheel of the stop
const STOP := "stop"
## Stops the car even with steps left, then spins the wheel
const MANDATORY_STOP := "mandatory_stop"
## Where the road splits: the car stops and its player picks a route
const FORK := "fork"
## Ruta 11 gravel: -1 to the die
const GRAVEL := "gravel"
## A toll: stops the car even with steps left; to go on, its player has to
## roll the toll's value or more, one try per turn
const TOLL := "toll"
## Draws a luck card: mostly good. Spread by the builder over plain filler
const LUCK := "luck"
## Draws a misfortune card: mostly bad. Spread by the builder over plain
## filler
const MISFORTUNE := "misfortune"
## Types a tile may be given in content/
const TYPES: Array[String] = [START, FINISH, ROAD, STOP, MANDATORY_STOP, GRAVEL, FORK, TOLL]
## Types the builder spreads over plain filler, with the counts of the layout
const SPREAD_TYPES: Array[String] = [LUCK, MISFORTUNE]
## List of cards drawn on a luck tile (content/tarjetas.csv)
const LUCK_DECK := "suerte"
## List of cards drawn on a misfortune tile
const MISFORTUNE_DECK := "desgracia"
## Types that need a wheel
const TYPES_WITH_WHEEL: Array[String] = [STOP, MANDATORY_STOP]
## Wheels a stop may spin: the list of cards it draws from (content/tarjetas.csv)
const WHEELS: Array[String] = ["baño", "nafta", "foto", "parrilla", "atalaya", "pipinas"]

## Position on the board, from 0 (start) to the last tile (finish)
var index: int
## Region number (1 is Zona Norte, 5 is Pinamar)
var region: int
## Distance on the real road
var km: float
## Point on the road, as (lon, lat)
var pos: Vector2
## One of TYPES
var type: String = ROAD
## Id of the real or invented stop anchored here, empty for plain road
var stop_id: String
## Name to show, empty for plain road
var name: String
## Wheel spun here, one of WHEELS, empty when there is none
var wheel: String
## Whether the stop was added from content/paradas instead of a route file
var invented: bool
## Whether it is a filler tile named after a real place: it counts as
## filler (gravel, luck and misfortune go on it like on plain road)
var place: bool
## Least roll that pays a toll, from 1 to 6; 0 when the tile is no toll
var pay: int
## Stretch of the board: BoardBuilder.TRUNK, a route id or BoardBuilder.TAIL
var segment: String
## Whether passing here rolls the traffic of the car again
var resort: bool
## Same on every board for a tile of a shared stretch, like "tail:3", so
## the map draws it once
var key: String


## Deck of the card drawn on landing here: the stop's wheel, LUCK_DECK or
## MISFORTUNE_DECK; empty when landing draws nothing
func deck() -> String:
	if type == LUCK:
		return LUCK_DECK
	if type == MISFORTUNE:
		return MISFORTUNE_DECK
	if type in TYPES_WITH_WHEEL:
		return wheel
	return ""
