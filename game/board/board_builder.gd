## Builds a route's board from content/: the road from content/routes and the
## layout from content/boards/tablero.json (tiles per region and which real
## stops take a tile). Each stop is anchored on the tile closest to its km and
## the plain road tiles are spread evenly between them.
class_name BoardBuilder
extends RefCounted

## Tiles per region and stops of each route
const LAYOUT_PATH := "res://content/boards/tablero.json"


## Ids of the routes with a board, in the order of the layout file
static func route_ids() -> Array[String]:
	var ids: Array[String] = []
	var layout: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT_PATH))
	if layout is Dictionary and (layout as Dictionary).get("routes") is Dictionary:
		for key: Variant in (layout as Dictionary)["routes"]:
			ids.append(str(key))
	return ids


## Builds the board of a route, like "ruta2", with the invented stops found in
## paradas_dirs. Returns null (and reports why) on error.
static func load_board(route_id: String, paradas_dirs: Array[String] = InventedStops.DIRS) -> Board:
	var route := RoutePath.load_route(route_id)
	if route == null:
		return null
	var layout: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT_PATH))
	if not layout is Dictionary:
		push_error("Board layout missing or not a JSON object: %s" % LAYOUT_PATH)
		return null
	var routes: Variant = (layout as Dictionary).get("routes", {})
	if not routes is Dictionary or not (routes as Dictionary).get(route_id) is Dictionary:
		push_error("No layout for route '%s' in %s" % [route_id, LAYOUT_PATH])
		return null
	var invented := InventedStops.load_dirs(paradas_dirs, route)
	return build(route, (routes as Dictionary)[route_id] as Dictionary, invented)


## Builds a board from a route, its layout entry and invented stops. An
## invented stop that finds its region full is reported and skipped. Returns
## null on error.
static func build(route: RoutePath, layout: Dictionary, invented: Array[BoardAnchor] = []) -> Board:
	var counts := _region_counts(layout)
	if counts.is_empty():
		push_error("Route '%s' layout has no regions" % route.id)
		return null
	var anchors: Array[BoardAnchor] = []
	for entry: Variant in layout.get("stops", []):
		var anchor := _real_anchor(route, entry)
		if anchor == null:
			return null
		anchors.append(anchor)
	for anchor in invented:
		var reason := _room_for(anchor, anchors, counts)
		if reason.is_empty():
			anchors.append(anchor)
		else:
			push_warning("Invented stop '%s' skipped on %s: %s" % [anchor.name, route.id, reason])
	var board := Board.new()
	board.route = route
	for region: int in counts:
		var region_anchors: Array[BoardAnchor] = []
		for anchor in anchors:
			if anchor.region == region:
				region_anchors.append(anchor)
		var tiles := _lay_region(route, region, counts[region], region_anchors)
		if tiles.is_empty():
			return null
		board.tiles.append_array(tiles)
	for i in board.tiles.size():
		board.tiles[i].index = i
	var problem := _check(board)
	if not problem.is_empty():
		push_error("Route '%s' board: %s" % [route.id, problem])
		return null
	return board


## Why an invented stop can't join these anchors, or an empty string
static func _room_for(anchor: BoardAnchor, anchors: Array[BoardAnchor], counts: Dictionary[int, int]) -> String:
	var taken := 0
	for other in anchors:
		if other.id == anchor.id:
			return "id '%s' is already on the board" % anchor.id
		if other.region == anchor.region:
			taken += 1
	if taken >= counts.get(anchor.region, 0):
		return "region %d has no free tile" % anchor.region
	return ""


## Region number to tile count, in region order
static func _region_counts(layout: Dictionary) -> Dictionary[int, int]:
	var counts: Dictionary[int, int] = {}
	for entry: Variant in layout.get("regions", []):
		if entry is Dictionary:
			var data := entry as Dictionary
			counts[int(data.get("region", 0))] = int(data.get("tiles", 0))
	counts.sort()
	return counts


## Builds the anchor of a real stop from its layout entry, or null on error
static func _real_anchor(route: RoutePath, entry: Variant) -> BoardAnchor:
	if not entry is Dictionary:
		push_error("Route '%s' layout: a stop entry is not an object" % route.id)
		return null
	var data := entry as Dictionary
	var stop := route.find_stop(str(data.get("stop", "")))
	if stop == null:
		push_error("Route '%s' layout: no stop '%s'" % [route.id, data.get("stop", "")])
		return null
	var anchor := BoardAnchor.new()
	anchor.id = stop.id
	anchor.name = str(data.get("name", stop.name))
	anchor.km = stop.km
	anchor.region = stop.region
	anchor.type = str(data.get("type", BoardTile.ROAD))
	anchor.wheel = str(data.get("wheel", ""))
	var problem := anchor.check()
	if not problem.is_empty():
		push_error("Route '%s' layout, stop '%s': %s" % [route.id, stop.id, problem])
		return null
	return anchor


