extends GdUnitTestSuite


func _player(route_id: String, player_name: String) -> Player:
	var player := Player.new()
	player.name = player_name
	player.board = BoardBuilder.load_board(route_id)
	return player


func _race(routes: Array[String]) -> Match:
	var players: Array[Player] = []
	for route_id in routes:
		players.append(_player(route_id, route_id))
	return Match.create(players, CatchUp.new())


func test_everyone_starts_at_zona_norte() -> void:
	var race := _race(["ruta2", "ruta11"])
	for player in race.players:
		assert_int(player.tile).is_equal(0)
	assert_int(race.current).is_equal(0)
	assert_bool(race.is_over()).is_false()
	# Both routes start with the whole trip ahead, in tiles of the shorter one
	assert_array(race.trip_left()).is_equal([39.0, 39.0])


func test_turns_go_around() -> void:
	var race := _race(["ruta2", "ruta11", "ruta2"])
	var turn := race.move_current(3)
	assert_int(turn.player).is_equal(0)
	assert_array(turn.path).is_equal([1, 2, 3])
	assert_int(race.current).is_equal(1)
	race.move_current(2)
	race.move_current(1)
	assert_int(race.current).is_equal(0)
	assert_int(race.players[0].tiles_left()).is_equal(36)
	assert_int(race.players[1].tiles_left()).is_equal(43)
	assert_int(race.players[2].tiles_left()).is_equal(38)


func test_mandatory_stop_holds_the_car() -> void:
	var race := _race(["ruta2"])
	var atalaya := race.players[0].board.find_tile("atalaya").index
	race.players[0].tile = atalaya - 2
	var turn := race.move_current(5)
	assert_int(turn.last_tile()).is_equal(atalaya)
	assert_bool(turn.held).is_true()
	# Next turn it goes on
	turn = race.move_current(2)
	assert_array(turn.path).is_equal([atalaya + 1, atalaya + 2])
	assert_bool(turn.held).is_false()


func test_landing_exactly_on_the_stop_is_not_held() -> void:
	var race := _race(["ruta11"])
	var pipinas := race.players[0].board.find_tile("pipinas").index
	race.players[0].tile = pipinas - 3
	var turn := race.move_current(3)
	assert_int(turn.last_tile()).is_equal(pipinas)
	assert_bool(turn.held).is_false()


func test_reaching_the_house_wins_with_steps_to_spare() -> void:
	var race := _race(["ruta2", "ruta11"])
	race.players[0].tile = 37
	var turn := race.move_current(6)
	assert_array(turn.path).is_equal([38, 39])
	assert_bool(turn.won).is_true()
	assert_int(race.winner).is_equal(0)
	assert_bool(race.is_over()).is_true()
	# Nothing moves after the race is over
	assert_array(race.move_current(4).path).is_empty()
	assert_int(race.players[1].tile).is_equal(0)


func _left(level: String) -> Departure:
	var departure := Departure.new()
	departure.level = level
	return departure


func test_without_a_departure_traffic_is_normal() -> void:
	var race := _race(["ruta2"])
	assert_str(race.players[0].traffic()).is_equal(DepartureRules.NORMAL)
	assert_int(race.die_change()).is_equal(0)


func test_traffic_changes_the_die_where_the_car_is() -> void:
	var race := _race(["ruta2", "ruta11"])
	race.players[0].departure = _left(DepartureRules.HEAVY)
	race.players[1].departure = _left(DepartureRules.HEAVY)
	assert_int(race.die_change()).is_equal(-1)
	# On the road (region 3), Ruta 11 is lighter; in region 4 nobody has traffic
	var road := race.players[0].board.find_tile("castelli").index
	race.players[0].tile = road
	assert_int(race.die_change()).is_equal(-1)
	race.current = 1
	race.players[1].tile = race.players[1].board.find_tile("pipinas").index
	assert_int(race.die_change()).is_equal(0)
	race.players[1].departure = _left(DepartureRules.JAMMED)
	for tile in race.players[1].board.tiles:
		if tile.region == 4:
			race.players[1].tile = tile.index
			break
	assert_int(race.die_change()).is_equal(0)


func test_traffic_moves_the_car_at_least_one_tile() -> void:
	var race := _race(["ruta2"])
	race.players[0].departure = _left(DepartureRules.JAMMED)
	race.rng.seed = 3
	for i in 30:
		race.players[0].tile = 0
		var turn := race.take_turn()
		assert_int(turn.path.size()).is_equal(maxi(turn.roll - 1, 1))
		assert_int(turn.change).is_equal(turn.path.size() - turn.roll)
	race.players[0].departure = _left(DepartureRules.LIGHT)
	race.players[0].tile = 0
	var light := race.take_turn()
	assert_int(light.change).is_equal(1)
	assert_int(light.path.size()).is_equal(light.roll + 1)


func test_a_seeded_race_ends() -> void:
	var race := _race(["ruta2", "ruta11", "ruta2", "ruta11"])
	race.rng.seed = 11
	var turns := 0
	while not race.is_over() and turns < 400:
		var turn := race.take_turn()
		assert_int(turn.roll).is_between(1, 6)
		turns += 1
	assert_bool(race.is_over()).is_true()
	assert_bool(race.players[race.winner].arrived()).is_true()
