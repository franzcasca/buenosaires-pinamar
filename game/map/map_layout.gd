## Where everything of the boards goes on the map, in map pixels: each road
## and each tile. Where two routes share the road, each route's tiles are
## moved to its side (the first board to the left, the second to the right),
## by a screen distance that stays the same at any zoom.
class_name MapLayout
extends RefCounted

## A tile closer than this to another route's road is on a shared stretch
const SHARED_KM := 0.5

## Turns (lon, lat) into map pixels
var projection: MapProjection
## The boards, in drawing order
var boards: Array[Board] = []
## Road of each board, in map pixels
var roads: Array[PackedVector2Array] = []
## Each board's tiles, in map pixels, on the road
var tile_points: Array[PackedVector2Array] = []
## Each board's tiles: the direction they move to on a shared stretch, or zero
var tile_sides: Array[PackedVector2Array] = []
## The box around every road
var bounds: Rect2


## Lays out these boards on one map
static func build(p_boards: Array[Board]) -> MapLayout:
	var layout := MapLayout.new()
	layout.boards = p_boards
	var routes: Array[RoutePath] = []
	for board in p_boards:
		routes.append(board.route)
	layout.projection = MapProjection.for_routes(routes)
	for board in p_boards:
		layout.roads.append(layout.projection.to_map_all(board.route.points))
	var all_points := PackedVector2Array()
	for road in layout.roads:
		all_points.append_array(road)
	layout.bounds = Rect2(all_points[0], Vector2.ZERO) if not all_points.is_empty() else Rect2()
	for point in all_points:
		layout.bounds = layout.bounds.expand(point)
	for i in p_boards.size():
		layout._place_tiles(i)
	return layout


## Where a tile is drawn at this camera zoom, moved by offset screen pixels to
## its side when its road is shared
func tile_position(board_index: int, tile_index: int, zoom: float, offset: float) -> Vector2:
	return tile_points[board_index][tile_index] + tile_sides[board_index][tile_index] * offset / zoom


## Fills tile_points and tile_sides of one board
func _place_tiles(board_index: int) -> void:
	var board := boards[board_index]
	var points := PackedVector2Array()
	var sides := PackedVector2Array()
	var shared_pixels := SHARED_KM * MapProjection.PIXELS_PER_KM
	# The first board goes to the left of the screen, the others to the right
	var toward := Vector2.LEFT if board_index == 0 else Vector2.RIGHT
	for tile in board.tiles:
		var point := projection.to_map(tile.pos)
		points.append(point)
		var side := Vector2.ZERO
		if _near_other_road(point, board_index, shared_pixels):
			var ahead := projection.to_map(board.route.position_at_km(tile.km + 0.5))
			var behind := projection.to_map(board.route.position_at_km(tile.km - 0.5))
			var normal := (ahead - behind).orthogonal().normalized()
			# Mostly vertical roads pick by x; mostly horizontal ones by y, so
			# the first board stays above
			var lean := toward if absf(normal.x) >= absf(normal.y) else (Vector2.UP if board_index == 0 else Vector2.DOWN)
			side = normal if normal.dot(lean) >= 0.0 else -normal
		sides.append(side)
	tile_points.append(points)
	tile_sides.append(sides)


## Whether a point is within distance of another board's road
func _near_other_road(point: Vector2, board_index: int, distance: float) -> bool:
	for other in roads.size():
		if other == board_index:
			continue
		var road := roads[other]
		for i in range(1, road.size()):
			var closest := Geometry2D.get_closest_point_to_segment(point, road[i - 1], road[i])
			if closest.distance_to(point) <= distance:
				return true
	return false
