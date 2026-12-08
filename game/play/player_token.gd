## A player's car on the map: their face in a ring of their color, the same
## screen size at any zoom. It hops from tile to tile; GameView says where.
class_name PlayerToken
extends Node2D

## Radius in screen pixels
const RADIUS := 20.0
## Ring width in screen pixels
const RING := 4.0
## Height of a hop at its top, in screen pixels
const HOP_HEIGHT := 18.0

## Whose car it is
var player: Player
## Tile it rests on, or leaves from while hopping
var tile := 0
## Tile it hops to, or -1 when resting
var hop_to := -1
## How far along the hop, 0 to 1
var hop := 0.0

var _photo: Texture2D


## Shows this player's face
func setup(p_player: Player) -> void:
	player = p_player
	tile = p_player.tile
	_photo = Faces.texture(p_player.face)
	queue_redraw()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var zoom := get_viewport().get_canvas_transform().get_scale().x
	var lift := Vector2.UP * sin(PI * hop) * HOP_HEIGHT / zoom if hop_to >= 0 else Vector2.ZERO
	var scale_back := 1.0 / zoom
	draw_set_transform(lift, 0.0, Vector2(scale_back, scale_back))
	draw_circle(Vector2(2, 3), RADIUS, Color(0, 0, 0, 0.25))
	Faces.draw(self, Vector2.ZERO, RADIUS, _photo, player.color, player.name.left(1).to_upper(), ThemeDB.fallback_font, RING)
