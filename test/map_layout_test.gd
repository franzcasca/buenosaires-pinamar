extends GdUnitTestSuite


func _layout() -> MapLayout:
	var boards: Array[Board] = [BoardBuilder.load_board("ruta2"), BoardBuilder.load_board("ruta11")]
	return MapLayout.build(boards)


func test_route_ids_come_from_the_layout_file() -> void:
	assert_array(BoardBuilder.route_ids()).contains_exactly(["ruta2", "ruta11"])


func test_routes_carry_the_openstreetmap_credit() -> void:
	assert_str(RoutePath.load_route("ruta2").attribution).contains("OpenStreetMap")


func test_every_tile_falls_inside_the_map() -> void:
	var layout := _layout()
	var box := layout.bounds.grow(1.0)
	for b in layout.boards.size():
		assert_int(layout.tile_points[b].size()).is_equal(layout.boards[b].size())
		for point in layout.tile_points[b]:
			assert_bool(box.has_point(point)).is_true()


func test_shared_road_moves_each_route_to_its_side() -> void:
	var layout := _layout()
	# Zona Norte and the house: both routes share the road
	for tile_index: int in [0, 1]:
		assert_float(layout.tile_sides[0][tile_index].x).is_less(0.0)
		assert_float(layout.tile_sides[1][tile_index].x).is_greater(0.0)
	var last2 := layout.boards[0].size() - 1
	var last11 := layout.boards[1].size() - 1
	assert_float(layout.tile_sides[0][last2].length()).is_equal_approx(1.0, 0.001)
	assert_float(layout.tile_sides[1][last11].length()).is_equal_approx(1.0, 0.001)
	assert_float(layout.tile_sides[0][last2].dot(layout.tile_sides[1][last11])).is_less(-0.8)


func test_own_road_stays_put() -> void:
	var layout := _layout()
	var atalaya := layout.boards[0].find_tile("atalaya")
	var pipinas := layout.boards[1].find_tile("pipinas")
	assert_vector(layout.tile_sides[0][atalaya.index]).is_equal(Vector2.ZERO)
	assert_vector(layout.tile_sides[1][pipinas.index]).is_equal(Vector2.ZERO)


func test_side_offset_is_the_same_on_screen_at_any_zoom() -> void:
	var layout := _layout()
	for zoom: float in [0.5, 2.0]:
		var moved := layout.tile_position(0, 0, zoom, 10.0) - layout.tile_points[0][0]
		assert_float(moved.length() * zoom).is_equal_approx(10.0, 0.001)
