extends GdUnitTestSuite


func _game(race: Match = null) -> GameView:
	Match.next = race
	var game: GameView = auto_free((load("res://game/play/game_view.tscn") as PackedScene).instantiate())
	game.pause_time = 0.0
	add_child(game)
	return game


func test_the_die_takes_each_change_in_turn() -> void:
	var turn := MatchTurn.new()
	turn.roll = 4
	turn.traffic = -1
	turn.urge = 2
	turn.change = 1
	assert_array(GameView.die_steps(turn)).is_equal([-1, 2])
	assert_array(GameView.die_step_names(turn)).is_equal(["Tráfico", "Ganas de hacer pis"])
	turn.traffic = 0
	turn.gravel = -1
	turn.urge = 0
	turn.change = -1
	assert_array(GameView.die_step_names(turn)).is_equal(["Ripio"])
	turn.gravel = 0
	turn.change = 0
	assert_array(GameView.die_steps(turn)).is_empty()
	assert_array(GameView.die_step_names(turn)).is_empty()


func test_a_tap_skips_the_pause_after_a_move() -> void:
	var game := _game(_race(["ruta2", "ruta2"]))
	game.pause_time = GameView.PAUSE_TIME
	game.show_turn(game.race.move_current(1))
	game.finish_move()
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a P0")
	assert_bool((game.get_node("%SkipArea") as Control).visible).is_true()
	game.finish_move()
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a P1")
	assert_bool((game.get_node("%SkipArea") as Control).visible).is_false()


func _race(routes: Array[String]) -> Match:
	var players: Array[Player] = []
	for i in routes.size():
		var player := Player.new()
		player.name = "P%d" % i
		player.color = Faces.color(i)
		player.take_route(BoardBuilder.load_board(routes[i]))
		players.append(player)
	return Match.create(players, CatchUp.new(), null, {}, CardRules.new())


## Moves the first car onto its first luck tile, whose only card is entry
func _land_on_luck(entry: Dictionary) -> GameView:
	var race := _race(["ruta2", "ruta2"])
	race.cards.decks[CardRules.LUCK] = [TileCard.from_entry(entry)]
	var player := race.players[0]
	for tile in player.board.tiles:
		if tile.type == BoardTile.LUCK:
			player.tile = tile.index - 1
			break
	var game := _game(race)
	game.show_turn(race.move_current(1))
	game.finish_move()
	return game


func test_a_card_with_a_prompt_shows_it_first() -> void:
	var game := _land_on_luck({"text": "Sale el sol.", "prompt": "Se larga a llover.", "kind": "good", "effect": "roll_again"})
	var ok := game.get_node("%CardOk") as Button
	assert_str((game.get_node("%CardText") as Label).text).is_equal("Se larga a llover.")
	assert_bool((game.get_node("%CardEffect") as Label).visible).is_false()
	assert_str(ok.text).is_equal(GameView.REVEAL_TEXT)
	game.close_card()
	assert_bool((game.get_node("%CardPanel") as Control).visible).is_true()
	assert_str((game.get_node("%CardText") as Label).text).is_equal("Sale el sol.")
	assert_str((game.get_node("%CardEffect") as Label).text).is_equal("¡Tira de nuevo!")
	assert_str(ok.text).is_equal("Seguir")
	game.close_card()
	assert_bool((game.get_node("%CardPanel") as Control).visible).is_false()


func test_a_card_without_a_prompt_shows_at_once() -> void:
	var game := _land_on_luck({"text": "Nada.", "kind": "neutral"})
	assert_str((game.get_node("%CardText") as Label).text).is_equal("Nada.")
	assert_str((game.get_node("%CardOk") as Button).text).is_equal("Seguir")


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
	assert_str((game.get_node("%Traffic") as Label).text).is_equal("Tráfico atascado: −1 al dado")
	var turn := race.move_current(3)
	turn.roll = 4
	turn.change = -1
	game.show_turn(turn)
	game.finish_move()
	assert_str((game.get_node("%Said") as Label).text).starts_with("P0 sacó 4, −1 por el tráfico: avanza 3")
	assert_str((game.get_node("%Traffic") as Label).text).is_equal("Tráfico normal")
	# Past the road, the jam is over
	race.current = 0
	race.players[0].tile = race.players[0].board.find_tile("general_madariaga").index
	assert_str(game.traffic_text()).is_equal("Tráfico atascado, ya sin efecto")


