extends GdUnitTestSuite


func test_tile_counts_per_route() -> void:
	assert_int(BoardBuilder.load_board("ruta2").size()).is_equal(40)
	assert_int(BoardBuilder.load_board("ruta11").size()).is_equal(46)


func test_starts_at_zona_norte_and_ends_at_the_house() -> void:
	for route_id: String in ["ruta2", "ruta11"]:
		var board := BoardBuilder.load_board(route_id)
		assert_str(board.tiles[0].type).is_equal(BoardTile.START)
		assert_str(board.tiles[0].name).is_equal("Zona Norte")
		var last := board.tiles[board.size() - 1]
		assert_str(last.type).is_equal(BoardTile.FINISH)
		assert_str(last.stop_id).is_equal("la_casa")


func test_tiles_go_forward_in_km_index_and_region() -> void:
	for route_id: String in ["ruta2", "ruta11"]:
		var board := BoardBuilder.load_board(route_id)
		for i in range(1, board.size()):
			var previous := board.tiles[i - 1]
			var tile := board.tiles[i]
			assert_int(tile.index).is_equal(i)
			assert_float(tile.km).override_failure_message("%s tile %d km %.1f after %.1f" % [route_id, i, tile.km, previous.km]) \
				.is_greater(previous.km)
			assert_int(tile.region).is_greater_equal(previous.region)


func test_every_listed_stop_has_its_tile_on_the_road() -> void:
	var board := BoardBuilder.load_board("ruta2")
	var atalaya := board.find_tile("atalaya")
	assert_str(atalaya.type).is_equal(BoardTile.MANDATORY_STOP)
	assert_str(atalaya.wheel).is_equal("atalaya")
	assert_float(atalaya.pos.distance_to(board.route.find_stop("atalaya").pos)).is_less(0.03)
	assert_object(board.find_tile("quilmes")).is_null()


func test_each_route_has_its_mandatory_stop() -> void:
	var ruta2 := BoardBuilder.load_board("ruta2").tiles_of_type(BoardTile.MANDATORY_STOP)
	var ruta11 := BoardBuilder.load_board("ruta11").tiles_of_type(BoardTile.MANDATORY_STOP)
	assert_int(ruta2.size()).is_equal(1)
	assert_str(ruta2[0].stop_id).is_equal("atalaya")
	assert_int(ruta11.size()).is_equal(1)
	assert_str(ruta11[0].stop_id).is_equal("pipinas")


func test_gravel_only_on_ruta11() -> void:
	assert_int(BoardBuilder.load_board("ruta2").tiles_of_type(BoardTile.GRAVEL).size()).is_equal(0)
	var gravel := BoardBuilder.load_board("ruta11").tiles_of_type(BoardTile.GRAVEL)
	assert_int(gravel.size()).is_greater_equal(3)
	for tile in gravel:
		assert_str(tile.stop_id).is_empty()


func test_arrival_streets_are_the_last_five_tiles() -> void:
	var board := BoardBuilder.load_board("ruta11")
	var ids: Array[String] = []
	for tile in board.tiles.slice(board.size() - 5):
		ids.append(tile.stop_id)
	assert_array(ids).is_equal(["rotonda_pinamar", "av_bunge", "de_las_artes", "de_las_gaviotas", "la_casa"])


func test_stops_need_a_known_wheel() -> void:
	var anchor := BoardAnchor.new()
	anchor.id = "x"
	anchor.name = "X"
	anchor.type = BoardTile.STOP
	assert_str(anchor.check()).contains("wheel")
	anchor.wheel = "fuel"
	assert_str(anchor.check()).is_empty()
	anchor.type = "teleport"
	assert_str(anchor.check()).contains("unknown type")
