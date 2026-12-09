extends GdUnitTestSuite
## What the cards drawn on landing do in a race


## A race on Ruta 2 whose only card, in every deck it is given, is this one
func _race(count: int, entry: Dictionary, deck_names: Array[String] = [CardRules.LUCK]) -> Match:
	var rules := CardRules.load_rules(CardRules.GENERIC)
	for deck_name in rules.decks:
		rules.decks[deck_name] = []
	var card := TileCard.from_entry(entry)
	for deck_name in deck_names:
		rules.decks[deck_name] = [card]
	var players: Array[Player] = []
	for i in count:
		var player := Player.new()
		player.name = "P%d" % i
		player.take_route(BoardBuilder.load_board("ruta2"))
		players.append(player)
	return Match.create(players, CatchUp.new(), null, {}, rules)


## Puts the current car one tile before a tile of this type past the fork,
## and returns that tile
func _before(race: Match, type: String) -> int:
	var player := race.current_player()
	var fork := player.board.fork_tile().index
	var tiles := player.board.tiles
	for tile in tiles:
		if tile.index > fork + 1 and tile.type == type:
			player.tile = tile.index - 1
			return tile.index
	return -1


func test_a_luck_card_moves_the_car_on() -> void:
	var race := _race(1, {"text": "Atajo", "kind": "good", "effect": "move", "value": 2})
	var luck := _before(race, BoardTile.LUCK)
	var turn := race.move_current(1)
	assert_array(turn.path).is_equal([luck])
	assert_str(turn.card_text).is_equal("Atajo")
	assert_array(turn.card_path).is_equal([luck + 1, luck + 2])
	assert_int(turn.last_tile()).is_equal(luck + 2)
	assert_int(race.players[0].tile).is_equal(luck + 2)


func test_a_prompt_is_read_and_said_with_the_same_companion() -> void:
	var card := TileCard.from_row({"consigna": " {acompañante} ve una nube. ", "texto": "{acompañante} se moja.", "tipo": "mala"})
	assert_str(card.prompt).is_equal("{acompañante} ve una nube.")
	var race := _race(1, {"text": card.text, "prompt": card.prompt, "kind": "bad"})
	_before(race, BoardTile.LUCK)
	var turn := race.move_current(1)
	assert_str(turn.card_prompt).is_equal("P0 ve una nube.")
	assert_str(turn.card_text).is_equal("P0 se moja.")


func test_going_back_stops_after_the_fork() -> void:
	var race := _race(1, {"text": "Atrás", "kind": "bad", "effect": "move", "value": -5}, [CardRules.MISFORTUNE])
	var fork := race.players[0].board.fork_tile().index
	race.players[0].board.tiles[fork + 2].type = BoardTile.MISFORTUNE
	race.players[0].tile = fork + 1
	var turn := race.move_current(1)
	assert_array(turn.card_path).is_equal([fork + 1])


func test_a_lost_turn_is_skipped_next_round() -> void:
	var race := _race(2, {"text": "Cola", "kind": "bad", "effect": "lose_turn", "cause": "espera"}, [CardRules.MISFORTUNE])
	_before(race, BoardTile.MISFORTUNE)
	var turn := race.move_current(1)
	assert_bool(turn.lost_turn).is_true()
	assert_int(race.current).is_equal(1)
	race.move_current(1)
	# P0 skips: P1 plays again
	assert_int(race.current).is_equal(1)
	assert_array(race.skipped).is_equal([0])
	race.move_current(1)
	assert_int(race.current).is_equal(0)
	assert_array(race.skipped).is_empty()


func test_a_guard_card_saves_the_turn() -> void:
	var race := _race(2, {"text": "Cola", "kind": "bad", "effect": "lose_turn", "cause": "espera"}, [CardRules.MISFORTUNE])
	var flask := race.cards.hand["termo"].dealt("Termo lleno")
	var spare := race.cards.hand["auxilio"].dealt("Rueda de auxilio")
	race.players[0].hand.append_array([spare, flask])
	_before(race, BoardTile.MISFORTUNE)
	var turn := race.move_current(1)
	assert_bool(turn.lost_turn).is_false()
	assert_object(turn.guarded).is_same(flask)
	assert_array(race.players[0].hand).is_equal([spare])
	assert_int(race.players[0].lost_turns).is_equal(0)


func test_roll_again_keeps_the_turn() -> void:
	var race := _race(2, {"text": "De nuevo", "kind": "good", "effect": "roll_again"})
	_before(race, BoardTile.LUCK)
	var turn := race.move_current(1)
	assert_bool(turn.roll_again).is_true()
	assert_int(race.current).is_equal(0)