func test_gravel_shows_on_the_sign_and_after_the_roll() -> void:
	var race := _race(["ruta11", "ruta2"])
	var gravel := race.players[0].board.tiles_of_type(BoardTile.GRAVEL)[0]
	race.players[0].tile = gravel.index
	race.cards.gravel_signs = ["Pronto se pavimenta."]
	var game := _game(race)
	assert_str(game.traffic_text()).is_equal("Tráfico normal. Ripio: −1 al dado")
	var road_sign := game.get_node("%GravelSign") as Label
	assert_bool(road_sign.visible).is_true()
	assert_str(road_sign.text).is_equal("«Pronto se pavimenta.»")
	var turn := race.move_current(2)
	turn.roll = 3
	turn.change = -1
	turn.gravel = -1
	game.show_turn(turn)
	game.finish_move()
	assert_str((game.get_node("%Said") as Label).text).starts_with("P0 sacó 3, −1 por el ripio: avanza 2")
	# P1 is on the Ruta 2, with no gravel
	assert_bool(road_sign.visible).is_false()


func test_the_car_hops_one_tile_at_a_time() -> void:
	var game := _game(_race(["ruta2"]))
	game.show_turn(game.race.move_current(3))
	await await_millis(int((GameView.ROLL_TIME + GameView.SHOW_ROLL_TIME + GameView.HOP_TIME * 1.5) * 1000))
	assert_int(game.tokens[0].tile).is_between(1, 2)
	await await_millis(int(GameView.HOP_TIME * 3 * 1000))
	assert_int(game.tokens[0].tile).is_equal(3)


func test_the_camera_comes_closer_for_tiles_nearly_on_top_of_each_other() -> void:
	# Retiro and Paseo del Bajo are 300 m apart: a few map pixels
	var race := _race(["ruta2"])
	race.players[0].tile = 6
	var game := _game(race)
	var token := game.tokens[0]
	var gap := game.token_base(token, 6).distance_to(game.token_base(token, 7))
	assert_float(gap * game.camera().zoom.x).is_less(GameView.MIN_HOP_SCREEN)
	var close := game.hop_zoom(token, 6, 7, game.camera().zoom.x)
	assert_float(gap * close).is_greater_equal(GameView.MIN_HOP_SCREEN - 0.01)
	var start := game.camera().zoom.x
	game.show_turn(race.move_current(1))
	await await_millis(int((GameView.ROLL_TIME + GameView.SHOW_ROLL_TIME + GameView.HOP_TIME * 0.9) * 1000))
	assert_float(game.camera().zoom.x).is_greater(start * 2.0)
	# Once the move ends, back to where it was (the turn sign comes no
	# farther than the middle zoom)
	await await_millis(int((GameView.HOP_TIME + GameView.TURN_GLIDE_TIME) * 1000) + 300)
	var back := maxf(start, game.map.style.mid_zoom * 1.5)
	assert_float(game.camera().zoom.x).is_equal_approx(back, 0.01)


func test_a_long_hop_keeps_the_zoom() -> void:
	var game := _game(_race(["ruta2"]))
	var token := game.tokens[0]
	var far := 1
	while game.token_base(token, far).distance_to(game.token_base(token, far + 1)) < 100.0:
		far += 1
	assert_float(game.hop_zoom(token, far, far + 1, 1.2)).is_equal_approx(1.2, 0.001)


func test_a_car_sharing_a_tile_hops_from_where_it_rests() -> void:
	var race := _race(["ruta2", "ruta2"])
	race.players[0].tile = 5
	race.players[1].tile = 5
	var game := _game(race)
	var token := game.tokens[0]
	game._place_tokens()
	var resting := token.position
	assert_float(resting.distance_to(game.token_base(token, 5))).is_greater(1.0)
	token.hop_to = 6
	token.hop = 0.0
	game._place_tokens()
	assert_float(token.position.distance_to(resting)).is_less(0.01)
	token.hop = 1.0
	game._place_tokens()
	assert_float(token.position.distance_to(game.token_base(token, 6))).is_less(0.01)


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
	# The round ends first
	assert_bool((game.get_node("%WinPanel") as Control).visible).is_false()
	assert_str((game.get_node("%Said") as Label).text).starts_with("¡P0 llegó a la casa!")
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a P1")
	game.show_turn(race.move_current(2))
	game.finish_move()
	assert_bool((game.get_node("%WinPanel") as Control).visible).is_true()
	assert_str((game.get_node("%WinLabel") as Label).text).is_equal("¡Ganó P0!")
	assert_int(game.get_node("%WinFaces").get_child_count()).is_equal(1)
	game.roll()
	assert_int(race.players[1].tile).is_equal(2)


