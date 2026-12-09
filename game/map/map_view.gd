## The map: every route with a board, drawn from its real shape, with its
## tiles on top and the OpenStreetMap credit. Opens showing the whole trip;
## the toggle button goes from the whole trip (<->) to the car to follow
## (>-<) and back, showing what its next touch does.
class_name MapView
extends Node2D

## Scene the back button returns to
const MAIN_SCENE := "res://game/main.tscn"
## A tap closer than this to a tile (screen pixels) goes to that tile
const TAP_REACH := 36.0
## Seconds between steps of the test dot
const WALK_STEP := 0.5
## Screen pixels kept free around the whole trip: left, top, right, bottom
## (the buttons above, the credit below)
const FIT_INSETS := Vector4(24, 100, 24, 64)
## Icon of the toggle when it shows the whole trip
const WHOLE_TRIP_ICON := preload("res://game/map/whole_trip.svg")
## Icon of the toggle when it goes back to the car
const BACK_TO_CAR_ICON := preload("res://game/map/back_to_car.svg")

## Colors and sizes
@export var style: MapStyle
## Screen pixels at the bottom covered by a panel of the screen that shows
## the map (the game's turn panel): the trip fits above it, and the credit too
var bottom_space := 0.0
## Whether the test dot button shows (only when looking at the map alone)
var show_walk := true
## Boards to draw, set before the map enters the tree; empty loads every
## route in the full game
var boards: Array[Board] = []
## What "Volver" and back do instead of going to the title, if set (the
## game asks first)
var on_back: Callable
## Returns the car the toggle goes back to (a Node2D), or null; when unset
## or null, it always shows the whole trip
var focus: Callable
## What "Tengo una idea" does; the button shows only when this is set
## before the map enters the tree
var on_idea: Callable

## Where everything goes, in map pixels
var layout: MapLayout

var _lines: Array[Line2D] = []
var _zoom_drawn := 0.0
var _position_drawn := Vector2.INF
var _walk_tile := -1
## Zoom the camera had before the toggle showed the whole trip
var _zoom_before_all := 0.0


func _ready() -> void:
	(%Background as ColorRect).color = style.background
	(%Back as Button).pressed.connect(_on_back_pressed)
	GoBack.attach(self, _on_back_pressed)
	(%WholeTrip as Button).pressed.connect(toggle_whole_trip)
	(%Follow as Button).pressed.connect(_on_follow_pressed)
	(%WalkTimer as Timer).timeout.connect(_on_walk_step)
	(%Camera as MapCamera).tapped.connect(_on_map_tapped)
	(%Follow as Button).visible = show_walk
	(%Idea as Button).visible = on_idea.is_valid()
	(%Idea as Button).pressed.connect(func() -> void: on_idea.call())
	var credit := %Attribution as Label
	credit.offset_top -= bottom_space
	credit.offset_bottom -= bottom_space
	if boards.is_empty():
		var loaded := BoardBuilder.load_boards()
		for route_id in loaded:
			boards.append(loaded[route_id])
	var credits: Array[String] = []
	for board in boards:
		if not board.route.attribution.is_empty() and board.route.attribution not in credits:
			credits.append(board.route.attribution)
	(%Attribution as Label).text = "\n".join(PackedStringArray(credits))
	if boards.is_empty():
		push_error("The map has no board to draw")
		return
	layout = MapLayout.build(boards)
	for b in boards.size():
		_add_line(layout.own_roads[b], style.route_color(boards[b].route.id))
	for road in layout.shared_roads:
		_add_line(road, style.shared_road)
	var tiles := %Tiles as MapTiles
	tiles.layout = layout
	tiles.style = style
	(%Names as MapNames).setup(layout, style)
	var camera := %Camera as MapCamera
	camera.area = layout.bounds
	camera.min_zoom = fit_zoom(get_viewport_rect().size) * 0.8
	fit_all()


## Adds a road line of this color
func _add_line(points: PackedVector2Array, color: Color) -> void:
	var line := Line2D.new()
	line.points = points
	line.default_color = color
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	line.antialiased = true
	%Roads.add_child(line)
	_lines.append(line)


func _process(_delta: float) -> void:
	if layout == null:
		return
	_refresh_toggle()
	var camera := %Camera as MapCamera
	var names := %Names as MapNames
	if not camera.position.is_equal_approx(_position_drawn):
		_position_drawn = camera.position
		names.queue_redraw()
	var zoom := camera.zoom.x
	if is_equal_approx(zoom, _zoom_drawn):
		return
	_zoom_drawn = zoom
	for line in _lines:
		line.width = style.line_width / zoom
	(%Tiles as MapTiles).set_zoom(zoom)
	names.show_at(zoom)


## Shows on the toggle what its next touch does
func _refresh_toggle() -> void:
	var button := %WholeTrip as Button
	var icon: Texture2D = BACK_TO_CAR_ICON if toggle_goes_to_car() else WHOLE_TRIP_ICON
	if button.icon != icon:
		button.icon = icon
		button.tooltip_text = "Volver al auto" if icon == BACK_TO_CAR_ICON else "Todo el viaje"


## Part of a screen of this size left for the map by FIT_INSETS, and by a
## panel this tall at the bottom
static func fit_area(screen: Vector2, bottom: float = 0.0) -> Rect2:
	return Rect2(FIT_INSETS.x, FIT_INSETS.y, screen.x - FIT_INSETS.x - FIT_INSETS.z, screen.y - FIT_INSETS.y - FIT_INSETS.w - bottom)


