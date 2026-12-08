## Draws the tiles of every board as circles colored by type, the same size
## on screen at any zoom. A tile shared by the boards is drawn once. Big
## tiles (start, house, fork, mandatory stops) go on top.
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


## Each tile to draw once, as [board index, tile index]
func drawn_tiles() -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var seen: Dictionary[String, bool] = {}
	for b in layout.boards.size():
		for tile in layout.boards[b].tiles:
			if not tile.key.is_empty():
				if seen.has(tile.key):
					continue
				seen[tile.key] = true
			result.append(Vector2i(b, tile.index))
	return result


func _draw() -> void:
	if layout == null or style == null:
		return
	var tiles := drawn_tiles()
	for big: bool in [false, true]:
		for at in tiles:
			var tile := layout.boards[at.x].tiles[at.y]
			var radius := style.tile_size(tile.type)
			if (radius > style.tile_radius) != big:
				continue
			var center := layout.tile_position(at.x, at.y)
			draw_circle(center, radius / zoom, style.tile_color(tile.type))
			draw_arc(center, radius / zoom, 0.0, TAU, 24, style.tile_border, style.tile_border_width / zoom, true)
