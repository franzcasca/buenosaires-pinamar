extends GdUnitTestSuite


func _map() -> MapView:
	var map: MapView = auto_free((load("res://game/map/map_view.tscn") as PackedScene).instantiate())
	add_child(map)
	return map


func test_draws_a_line_per_route_and_the_credit() -> void:
	var map := _map()
	assert_int(map.get_node("%Roads").get_child_count()).is_equal(2)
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
