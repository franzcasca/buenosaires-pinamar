extends GdUnitTestSuite


func _map() -> MapView:
	var map: MapView = auto_free((load("res://game/map/map_view.tscn") as PackedScene).instantiate())
	add_child(map)
	return map


func test_draws_a_line_per_route_and_the_credit() -> void:
	var map := _map()
	assert_int(map.get_node("%Roads").get_child_count()).is_equal(4)
	assert_int(map.layout.boards.size()).is_equal(2)
	assert_str((map.get_node("%Attribution") as Label).text).contains("OpenStreetMap")


func test_whole_trip_fits_clear_of_the_buttons() -> void:
	var map := _map()
	var screen := Vector2(720, 1280)
	var area := MapView.fit_area(screen)
	var zoom := map.fit_zoom(screen)
	var seen := map.layout.bounds.size * zoom
	assert_float(seen.x).is_less_equal(area.size.x + 0.01)
	assert_float(seen.y).is_less_equal(area.size.y + 0.01)
	assert_float(maxf(seen.x / area.size.x, seen.y / area.size.y)).is_equal_approx(1.0, 0.001)


func test_a_tap_near_a_tile_finds_it() -> void:
	var map := _map()
	var zoom := 1.0
	var atalaya := map.layout.boards[0].find_tile("atalaya")
	var point := map.layout.tile_position(0, atalaya.index)
	assert_vector(map.tile_near(point + Vector2(10, 5), zoom)).is_equal(point)
	assert_vector(map.tile_near(point + Vector2(400, 0), zoom)).is_equal(Vector2.INF)


func test_the_test_dot_walks_the_first_board() -> void:
	var map := _map()
	map._on_follow_pressed()
	var marker := map.get_node("%Marker") as MapMarker
	assert_bool(marker.visible).is_true()
	assert_object((map.get_node("%Camera") as MapCamera).target).is_same(marker)
	map._on_walk_step()
	assert_vector(marker.position).is_equal(map.layout.tile_points[0][1])
	map._on_follow_pressed()
	assert_bool(marker.visible).is_false()
	assert_object((map.get_node("%Camera") as MapCamera).target).is_null()


func test_whole_trip_alone_always_shows_the_whole_trip() -> void:
	var map := _map()
	var camera := map.get_node("%Camera") as MapCamera
	assert_bool(map.showing_whole_trip()).is_true()
	camera.pan(Vector2(200, 0))
	assert_bool(map.showing_whole_trip()).is_false()
	map.toggle_whole_trip()
	assert_object(camera.target).is_null()


func test_whole_trip_goes_back_to_the_car_and_out_again() -> void:
	var map := _map()
	var camera := map.get_node("%Camera") as MapCamera
	var car: Node2D = auto_free(Node2D.new())
	car.position = map.layout.tile_points[0][3]
	map.focus = func() -> Node2D: return car
	camera.zoom = Vector2(2, 2)
	map.toggle_whole_trip()
	assert_object(camera.target).is_null()
	map.fit_all()
	map.toggle_whole_trip()
	assert_object(camera.target).is_same(car)
	# Once the glide ends, the camera is at the car
	camera.position = car.position
	camera.zoom = Vector2(2, 2)
	map.toggle_whole_trip()
	assert_object(camera.target).is_null()


func test_the_toggle_shows_what_its_next_touch_does() -> void:
	var map := _map()
	var button := map.get_node("%WholeTrip") as Button
	map._refresh_toggle()
	assert_object(button.icon).is_same(MapView.WHOLE_TRIP_ICON)
	var car: Node2D = auto_free(Node2D.new())
	map.focus = func() -> Node2D: return car
	map._refresh_toggle()
	assert_object(button.icon).is_same(MapView.BACK_TO_CAR_ICON)
	(map.get_node("%Camera") as MapCamera).zoom = Vector2(2, 2)
	map._refresh_toggle()
	assert_object(button.icon).is_same(MapView.WHOLE_TRIP_ICON)
