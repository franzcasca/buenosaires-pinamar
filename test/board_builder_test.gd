extends GdUnitTestSuite


func test_tile_counts_per_route_and_mode() -> void:
	assert_int(BoardBuilder.load_board("ruta2").size()).is_equal(80)
	assert_int(BoardBuilder.load_board("ruta11").size()).is_equal(92)
	assert_int(BoardBuilder.load_board("ruta2", InventedStops.DIRS, BoardBuilder.QUICK).size()).is_equal(40)
	assert_int(BoardBuilder.load_board("ruta11", InventedStops.DIRS, BoardBuilder.QUICK).size()).is_equal(46)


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
	# Quilmes has no stop tile: it only names a filler tile
	assert_bool(board.find_tile("quilmes").place).is_true()
	assert_object(board.find_tile("lugones")).is_null()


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
		assert_bool(tile.stop_id.is_empty() or tile.place).is_true()


func test_arrival_streets_end_the_board() -> void:
	for mode in BoardBuilder.MODES:
		var board := BoardBuilder.load_board("ruta11", [], mode)
		var ids: Array[String] = []
		for tile in board.tiles:
			if tile.region == 5 and not tile.stop_id.is_empty():
				ids.append(tile.stop_id)
		assert_array(ids).is_equal(["rotonda_pinamar", "av_bunge", "de_las_artes", "de_las_gaviotas", "la_casa"])
	var quick := BoardBuilder.load_board("ruta11", [], BoardBuilder.QUICK)
	assert_str(quick.tiles[quick.size() - 5].stop_id).is_equal("rotonda_pinamar")


func test_stops_need_a_known_wheel() -> void:
	var anchor := BoardAnchor.new()
	anchor.id = "x"
	anchor.name = "X"
	anchor.type = BoardTile.STOP
	assert_str(anchor.check()).contains("wheel")
	anchor.wheel = "nafta"
	assert_str(anchor.check()).is_empty()
	anchor.type = "teleport"
	assert_str(anchor.check()).contains("unknown type")


func test_tolls_have_their_value_and_ruta11_one_less() -> void:
	var expected: Dictionary[String, Dictionary] = {
		"ruta2": {"peaje_hudson": 3, "peaje_samborombon": 4, "peaje_la_huella": 3},
		"ruta11": {"peaje_hudson": 3, "peaje_la_huella": 3},
	}
	for route_id: String in expected:
		var tolls := BoardBuilder.load_board(route_id).tiles_of_type(BoardTile.TOLL)
		var found: Dictionary = {}
		for tile in tolls:
			assert_str(tile.wheel).is_empty()
			found[tile.stop_id] = tile.pay
		assert_dict(found).is_equal(expected[route_id])


func test_a_toll_needs_a_value_and_only_a_toll_has_one() -> void:
	var anchor := BoardAnchor.new()
	anchor.id = "x"
	anchor.name = "X"
	anchor.type = BoardTile.TOLL
	assert_str(anchor.check()).contains("pay")
	anchor.pay = 7
	assert_str(anchor.check()).contains("pay")
	anchor.pay = 3
	assert_str(anchor.check()).is_empty()
	anchor.type = BoardTile.ROAD
	assert_str(anchor.check()).contains("only a toll")


func test_the_trunk_ends_at_the_fork_on_both_boards() -> void:
	for mode in BoardBuilder.MODES:
		var boards := BoardBuilder.load_boards(InventedStops.DIRS, mode)
		var fork2 := boards["ruta2"].find_tile("hudson")
		var fork11 := boards["ruta11"].find_tile("hudson")
		assert_str(fork2.type).is_equal(BoardTile.FORK)
		assert_int(fork2.index).is_equal(fork11.index)
		assert_str(fork2.segment).is_equal(BoardBuilder.TRUNK)
		assert_str(boards["ruta2"].tiles[fork2.index + 1].segment).is_equal("ruta2")
		assert_str(boards["ruta11"].tiles[fork11.index + 1].segment).is_equal("ruta11")


func test_shared_stretches_are_the_same_tiles_on_both_boards() -> void:
	var boards := BoardBuilder.load_boards()
	var ruta2 := boards["ruta2"]
	var ruta11 := boards["ruta11"]
	var by_key: Dictionary[String, BoardTile] = {}
	for tile in ruta2.tiles:
		if tile.segment != "ruta2":
			by_key[tile.key] = tile
	var shared := 0
	for tile in ruta11.tiles:
		if tile.segment == "ruta11":
			assert_bool(by_key.has(tile.key)).is_false()
			continue
		shared += 1
		var other := by_key[tile.key]
		assert_str(tile.type).is_equal(other.type)
		assert_str(tile.stop_id).is_equal(other.stop_id)
		assert_int(tile.region).is_equal(other.region)
		assert_float(tile.pos.distance_to(other.pos)).override_failure_message("%s apart" % tile.key).is_less(0.01)
	assert_int(shared).is_equal(by_key.size())
	assert_str(ruta2.find_tile("esquina_de_crotto").segment).is_equal(BoardBuilder.TAIL)