func test_a_tie_shows_everyone_who_arrived() -> void:
	var race := _race(["ruta2", "ruta11"])
	race.players[0].tile = race.players[0].board.size() - 2
	race.players[1].tile = race.players[1].board.size() - 2
	var game := _game(race)
	game.show_turn(race.move_current(3))
	game.finish_move()
	game.show_turn(race.move_current(3))
	game.finish_move()
	assert_bool((game.get_node("%WinPanel") as Control).visible).is_true()
	assert_str((game.get_node("%WinLabel") as Label).text).is_equal("¡Empate!")
	assert_str((game.get_node("%Arrived") as Label).text).is_equal("P0 y P1 llegaron a la casa en la misma ronda.")
	assert_int(game.get_node("%WinFaces").get_child_count()).is_equal(2)


func test_names_are_joined_for_a_sentence() -> void:
	var names: Array[String] = ["Ana", "Beto", "Caro"]
	assert_str(GameView.and_list(names)).is_equal("Ana, Beto y Caro")
	assert_str(GameView.and_list(names.slice(0, 1))).is_equal("Ana")


func _open_race(count: int) -> Match:
	var players: Array[Player] = []
	for i in count:
		var player := Player.new()
		player.name = "P%d" % i
		player.color = Faces.color(i)
		players.append(player)
	return Match.create(players, CatchUp.new(), null, BoardBuilder.load_boards(), CardRules.new())


func test_the_fork_asks_for_a_route_then_passes_the_phone() -> void:
	var race := _open_race(2)
	var fork := race.players[0].board.fork_tile().index
	race.players[0].tile = fork - 1
	var game := _game(race)
	game.show_turn(race.move_current(5))
	game.finish_move()
	assert_bool((game.get_node("%ForkPanel") as Control).visible).is_true()
	assert_bool((game.get_node("%TurnPanel") as Control).visible).is_false()
	assert_str((game.get_node("%ForkSaid") as Label).text).contains("Hudson")
	var options := game.get_node("%ForkOptions").get_children()
	assert_int(options.size()).is_equal(2)
	assert_str((options[1] as Button).text).starts_with("Ruta 11: ")
	assert_str((options[1] as Button).text).contains("Pipinas")
	# No rolling until a route is picked
	game.roll()
	assert_int(race.current).is_equal(0)
	(options[1] as Button).pressed.emit()
	assert_bool((game.get_node("%ForkPanel") as Control).visible).is_false()
	assert_bool((game.get_node("%TurnPanel") as Control).visible).is_true()
	assert_str(race.players[0].route_id).is_equal("ruta11")
	assert_str((game.get_node("%Said") as Label).text).is_equal("P0 sigue por la Ruta 11.")
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a P1")


func test_the_train_shows_cancelled_at_the_fork() -> void:
	var game := _game(_open_race(1))
	assert_bool((game.get_node("%Train") as Control).visible).is_true()
	assert_str((game.get_node("%TrainName") as Label).text).contains("Tren")
	assert_str((game.get_node("%TrainDates") as Label).text).is_equal("Suspendido el 1/4/2025, cancelado el 6/4/2026")
	assert_str((game.get_node("%Stamp") as Label).text).is_equal("CANCELADO")


func test_route_option_counts_the_tiles_from_the_fork() -> void:
	var board := BoardBuilder.load_board("ruta2")
	var left := board.size() - 1 - board.fork_tile().index
	assert_str(GameView.route_option_text(board)).starts_with("Ruta 2: %d casilleros hasta la casa\n" % left)


func test_at_a_toll_the_sign_asks_to_pay() -> void:
	var race := _race(["ruta2", "ruta11"])
	var game := _game(race)
	assert_bool((game.get_node("%Toll") as Control).visible).is_false()
	var toll := race.players[0].board.find_tile("peaje_samborombon").index
	race.players[0].tile = toll - 1
	game.show_turn(race.move_current(3))
	game.finish_move()
	assert_str((game.get_node("%Said") as Label).text).contains("frena en el Peaje Samborombón: para pasar necesita 4 o más")
	# Back to P0 after P1
	game.show_turn(race.move_current(1))
	game.finish_move()
	assert_bool((game.get_node("%Toll") as Control).visible).is_true()
	assert_str((game.get_node("%Toll") as Label).text).is_equal("En el Peaje Samborombón: necesita 4 o más para pasar")
	assert_str((game.get_node("%RollButton") as Button).text).is_equal("Tirar para pagar")


