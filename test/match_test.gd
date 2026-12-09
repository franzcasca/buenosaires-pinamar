extends GdUnitTestSuite


func _player(route_id: String, player_name: String) -> Player:
	var player := Player.new()
	player.name = player_name
	player.take_route(BoardBuilder.load_board(route_id))
	return player


func _race(routes: Array[String]) -> Match:
	var players: Array[Player] = []
	for route_id in routes:
		players.append(_player(route_id, route_id))
	return Match.create(players, CatchUp.new(), null, {}, CardRules.new())


func test_everyone_starts_at_zona_norte() -> void:
	var race := _race(["ruta2", "ruta11"])
	for player in race.players:
		assert_int(player.tile).is_equal(0)
	assert_int(race.current).is_equal(0)
	assert_bool(race.is_over()).is_false()
	# Both routes start with the whole trip ahead, in tiles of the shorter one
	assert_array(race.trip_left()).is_equal([79.0, 79.0])


func test_turns_go_around() -> void:
	var race := _race(["ruta2", "ruta11", "ruta2"])
	var turn := race.move_current(3)
	assert_int(turn.player).is_equal(0)
	assert_array(turn.path).is_equal([1, 2, 3])
	assert_int(race.current).is_equal(1)
	race.move_current(2)
	race.move_current(1)
	assert_int(race.current).is_equal(0)
	assert_int(race.players[0].tiles_left()).is_equal(76)
	assert_int(race.players[1].tiles_left()).is_equal(89)
	assert_int(race.players[2].tiles_left()).is_equal(78)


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
	race.players[0].tile = 77
	var turn := race.move_current(6)
	assert_array(turn.path).is_equal([78, 79])
	assert_bool(turn.won).is_true()
	assert_array(race.winners).is_equal([0])
	# The round goes on: the last player still plays
	assert_bool(race.is_over()).is_false()
	assert_int(race.current).is_equal(1)
	race.move_current(4)
	assert_bool(race.is_over()).is_true()
	assert_array(race.winners).is_equal([0])
	# Nothing moves after the race is over
	assert_array(race.move_current(4).path).is_empty()
	assert_int(race.players[1].tile).is_equal(4)


func test_arriving_in_the_same_round_is_a_tie() -> void:
	var race := _race(["ruta2", "ruta11", "ruta2"])
	race.players[0].tile = 78
	race.players[1].tile = 90
	race.move_current(3)
	race.move_current(3)
	assert_bool(race.is_over()).is_false()
	race.move_current(1)
	assert_bool(race.is_over()).is_true()
	assert_array(race.winners).is_equal([0, 1])


func test_the_last_of_the_round_arriving_ends_the_race_at_once() -> void:
	var race := _race(["ruta2", "ruta11"])
	race.players[1].tile = 90
	race.move_current(2)
	race.move_current(3)
	assert_bool(race.is_over()).is_true()
	assert_array(race.winners).is_equal([1])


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


func test_gravel_takes_one_from_the_die() -> void:
	var race := _race(["ruta11"])
	var gravel := race.players[0].board.tiles_of_type(BoardTile.GRAVEL)[0]
	race.players[0].tile = gravel.index
	assert_int(race.tile_change()).is_equal(-1)
	assert_int(race.die_change()).is_equal(-1)
	var turn := race.take_turn()
	assert_int(turn.gravel).is_equal(-1)
	assert_int(turn.traffic).is_equal(0)
	assert_int(turn.change).is_equal(maxi(turn.roll - 1, 1) - turn.roll)


func test_traffic_moves_the_car_at_least_one_tile() -> void:
	var race := _race(["ruta2"])
	race.players[0].departure = _left(DepartureRules.JAMMED)
	race.rng.seed = 3
	for i in 30:
		race.players[0].tile = 0
		var turn := race.take_turn()
		assert_int(turn.change).is_equal(maxi(turn.roll - 1, 1) - turn.roll)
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
		if not turn.stuck_at_toll():
			assert_int(turn.roll).is_between(1, 6)
		turns += 1
	assert_bool(race.is_over()).is_true()
	assert_array(race.winners).is_not_empty()
	for index in race.winners:
		assert_bool(race.players[index].arrived()).is_true()


## A race whose players pick their route at the fork
func _open_race(count: int) -> Match:
	var players: Array[Player] = []
	for i in count:
		var player := Player.new()
		player.name = "P%d" % i
		players.append(player)
	return Match.create(players, CatchUp.new(), null, BoardBuilder.load_boards(), CardRules.new())


func test_without_a_route_cars_ride_the_shortest_board() -> void:
	var race := _open_race(2)
	for player in race.players:
		assert_bool(player.has_route()).is_false()
		assert_str(player.board.route.id).is_equal("ruta2")
	assert_array(race.trip_left()).is_equal([79.0, 79.0])


