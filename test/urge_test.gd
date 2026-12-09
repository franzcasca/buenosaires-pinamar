extends GdUnitTestSuite
## The urge to pee: it takes from the die, more as turns go by, until a pit
## stop or a bathroom


## A race on Ruta 2 where every deck holds only these cards, with the urge
## card and the card that gives it to another car
func _race(count: int, entries: Array[Dictionary] = [{"text": "Nada"}]) -> Match:
	var rules := CardRules.load_rules(CardRules.GENERIC)
	var cards: Array[TileCard] = []
	for entry in entries:
		cards.append(TileCard.from_entry(entry))
	for deck_name in rules.decks:
		rules.decks[deck_name] = cards
	rules.decks["baño"] = cards
	rules.hand["ganas"] = HandCard.from_entry("ganas", {"name": "Ganas de {acompañante}", "effect": "urge"})
	rules.hand["pis"] = HandCard.from_entry("pis", {"name": "Pis", "target": "other", "effect": "give_urge"})
	var players: Array[Player] = []
	for i in count:
		var player := Player.new()
		player.name = "P%d" % i
		player.take_route(BoardBuilder.load_board("ruta2"))
		players.append(player)
	var race := Match.create(players, CatchUp.new(), null, {}, rules)
	race.extra_chances = {}
	return race


## Puts the current car one tile before the first tile of this type past
## the fork, and returns that tile
func _before(race: Match, type: String) -> int:
	var player := race.current_player()
	var fork := player.board.fork_tile().index
	for tile in player.board.tiles:
		if tile.index > fork + 1 and tile.type == type:
			player.tile = tile.index - 1
			return tile.index
	return -1


func test_a_card_gives_the_urge_named_after_a_companion() -> void:
	var race := _race(2, [{"text": "{acompañante} tiene ganas", "kind": "bad", "effect": "urge"}])
	var tomi := Character.new()
	tomi.name = "Tomi"
	race.players[0].companions.append(tomi)
	_before(race, BoardTile.MISFORTUNE)
	var turn := race.move_current(1)
	assert_str(turn.card_text).is_equal("Tomi tiene ganas")
	assert_object(turn.urged).is_same(race.players[0].urge)
	assert_str(race.players[0].urge.name).is_equal("Ganas de Tomi")
	assert_array(race.players[0].hand).is_empty()


func test_the_urge_takes_more_every_three_turns() -> void:
	var race := _race(2)
	race.players[0].urge = race.cards.hand["ganas"]
	var expected: Array[int] = [-1, -1, -1, -1, -2, -2, -2, -3, -3, -3, -3]
	for turns in expected.size():
		race.players[0].urge_turns = turns
		assert_int(race.urge_change_of(0)).override_failure_message("turn %d" % turns).is_equal(expected[turns])
	assert_int(race.urge_change_of(1)).is_equal(0)


func test_turns_count_while_the_urge_lasts() -> void:
	var race := _race(2)
	race.players[0].urge = race.cards.hand["ganas"]
	race.move_current(1)
	race.move_current(1)
	assert_int(race.players[0].urge_turns).is_equal(1)
	# A lost turn counts too
	race.players[0].lost_turns = 1
	race.move_current(1)
	race.move_current(1)
	assert_int(race.players[0].urge_turns).is_equal(2)
	assert_int(race.current).is_equal(1)


func test_the_urge_takes_from_the_die_to_move() -> void:
	var race := _race(1)
	race.players[0].urge = race.cards.hand["ganas"]
	race.players[0].urge_turns = 7
	var turn := race.take_turn()
	assert_int(turn.urge).is_equal(-3)
	assert_int(turn.path.size()).is_equal(maxi(turn.roll - 3, 1))