func test_a_toll_roll_that_falls_short_keeps_the_car() -> void:
	var race := _race(["ruta2", "ruta11"])
	var toll := race.players[0].board.find_tile("peaje_hudson").index
	race.players[0].tile = toll
	var game := _game(race)
	var turn := MatchTurn.new()
	turn.player = 0
	turn.toll_pay = 3
	turn.toll_roll = 2
	race.current = 1
	game.show_turn(turn)
	assert_bool((game.get_node("%DieNote") as Control).visible).is_true()
	game.finish_move()
	assert_int(game.tokens[0].tile).is_equal(toll)
	assert_str((game.get_node("%Said") as Label).text).is_equal("P0 sacó 2 en el Peaje Hudson: necesita 3 o más. Sigue ahí.")
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a P1")
	assert_str((game.get_node("%RollButton") as Button).text).is_equal("Tirar el dado")


func test_paying_the_toll_rolls_again_and_moves() -> void:
	var race := _race(["ruta2", "ruta11"])
	var toll := race.players[0].board.find_tile("peaje_la_huella").index
	race.players[0].tile = toll
	var game := _game(race)
	var turn := race.move_current(2)
	turn.toll_pay = 3
	turn.toll_roll = 5
	game.show_turn(turn)
	game.finish_move()
	assert_int(game.tokens[0].tile).is_equal(toll + 2)
	assert_str((game.get_node("%Said") as Label).text).starts_with("P0 pagó el peaje con un 5 y sacó 2")


func test_the_turn_sign_shows_who_rides_along() -> void:
	var race := _race(["ruta2", "ruta11"])
	var family := Characters.load_file(Characters.PATH)
	race.players[0].companions.append(Characters.find(family, "tomi"))
	race.players[0].companions.append(Characters.find(family, "nora"))
	var game := _game(race)
	var row := game.get_node("%CompanionRow")
	assert_bool((row as Control).visible).is_true()
	# Two faces and the names
	assert_int(row.get_child_count()).is_equal(3)
	assert_str((row.get_child(2) as Label).text).is_equal("con Tomi y Nora")
	game.show_turn(race.move_current(2))
	game.finish_move()
	assert_bool((row as Control).visible).is_false()


func test_nine_switches_the_car_and_the_face_bubble() -> void:
	var game := _game()
	assert_str(game.tokens[0].player.car).is_equal("red")
	assert_bool(PlayerToken.show_car).is_true()
	var nine := InputEventKey.new()
	nine.keycode = KEY_9
	nine.pressed = true
	game._unhandled_key_input(nine)
	assert_bool(PlayerToken.show_car).is_false()
	game.toggle_pieces()
	assert_bool(PlayerToken.show_car).is_true()


## A race on Ruta 2 whose every luck card is this one, with P0 one tile
## before the first luck tile past the fork; returns that tile in meta "luck"
func _card_race(entry: Dictionary) -> Match:
	var race := _race(["ruta2", "ruta2"])
	race.cards = CardRules.load_rules(CardRules.GENERIC)
	race.cards.decks[CardRules.LUCK] = [TileCard.from_entry(entry)]
	var board := race.players[0].board
	for tile in board.tiles:
		if tile.index > board.fork_tile().index + 1 and tile.type == BoardTile.LUCK:
			race.players[0].tile = tile.index - 1
			race.set_meta("luck", tile.index)
			break
	return race


func test_a_card_shows_then_moves_the_car() -> void:
	var race := _card_race({"text": "Atajo de {jugador}", "kind": "good", "effect": "move", "value": 2})
	var luck: int = race.get_meta("luck")
	var game := _game(race)
	game.show_turn(race.move_current(1))
	game.finish_move()
	assert_bool((game.get_node("%CardPanel") as Control).visible).is_true()
	assert_str((game.get_node("%CardTitle") as Label).text).is_equal("Suerte")
	assert_str((game.get_node("%CardText") as Label).text).is_equal("Atajo de P0")
	assert_str((game.get_node("%CardEffect") as Label).text).is_equal("Avanza 2.")
	assert_int(game.tokens[0].tile).is_equal(luck)
	# A tap does not skip the card
	game.finish_move()
	assert_bool((game.get_node("%CardPanel") as Control).visible).is_true()
	game.close_card()
	game.finish_move()
	assert_int(game.tokens[0].tile).is_equal(luck + 2)
	assert_str((game.get_node("%Said") as Label).text).ends_with("Avanza 2.")
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a P1")


