extends GdUnitTestSuite


func _rules() -> Dictionary:
	return {"chance": 1.0, "tiles": 3, "skip_min": 30, "skip_max": 35, "deck": "fantasma"}


func test_it_joins_two_plain_tiles_of_the_own_stretches() -> void:
	var boards := BoardBuilder.load_boards()
	var rng := RandomNumberGenerator.new()
	for seed_value in 20:
		rng.seed = seed_value
		var road := GhostRoad.pick(boards, rng, _rules())
		assert_object(road).is_not_null()
		var entry := boards[road.entry_route].tiles[road.entry]
		var exit := boards[road.exit_route].tiles[road.exit]
		for tile: BoardTile in [entry, exit]:
			assert_str(tile.type).is_equal(BoardTile.ROAD)
			assert_str(tile.segment).is_not_equal(BoardBuilder.TRUNK)
			assert_str(tile.segment).is_not_equal(BoardBuilder.TAIL)
		var skip := (boards[road.entry_route].size() - 1 - road.entry) - (boards[road.exit_route].size() - 1 - road.exit)
		assert_int(skip).is_between(30, 35)


func test_some_games_have_none() -> void:
	var rules := _rules()
	rules["chance"] = 0.0
	assert_object(GhostRoad.pick(BoardBuilder.load_boards(), RandomNumberGenerator.new(), rules)).is_null()


## A race of these routes with a ghost road from the 10th plain tile of
## Ruta 2 to a tile of Ruta 11
func _race(routes: Array[String]) -> Match:
	var boards := BoardBuilder.load_boards()
	var players: Array[Player] = []
	for i in routes.size():
		var player := Player.new()
		player.name = "P%d" % i
		player.take_route(boards[routes[i]])
		players.append(player)
	var race := Match.create(players, CatchUp.new(), null, boards, CardRules.new())
	var road := GhostRoad.new()
	road.entry_route = "ruta2"
	road.entry = GhostRoad._plain(boards["ruta2"])[10]
	road.exit_route = "ruta11"
	road.exit = GhostRoad._plain(boards["ruta11"])[20]
	race.ghost = road
	return race


func test_the_first_car_on_the_entry_rides_it_one_tile_a_turn() -> void:
	var race := _race(["ruta2"])
	var player := race.players[0]
	player.tile = race.ghost.entry - 1
	assert_bool(race.move_current(1).ghost_found).is_true()
	assert_bool(race.in_ghost()).is_true()
	var hand_card := HandCard.new()
	hand_card.target = HandCard.SELF
	player.hand.append(hand_card)
	assert_bool(race.can_play(hand_card)).is_false()
	var first := race.take_turn()
	assert_int(first.ghost_step).is_equal(1)
	assert_bool(first.engine_off).is_false()
	assert_int(player.tile).is_equal(race.ghost.entry)
	var middle := race.take_turn()
	assert_bool(middle.engine_off).is_true()
	assert_array(race.skipped).contains([0])
	assert_int(race.take_turn().ghost_step).is_equal(3)
	var out := race.take_turn()
	assert_int(out.ghost_step).is_equal(4)
	assert_str(player.route_id).is_equal("ruta11")
	assert_int(player.tile).is_equal(race.ghost.exit)
	assert_bool(race.ghost.gone).is_true()
	assert_int(race.take_turn().ghost_step).is_equal(0)


func test_only_the_first_finds_it() -> void:
	var race := _race(["ruta2", "ruta2"])
	race.players[0].tile = race.ghost.entry - 1
	race.players[1].tile = race.ghost.entry - 1
	race.move_current(1)
	assert_bool(race.move_current(1).ghost_found).is_false()
	assert_int(race.ghost.who).is_equal(0)


func test_the_diary_tells_the_ghost_road_and_its_cards() -> void:
	var race := _race(["ruta2"])
	race.cards = CardRules.load_rules(["res://content"] as Array[String])
	var player := race.players[0]
	player.tile = race.ghost.entry - 1
	race.move_current(1)
	var first := race.take_turn()
	assert_object(first.card).is_not_null()
	race.take_turn()
	race.take_turn()
	race.take_turn()
	var diary := "\n".join(PackedStringArray(TravelDiary.lines(race, 0)))
	assert_str(diary).contains(TravelDiary.GHOST_FOUND)
	assert_str(diary).contains("Camino de tierra, en la niebla")
	assert_str(diary).contains("El motor se apagó")
	assert_str(diary).contains(TravelDiary.GHOST_OUT)


func test_the_map_draws_it_only_for_its_rider() -> void:
	var race := _race(["ruta2", "ruta2"])
	race.players[0].tile = race.ghost.entry - 1
	Match.next = race
	var game: GameView = auto_free((load("res://game/play/game_view.tscn") as PackedScene).instantiate())
	game.pause_time = 0.0
	add_child(game)
	var line := game._ghost_line
	game.show_turn(race.move_current(1))
	game.finish_move()
	assert_bool(line.visible).is_true()
	# P1's turn: it fades away
	await await_millis(1000)
	assert_bool(line.visible).is_false()
	game.show_turn(race.move_current(1))
	game.finish_move()
	await await_millis(1000)
	assert_bool(line.visible).is_true()
	var first := race.take_turn()
	assert_array(game.shown_path(first)).is_equal([-1])
	assert_vector(game.token_base(game.tokens[0], -1)).is_equal(game.ghost_point(1))
