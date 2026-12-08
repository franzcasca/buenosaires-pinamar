## A player's piece on the map: their car, or their face in a ring of their
## color (show_car picks, "9" toggles it in GameView), the same screen size
## at any zoom. It hops from tile to tile; GameView says where. The car faces
## the way it last moved.
class_name PlayerToken
extends Node2D

## Radius in screen pixels
const RADIUS := 20.0
## Ring width in screen pixels
const RING := 4.0
## Height of a hop at its top, in screen pixels
const HOP_HEIGHT := 18.0
## Width of the car in screen pixels
const CAR_WIDTH := 64.0

## Whether every piece is the car (true) or the face bubble, while the
## final look is decided
static var show_car := true

## Whose car it is
var player: Player
## Tile it rests on, or leaves from while hopping
var tile := 0
## Tile it hops to, or -1 when resting
var hop_to := -1
## How far along the hop, 0 to 1
var hop := 0.0

var _photo: Texture2D
var _car: Texture2D
## The car picture looks left; true once it hops right
var _facing_right := false
var _last_x := 0.0


## Shows this player's face
func setup(p_player: Player) -> void:
	player = p_player
	tile = p_player.tile
	_photo = Faces.texture(p_player.face)
	_car = Cars.texture(p_player.car)
	queue_redraw()


func _process(_delta: float) -> void:
	if hop_to >= 0 and absf(position.x - _last_x) > 0.01:
		_facing_right = position.x > _last_x
	_last_x = position.x
	queue_redraw()


func _draw() -> void:
	var zoom := get_viewport().get_canvas_transform().get_scale().x
	var lift := Vector2.UP * sin(PI * hop) * HOP_HEIGHT / zoom if hop_to >= 0 else Vector2.ZERO
	var scale_back := 1.0 / zoom
	if show_car and _car != null:
		var car_scale := scale_back * CAR_WIDTH / _car.get_width()
		var flip := -1.0 if _facing_right else 1.0
		draw_set_transform(lift, 0.0, Vector2(car_scale * flip, car_scale))
		draw_texture(_car, -_car.get_size() / 2.0)
		return
	draw_set_transform(lift, 0.0, Vector2(scale_back, scale_back))
	draw_circle(Vector2(2, 3), RADIUS, Color(0, 0, 0, 0.25))
	Faces.draw(self, Vector2.ZERO, RADIUS, _photo, player.color, player.name.left(1).to_upper(), ThemeDB.fallback_font, RING)