func test_a_lost_turn_shows_on_the_sign() -> void:
	var race := _card_race({"text": "Pinchadura", "kind": "bad", "effect": "lose_turn", "cause": "pinchadura"})
	var game := _game(race)
	game.show_turn(race.move_current(1))
	game.finish_move()
	assert_str((game.get_node("%CardEffect") as Label).text).is_equal("Pierde el próximo turno.")
	game.close_card()
	game.show_turn(race.move_current(1))
	game.finish_move()
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a P1")
	assert_str((game.get_node("%Said") as Label).text).ends_with("P0 pierde este turno.")


## A race on Ruta 2 with the hand cards of content/ and decks that do nothing
func _hand_race(count: int) -> Match:
	var rules := CardRules.load_rules(CardRules.GENERIC)
	for deck_name in rules.decks:
		rules.decks[deck_name] = []
	var players: Array[Player] = []
	for i in count:
		var player := Player.new()
		player.name = "P%d" % i
		player.color = Faces.color(i)
		player.take_route(BoardBuilder.load_board("ruta2"))
		players.append(player)
	return Match.create(players, CatchUp.new(), null, {}, rules)


func _deal(race: Match, who: int, id: String, p_name: String = "") -> HandCard:
	var card := race.cards.hand[id].dealt(p_name if not p_name.is_empty() else race.cards.hand[id].name)
	race.players[who].hand.append(card)
	return card


func test_a_shortcut_is_played_from_the_big_card() -> void:
	var race := _hand_race(2)
	var shortcut := _deal(race, 0, "atajo")
	var game := _game(race)
	var row := game.get_node("%HandRow") as Control
	assert_bool(row.visible).is_true()
	assert_str((row.get_child(0) as Button).text).is_equal("Conozco un atajo")
	game.open_hand(shortcut)
	assert_bool((game.get_node("%HandPanel") as Control).visible).is_true()
	assert_bool((game.get_node("%HandPlay") as Button).visible).is_true()
	assert_bool((game.get_node("%RollButton") as Button).disabled).is_true()
	assert_bool(game.play_hand()).is_true()
	game.finish_move()
	assert_int(game.tokens[0].tile).is_equal(3)
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a P0")
	assert_str((game.get_node("%Said") as Label).text).is_equal("P0 jugó Conozco un atajo. Avanza 3.")
	assert_bool((game.get_node("%HandRow") as Control).visible).is_false()
	assert_bool((game.get_node("%RollButton") as Button).disabled).is_false()


func test_a_held_card_is_not_played() -> void:
	var race := _hand_race(2)
	var flask := _deal(race, 0, "termo")
	var money := _deal(race, 0, "plata", "Plata de Tomi")
	var game := _game(race)
	game.open_hand(flask)
	assert_bool((game.get_node("%HandPlay") as Button).visible).is_false()
	assert_str((game.get_node("%HandNote") as Label).text).is_equal("Se usa sola cuando hace falta.")
	game.close_hand()
	assert_bool((game.get_node("%HandPanel") as Control).visible).is_false()
	assert_bool((game.get_node("%RollButton") as Button).disabled).is_false()
	game.open_hand(money)
	assert_str((game.get_node("%HandNote") as Label).text).is_equal("Se usa en un peaje: \"Pagar con la plata de Tomi\".")


func test_no_roll_while_a_card_is_open() -> void:
	var race := _hand_race(2)
	var game := _game(race)
	game.open_hand(_deal(race, 0, "atajo"))
	game.roll()
	assert_object(game._turn).is_null()
	assert_int(race.players[0].tile).is_equal(0)


func test_a_card_against_another_picks_who_by_face() -> void:
	var race := _hand_race(3)
	var flat := _deal(race, 0, "pinchadura")
	var game := _game(race)
	game.open_hand(flat)
	var targets := game.get_node("%Targets") as Control
	assert_bool(targets.visible).is_true()
	assert_int(targets.get_child_count()).is_equal(2)
	assert_bool((game.get_node("%HandPlay") as Button).visible).is_false()
	assert_str((game.get_node("%HandNote") as Label).text).is_equal("¿A quién?")
	assert_bool(game.play_hand(2)).is_true()
	game.finish_move()
	assert_str((game.get_node("%Said") as Label).text).is_equal("P0 jugó Pinchadura. P2 pierde el próximo turno.")
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a P0")
	assert_int(race.players[2].lost_turns).is_equal(1)


