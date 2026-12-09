## Builds the board of each route from content/: the road from content/routes
## and the layout from content/boards/tablero.json. The road is a trunk from
## Zona Norte to the fork at Hudson, one stretch per route up to Esquina de
## Crotto and a tail shared to the house. Each route gets a whole board of
## its own; the trunk and tail tiles are equal on every board and share a
## key. Between two stops go as many plain filler tiles as the layout says
## (fewer in the quick game), spread evenly along the real road. Filler tiles
## take the name of a real place nearby ("places" in the route file) when
## there is one.
class_name BoardBuilder
extends RefCounted

## The stretches and stops of the board
const LAYOUT_PATH := "res://content/boards/tablero.json"
## The full game: every filler tile
const FULL := "full"
## The quick game: a part of the filler tiles ("quick_fill" in the layout)
const QUICK := "quick"
## Game modes
const MODES: Array[String] = [FULL, QUICK]
## Stretch from the start to the fork
const TRUNK := "trunk"
## Stretch from where the routes meet again to the house
const TAIL := "tail"
## Part of the filler tiles in the quick game, when the layout doesn't say
const DEFAULT_QUICK_FILL := 0.34
## A place this close to an invented stop, in km, is left out
const PLACE_GAP_KM := 1.0


## Ids of the routes with a board, in the order of the layout file
static func route_ids() -> Array[String]:
	var ids: Array[String] = []
	var routes: Variant = _read_layout().get("routes")
	if routes is Dictionary:
		for key: Variant in routes:
			ids.append(str(key))
	return ids


## Builds the board of a route, like "ruta2", with the invented stops found in
## paradas_dirs, for a game mode (FULL or QUICK). Returns null (and reports
## why) on error.
static func load_board(route_id: String, paradas_dirs: Array[String] = InventedStops.DIRS, mode: String = FULL) -> Board:
	var boards := load_boards(paradas_dirs, mode)
	if not boards.has(route_id):
		push_error("No board for route '%s'" % route_id)
		return null
	return boards[route_id]


## Builds the board of every route, by route id. Empty (and reported) on error.
static func load_boards(paradas_dirs: Array[String] = InventedStops.DIRS, mode: String = FULL) -> Dictionary[String, Board]:
	var none: Dictionary[String, Board] = {}
	var layout := _read_layout()
	if layout.is_empty():
		push_error("Board layout missing or not a JSON object: %s" % LAYOUT_PATH)
		return none
	var routes: Array[RoutePath] = []
	for route_id in route_ids():
		var route := RoutePath.load_route(route_id)
		if route == null:
			return none
		routes.append(route)
	var invented: Dictionary[String, Array] = {}
	for route in routes:
		invented[route.id] = InventedStops.load_dirs(paradas_dirs, route)
	return build(layout, routes, invented, mode)


## Builds the boards from the layout, the routes and the invented stops of
## each route (route id to Array of BoardAnchor). An invented stop on the
## trunk or the tail goes on every board, once. Empty on error.
static func build(layout: Dictionary, routes: Array[RoutePath], invented: Dictionary[String, Array], mode: String) -> Dictionary[String, Board]:
	var boards: Dictionary[String, Board] = {}
	var factor := 1.0 if mode == FULL else clampf(float(layout.get("quick_fill", DEFAULT_QUICK_FILL)), 0.0, 1.0)
	var places: Dictionary[String, Array] = {}
	for route in routes:
		places[route.id] = _place_anchors(route)
	var shared := _shared_anchors(layout, routes, invented)
	var shared_places := _shared_anchors(layout, routes, places)
	for route in routes:
		var stops := _real_stops(layout, route)
		if stops.is_empty():
			return {}
		var extra := _route_anchors(layout, route, invented, shared)
		var named := _route_anchors(layout, route, places, shared_places)
		var board := _lay(route, stops, extra, named, factor)
		_spread(board, layout, factor)
		board.description = str(((layout.get("routes", {}) as Dictionary).get(route.id, {}) as Dictionary).get("description", ""))
		var problem := _check(board)
		if not problem.is_empty():
			push_error("Route '%s' board: %s" % [route.id, problem])
			return {}
		boards[route.id] = board
	_same_shared_points(boards)
	return boards