## Zoom that fits the whole trip on this screen size
func fit_zoom(screen: Vector2) -> float:
	if layout == null or layout.bounds.size.x <= 0.0 or layout.bounds.size.y <= 0.0:
		return 1.0
	var area := fit_area(screen, bottom_space)
	return minf(area.size.x / layout.bounds.size.x, area.size.y / layout.bounds.size.y)


## Camera position that shows the whole trip on this screen size: the trip's
## center goes to the center of the free area
func fit_center(screen: Vector2) -> Vector2:
	if layout == null:
		return Vector2.ZERO
	return layout.bounds.get_center() - (fit_area(screen, bottom_space).get_center() - screen / 2.0) / fit_zoom(screen)


## Whether the camera shows the whole trip as fit_all leaves it (within a
## few screen pixels and a bit of zoom)
func showing_whole_trip() -> bool:
	if layout == null:
		return false
	var camera := %Camera as MapCamera
	var screen := get_viewport_rect().size
	var zoom := fit_zoom(screen)
	if absf(camera.zoom.x / zoom - 1.0) > 0.02:
		return false
	return camera.position.distance_to(fit_center(screen)) * zoom <= 16.0


## The car the toggle goes back to, or null
func focus_car() -> Node2D:
	return focus.call() as Node2D if focus.is_valid() else null


## Whether the next touch of the toggle goes back to the car (>-<) rather
## than to the whole trip (<->)
func toggle_goes_to_car() -> bool:
	return focus_car() != null and showing_whole_trip()


## The toggle: from the whole trip, back to the car to follow (at the zoom it
## had, or closer if that was far); from anywhere else, the whole trip
func toggle_whole_trip() -> void:
	var camera := %Camera as MapCamera
	if not toggle_goes_to_car():
		_zoom_before_all = camera.zoom.x
		fit_all(true)
		return
	go_to_car(_zoom_before_all)


## Glides to the car to follow and keeps following it, at this zoom or
## closer if that is far (by default, the zoom the camera has)
func go_to_car(zoom: float = -1.0) -> void:
	var camera := %Camera as MapCamera
	var car := focus_car()
	if car == null:
		return
	if zoom <= 0.0:
		zoom = camera.zoom.x
	if zoom < fit_zoom(get_viewport_rect().size) * 1.5:
		zoom = style.mid_zoom * 1.5
	camera.glide_to(car.position, zoom)
	camera.follow(car)


## Puts the whole trip in view, gliding there or at once
func fit_all(glide: bool = false) -> void:
	var camera := %Camera as MapCamera
	if layout == null:
		return
	var screen := get_viewport_rect().size
	var zoom := fit_zoom(screen)
	var center := fit_center(screen)
	camera.stop_following()
	# A taller panel at the bottom may need to see the trip from farther
	camera.min_zoom = minf(camera.min_zoom, zoom * 0.8)
	if glide:
		camera.glide_to(center, zoom)
	else:
		camera.zoom = Vector2(zoom, zoom)
		camera.position = center


## Index in layout.boards of the board of this route, or -1
func board_index(route_id: String) -> int:
	for b in layout.boards.size():
		if layout.boards[b].route.id == route_id:
			return b
	return -1


## The map point of the tile drawn closest to a map point, if it is within
## TAP_REACH screen pixels at this zoom, or Vector2.INF
func tile_near(map_point: Vector2, zoom: float) -> Vector2:
	var best := Vector2.INF
	var best_distance := TAP_REACH / zoom
	for b in layout.boards.size():
		for tile in layout.boards[b].tiles:
			var point := layout.tile_position(b, tile.index)
			var distance := point.distance_to(map_point)
			if distance <= best_distance:
				best = point
				best_distance = distance
	return best


func _on_map_tapped(map_point: Vector2) -> void:
	var camera := %Camera as MapCamera
	var tile := tile_near(map_point, camera.zoom.x)
	if tile == Vector2.INF:
		return
	camera.stop_following()
	camera.glide_to(tile, maxf(camera.zoom.x * 2.5, style.mid_zoom * 1.5))


## Starts or stops the test dot walking the first board, camera following
func _on_follow_pressed() -> void:
	var marker := %Marker as MapMarker
	var camera := %Camera as MapCamera
	var timer := %WalkTimer as Timer
	if not timer.is_stopped():
		timer.stop()
		marker.visible = false
		camera.stop_following()
		(%Follow as Button).text = "Seguir"
		return
	_walk_tile = 0
	marker.position = layout.tile_points[0][0]
	marker.visible = true
	camera.glide_to(marker.position, maxf(camera.zoom.x, style.mid_zoom * 1.5))
	camera.follow(marker)
	timer.start(WALK_STEP)
	(%Follow as Button).text = "Parar"


func _on_walk_step() -> void:
	_walk_tile += 1
	if _walk_tile >= layout.boards[0].size():
		_on_follow_pressed()
		return
	(%Marker as MapMarker).position = layout.tile_points[0][_walk_tile]


func _on_back_pressed() -> void:
	if on_back.is_valid():
		on_back.call()
		return
	get_tree().change_scene_to_file(MAIN_SCENE)