func test_who_cant_be_sent_to_a_stop_is_grey() -> void:
	var race := _hand_race(2)
	race.cards.hand["pis"] = HandCard.from_entry("pis", {"name": "Hay que parar", "target": "other", "effect": "to_stop"})
	var pee := _deal(race, 0, "pis")
	var game := _game(race)
	game.open_hand(pee)
	var option := (game.get_node("%Targets") as Control).get_child(0)
	assert_bool((option.get_child(1) as Button).disabled).is_true()
	assert_str((game.get_node("%HandNote") as Label).text).starts_with("No hay a quién.")


func test_a_fourth_card_asks_which_to_drop() -> void:
	var race := _hand_race(2)
	race.cards.decks[CardRules.LUCK] = [TileCard.from_entry({"text": "Plata", "effect": "card", "card": "plata"})]
	for i in 3:
		_deal(race, 0, "atajo")
	var luck := race.players[0].board.tiles_of_type(BoardTile.LUCK)[0].index
	race.players[0].tile = luck - 1
	var game := _game(race)
	game.show_turn(race.move_current(1))
	game.finish_move()
	game.close_card()
	var panel := game.get_node("%HandPanel") as Control
	assert_bool(panel.visible).is_true()
	assert_str((game.get_node("%HandName") as Label).text).is_equal("¿Qué carta deja P0?")
	var buttons := (game.get_node("%Targets") as Control).get_child(0)
	assert_int(buttons.get_child_count()).is_equal(4)
	(buttons.get_child(3) as Button).pressed.emit()
	assert_bool(panel.visible).is_false()
	assert_int(race.players[0].hand.size()).is_equal(Player.HAND_SIZE)
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a P1")


func test_money_pays_the_toll_from_the_turn_panel() -> void:
	var race := _hand_race(2)
	race.players[0].tile = race.players[0].board.tiles_of_type(BoardTile.TOLL)[0].index
	_deal(race, 0, "plata", "Plata de Tomi")
	var game := _game(race)
	var pay := game.get_node("%PayButton") as Button
	assert_bool(pay.visible).is_true()
	assert_str(pay.text).is_equal("Pagar con la plata de Tomi")
	game.pay_with_money()
	game.finish_move()
	assert_str((game.get_node("%Said") as Label).text).starts_with("P0 pagó el peaje con la plata de Tomi y sacó")
	assert_array(race.players[0].hand).is_empty()
	assert_bool(pay.visible).is_false()


func test_a_toll_not_paid_says_why_on_the_sign() -> void:
	var race := _hand_race(2)
	var toll := race.players[0].board.tiles_of_type(BoardTile.TOLL)[0]
	race.players[0].tile = toll.index
	toll.pay = 7
	var game := _game(race)
	game.roll()
	game.finish_move()
	var said := (game.get_node("%Said") as Label).text
	var why := said.get_slice("o más. ", 1).trim_suffix(" Sigue ahí.")
	assert_array(race.cards.toll_fails).contains([why])


func test_the_urge_shows_first_in_the_hand_and_on_the_sign() -> void:
	var race := _hand_race(2)
	race.players[0].urge = race.cards.hand["ganas"].dealt("Ganas de hacer pis de Tomi")
	_deal(race, 0, "atajo")
	var game := _game(race)
	var row := game.get_node("%HandRow") as Control
	assert_int(row.get_child_count()).is_equal(2)
	assert_str((row.get_child(0) as Button).text).is_equal("Ganas de hacer pis de Tomi")
	assert_str((game.get_node("%Traffic") as Label).text).ends_with("Ganas de hacer pis: −1 al dado")
	var turn := race.move_current(2)
	turn.roll = 3
	turn.change = -1
	turn.urge = -1
	game.show_turn(turn)
	game.finish_move()
	assert_str((game.get_node("%Said") as Label).text).starts_with("P0 sacó 3, −1 por las ganas de hacer pis: avanza 2")


func test_a_pit_stop_from_the_big_card() -> void:
	var race := _hand_race(2)
	race.players[0].urge = race.cards.hand["ganas"].dealt("Ganas de hacer pis de Tomi")
	var game := _game(race)
	game.open_hand(race.players[0].urge)
	var play := game.get_node("%HandPlay") as Button
	assert_bool(play.visible).is_true()
	assert_str(play.text).is_equal("Parada técnica")
	assert_bool(game.play_hand()).is_true()
	game.finish_move()
	assert_str((game.get_node("%Said") as Label).text).starts_with("P0 hace una parada técnica: Ganas de hacer pis de Tomi.")
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a P1")
	assert_object(race.players[0].urge).is_null()
	assert_int(race.players[0].tile).is_equal(0)


