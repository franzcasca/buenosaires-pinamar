## A player's face in the menus: their photo cut round, or their color with
## the first letter of their name.
class_name FaceIcon
extends Control

## The photo, or null for the color
var photo: Texture2D:
	set(value):
		photo = value
		queue_redraw()
## Fill and ring color
var color := Color.WHITE:
	set(value):
		color = value
		queue_redraw()
## Letter drawn when there is no photo
var letter := "":
	set(value):
		letter = value
		queue_redraw()


func _draw() -> void:
	var radius := minf(size.x, size.y) / 2.0 - 3.0
	Faces.draw(self, size / 2.0, radius, photo, color, letter, get_theme_default_font(), 5.0)