func test_a_card_gives_money_with_a_companion_name() -> void:
	var race := _race(1, {"text": "Plata", "kind": "good", "effect": "card", "card": "plata"})
	var tomi := Character.new()
	tomi.name = "Tomi"
	race.players[0].companions.append(tomi)
	var luck := _before(race, BoardTile.LUCK)
	var turn := race.move_current(1)
	assert_str(turn.gained.name).is_equal("Plata de Tomi")
	assert_array(race.players[0].hand).is_equal([turn.gained])
	# With a full hand the player drops one
	for i in 2:
		race.players[0].hand.append(race.cards.hand["atajo"])
	race.players[0].tile = luck - 1
	turn = race.move_current(1)
	assert_bool(turn.hand_full).is_true()
	assert_bool(race.must_drop(0)).is_true()
	assert_int(race.players[0].hand.size()).is_equal(Player.HAND_SIZE + 1)
	assert_bool(race.drop_card(0, turn.gained)).is_true()
	assert_bool(race.must_drop(0)).is_false()
	assert_bool(race.drop_card(0, turn.gained)).is_false()


func test_the_jam_card_only_for_who_left_in_a_jam_near_town() -> void:
	var race := _race(2, {"text": "Atascado", "kind": "bad", "effect": "lose_turn", "cause": "espera"}, [CardRules.JAMMED])
	var jam := Departure.new()
	jam.level = DepartureRules.JAMMED
	race.players[0].departure = jam
	var trunk := race.players[0].board.tiles_of_type(BoardTile.MISFORTUNE)[0].index
	race.players[0].tile = trunk - 1
	assert_object(race.move_current(1).card).is_not_null()
	race.players[1].tile = trunk - 1
	assert_object(race.move_current(1).card).is_null()
	# Far from town the jam is over
	race.current = 0
	race.players[0].tile = race.players[0].board.tiles_of_type(BoardTile.MISFORTUNE)[-1].index - 1
	assert_object(race.move_current(1).card).is_null()


func test_a_gas_station_may_draw_the_bathroom_too() -> void:
	var race := _race(2, {"text": "Cola", "kind": "bad", "effect": "lose_turn", "cause": "espera"}, ["nafta", "baño"])
	race.extra_decks = {"nafta": "baño"}
	race.extra_chances = {"nafta": 1.0}
	var gas := _first_gas(race)
	race.players[0].tile = gas - 1
	var turn := race.move_current(1)
	assert_object(turn.extra).is_not_null()
	assert_str(turn.extra.deck).is_equal("baño")
	assert_bool(turn.lost_turn).is_true()
	assert_bool(turn.extra.lost_turn).is_true()
	assert_int(race.players[0].lost_turns).is_equal(2)
	# Without the chance there is no second card
	race.extra_chances = {"nafta": 0.0}
	race.current = 0
	race.players[0].tile = gas - 1
	assert_object(race.move_current(1).extra).is_null()


func test_the_second_card_never_moves_the_car() -> void:
	var race := _race(1, {"text": "Atajo", "kind": "good", "effect": "move", "value": 2}, ["nafta", "baño"])
	race.extra_decks = {"nafta": "baño"}
	race.extra_chances = {"nafta": 1.0}
	var gas := _first_gas(race)
	race.players[0].tile = gas - 1
	var turn := race.move_current(1)
	assert_object(turn.card).is_not_null()
	assert_object(turn.extra).is_null()


func test_the_rules_say_gas_stations_may_draw_the_bathroom() -> void:
	var race := _race(1, {"text": "Nada"})
	assert_str(race.extra_decks.get("nafta", "")).is_equal("baño")
	assert_float(race.extra_chances["nafta"]).is_between(0.01, 1.0)


## The first gas station past the fork
func _first_gas(race: Match) -> int:
	var fork := race.players[0].board.fork_tile().index
	for tile in race.players[0].board.tiles:
		if tile.index > fork + 1 and tile.wheel == "nafta":
			return tile.index
	return -1


func test_a_traffic_card_moves_the_level_and_the_sign_says_so() -> void:
	var race := _race(1, {"text": "Tramo despejado", "kind": "good", "effect": "traffic", "value": -1})
	var departure := Departure.new()
	departure.level = DepartureRules.HEAVY
	race.players[0].departure = departure
	_before(race, BoardTile.LUCK)
	var turn := race.move_current(1)
	assert_str(race.players[0].traffic()).is_equal(DepartureRules.NORMAL)
	assert_str(TravelDiary.traffic_news(race, turn)).is_equal("El tráfico se largó: ahora normal.")
	# It never goes past light
	race.players[0].level = DepartureRules.LIGHT
	race.current = 0
	_before(race, BoardTile.LUCK)
	race.move_current(1)
	assert_str(race.players[0].traffic()).is_equal(DepartureRules.LIGHT)


func test_a_traffic_card_needs_a_value() -> void:
	var problem: Array[String] = []
	var row := {"lista": "suerte", "texto": "Despejado", "tipo": "buena", "efecto": "Tráfico", "valor": ""}
	assert_object(TileCard.from_row(row, problem)).is_null()
	assert_str(problem[0]).contains("value")
	row["valor"] = "-1"
	var card := TileCard.from_row(row)
	assert_str(card.effect).is_equal(TileCard.TRAFFIC)
	assert_int(card.value).is_equal(-1)
