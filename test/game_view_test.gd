extends GdUnitTestSuite


func _game(race: Match = null) -> GameView:
	Match.next = race
	var game: GameView = auto_free((load("res://game/play/game_view.tscn") as PackedScene).instantiate())
	add_child(game)
	return game


func _race(routes: Array[String]) -> Match:
	var players: Array[Player] = []
	for i in routes.size():
		var player := Player.new()
		player.name = "P%d" % i
		player.color = Faces.color(i)
		player.take_route(BoardBuilder.load_board(routes[i]))
		players.append(player)
	return Match.create(players, CatchUp.new())


func test_opens_a_demo_race_without_setup() -> void:
	var game := _game()
	assert_int(game.tokens.size()).is_equal(2)
	assert_object(Match.next).is_null()
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a Ana")
	assert_bool((game.get_node("%WinPanel") as Control).visible).is_false()


func test_cars_start_at_their_start_place() -> void:
	var race := _race(["ruta2", "ruta2"])
	race.players[1].start_id = "san_isidro"
	var game := _game(race)
	var martinez := game.token_base(game.tokens[0], 0)
	var san_isidro := game.token_base(game.tokens[1], 0)
	assert_float(martinez.distance_to(san_isidro)).is_greater(1.0)


func test_a_turn_moves_the_car_and_passes_the_phone() -> void:
	var game := _game(_race(["ruta2", "ruta11"]))
	game.show_turn(game.race.move_current(4))
	assert_bool((game.get_node("%RollButton") as Button).disabled).is_true()
	game.finish_move()
	assert_int(game.tokens[0].tile).is_equal(4)
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a P1")
	assert_str((game.get_node("%Said") as Label).text).starts_with("P0 sacó 4")
	assert_bool((game.get_node("%RollButton") as Button).disabled).is_false()


func test_traffic_shows_on_the_sign_and_after_the_roll() -> void:
	var race := _race(["ruta2", "ruta11"])
	var jam := Departure.new()
	jam.level = DepartureRules.JAMMED
	race.players[0].departure = jam
	var game := _game(race)
	assert_str((game.get_node("%Traffic") as Label).text).is_equal("Tránsito atascado: −1 al dado")
	var turn := race.move_current(3)
	turn.roll = 4
	turn.change = -1
	game.show_turn(turn)
	game.finish_move()
	assert_str((game.get_node("%Said") as Label).text).starts_with("P0 sacó 4, −1 por el tránsito: avanza 3")
	assert_str((game.get_node("%Traffic") as Label).text).is_equal("Tránsito normal")
	# Past the road, the jam is over
	race.current = 0
	race.players[0].tile = race.players[0].board.find_tile("general_madariaga").index
	assert_str(game.traffic_text()).is_equal("Tránsito atascado, ya sin efecto")


func test_the_car_hops_one_tile_at_a_time() -> void:
	var game := _game(_race(["ruta2"]))
	game.show_turn(game.race.move_current(3))
	await await_millis(int((GameView.ROLL_TIME + GameView.SHOW_ROLL_TIME + GameView.HOP_TIME * 1.5) * 1000))
	assert_int(game.tokens[0].tile).is_between(1, 2)
	await await_millis(int(GameView.HOP_TIME * 3 * 1000))
	assert_int(game.tokens[0].tile).is_equal(3)


func test_mandatory_stop_is_announced() -> void:
	var race := _race(["ruta2"])
	var atalaya := race.players[0].board.find_tile("atalaya").index
	race.players[0].tile = atalaya - 1
	var game := _game(race)
	game.show_turn(race.move_current(5))
	game.finish_move()
	assert_str((game.get_node("%Said") as Label).text).contains("parada obligatoria")


func test_reaching_the_house_shows_the_winner() -> void:
	var race := _race(["ruta2", "ruta11"])
	race.players[0].tile = race.players[0].board.size() - 3
	var game := _game(race)
	game.show_turn(race.move_current(6))
	game.finish_move()
	assert_bool((game.get_node("%WinPanel") as Control).visible).is_true()
	assert_str((game.get_node("%WinLabel") as Label).text).is_equal("¡Ganó P0!")
	game.roll()
	assert_int(race.players[1].tile).is_equal(0)
