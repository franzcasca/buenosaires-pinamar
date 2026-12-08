## Draws the tiles of every board as circles colored by type, the same size
## on screen at any zoom. Big tiles (start, house, mandatory stops) go on top.
class_name MapTiles
extends Node2D

## Where the tiles go
var layout: MapLayout
## Colors and sizes
var style: MapStyle
## Camera zoom the tiles are drawn for
var zoom: float = 1.0


## Redraws for a new camera zoom
func set_zoom(p_zoom: float) -> void:
	zoom = p_zoom
	queue_redraw()


func _draw() -> void:
	if layout == null or style == null:
		return
	for big: bool in [false, true]:
		for b in layout.boards.size():
			var board := layout.boards[b]
			for tile in board.tiles:
				var radius := style.tile_size(tile.type)
				if (radius > style.tile_radius) != big:
					continue
				var center := layout.tile_position(b, tile.index, zoom, style.shared_offset)
				draw_circle(center, radius / zoom, style.tile_color(tile.type))
				draw_arc(center, radius / zoom, 0.0, TAU, 24, style.tile_border, style.tile_border_width / zoom, true)