func test_filler_between_stops_varies() -> void:
	var board := BoardBuilder.load_board("ruta2")
	var gaps: Array[int] = []
	var plain := 0
	for tile in board.tiles:
		if tile.stop_id.is_empty() or tile.place:
			plain += 1
		elif tile.index > 0:
			gaps.append(plain)
			plain = 0
	assert_int(gaps.max()).is_greater_equal(gaps.min() + 4)
	assert_bool(gaps.has(0)).is_true()


func _count(board: Board, type: String) -> int:
	return board.tiles_of_type(type).size()


func test_luck_and_misfortune_are_spread_per_stretch() -> void:
	var boards := BoardBuilder.load_boards()
	# trunk 1 and 1, the route, tail 2 and 2
	assert_int(_count(boards["ruta2"], BoardTile.LUCK)).is_equal(7)
	assert_int(_count(boards["ruta2"], BoardTile.MISFORTUNE)).is_equal(6)
	assert_int(_count(boards["ruta11"], BoardTile.LUCK)).is_equal(8)
	assert_int(_count(boards["ruta11"], BoardTile.MISFORTUNE)).is_equal(7)
	var quick := BoardBuilder.load_boards(InventedStops.DIRS, BoardBuilder.QUICK)
	assert_int(_count(quick["ruta2"], BoardTile.LUCK)).is_equal(2)
	assert_int(_count(quick["ruta2"], BoardTile.MISFORTUNE)).is_equal(2)
	for route_id in boards:
		for tile in boards[route_id].tiles:
			if tile.type in BoardTile.SPREAD_TYPES:
				assert_bool(tile.stop_id.is_empty() or tile.place).is_true()
				assert_str(tile.deck()).is_equal(BoardTile.LUCK_DECK if tile.type == BoardTile.LUCK else BoardTile.MISFORTUNE_DECK)


func test_filler_takes_real_place_names() -> void:
	var boards := BoardBuilder.load_boards([])
	var salado := boards["ruta2"].find_tile("rio_salado")
	assert_object(salado).is_not_null()
	assert_str(salado.name).is_equal("Río Salado")
	assert_bool(salado.place).is_true()
	assert_float(salado.km).is_equal_approx(197.2, 0.01)
	assert_float(salado.pos.distance_to(boards["ruta2"].route.position_at_km(197.2))).is_less(0.001)
	# A stop of the route file can be a place: el Pato has no stop tile
	assert_str(boards["ruta2"].find_tile("el_pato").name).is_equal("El Pato")
	# Gravel stays gravel with a name
	assert_str(boards["ruta11"].find_tile("arroyo_villoldo").type).is_equal(BoardTile.GRAVEL)
	# Shared stretches name the same tiles on both boards
	assert_int(boards["ruta2"].find_tile("riachuelo").index).is_equal(boards["ruta11"].find_tile("riachuelo").index)
	assert_str(boards["ruta2"].find_tile("canal_2").key).is_equal(boards["ruta11"].find_tile("canal_2").key)
	# Most filler gets a name, and places never take a stop's tile
	for route_id in boards:
		var named := 0
		var filler := 0
		for tile in boards[route_id].tiles:
			if tile.place:
				named += 1
			if tile.place or tile.stop_id.is_empty():
				filler += 1
		assert_int(named * 2).override_failure_message("%s: %d of %d" % [route_id, named, filler]).is_greater(filler)


func test_quick_game_takes_an_even_share_of_places() -> void:
	var board := BoardBuilder.load_board("ruta2", [], BoardBuilder.QUICK)
	var names: Array[String] = []
	for tile in board.tiles:
		if tile.place:
			names.append(tile.name)
	assert_int(names.size()).is_greater(5)
	# Chascomús to Castelli: 7 places for 2 tiles in the quick game, the
	# second and the sixth
	assert_bool("Adela" in names and "Guerrero" in names).is_true()
	assert_bool("Arroyo San Felipe" in names or "Lezama" in names).is_false()


func test_places_leave_room_for_invented_stops() -> void:
	# The fixture's stop at km 100 falls among the places from the rotonda to
	# the Samborombón toll, which has more places than tiles
	var board := BoardBuilder.load_board("ruta2", ["res://test/fixtures/paradas_ok"])
	var mirador := board.find_tile("mirador_de_prueba")
	assert_object(mirador).is_not_null()
	assert_bool(mirador.place).is_false()
	var named := 0
	for i in range(board.find_tile("rotonda_gutierrez").index + 1, board.find_tile("peaje_samborombon").index):
		if board.tiles[i].place:
			named += 1
	assert_int(named).is_equal(5)


func test_landing_draws_from_the_stop_or_nothing() -> void:
	var board := BoardBuilder.load_board("ruta2")
	assert_str(board.find_tile("atalaya").deck()).is_equal("atalaya")
	assert_str(board.find_tile("dolores").deck()).is_equal("nafta")
	assert_str(board.find_tile("peaje_samborombon").deck()).is_empty()
	assert_str(board.find_tile("hudson").deck()).is_empty()
	assert_str(board.tiles[0].deck()).is_empty()


func test_some_stops_roll_the_traffic_again() -> void:
	var marked: Array[String] = []
	for route_id: String in ["ruta2", "ruta11"]:
		for tile in BoardBuilder.load_board(route_id).tiles:
			if tile.resort and not tile.stop_id in marked:
				marked.append(tile.stop_id)
	marked.sort()
	assert_array(marked).is_equal(["atalaya", "esquina_de_crotto", "hudson", "pipinas"])
