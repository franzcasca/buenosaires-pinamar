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
## Ruta 11 gravel: -1 to the die
const GRAVEL := "gravel"
## Types a tile may be given in content/
const TYPES: Array[String] = [START, FINISH, ROAD, STOP, MANDATORY_STOP, GRAVEL]
## Types that need a wheel
const TYPES_WITH_WHEEL: Array[String] = [STOP, MANDATORY_STOP]
## Wheels a stop may spin (their texts come in a later step)
const WHEELS: Array[String] = ["bathroom", "fuel", "photo", "grill", "toll", "atalaya", "pipinas"]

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
