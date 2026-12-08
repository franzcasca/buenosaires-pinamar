## The names on the map, drawn on screen at a fixed size. Which ones show
## depends on the zoom:
## - far: the start, the mandatory stops, the last region (Pinamar) and the
##   route names (these two hide when closer);
## - mid (MapStyle.mid_zoom): every tile with a name;
## - near (MapStyle.near_zoom): the places that name filler tiles and the
##   towns without a tile, in gray.
## When two names overlap, the second tries the other side of its place, and
## if it still overlaps, it hides.
class_name MapNames
extends Node2D

## Level of the names seen from far away
const FAR := 1
## Level of the tile names
const MID := 2
## Level of the towns without a tile
const NEAR := 3
## Route stop kinds that get a gray name when they have no tile
const MINOR_KINDS: Array[String] = ["town", "access", "landmark", "grill"]


## One name on the map
class Name:
	## What it says
	var text: String
	## The place it names, in map pixels
	var point: Vector2
	## Screen pixels between the place and the text
	var gap: float
	## Whether the text goes to the left of the place
	var left: bool
	## FAR, MID or NEAR
	var level: int
	## Level from which it hides again, or 0 to never hide
	var hide_from: int
	## Text color
	var color: Color
	## Text size
	var size: int


## Colors, sizes and zoom levels
var style: MapStyle
## Every name, in priority order
var names: Array[Name] = []
## Index in names of each name shown at the current zoom
var shown: Array[int] = []
## Whether each shown name went to the left of its place
var shown_left: Array[bool] = []
## Font of every name
var font: Font = ThemeDB.fallback_font


## Collects the names of a laid out map
func setup(layout: MapLayout, p_style: MapStyle) -> void:
	style = p_style
	names.clear()
	var tile_names: Array[Name] = []
	var place_names: Array[Name] = []
	var seen: Dictionary[String, bool] = {}
	for b in layout.boards.size():
		var board := layout.boards[b]
		for tile in board.tiles:
			if tile.name.is_empty() or seen.has(tile.stop_id):
				continue
			seen[tile.stop_id] = true
			if tile.place:
				var place := _name(tile.name, layout.tile_points[b][tile.index], style.minor_label, style.minor_label_size, NEAR)
				place.gap = style.tile_size(tile.type) + style.label_gap
				place_names.append(place)
				continue
			var entry := _name(tile.name, layout.tile_points[b][tile.index], style.label, style.label_size, MID)
			entry.gap = style.tile_size(tile.type) + style.label_gap
			if tile.type in [BoardTile.START, BoardTile.MANDATORY_STOP]:
				entry.level = FAR
				names.append(entry)
			else:
				tile_names.append(entry)
			if tile.type == BoardTile.FINISH:
				var region := board.route.region_names.get(tile.region, "") as String
				if not region.is_empty():
					var far := _name(region, entry.point, style.label, style.label_size, FAR)
					far.gap = entry.gap
					far.left = entry.left
					far.hide_from = MID
					names.append(far)
	for b in layout.boards.size():
		var route := layout.boards[b].route
		var own := layout.boards[b].own_km()
		var point := layout.projection.to_map(route.position_at_km((own.x + own.y) / 2.0))
		var route_name := _name(route.name, point, style.route_color(route.id), style.route_label_size, FAR)
		route_name.gap = style.line_width + style.label_gap
		route_name.left = b == 0
		route_name.hide_from = NEAR
		names.append(route_name)
	names.append_array(tile_names)
	names.append_array(place_names)
	for board in layout.boards:
		for stop in board.route.stops:
			if seen.has(stop.id) or stop.kind not in MINOR_KINDS:
				continue
			seen[stop.id] = true
			var minor := _name(stop.name, layout.projection.to_map(stop.pos), style.minor_label, style.minor_label_size, NEAR)
			minor.gap = style.line_width + style.label_gap
			names.append(minor)


## The level of names seen at a zoom
func level_at(zoom: float) -> int:
	if zoom >= style.near_zoom:
		return NEAR
	if zoom >= style.mid_zoom:
		return MID
	return FAR


## Chooses the names shown at a zoom: those of its level that don't overlap
## a name listed before them
func show_at(zoom: float) -> void:
	shown.clear()
	shown_left.clear()
	var level := level_at(zoom)
	var taken: Array[Rect2] = []
	for i in names.size():
		var entry := names[i]
		if entry.level > level or (entry.hide_from > 0 and level >= entry.hide_from):
			continue
		for left: bool in [entry.left, not entry.left]:
			var box := text_box(entry, entry.point * zoom, left)
			if not _overlaps(box, taken):
				taken.append(box)
				shown.append(i)
				shown_left.append(left)
				break
	queue_redraw()


## Screen box of a name's text when its place is at this screen point, to
## the left of it or to the right
func text_box(entry: Name, place: Vector2, left: bool) -> Rect2:
	var text_size := font.get_string_size(entry.text, HORIZONTAL_ALIGNMENT_LEFT, -1, entry.size)
	var anchor := place
	var x := anchor.x - entry.gap - text_size.x if left else anchor.x + entry.gap
	return Rect2(x, anchor.y - text_size.y / 2.0, text_size.x, text_size.y)


func _draw() -> void:
	var view := get_viewport().get_canvas_transform()
	for n in shown.size():
		var entry := names[shown[n]]
		var box := text_box(entry, view * entry.point, shown_left[n])
		var baseline := box.position + Vector2(0, font.get_ascent(entry.size))
		draw_string_outline(font, baseline, entry.text, HORIZONTAL_ALIGNMENT_LEFT, -1, entry.size, style.label_outline_size, style.label_outline)
		draw_string(font, baseline, entry.text, HORIZONTAL_ALIGNMENT_LEFT, -1, entry.size, entry.color)


## Whether a box overlaps any of these
static func _overlaps(box: Rect2, taken: Array[Rect2]) -> bool:
	for other in taken:
		if other.intersects(box):
			return true
	return false


## A new name
static func _name(text: String, point: Vector2, color: Color, size: int, level: int) -> Name:
	var entry := Name.new()
	entry.text = text
	entry.point = point
	entry.color = color
	entry.size = size
	entry.level = level
	return entry
