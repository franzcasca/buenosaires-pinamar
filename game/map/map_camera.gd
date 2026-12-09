## The map camera: pinch or mouse wheel to zoom (toward the fingers or the
## pointer), drag to move, tap to pick a place. It can glide to a place and
## follow a moving node. It never rotates.
class_name MapCamera
extends Camera2D

## A tap on the map, at this map point
signal tapped(map_point: Vector2)

## Zoom factor of one mouse wheel step
const WHEEL_STEP := 1.15
## Screen pixels a finger may move and still count as a tap
const TAP_SLOP := 12.0
## How fast the camera catches up with the node it follows (per second)
const FOLLOW_SPEED := 6.0
## Seconds a glide takes
const GLIDE_TIME := 0.45

## Closest zoom (the arrival in Pinamar is about 4 km long)
@export var max_zoom := 20.0
## Farthest zoom, set by the map from the whole trip
var min_zoom := 0.1
## The camera's center stays inside this box (map pixels)
var area := Rect2()
## Node followed, or null
var target: Node2D

var _touches: Dictionary[int, Vector2] = {}
var _press_at := Vector2.INF
var _dragged := false
var _glide: Tween
var _zoom_tween: Tween


## The map point under a screen point
func screen_to_map(screen_point: Vector2) -> Vector2:
	return position + (screen_point - _screen_center()) / zoom.x


## Zooms by a factor keeping the map point under screen_point in place
func zoom_at(factor: float, screen_point: Vector2) -> void:
	var anchor := screen_to_map(screen_point)
	var new_zoom := clampf(zoom.x * factor, min_zoom, max_zoom)
	zoom = Vector2(new_zoom, new_zoom)
	position = _clamped(anchor - (screen_point - _screen_center()) / new_zoom)


## Moves the view by a screen distance, like dragging the map
func pan(screen_delta: Vector2) -> void:
	position = _clamped(position - screen_delta / zoom.x)


## Moves smoothly to a map point and zoom
func glide_to(map_point: Vector2, to_zoom: float, time: float = GLIDE_TIME) -> void:
	if _glide != null:
		_glide.kill()
	if _zoom_tween != null:
		_zoom_tween.kill()
	var end_zoom := clampf(to_zoom, min_zoom, max_zoom)
	_glide =create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_glide.tween_property(self, "position", _clamped(map_point), time)
	_glide.tween_property(self, "zoom", Vector2(end_zoom, end_zoom), time)


## Zooms smoothly in this many seconds, wherever the camera is or goes
func zoom_to(to_zoom: float, time: float) -> void:
	if _zoom_tween != null:
		_zoom_tween.kill()
	var end_zoom := clampf(to_zoom, min_zoom, max_zoom)
	_zoom_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_zoom_tween.tween_property(self, "zoom", Vector2(end_zoom, end_zoom), time)


## Keeps a node in the middle of the screen until stop_following or a drag
func follow(node: Node2D) -> void:
	target = node


## Stops following
func stop_following() -> void:
	target = null


func _process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	var weight := 1.0 - exp(-FOLLOW_SPEED * delta)
	position = _clamped(position.lerp(target.position, weight))


func _unhandled_input(event: InputEvent) -> void:
	# Touches also arrive as emulated mouse events: those are skipped
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseButton:
		_on_mouse_button(event as InputEventMouseButton)
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if motion.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_drag(motion.relative, motion.position)
	elif event is InputEventMagnifyGesture:
		var magnify := event as InputEventMagnifyGesture
		zoom_at(magnify.factor, magnify.position)
	elif event is InputEventScreenTouch:
		_on_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		_on_touch_drag(event as InputEventScreenDrag)


func _on_mouse_button(event: InputEventMouseButton) -> void:
	match event.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			if event.pressed:
				zoom_at(WHEEL_STEP, event.position)
		MOUSE_BUTTON_WHEEL_DOWN:
			if event.pressed:
				zoom_at(1.0 / WHEEL_STEP, event.position)
		MOUSE_BUTTON_LEFT:
			_press(event.pressed, event.position)


func _on_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		_touches[event.index] = event.position
		if _touches.size() == 1:
			_press(true, event.position)
		else:
			_dragged = true
		return
	_touches.erase(event.index)
	if _touches.is_empty():
		_press(false, event.position)
	else:
		# Back to one finger: it keeps dragging from where it is
		_press_at = _touches.values()[0]


func _on_touch_drag(event: InputEventScreenDrag) -> void:
	if not _touches.has(event.index):
		return
	if _touches.size() == 1:
		_touches[event.index] = event.position
		_drag(event.relative, event.position)
		return
	# Two fingers: zoom by how much they spread, move by their middle
	var other := -1
	for index: int in _touches:
		if index != event.index:
			other = index
			break
	var fixed := _touches[other]
	var before := _touches[event.index]
	_touches[event.index] = event.position
	var old_spread := before.distance_to(fixed)
	if old_spread > 1.0:
		zoom_at(event.position.distance_to(fixed) / old_spread, (event.position + fixed) / 2.0)
	pan((event.position - before) / 2.0)
	_dragged = true
	stop_following()


## Start (pressed) or end of a one-finger or left-button press
func _press(pressed: bool, screen_point: Vector2) -> void:
	if pressed:
		_press_at = screen_point
		_dragged = false
		return
	if not _dragged and _press_at != Vector2.INF and screen_point.distance_to(_press_at) <= TAP_SLOP:
		tapped.emit(screen_to_map(screen_point))
	_press_at = Vector2.INF


func _drag(relative: Vector2, screen_point: Vector2) -> void:
	if _press_at == Vector2.INF:
		return
	if not _dragged and screen_point.distance_to(_press_at) <= TAP_SLOP:
		return
	_dragged = true
	stop_following()
	if _glide != null:
		_glide.kill()
	pan(relative)


func _screen_center() -> Vector2:
	return get_viewport_rect().size / 2.0


func _clamped(map_point: Vector2) -> Vector2:
	if area.size == Vector2.ZERO:
		return map_point
	return map_point.clamp(area.position, area.end)