## Km where a region starts: its first stop
static func _region_start(route: RoutePath, region: int) -> float:
	for stop in route.stops:
		if stop.region == region:
			return stop.km
	return route.total_km


## Km where a region ends: the start of the next region, or the house
static func _region_end(route: RoutePath, region: int) -> float:
	for stop in route.stops:
		if stop.region > region:
			return stop.km
	return route.total_km


## The tiles of one region, or an empty array on error
static func _lay_region(route: RoutePath, region: int, count: int, anchors: Array[BoardAnchor]) -> Array[BoardTile]:
	var tiles: Array[BoardTile] = []
	if anchors.size() > count:
		push_error("Route '%s' region %d: %d stops for %d tiles" % [route.id, region, anchors.size(), count])
		return tiles
	var start := _region_start(route, region)
	var end := _region_end(route, region)
	anchors.sort_custom(func(a: BoardAnchor, b: BoardAnchor) -> bool: return a.km < b.km)
	var slots := _anchor_slots(anchors, start, end, count)

	# Known (tile, km) points: the anchors, plus the region's ends when they
	# are plain road. Plain tiles are spread evenly between them.
	var known_tiles: Array[float] = []
	var known_km: Array[float] = []
	if slots.is_empty() or slots[0] > 0:
		known_tiles.append(0.0)
		known_km.append(start)
	for i in anchors.size():
		known_tiles.append(float(slots[i]))
		known_km.append(anchors[i].km)
	if slots.is_empty() or slots[slots.size() - 1] < count - 1:
		known_tiles.append(float(count))
		known_km.append(end)

	var next_anchor := 0
	for slot in count:
		var tile := BoardTile.new()
		tile.region = region
		if next_anchor < anchors.size() and slots[next_anchor] == slot:
			var anchor := anchors[next_anchor]
			next_anchor += 1
			tile.km = anchor.km
			tile.type = anchor.type
			tile.stop_id = anchor.id
			tile.name = anchor.name
			tile.wheel = anchor.wheel
			tile.invented = anchor.invented
		else:
			tile.km = _interpolate(known_tiles, known_km, float(slot))
		if tile.type == BoardTile.ROAD and route.is_gravel(tile.km):
			tile.type = BoardTile.GRAVEL
		tile.pos = route.position_at_km(tile.km)
		tiles.append(tile)
	return tiles


## Tile of each anchor (sorted by km): the closest to its km, then pushed
## apart so no two share a tile
static func _anchor_slots(anchors: Array[BoardAnchor], start: float, end: float, count: int) -> Array[int]:
	var slots: Array[int] = []
	var length := maxf(end - start, 0.001)
	for anchor in anchors:
		slots.append(clampi(roundi((anchor.km - start) / length * count), 0, count - 1))
	for i in range(1, slots.size()):
		slots[i] = maxi(slots[i], slots[i - 1] + 1)
	if not slots.is_empty():
		slots[slots.size() - 1] = mini(slots[slots.size() - 1], count - 1)
	for i in range(slots.size() - 2, -1, -1):
		slots[i] = mini(slots[i], slots[i + 1] - 1)
	return slots


## Linear km at a tile, between the known points around it
static func _interpolate(known_tiles: Array[float], known_km: Array[float], at: float) -> float:
	for i in range(1, known_tiles.size()):
		if at <= known_tiles[i]:
			var weight := (at - known_tiles[i - 1]) / (known_tiles[i] - known_tiles[i - 1])
			return lerpf(known_km[i - 1], known_km[i], weight)
	return known_km[known_km.size() - 1]


## What is wrong with a finished board, or an empty string
static func _check(board: Board) -> String:
	if board.tiles.size() < 2:
		return "fewer than 2 tiles"
	if board.tiles[0].type != BoardTile.START:
		return "the first tile is not the start"
	if board.tiles[board.tiles.size() - 1].type != BoardTile.FINISH:
		return "the last tile is not the house"
	if board.tiles_of_type(BoardTile.START).size() != 1 or board.tiles_of_type(BoardTile.FINISH).size() != 1:
		return "needs exactly one start and one house"
	return ""