## Puts each trunk and tail tile where the first board has it: the route
## files measure the shared road a little differently
static func _same_shared_points(boards: Dictionary[String, Board]) -> void:
	var points: Dictionary[String, Vector2] = {}
	for route_id in boards:
		for tile in boards[route_id].tiles:
			if tile.segment != TRUNK and tile.segment != TAIL:
				continue
			if points.has(tile.key):
				tile.pos = points[tile.key]
			else:
				points[tile.key] = tile.pos


## The layout file as a dictionary, empty when missing or broken
static func _read_layout() -> Dictionary:
	var layout: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT_PATH))
	return layout as Dictionary if layout is Dictionary else {}


## The real stops of a route's board, in order: trunk, its own stretch and
## tail. Empty (and reported) on error.
static func _real_stops(layout: Dictionary, route: RoutePath) -> Array[BoardAnchor]:
	var none: Array[BoardAnchor] = []
	var branch: Variant = (layout.get("routes", {}) as Dictionary).get(route.id)
	if not branch is Dictionary:
		push_error("No layout for route '%s' in %s" % [route.id, LAYOUT_PATH])
		return none
	var stops: Array[BoardAnchor] = []
	var parts: Array[Array] = [
		[TRUNK, layout.get(TRUNK, [])],
		[route.id, (branch as Dictionary).get("stops", [])],
		[TAIL, layout.get(TAIL, [])],
	]
	for part in parts:
		if not part[1] is Array or (part[1] as Array).is_empty():
			push_error("Board layout: '%s' has no stops" % part[0])
			return none
		for entry: Variant in part[1]:
			var anchor := _real_anchor(route, entry)
			if anchor == null:
				return none
			anchor.segment = str(part[0])
			stops.append(anchor)
	# The filler from the route's last stop to the tail belongs to the route
	var tail_start := (layout[TRUNK] as Array).size() + ((branch as Dictionary)["stops"] as Array).size()
	stops[tail_start].fill = maxi(int((branch as Dictionary).get("fill_after", 0)), 0)
	return stops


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
	anchor.pay = int(data.get("pay", 0))
	anchor.fill = maxi(int(data.get("fill", 0)), 0)
	anchor.resort = data.get("traffic", false) == true
	var problem := anchor.check()
	if not problem.is_empty():
		push_error("Route '%s' layout, stop '%s': %s" % [route.id, stop.id, problem])
		return null
	return anchor


## The stretch a km of a route falls on: TRUNK up to the fork, TAIL from
## where the routes meet, the route id in between
static func _segment_of(layout: Dictionary, route: RoutePath, km: float) -> String:
	if km <= _segment_end_km(layout, route, TRUNK):
		return TRUNK
	if km >= _segment_start_km(layout, route, TAIL):
		return TAIL
	return route.id


## Km on a route where the trunk or the tail starts
static func _segment_start_km(layout: Dictionary, route: RoutePath, segment: String) -> float:
	if segment == TAIL:
		var tail: Array = layout.get(TAIL, [])
		var stop: RouteStop = route.find_stop(str((tail[0] as Dictionary).get("stop", ""))) if not tail.is_empty() else null
		return stop.km if stop != null else route.total_km
	return 0.0


## Km on a route where the trunk ends: the fork
static func _segment_end_km(layout: Dictionary, route: RoutePath, segment: String) -> float:
	var stops: Array = layout.get(segment, [])
	var stop: RouteStop = route.find_stop(str((stops[stops.size() - 1] as Dictionary).get("stop", ""))) if not stops.is_empty() else null
	return stop.km if stop != null else 0.0


## The anchors of a route's real places ("places" in its file), which only
## name filler tiles
static func _place_anchors(route: RoutePath) -> Array[BoardAnchor]:
	var anchors: Array[BoardAnchor] = []
	for stop in route.places:
		var anchor := BoardAnchor.new()
		anchor.id = stop.id
		anchor.name = stop.name
		anchor.km = stop.km
		anchor.region = route.region_at_km(stop.km)
		anchor.type = BoardTile.ROAD
		anchor.place = true
		anchors.append(anchor)
	return anchors


