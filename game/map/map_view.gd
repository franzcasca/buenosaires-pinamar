## The map: every route with a board, drawn from its real shape, with its
## tiles on top and the OpenStreetMap credit. Opens showing the whole trip.
class_name MapView
extends Node2D

## Scene the back button returns to
const MAIN_SCENE := "res://game/main.tscn"
## Screen pixels kept free around the whole trip: left, top, right, bottom
## (the buttons above, the credit below)
const FIT_INSETS := Vector4(24, 100, 24, 64)

## Colors and sizes
@export var style: MapStyle

## Where everything goes, in map pixels
var layout: MapLayout

var _lines: Array[Line2D] = []
var _zoom_drawn := 0.0
var _position_drawn := Vector2.INF


func _ready() -> void:
	(%Background as ColorRect).color = style.background
	(%Back as Button).pressed.connect(_on_back_pressed)
	var boards: Array[Board] = []
	var credits: Array[String] = []
	for route_id in BoardBuilder.route_ids():
		var board := BoardBuilder.load_board(route_id)
		if board == null:
			continue
		boards.append(board)
		if not board.route.attribution.is_empty() and board.route.attribution not in credits:
			credits.append(board.route.attribution)
	(%Attribution as Label).text = "\n".join(PackedStringArray(credits))
	if boards.is_empty():
		push_error("The map has no board to draw")
		return
	layout = MapLayout.build(boards)
	# The last board is drawn first, so the first one's line stays on top
	for b in range(boards.size() - 1, -1, -1):
		var line := Line2D.new()
		line.points = layout.roads[b]
		line.default_color = style.route_color(boards[b].route.id)
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		line.antialiased = true
		%Roads.add_child(line)
		_lines.append(line)
	var tiles := %Tiles as MapTiles
	tiles.layout = layout
	tiles.style = style
	(%Names as MapNames).setup(layout, style)
	fit_all()


func _process(_delta: float) -> void:
	if layout == null:
		return
	var camera := %Camera as Camera2D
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


## Part of a screen of this size left for the map by FIT_INSETS
static func fit_area(screen: Vector2) -> Rect2:
	return Rect2(FIT_INSETS.x, FIT_INSETS.y, screen.x - FIT_INSETS.x - FIT_INSETS.z, screen.y - FIT_INSETS.y - FIT_INSETS.w)


## Zoom that fits the whole trip on this screen size
func fit_zoom(screen: Vector2) -> float:
	if layout == null or layout.bounds.size.x <= 0.0 or layout.bounds.size.y <= 0.0:
		return 1.0
	var area := fit_area(screen)
	return minf(area.size.x / layout.bounds.size.x, area.size.y / layout.bounds.size.y)


## Puts the whole trip in view
func fit_all() -> void:
	var camera := %Camera as Camera2D
	var screen := get_viewport_rect().size
	var zoom := fit_zoom(screen)
	camera.zoom = Vector2(zoom, zoom)
	if layout != null:
		# The trip's center goes to the center of the free area
		camera.position = layout.bounds.get_center() - (fit_area(screen).get_center() - screen / 2.0) / zoom


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_SCENE)
