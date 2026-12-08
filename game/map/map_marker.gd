## A dot on the map that keeps its screen size at any zoom. For now it only
## shows the camera following a moving point; the players' tokens come later.
class_name MapMarker
extends Node2D

## Fill color
@export var color := Color(0.85, 0.1, 0.55)
## Ring color
@export var border := Color(1, 1, 1)
## Radius in screen pixels
@export var radius := 13.0


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var zoom := get_viewport().get_canvas_transform().get_scale().x
	draw_circle(Vector2.ZERO, radius / zoom, color)
	draw_arc(Vector2.ZERO, radius / zoom, 0.0, TAU, 24, border, 3.0 / zoom, true)