func test_the_fork_holds_the_car_and_waits_for_a_route() -> void:
	var race := _open_race(2)
	var fork := race.players[0].board.fork_tile().index
	race.players[0].tile = fork - 1
	var turn := race.move_current(5)
	assert_int(turn.last_tile()).is_equal(fork)
	assert_bool(turn.held).is_true()
	assert_bool(turn.at_fork).is_true()
	# The turn stays with them until they pick
	assert_int(race.current).is_equal(0)
	assert_bool(race.awaiting_route()).is_true()
	assert_array(race.take_turn().path).is_empty()
	assert_bool(race.choose_route("tren")).is_false()
	assert_bool(race.choose_route("ruta11")).is_true()
	assert_str(race.players[0].route_id).is_equal("ruta11")
	assert_str(race.players[0].board.route.id).is_equal("ruta11")
	assert_int(race.players[0].tile).is_equal(fork)
	assert_int(race.current).is_equal(1)
	assert_bool(race.choose_route("ruta2")).is_false()
	# Next turn it goes on along Ruta 11, without stopping at the fork again
	race.move_current(1)
	turn = race.move_current(2)
	assert_array(turn.path).is_equal([fork + 1, fork + 2])
	assert_str(race.players[0].board.tiles[fork + 1].segment).is_equal("ruta11")


func test_landing_on_the_fork_also_waits() -> void:
	var race := _open_race(1)
	var fork := race.players[0].board.fork_tile().index
	race.players[0].tile = fork - 1
	var turn := race.move_current(1)
	assert_bool(turn.at_fork).is_true()
	assert_bool(turn.held).is_false()
	assert_bool(race.awaiting_route()).is_true()


func test_before_the_fork_catch_up_counts_the_shortest_way() -> void:
	var race := _open_race(2)
	race.players[0].tile = race.players[0].board.fork_tile().index
	race.choose_route("ruta11")
	# Same tile, but Ruta 11 has more to go: it counts as behind
	race.players[1].tile = race.players[0].tile
	var left := race.trip_left()
	assert_float(left[0]).is_greater(left[1])


func test_a_seeded_open_race_ends() -> void:
	var race := _open_race(4)
	race.rng.seed = 5
	var turns := 0
	while not race.is_over() and turns < 400:
		if race.awaiting_route():
			race.choose_route("ruta2" if race.current % 2 == 0 else "ruta11")
			continue
		race.take_turn()
		turns += 1
	assert_bool(race.is_over()).is_true()
	for i in race.players.size():
		assert_str(race.players[i].route_id).is_equal("ruta2" if i % 2 == 0 else "ruta11")


func test_a_toll_holds_the_car() -> void:
	var race := _race(["ruta2"])
	var toll := race.players[0].board.find_tile("peaje_samborombon").index
	race.players[0].tile = toll - 2
	var turn := race.move_current(5)
	assert_int(turn.last_tile()).is_equal(toll)
	assert_bool(turn.held).is_true()
	assert_bool(race.at_toll()).is_true()


func test_at_a_toll_the_car_moves_only_if_it_pays() -> void:
	var race := _race(["ruta2", "ruta11"])
	race.catch_up.strength = 0.0
	var toll := race.players[0].board.find_tile("peaje_samborombon")
	var outcomes: Dictionary[String, int] = {"paid": 0, "stuck": 0}
	for i in 300:
		race.rng.seed = i
		race.current = 0
		race.players[0].tile = toll.index
		# Atalaya rolls the traffic again: back to the departure one each time
		race.players[0].level = ""
		var turn := race.take_turn()
		assert_int(turn.toll_pay).is_equal(4)
		assert_int(turn.toll_roll).is_between(1, 6)
		assert_int(race.current).is_equal(1)
		if turn.stuck_at_toll():
			outcomes["stuck"] += 1
			assert_array(turn.path).is_empty()
			assert_int(race.players[0].tile).is_equal(toll.index)
		else:
			outcomes["paid"] += 1
			assert_int(turn.toll_roll).is_greater_equal(4)
			# Atalaya, a few tiles on, may hold it before the roll runs out
			assert_bool(turn.held or turn.path.size() == turn.roll).is_true()
			assert_int(race.players[0].tile).is_greater(toll.index)
	# With a plain die, 4 or more pays half of the time
	assert_int(outcomes["paid"]).is_between(120, 180)


