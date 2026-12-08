## Where everything of the boards goes on the map, in map pixels: each road
## and each tile. The road both routes share (the trunk to the fork and the
## tail to the house) is one line, taken from the first board; each route's
## own stretch is its own line. A shared tile sits at the same point on every
## board, so it is drawn once.
class_name MapLayout
extends RefCounted

## Turns (lon, lat) into map pixels
var projection: MapProjection
## The boards, in drawing order
var boards: Array[Board] = []
## Whole road of each board, in map pixels
var roads: Array[PackedVector2Array] = []
## Each board's own stretch, from the fork to the shared tail, in map pixels
var own_roads: Array[PackedVector2Array] = []
## The road every board shares: the trunk and the tail, in map pixels
var shared_roads: Array[PackedVector2Array] = []
## Each board's tiles, in map pixels, on the road
var tile_points: Array[PackedVector2Array] = []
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
		var own := board.own_km()
		var own_road := layout.projection.to_map_all(board.route.points_between(own.x, own.y))
		# Its ends meet the shared road exactly, where the shared tiles are
		if board.fork_tile() != null:
			own_road[0] = layout.projection.to_map(board.fork_tile().pos)
		if board.tail_tile() != null:
			own_road[own_road.size() - 1] = layout.projection.to_map(board.tail_tile().pos)
		layout.own_roads.append(own_road)
		var points := PackedVector2Array()
		for tile in board.tiles:
			points.append(layout.projection.to_map(tile.pos))
		layout.tile_points.append(points)
	if not p_boards.is_empty():
		var first := p_boards[0]
		var own := first.own_km()
		if own.x > 0.0:
			layout.shared_roads.append(layout.projection.to_map_all(first.route.points_between(0.0, own.x)))
		if own.y < first.route.total_km:
			layout.shared_roads.append(layout.projection.to_map_all(first.route.points_between(own.y, first.route.total_km)))
	var all_points := PackedVector2Array()
	for road in layout.roads:
		all_points.append_array(road)
	layout.bounds = Rect2(all_points[0], Vector2.ZERO) if not all_points.is_empty() else Rect2()
	for point in all_points:
		layout.bounds = layout.bounds.expand(point)
	return layout


## Where a tile is drawn
func tile_position(board_index: int, tile_index: int) -> Vector2:
	return tile_points[board_index][tile_index]