func test_a_pit_stop_spends_the_turn_and_ends_the_urge() -> void:
	var race := _race(2)
	race.players[0].urge = race.cards.hand["ganas"].dealt("Ganas de Tomi")
	var tile := race.players[0].tile
	assert_bool(race.can_play(race.players[0].urge)).is_true()
	var turn := race.play_card(race.players[0].urge)
	assert_bool(turn.pit_stop).is_true()
	assert_str(turn.played.name).is_equal("Ganas de Tomi")
	assert_object(race.players[0].urge).is_null()
	assert_int(race.players[0].tile).is_equal(tile)
	assert_int(race.current).is_equal(1)


func test_a_bathroom_takes_the_urge_away() -> void:
	var race := _race(1)
	race.players[0].urge = race.cards.hand["ganas"]
	race.players[0].urge_turns = 5
	var gas := -1
	var fork := race.players[0].board.fork_tile().index
	for tile in race.players[0].board.tiles:
		if tile.index > fork + 1 and tile.wheel == "nafta":
			gas = tile.index
			break
	race.players[0].tile = gas - 1
	race.extra_decks = {"nafta": "baño"}
	race.extra_chances = {"nafta": 1.0}
	var turn := race.move_current(1)
	assert_bool(turn.relieved).is_false()
	assert_bool(turn.extra.relieved).is_true()
	assert_object(race.players[0].urge).is_null()
	assert_int(race.urge_change_of(0)).is_equal(0)


func test_no_second_urge() -> void:
	var race := _race(2, [{"text": "Ganas", "kind": "bad", "effect": "urge"}, {"text": "Nada"}])
	var urge := race.cards.hand["ganas"]
	race.players[0].urge = urge
	for i in 20:
		race.current = 0
		_before(race, BoardTile.MISFORTUNE)
		assert_str(race.move_current(1).card_text).is_equal("Nada")
	assert_object(race.players[0].urge).is_same(urge)


func test_the_pee_card_gives_another_car_the_urge() -> void:
	var race := _race(3)
	var pee := race.cards.hand["pis"].dealt("Pis")
	race.players[0].hand.append(pee)
	race.players[2].urge = race.cards.hand["ganas"]
	assert_array(race.targets(pee)).is_equal([1])
	var turn := race.play_card(pee, 1)
	assert_object(turn.urged).is_not_null()
	assert_object(race.players[1].urge).is_same(turn.urged)
	assert_str(turn.urged.name).is_equal("Ganas de P1")
	# The player who played it still rolls
	assert_int(race.current).is_equal(0)


func test_after_a_bathroom_no_urge_for_a_while() -> void:
	var race := _race(2, [{"text": "Ganas", "kind": "bad", "effect": "urge"}, {"text": "Nada"}])
	race.relief_turns = 8
	race.players[0].relief_turns = 8
	assert_bool(race.can_get_urge(0)).is_false()
	var pee := race.cards.hand["pis"].dealt("Pis")
	race.players[1].hand.append(pee)
	race.current = 1
	assert_array(race.targets(pee)).is_empty()
	race.current = 0
	for i in 20:
		race.current = 0
		_before(race, BoardTile.MISFORTUNE)
		race.players[0].relief_turns = 8
		assert_str(race.move_current(1).card_text).is_equal("Nada")
	# Each of their turns counts down
	race.current = 0
	race.players[0].relief_turns = 2
	race.move_current(1)
	race.move_current(1)
	assert_int(race.players[0].relief_turns).is_equal(1)
	race.move_current(1)
	race.move_current(1)
	assert_bool(race.can_get_urge(0)).is_true()


func test_a_bathroom_card_starts_the_relief() -> void:
	var race := _race(2)
	race.relief_turns = 8
	race.extra_decks = {"nafta": "baño"}
	race.extra_chances = {"nafta": 1.0}
	var fork := race.players[0].board.fork_tile().index
	for tile in race.players[0].board.tiles:
		if tile.index > fork + 1 and tile.wheel == "nafta":
			race.players[0].tile = tile.index - 1
			break
	race.move_current(1)
	assert_int(race.players[0].relief_turns).is_equal(8)