## A route's extra anchors (invented stops or places): those on its own
## stretch, and a copy of each shared one at its km on this route
static func _route_anchors(layout: Dictionary, route: RoutePath, by_route: Dictionary[String, Array], shared: Array[Array]) -> Array[BoardAnchor]:
	var anchors: Array[BoardAnchor] = []
	for anchor: BoardAnchor in by_route.get(route.id, []):
		if _segment_of(layout, route, anchor.km) == route.id:
			anchor.segment = route.id
			anchors.append(anchor)
	for item in shared:
		var anchor := _copy(item[0] as BoardAnchor)
		anchor.km = _segment_start_km(layout, route, anchor.segment) + float(item[1])
		anchor.region = route.region_at_km(anchor.km)
		anchors.append(anchor)
	return anchors


## Extra anchors (invented stops or places) on the trunk or the tail, each
## once, as [anchor, km from the start of its stretch]. The first route that
## lists an id wins.
static func _shared_anchors(layout: Dictionary, routes: Array[RoutePath], by_route: Dictionary[String, Array]) -> Array[Array]:
	var shared: Array[Array] = []
	var ids: Array[String] = []
	for route in routes:
		for anchor: BoardAnchor in by_route.get(route.id, []):
			var segment := _segment_of(layout, route, anchor.km)
			if segment == route.id or anchor.id in ids:
				continue
			ids.append(anchor.id)
			anchor.segment = segment
			shared.append([anchor, anchor.km - _segment_start_km(layout, route, segment)])
	return shared


## A copy of an anchor
static func _copy(anchor: BoardAnchor) -> BoardAnchor:
	var copy := BoardAnchor.new()
	copy.id = anchor.id
	copy.name = anchor.name
	copy.km = anchor.km
	copy.region = anchor.region
	copy.type = anchor.type
	copy.wheel = anchor.wheel
	copy.fill = anchor.fill
	copy.pay = anchor.pay
	copy.resort = anchor.resort
	copy.segment = anchor.segment
	copy.invented = anchor.invented
	copy.place = anchor.place
	return copy


## Lays the tiles of a board: each real stop, and before it its filler tiles
## (times factor, rounded). An invented stop takes the filler tile closest to
## its km between the two stops around it; with none free it is reported and
## skipped. The places then name the free filler tiles, at their real km: when
## a gap has more places than free tiles, an even share of them.
static func _lay(route: RoutePath, stops: Array[BoardAnchor], extra: Array[BoardAnchor], places: Array[BoardAnchor], factor: float) -> Board:
	var board := Board.new()
	board.route = route
	var by_km := func(a: BoardAnchor, b: BoardAnchor) -> bool: return a.km < b.km
	extra.sort_custom(by_km)
	places.sort_custom(by_km)
	var taken: Array[String] = []
	for stop in stops:
		taken.append(stop.id)
	var counts: Dictionary[String, int] = {}
	_add_tile(board, route, stops[0], stops[0].km, stops[0].segment, counts)
	for j in range(1, stops.size()):
		var before := stops[j - 1]
		var after := stops[j]
		var segment := after.segment
		if before.segment != after.segment and after.segment == TAIL:
			segment = before.segment
		var count := roundi(after.fill * factor)
		var own: Array[BoardAnchor] = []
		for anchor in extra:
			if anchor.km <= before.km or anchor.km >= after.km:
				continue
			var problem := ""
			if anchor.id in taken:
				problem = "id '%s' is already on the board" % anchor.id
			elif own.size() >= count:
				problem = "no free tile between %s and %s" % [before.name, after.name]
			if not problem.is_empty():
				push_warning("Invented stop '%s' skipped on %s: %s" % [anchor.name, route.id, problem])
				continue
			own.append(anchor)
			taken.append(anchor.id)
		var named: Array[BoardAnchor] = []
		for anchor in places:
			if anchor.km > before.km and anchor.km < after.km and anchor.id not in taken and not _near_any(anchor, own):
				named.append(anchor)
		for anchor in _even_share(named, count - own.size()):
			own.append(anchor)
			taken.append(anchor.id)
		own.sort_custom(by_km)
		# Slot of each anchor in this gap, from 0 to count - 1, leaving room
		# for the ones after it
		var slots: Dictionary[int, BoardAnchor] = {}
		var last := -1
		for i in own.size():
			var anchor := own[i]
			var slot := roundi((anchor.km - before.km) / (after.km - before.km) * (count + 1)) - 1
			slot = clampi(slot, last + 1, count - own.size() + i)
			slots[slot] = anchor
			last = slot
		# Known (position, km) points: the stops around and the invented
		# ones; plain filler tiles are spread evenly between them
		var known_at: Array[float] = [0.0]
		var known_km: Array[float] = [before.km]
		for slot: int in slots:
			known_at.append(slot + 1.0)
			known_km.append(slots[slot].km)
		known_at.append(count + 1.0)
		known_km.append(after.km)
		for slot in count:
			if slots.has(slot):
				_add_tile(board, route, slots[slot], slots[slot].km, segment, counts)
			else:
				_add_tile(board, route, null, _interpolate(known_at, known_km, slot + 1.0), segment, counts)
		_add_tile(board, route, after, after.km, after.segment, counts)
	return board


