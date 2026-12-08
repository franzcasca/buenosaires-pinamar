extends GdUnitTestSuite


func _camera() -> MapCamera:
	var camera: MapCamera = auto_free(MapCamera.new())
	add_child(camera)
	camera.min_zoom = 0.25
	camera.max_zoom = 20.0
	camera.area = Rect2(-1000, -1500, 2000, 3000)
	camera.zoom = Vector2.ONE
	return camera


func _click(camera: MapCamera, screen_point: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = screen_point
	camera._unhandled_input(event)


func test_zoom_keeps_the_place_under_the_finger() -> void:
	var camera := _camera()
	var finger := Vector2(100, 900)
	var place := camera.screen_to_map(finger)
	camera.zoom_at(3.0, finger)
	assert_float(camera.zoom.x).is_equal_approx(3.0, 0.0001)
	assert_vector(camera.screen_to_map(finger)).is_equal_approx(place, Vector2(0.01, 0.01))


func test_zoom_stays_within_its_limits() -> void:
	var camera := _camera()
	camera.zoom_at(1000.0, Vector2.ZERO)
	assert_float(camera.zoom.x).is_equal(20.0)
	camera.zoom_at(0.00001, Vector2.ZERO)
	assert_float(camera.zoom.x).is_equal(0.25)


func test_the_view_never_leaves_the_map() -> void:
	var camera := _camera()
	camera.pan(Vector2(100000, -100000))
	assert_vector(camera.position).is_equal(Vector2(-1000, 1500))


func test_a_tap_names_the_map_point() -> void:
	var camera := _camera()
	var taps: Array[Vector2] = []
	camera.tapped.connect(func(point: Vector2) -> void: taps.append(point))
	_click(camera, Vector2(200, 300), true)
	_click(camera, Vector2(203, 302), false)
	assert_array(taps).contains_exactly([camera.screen_to_map(Vector2(203, 302))])


func test_a_drag_is_not_a_tap() -> void:
	var camera := _camera()
	var taps: Array[Vector2] = []
	camera.tapped.connect(func(point: Vector2) -> void: taps.append(point))
	_click(camera, Vector2(200, 300), true)
	var motion := InputEventMouseMotion.new()
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	motion.position = Vector2(300, 300)
	motion.relative = Vector2(100, 0)
	camera._unhandled_input(motion)
	_click(camera, Vector2(300, 300), false)
	assert_vector(camera.position).is_equal(Vector2(-100, 0))
	assert_array(taps).is_empty()


func test_follows_a_moving_node() -> void:
	var camera := _camera()
	var dot: Node2D = auto_free(Node2D.new())
	dot.position = Vector2(400, 600)
	camera.follow(dot)
	for _i in 60:
		camera._process(1.0 / 30.0)
	assert_vector(camera.position).is_equal_approx(dot.position, Vector2(1, 1))
	camera.stop_following()
	dot.position = Vector2.ZERO
	camera._process(1.0)
	assert_vector(camera.position).is_equal_approx(Vector2(400, 600), Vector2(1, 1))
