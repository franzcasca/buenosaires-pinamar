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


func test_shared_tiles_are_drawn_once_where_both_boards_have_them() -> void:
	var layout := _layout()
	var fork2 := layout.boards[0].fork_tile()
	var fork11 := layout.boards[1].fork_tile()
	assert_int(fork2.index).is_equal(fork11.index)
	assert_vector(layout.tile_position(0, fork2.index)).is_equal(layout.tile_position(1, fork11.index))
	var house2 := layout.boards[0].size() - 1
	var house11 := layout.boards[1].size() - 1
	assert_vector(layout.tile_position(0, house2)).is_equal(layout.tile_position(1, house11))
	var tiles: MapTiles = auto_free(MapTiles.new())
	tiles.layout = layout
	var shared := 0
	for tile in layout.boards[1].tiles:
		if tile.segment != "ruta11":
			shared += 1
	assert_int(tiles.drawn_tiles().size()).is_equal(layout.boards[0].size() + layout.boards[1].size() - shared)


func test_own_roads_run_from_the_fork_to_the_tail() -> void:
	var layout := _layout()
	assert_int(layout.shared_roads.size()).is_equal(2)
	for b in layout.boards.size():
		var board := layout.boards[b]
		var own := layout.own_roads[b]
		var first_tail := board.tail_tile()
		assert_float(own[0].distance_to(layout.tile_position(b, board.fork_tile().index))).is_less(1.0)
		assert_float(own[own.size() - 1].distance_to(layout.tile_position(b, first_tail.index))).is_less(1.0)
	# The trunk ends where the routes split, the tail starts at Esquina de Crotto
	var trunk := layout.shared_roads[0]
	assert_float(trunk[trunk.size() - 1].distance_to(layout.own_roads[0][0])).is_less(1.0)