## Turns evenly spaced plain filler tiles of each stretch (no name, not
## gravel) into its luck and misfortune tiles, taking turns, luck first. The
## counts come from "spread" in the layout, times factor, rounded. With too
## few plain tiles it warns and places what fits. The same stretch comes out
## the same on every board.
static func _spread(board: Board, layout: Dictionary, factor: float) -> void:
	var spread: Variant = layout.get("spread", {})
	if not spread is Dictionary:
		return
	for segment: Variant in spread:
		var counts: Variant = (spread as Dictionary)[segment]
		if not counts is Dictionary:
			continue
		var left: Dictionary[String, int] = {}
		for type in BoardTile.SPREAD_TYPES:
			left[type] = maxi(roundi(float((counts as Dictionary).get(type, 0)) * factor), 0)
		var plain: Array[BoardTile] = []
		for tile in board.tiles:
			if tile.segment == str(segment) and tile.type == BoardTile.ROAD and (tile.stop_id.is_empty() or tile.place):
				plain.append(tile)
		var types: Array[String] = []
		var wanted := 0
		for type in left:
			wanted += left[type]
		while types.size() < wanted:
			for type in BoardTile.SPREAD_TYPES:
				if left[type] > 0:
					types.append(type)
					left[type] -= 1
		if types.size() > plain.size():
			if segment == TRUNK or segment == TAIL or segment == board.route.id:
				push_warning("Board %s, stretch %s: %d luck and misfortune tiles for %d plain tiles" % [board.route.id, segment, types.size(), plain.size()])
			types.resize(plain.size())
		for i in types.size():
			plain[floori((i + 0.5) * plain.size() / types.size())].type = types[i]


## Whether a place is within PLACE_GAP_KM of any of the anchors: the
## invented stop names that spot instead
static func _near_any(place: BoardAnchor, anchors: Array[BoardAnchor]) -> bool:
	for anchor in anchors:
		if absf(anchor.km - place.km) < PLACE_GAP_KM:
			return true
	return false


## At most count of the anchors, spread evenly along the list, in order
static func _even_share(anchors: Array[BoardAnchor], count: int) -> Array[BoardAnchor]:
	if anchors.size() <= count:
		return anchors
	var share: Array[BoardAnchor] = []
	for i in maxi(count, 0):
		share.append(anchors[floori((i + 0.5) * anchors.size() / count)])
	return share


## Adds a tile at a km: the anchor's, or plain road (gravel on a gravel
## stretch) when anchor is null. A place names a road tile that is still
## filler.
static func _add_tile(board: Board, route: RoutePath, anchor: BoardAnchor, km: float, segment: String, counts: Dictionary[String, int]) -> void:
	var tile := BoardTile.new()
	tile.index = board.tiles.size()
	tile.km = km
	tile.pos = route.position_at_km(km)
	tile.segment = segment
	tile.key = "%s:%d" % [segment, counts.get(segment, 0)]
	counts[segment] = counts.get(segment, 0) + 1
	if anchor != null:
		tile.region = anchor.region
		tile.type = anchor.type
		tile.stop_id = anchor.id
		tile.name = anchor.name
		tile.wheel = anchor.wheel
		tile.pay = anchor.pay
		tile.resort = anchor.resort
		tile.invented = anchor.invented
		tile.place = anchor.place
	else:
		tile.region = route.region_at_km(km)
	if tile.type == BoardTile.ROAD and (anchor == null or anchor.place) and route.is_gravel(km):
		tile.type = BoardTile.GRAVEL
	board.tiles.append(tile)


## Linear km at a position, between the known points around it
static func _interpolate(known_at: Array[float], known_km: Array[float], at: float) -> float:
	for i in range(1, known_at.size()):
		if at <= known_at[i]:
			var weight := (at - known_at[i - 1]) / (known_at[i] - known_at[i - 1])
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
