## Colors and sizes of the map. The values in use live in map_style.tres, so
## they can be changed in the Godot inspector without touching code. Sizes
## are screen pixels: they stay the same at any zoom.
class_name MapStyle
extends Resource

## Behind everything
@export var background := Color(0.96, 0.89, 0.72)
## Ruta 2 line
@export var ruta2 := Color(0.17, 0.37, 0.66)
## Ruta 11 line
@export var ruta11 := Color(0.85, 0.47, 0.17)
## Any other route line
@export var other_route := Color(0.4, 0.4, 0.4)
## The road both routes share: Zona Norte to the fork, Esquina de Crotto to
## the house
@export var shared_road := Color(0.35, 0.35, 0.38)
## Width of a route line
@export var line_width := 6.0

## Plain road tile
@export var road := Color(1, 1, 1)
## Stop with a wheel
@export var stop := Color(0.24, 0.61, 0.31)
## Mandatory stop (Atalaya, Pipinas)
@export var mandatory_stop := Color(0.78, 0.21, 0.18)
## Gravel tile
@export var gravel := Color(0.55, 0.35, 0.17)
## Luck tile
@export var luck := Color(0.98, 0.84, 0.3)
## Misfortune tile
@export var misfortune := Color(0.2, 0.2, 0.22)
## The fork, where each player picks a route
@export var fork := Color(0.55, 0.2, 0.55)
## A toll, where the car stops and has to roll to pay
@export var toll := Color(0.12, 0.55, 0.62)
## Start tile
@export var start := Color(0.13, 0.22, 0.36)
## The house
@export var finish := Color(0.95, 0.72, 0.02)
## Ring around every tile
@export var tile_border := Color(0.25, 0.25, 0.25)
## Width of the ring
@export var tile_border_width := 2.0
## Radius of a tile
@export var tile_radius := 9.0
## Radius of the start, the house, the mandatory stops, the fork and the
## tolls
@export var big_tile_radius := 14.0

## Text of named places
@export var label := Color(0.13, 0.22, 0.36)
## Text of towns without a tile
@export var minor_label := Color(0.45, 0.45, 0.45)
## Outline behind the text, so it reads over the lines
@export var label_outline := Color(0.96, 0.89, 0.72)
## Text size
@export var label_size := 22
## Text size of towns without a tile
@export var minor_label_size := 18
## Text size of the route names
@export var route_label_size := 28
## Width of the outline behind the text
@export var label_outline_size := 8
## Gap between a tile and its name
@export var label_gap := 6.0
## From this zoom on, every tile with a name shows it
@export var mid_zoom := 0.8
## From this zoom on, towns without a tile show their name too
@export var near_zoom := 2.5


## Line color of a route, like "ruta2"
func route_color(route_id: String) -> Color:
	match route_id:
		"ruta2":
			return ruta2
		"ruta11":
			return ruta11
	return other_route


## Fill color of a tile type (BoardTile.TYPES)
func tile_color(type: String) -> Color:
	match type:
		BoardTile.STOP:
			return stop
		BoardTile.MANDATORY_STOP:
			return mandatory_stop
		BoardTile.FORK:
			return fork
		BoardTile.TOLL:
			return toll
		BoardTile.GRAVEL:
			return gravel
		BoardTile.LUCK:
			return luck
		BoardTile.MISFORTUNE:
			return misfortune
		BoardTile.START:
			return start
		BoardTile.FINISH:
			return finish
	return road


## Radius of a tile type, in screen pixels
func tile_size(type: String) -> float:
	if type in [BoardTile.START, BoardTile.FINISH, BoardTile.MANDATORY_STOP, BoardTile.FORK, BoardTile.TOLL]:
		return big_tile_radius
	return tile_radius