func test_the_pee_card_gives_the_other_the_urge() -> void:
	var race := _hand_race(2)
	var pee := _deal(race, 0, "pis")
	var game := _game(race)
	game.open_hand(pee)
	assert_bool(game.play_hand(1)).is_true()
	game.finish_move()
	assert_str((game.get_node("%Said") as Label).text).starts_with("P0 jugó Hay que parar a hacer pis. A P1 le toca: Ganas de hacer pis de P1.")
	assert_object(race.players[1].urge).is_not_null()
	assert_str((game.get_node("%TurnLabel") as Label).text).is_equal("Le toca a P0")


func test_back_asks_before_leaving_the_race() -> void:
	var game := _game()
	var panel := game.get_node("%QuitPanel") as Control
	assert_bool(panel.visible).is_false()
	(game.map.get_node("%Back") as Button).pressed.emit()
	assert_bool(panel.visible).is_true()
	(game.get_node("%KeepPlaying") as Button).pressed.emit()
	assert_bool(panel.visible).is_false()
	(game.map.get_node("GoBack") as GoBack).notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_bool(panel.visible).is_true()
	(game.map.get_node("GoBack") as GoBack).notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_bool(panel.visible).is_false()


func test_the_end_says_how_long_it_lasted() -> void:
	assert_str(GameView.stats_text(38, 24, 7)).is_equal("Duró 38 minutos y 24 rondas. El primero cambió 7 veces.")
	assert_str(GameView.stats_text(1, 1, 1)).is_equal("Duró 1 minuto y 1 ronda. El primero cambió 1 vez.")
	assert_str(GameView.stats_text(0, 3, 0)).is_equal("Duró menos de un minuto y 3 rondas. El primero no cambió nunca.")


func test_the_travel_diary_opens_from_the_end() -> void:
	var race := _race(["ruta2", "ruta11"])
	race.players[1].tile = race.players[1].board.size() - 3
	var game := _game(race)
	game.show_turn(race.move_current(2))
	game.finish_move()
	game.show_turn(race.move_current(6))
	game.finish_move()
	assert_bool((game.get_node("%WinPanel") as Control).visible).is_true()
	assert_array(game.diary_order()).is_equal([1, 0])
	(game.get_node("%DiaryButton") as Button).pressed.emit()
	assert_bool((game.get_node("%DiaryPanel") as Control).visible).is_true()
	var tabs := game.get_node("%DiaryTabs")
	assert_int(tabs.get_child_count()).is_equal(2)
	assert_str((tabs.get_child(0) as Button).text).is_equal("P1")
	assert_bool((tabs.get_child(0) as Button).button_pressed).is_true()
	var text := (game.get_node("%DiaryText") as Label).text
	assert_str(text).starts_with("Salió")
	assert_str(text).contains("¡llegó a la casa, en la ronda 1!")
	# The other tab: P0 stayed on the road
	(tabs.get_child(1) as Button).pressed.emit()
	assert_str((game.get_node("%DiaryText") as Label).text).contains("se quedó a")
	# Back goes to the end, and back again to the title
	game.ask_quit()
	assert_bool((game.get_node("%DiaryPanel") as Control).visible).is_false()
	assert_bool((game.get_node("%WinPanel") as Control).visible).is_true()


func test_whole_trip_goes_back_to_the_car_of_the_turn() -> void:
	var race := _race(["ruta2", "ruta2"])
	var game := _game(race)
	race.current = 1
	assert_object(game.map.focus.call()).is_same(game.tokens[1])


func _game_with_ideas(path: String) -> GameView:
	Match.next = _race(["ruta2", "ruta2"])
	var game: GameView = auto_free((load("res://game/play/game_view.tscn") as PackedScene).instantiate())
	game.idea_path = path
	add_child(game)
	return game


func test_without_the_ideas_file_there_is_no_idea_button() -> void:
	var game := _game_with_ideas("res://test/fixtures/ideas/no_existe.json")
	assert_bool((game.map.get_node("%Idea") as Button).visible).is_false()


func test_the_idea_button_opens_the_window_and_back_cancels_it() -> void:
	var game := _game_with_ideas("res://test/fixtures/ideas/ok.json")
	var button := game.map.get_node("%Idea") as Button
	assert_bool(button.visible).is_true()
	button.pressed.emit()
	var panel := game.get_node("%IdeaPanel") as IdeaPanel
	assert_bool(panel.visible).is_true()
	game.ask_quit()
	assert_bool(panel.visible).is_false()
	assert_bool((game.get_node("%QuitPanel") as Control).visible).is_false()


