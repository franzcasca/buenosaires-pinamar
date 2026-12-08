extends GdUnitTestSuite


func _routes() -> Array[RoutePath]:
	var routes: Array[RoutePath] = [RoutePath.load_route("ruta2"), RoutePath.load_route("ruta11")]
	return routes


func test_north_is_up_and_east_is_right() -> void:
	var projection := MapProjection.for_routes(_routes())
	var martinez := projection.to_map(Vector2(-58.51089, -34.49446))
	var pinamar := projection.to_map(Vector2(-56.8543, -37.1148))
	assert_float(pinamar.y).is_greater(martinez.y)
	assert_float(pinamar.x).is_greater(martinez.x)


func test_a_km_measures_the_same_both_ways() -> void:
	var projection := MapProjection.for_routes(_routes())
	var center := projection.origin
	var km_in_lat := 1.0 / MapProjection.KM_PER_DEGREE
	var km_in_lon := km_in_lat / cos(deg_to_rad(center.y))
	var north := projection.to_map(center + Vector2(0, km_in_lat))
	var east := projection.to_map(center + Vector2(km_in_lon, 0))
	assert_vector(projection.to_map(center)).is_equal(Vector2.ZERO)
	assert_float(north.length()).is_equal_approx(MapProjection.PIXELS_PER_KM, 0.01)
	assert_float(east.length()).is_equal_approx(MapProjection.PIXELS_PER_KM, 0.01)


func test_the_whole_trip_is_taller_than_wide_around_the_center() -> void:
	var routes := _routes()
	var projection := MapProjection.for_routes(routes)
	var box := projection.bounds(routes[0].points + routes[1].points)
	assert_float(box.size.y).is_greater(box.size.x)
	assert_float(box.get_center().length()).is_less(1.0)
	# About 290 km from north to south
	assert_float(box.size.y / MapProjection.PIXELS_PER_KM).is_between(280.0, 300.0)


func test_style_gives_each_type_its_look() -> void:
	var style := load("res://game/map/map_style.tres") as MapStyle
	assert_object(style).is_not_null()
	assert_object(style.tile_color(BoardTile.MANDATORY_STOP)).is_equal(style.mandatory_stop)
	assert_object(style.tile_color(BoardTile.ROAD)).is_equal(style.road)
	assert_object(style.route_color("ruta11")).is_equal(style.ruta11)
	assert_float(style.tile_size(BoardTile.FINISH)).is_greater(style.tile_size(BoardTile.STOP))