func test_traffic_does_not_change_the_toll_roll() -> void:
	var race := _race(["ruta2"])
	race.catch_up.strength = 0.0
	race.players[0].departure = _left(DepartureRules.JAMMED)
	var hudson := race.players[0].board.find_tile("peaje_hudson")
	assert_int(hudson.region).is_less_equal(2)
	for i in 60:
		race.rng.seed = i
		race.players[0].tile = hudson.index
		var turn := race.take_turn()
		# Paying needs the raw die; the jam only shortens the move after it
		assert_bool(turn.stuck_at_toll()).is_equal(turn.toll_roll < 3)
		if not turn.stuck_at_toll():
			assert_int(turn.change).is_equal(turn.path.size() - turn.roll)


func test_a_seeded_race_with_tolls_ends() -> void:
	var race := _race(["ruta2", "ruta11"])
	race.rng.seed = 21
	var stuck := 0
	var turns := 0
	while not race.is_over() and turns < 400:
		if race.take_turn().stuck_at_toll():
			stuck += 1
		turns += 1
	assert_bool(race.is_over()).is_true()
	assert_int(stuck).is_greater(0)


func test_counts_rounds_and_changes_of_the_first() -> void:
	var race := _race(["ruta2", "ruta2"])
	assert_int(race.rounds).is_equal(1)
	var tiles: Array[Vector2i] = [Vector2i(5, 0), Vector2i(5, 8), Vector2i(8, 8), Vector2i(10, 8)]
	var changes: Array[int] = [0, 1, 1, 2]
	for round_index in tiles.size():
		race.players[0].tile = tiles[round_index].x
		race.players[1].tile = tiles[round_index].y
		race.move_current(0)
		race.move_current(0)
		assert_int(race.rounds).is_equal(round_index + 2)
		assert_int(race.lead_changes).is_equal(changes[round_index])


func test_the_history_keeps_every_turn_in_order() -> void:
	var race := _race(["ruta2", "ruta11"])
	race.move_current(3)
	race.move_current(2)
	race.move_current(1)
	assert_int(race.history.size()).is_equal(3)
	assert_array(race.history.map(func(turn: MatchTurn) -> int: return turn.player)).is_equal([0, 1, 0])
	assert_array(race.history.map(func(turn: MatchTurn) -> int: return turn.at_round)).is_equal([1, 1, 2])
	assert_int(race.history[2].from_tile).is_equal(3)
	assert_array(race.history[2].path).is_equal([4])


func test_the_history_keeps_the_route_picked_and_a_toll_not_paid() -> void:
	var race := _open_race(2)
	var fork := race.players[0].board.fork_tile().index
	race.players[0].tile = fork - 1
	race.move_current(5)
	race.choose_route("ruta11")
	assert_str(race.history[-1].route_picked).is_equal("ruta11")
	assert_int(race.history[-1].from_tile).is_equal(fork)
	# A toll roll is a turn, paid or not
	var toll := race.players[1].board.tiles.filter(func(tile: BoardTile) -> bool: return tile.type == BoardTile.TOLL)[0] as BoardTile
	race.players[1].tile = toll.index
	var turn := race.take_turn()
	assert_int(turn.toll_pay).is_greater(0)
	assert_object(race.history[-1]).is_same(turn)
	assert_int(turn.player).is_equal(1)
	assert_int(turn.from_tile).is_equal(toll.index)


func test_a_played_card_is_in_the_history() -> void:
	var race := _race(["ruta2", "ruta11"])
	var shortcut := HandCard.new()
	shortcut.name = "Atajo"
	shortcut.effect = HandCard.MOVE
	shortcut.target = HandCard.SELF
	shortcut.value = 3
	race.players[0].hand.append(shortcut)
	race.play_card(shortcut)
	assert_int(race.history.size()).is_equal(1)
	assert_object(race.history[0].played).is_same(shortcut)
	assert_int(race.history[0].by).is_equal(0)


func test_passing_a_marked_stop_rolls_the_traffic_again() -> void:
	var race := _race(["ruta2"])
	race.departures.resort_weights = [0.0, 0.0, 1.0]
	race.players[0].departure = _left(DepartureRules.NORMAL)
	var crotto := race.players[0].board.find_tile("esquina_de_crotto").index
	race.players[0].tile = crotto - 1
	var turn := race.move_current(2)
	assert_str(turn.traffic_from).is_equal(DepartureRules.NORMAL)
	assert_str(turn.traffic_to).is_equal(DepartureRules.HEAVY)
	assert_str(race.players[0].traffic()).is_equal(DepartureRules.HEAVY)
	# The departure stays as it was; a turn that passes no marked stop says nothing
	assert_str(race.players[0].departure.level).is_equal(DepartureRules.NORMAL)
	var plain := race.move_current(1)
	assert_str(plain.traffic_from).is_empty()
	assert_str(plain.traffic_to).is_empty()
