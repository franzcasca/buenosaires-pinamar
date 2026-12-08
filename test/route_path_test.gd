extends GdUnitTestSuite

## How far a stop may be from the road point at its km, in degrees (~3 km)
const NEAR := 0.03


func test_loads_both_routes() -> void:
	for route_id: String in ["ruta2", "ruta11"]:
		var route := RoutePath.load_route(route_id)
		assert_object(route).is_not_null()
		assert_str(route.id).is_equal(route_id)
		assert_int(route.points.size()).is_greater(100)
		assert_int(route.stops.size()).is_greater(30)
		assert_str(route.stops[0].kind).is_equal("start")
		assert_str(route.stops[route.stops.size() - 1].id).is_equal("la_casa")


func test_ends_of_the_road_are_the_first_and_last_points() -> void:
	var route := RoutePath.load_route("ruta2")
	assert_vector(route.position_at_km(0.0)).is_equal(route.points[0])
	assert_vector(route.position_at_km(-5.0)).is_equal(route.points[0])
	var last := route.points[route.points.size() - 1]
	assert_vector(route.position_at_km(route.total_km)).is_equal(last)
	assert_vector(route.position_at_km(route.total_km + 10.0)).is_equal(last)


func test_stops_fall_near_the_road_at_their_km() -> void:
	for route_id: String in ["ruta2", "ruta11"]:
		var route := RoutePath.load_route(route_id)
		for stop in route.stops:
			var on_road := route.position_at_km(stop.km)
			assert_float(on_road.distance_to(stop.pos)) \
				.override_failure_message("%s %s is %.3f deg off the road" % [route_id, stop.id, on_road.distance_to(stop.pos)]) \
				.is_less(NEAR)


func test_gravel_only_on_ruta11() -> void:
	assert_bool(RoutePath.load_route("ruta2").gravel.is_empty()).is_true()
	var ruta11 := RoutePath.load_route("ruta11")
	assert_int(ruta11.gravel.size()).is_equal(2)
	assert_bool(ruta11.is_gravel(150.0)).is_true()
	assert_bool(ruta11.is_gravel(100.0)).is_false()


func test_region_at_km_follows_the_stops() -> void:
	var route := RoutePath.load_route("ruta2")
	assert_int(route.region_at_km(0.0)).is_equal(1)
	assert_int(route.region_at_km(143.1)).is_equal(3)
	assert_int(route.region_at_km(391.6)).is_equal(5)
	assert_object(route.find_stop("atalaya")).is_not_null()
	assert_object(route.find_stop("pipinas")).is_null()