func test_sending_an_idea_says_enviado_at_once_and_error_if_the_form_fails() -> void:
	var queue := "user://test_game_ideas.json"
	DirAccess.remove_absolute(queue)
	var answers: Array[Callable] = []
	var bodies: Array[String] = []
	var sender: IdeaSender = auto_free(IdeaSender.new())
	sender.setup(IdeaConfig.load_from("res://test/fixtures/ideas/ok.json"), queue)
	sender.transport = func(_url: String, _headers: PackedStringArray, body: String, done: Callable) -> void:
		bodies.append(body)
		answers.append(done)
	add_child(sender)
	var game := _game_with_ideas("res://test/fixtures/ideas/ok.json")
	game.idea_sender = sender
	var panel := game.get_node("%IdeaPanel") as IdeaPanel
	panel.open(Characters.load_all(), Characters.load_all()[0].id)
	(panel.get_node("%IdeaText") as TextEdit).text = "Un perro en la ruta"
	panel.send()
	var notice := game.get_node("%Notice") as Control
	assert_bool(notice.visible).is_true()
	assert_str((game.get_node("%NoticeText") as Label).text).is_equal(GameView.SENT_TEXT)
	assert_int(sender.pending().size()).is_equal(1)
	assert_str(bodies[0]).contains(Characters.load_all()[0].name.uri_encode())
	(answers[0]).call(HTTPRequest.RESULT_SUCCESS, 500)
	assert_str((game.get_node("%NoticeText") as Label).text).is_equal(GameView.FAILED_TEXT)
	DirAccess.remove_absolute(queue)


func test_fireworks_take_the_winners_colors() -> void:
	var game := _game(_race(["ruta2", "ruta2", "ruta2"]))
	game.race.winners.assign([0, 2])
	var colors := game.firework_colors()
	var first := game.race.players[0].color
	var third := game.race.players[2].color
	assert_array(colors).is_equal([first, third, first.lightened(GameView.FIREWORK_LIGHTER), third.lightened(GameView.FIREWORK_LIGHTER)])


func test_the_turn_sign_fades_in() -> void:
	var game := _game(_race(["ruta2", "ruta2"]))
	game.show_turn(game.race.move_current(1))
	game.finish_move()
	var panel := game.get_node("%TurnPanel") as Control
	assert_float(panel.modulate.a).is_less(1.0)
	await await_millis(roundi(GameView.SIGN_FADE_TIME * 1000) + 200)
	assert_float(panel.modulate.a).is_equal(1.0)


func test_a_stop_that_changes_the_traffic_says_so() -> void:
	var race := _race(["ruta2", "ruta11"])
	race.departures.resort_weights = [1.0, 0.0, 0.0]
	var game := _game(race)
	var crotto := race.players[0].board.find_tile("esquina_de_crotto").index
	race.players[0].tile = crotto - 1
	var turn := race.move_current(1)
	game.show_turn(turn)
	game.finish_move()
	assert_str((game.get_node("%Said") as Label).text).contains("El tráfico se largó: ahora liviano.")


func test_the_final_sign_says_who_guessed_the_winner() -> void:
	var race := _race(["ruta2", "ruta11"])
	race.players[0].tile = race.players[0].board.size() - 2
	race.players[0].bet = 0
	race.players[1].bet = 0
	var game := _game(race)
	game.show_turn(race.move_current(3))
	game.finish_move()
	game.show_turn(race.move_current(1))
	game.finish_move()
	assert_bool((game.get_node("%WinPanel") as Control).visible).is_true()
	assert_bool((game.get_node("%Bets") as Control).visible).is_true()
	assert_str((game.get_node("%Bets") as Label).text).is_equal("P0 y P1 acertaron la apuesta.")


func test_the_bets_text_names_who_guessed() -> void:
	var race := _race(["ruta2", "ruta11", "ruta2"])
	assert_str(GameView.bets_text(race)).is_empty()
	race.winners = [1]
	race.players[0].bet = 0
	race.players[1].bet = 2
	race.players[2].bet = 1
	assert_str(GameView.bets_text(race)).is_equal("P2 acertó la apuesta.")
	race.players[2].bet = 0
	assert_str(GameView.bets_text(race)).is_equal("Nadie acertó la apuesta.")
	# In a tie, a bet on any of those who tied counts
	race.winners = [0, 1]
	assert_array(race.bet_winners()).is_equal([0, 2])
	assert_str(GameView.bets_text(race)).is_equal("P0 y P2 acertaron la apuesta.")
