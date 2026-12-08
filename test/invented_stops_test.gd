extends GdUnitTestSuite

const OK_DIR := "res://test/fixtures/paradas_ok"
const BAD_DIR := "res://test/fixtures/paradas_bad"


func test_invented_stop_takes_a_road_tile() -> void:
	var board := BoardBuilder.load_board("ruta2", [OK_DIR])
	assert_int(board.size()).is_equal(80)
	var tile := board.find_tile("mirador_de_prueba")
	assert_object(tile).is_not_null()
	assert_bool(tile.invented).is_true()
	assert_str(tile.name).is_equal("Mirador de prueba")
	assert_str(tile.type).is_equal(BoardTile.STOP)
	assert_str(tile.wheel).is_equal("foto")
	assert_int(tile.region).is_equal(3)
	assert_float(tile.km).is_equal(100.0)
	assert_float(tile.pos.distance_to(board.route.position_at_km(100.0))).is_less(0.0001)


func test_stop_for_the_other_route_is_left_out() -> void:
	assert_object(BoardBuilder.load_board("ruta2", [OK_DIR]).find_tile("solo_en_la_11")).is_null()
	var tile := BoardBuilder.load_board("ruta11", [OK_DIR]).find_tile("solo_en_la_11")
	assert_str(tile.type).is_equal(BoardTile.ROAD)


func test_stop_on_the_tail_joins_both_boards_once() -> void:
	# Listed for both routes, between Av. Bunge and De las Artes: one filler
	# tile there in the full game, shared by both boards
	var boards := BoardBuilder.load_boards([OK_DIR])
	var ruta2 := boards["ruta2"].find_tile("kiosco_de_prueba")
	var ruta11 := boards["ruta11"].find_tile("kiosco_de_prueba")
	assert_str(ruta2.segment).is_equal(BoardBuilder.TAIL)
	assert_str(ruta2.key).is_equal(ruta11.key)
	assert_float(ruta2.pos.distance_to(ruta11.pos)).is_less(0.01)


func test_stop_with_no_free_tile_is_skipped() -> void:
	# The quick game has no filler between Av. Bunge and De las Artes
	for route_id: String in ["ruta2", "ruta11"]:
		var board := BoardBuilder.load_board(route_id, [OK_DIR], BoardBuilder.QUICK)
		assert_object(board).is_not_null()
		assert_object(board.find_tile("kiosco_de_prueba")).is_null()
		assert_int(board.size()).is_equal(40 if route_id == "ruta2" else 46)
		assert_str(board.tiles[board.size() - 1].stop_id).is_equal("la_casa")


func test_stops_with_mistakes_are_skipped() -> void:
	var route := RoutePath.load_route("ruta2")
	assert_array(InventedStops.load_dirs([BAD_DIR], route)).is_empty()
	var board := BoardBuilder.load_board("ruta2", [BAD_DIR])
	assert_int(board.size()).is_equal(80)
	assert_int(board.tiles.filter(func(tile: BoardTile) -> bool: return tile.invented).size()).is_equal(0)
	assert_str(board.find_tile("atalaya").name).is_equal("Atalaya (Chascomús)")


func test_missing_folder_is_fine() -> void:
	var route := RoutePath.load_route("ruta11")
	assert_array(InventedStops.load_dirs(["res://test/fixtures/no_such_folder"], route)).is_empty()


func test_shipped_examples_join_both_boards() -> void:
	var ruta2 := BoardBuilder.load_board("ruta2")
	var ruta11 := BoardBuilder.load_board("ruta11")
	assert_object(ruta2.find_tile("pulpería_de_campo")).is_not_null()
	assert_object(ruta2.find_tile("puesto_de_quesos_y_salames")).is_not_null()
	assert_object(ruta11.find_tile("estación_de_servicio")).is_not_null()
	assert_object(ruta11.find_tile("mirador_del_río")).is_not_null()
	assert_object(ruta2.find_tile("vaca_en_el_medio_del_camino")).is_not_null()
	assert_object(ruta11.find_tile("vaca_en_el_medio_del_camino")).is_not_null()


func test_spanish_words_of_a_row() -> void:
	var route := RoutePath.load_route("ruta11")
	var anchors := InventedStops.load_file(OK_DIR.path_join("extra.csv"), route)
	var names: Array[String] = []
	for anchor in anchors:
		names.append("%s:%s:%.1f" % [anchor.id, anchor.type, anchor.km])
	assert_array(names).is_equal(["kiosco_de_prueba:stop:434.5", "solo_en_la_11:road:100.0"])
