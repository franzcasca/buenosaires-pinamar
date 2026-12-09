extends GdUnitTestSuite
## Playing the cards of the hand in a race


## A race on Ruta 2 where every deck holds only these cards; "pis" sends
## the other car to the closest stop
func _race(count: int, entries: Array[Dictionary] = [{"text": "Nada"}]) -> Match:
	var rules := CardRules.load_rules(CardRules.GENERIC)
	rules.hand["pis"] = HandCard.from_entry("pis", {"name": "Hay que parar a hacer pis", "target": "other", "effect": "to_stop"})
	var cards: Array[TileCard] = []
	for entry in entries:
		cards.append(TileCard.from_entry(entry))
	for deck_name in rules.decks:
		rules.decks[deck_name] = cards
	var players: Array[Player] = []
	for i in count:
		var player := Player.new()
		player.name = "P%d" % i
		player.take_route(BoardBuilder.load_board("ruta2"))
		players.append(player)
	return Match.create(players, CatchUp.new(), null, {}, rules)


## Gives a player the hand card with this id
func _give(race: Match, who: int, id: String) -> HandCard:
	var card := race.cards.hand[id].dealt(race.cards.hand[id].name)
	race.players[who].hand.append(card)
	return card


## First tile of this type on the board
func _first(race: Match, type: String) -> int:
	return race.players[0].board.tiles_of_type(type)[0].index


func test_a_shortcut_moves_the_car_and_keeps_the_turn() -> void:
	var race := _race(2)
	var shortcut := _give(race, 0, "atajo")
	var turn := race.play_card(shortcut)
	assert_object(turn).is_not_null()
	assert_object(turn.played).is_same(shortcut)
	assert_int(turn.player).is_equal(0)
	assert_int(turn.by).is_equal(0)
	assert_array(turn.path).is_equal([1, 2, 3])
	assert_object(turn.card).is_null()
	assert_array(race.players[0].hand).is_empty()
	# Still their turn: now they roll
	assert_int(race.current).is_equal(0)


func test_one_card_a_turn() -> void:
	var race := _race(2)
	var first := _give(race, 0, "atajo")
	var second := _give(race, 0, "atajo")
	race.play_card(first)
	assert_bool(race.can_play(second)).is_false()
	assert_object(race.play_card(second)).is_null()
	race.move_current(1)
	race.move_current(1)
	assert_bool(race.can_play(second)).is_true()


func test_a_card_not_in_the_hand_or_held_is_not_played() -> void:
	var race := _race(2)
	assert_bool(race.can_play(race.cards.hand["atajo"])).is_false()
	var flask := _give(race, 0, "termo")
	var money := _give(race, 0, "plata")
	assert_bool(race.can_play(flask)).is_false()
	assert_bool(race.can_play(money)).is_false()


func test_a_shortcut_does_not_skip_a_toll() -> void:
	var race := _race(2)
	var shortcut := _give(race, 0, "atajo")
	race.players[0].tile = _first(race, BoardTile.TOLL)
	assert_bool(race.can_play(shortcut)).is_false()
	# A card against another car still can
	var flat := _give(race, 0, "pinchadura")
	assert_bool(race.can_play(flat, 1)).is_true()


func test_a_flat_makes_the_other_lose_a_turn() -> void:
	var race := _race(2)
	var flat := _give(race, 0, "pinchadura")
	assert_bool(race.can_play(flat)).is_false()
	assert_bool(race.can_play(flat, 0)).is_false()
	var turn := race.play_card(flat, 1)
	assert_int(turn.player).is_equal(1)
	assert_int(turn.by).is_equal(0)
	assert_bool(turn.lost_turn).is_true()
	assert_int(race.players[1].lost_turns).is_equal(1)
	race.move_current(1)
	# P1 skips
	assert_int(race.current).is_equal(0)
	assert_array(race.skipped).is_equal([1])


func test_the_other_guard_saves_the_turn() -> void:
	var race := _race(2)
	var jam := _give(race, 0, "atasco")
	var flask := _give(race, 1, "termo")
	var turn := race.play_card(jam, 1)
	assert_bool(turn.lost_turn).is_false()
	assert_object(turn.guarded).is_same(flask)
	assert_int(race.players[1].lost_turns).is_equal(0)
	assert_array(race.players[1].hand).is_empty()


func test_nobody_who_arrived_is_a_target() -> void:
	var race := _race(3)
	race.winners.append(2)
	var flat := _give(race, 0, "pinchadura")
	assert_array(race.targets(flat)).is_equal([1])


func test_pee_sends_the_other_to_the_closest_stop() -> void:
	var race := _race(2, [{"text": "De nuevo", "effect": "roll_again"}, {"text": "Cola", "kind": "bad", "effect": "lose_turn", "cause": "espera"}])
	var pee := _give(race, 0, "pis")
	# Before the fork, the Hudson toll comes first
	assert_array(race.targets(pee)).is_empty()
	var fork := race.players[1].board.fork_tile().index
	var stop := -1
	for tile in race.players[1].board.tiles:
		if tile.index > fork and tile.type == BoardTile.STOP:
			stop = tile.index
			break
	race.players[1].tile = stop - 3
	assert_int(race.stop_ahead(1)).is_equal(stop)
	var turn := race.play_card(pee, 1)
	assert_int(race.players[1].tile).is_equal(stop)
	assert_int(turn.path[-1]).is_equal(stop)
	# It draws the stop's card, but never rolls again out of its turn
	assert_str(turn.card_text).is_equal("Cola")
	assert_bool(turn.lost_turn).is_true()
	assert_int(race.current).is_equal(0)


func test_pee_needs_a_stop_before_a_toll() -> void:
	var race := _race(2)
	var pee := _give(race, 0, "pis")
	race.players[1].tile = _first(race, BoardTile.TOLL) - 1
	assert_int(race.stop_ahead(1)).is_equal(-1)
	assert_array(race.targets(pee)).is_empty()
	assert_bool(race.can_play(pee, 1)).is_false()


func test_a_shortcut_to_the_house_wins() -> void:
	var race := _race(2)
	var shortcut := _give(race, 0, "atajo")
	race.players[0].tile = race.players[0].board.size() - 2
	var turn := race.play_card(shortcut)
	assert_bool(turn.won).is_true()
	assert_array(race.winners).is_equal([0])
	assert_int(race.current).is_equal(1)


func test_money_pays_the_toll_without_rolling() -> void:
	var race := _race(2)
	var toll := _first(race, BoardTile.TOLL)
	race.players[0].tile = toll
	race.players[0].board.tiles[toll].pay = 7
	var money := _give(race, 0, "plata")
	assert_object(race.toll_money()).is_same(money)
	assert_bool(race.can_pay_with(money)).is_true()
	var turn := race.take_turn(money)
	assert_object(turn.toll_card).is_same(money)
	assert_bool(turn.stuck_at_toll()).is_false()
	assert_int(race.players[0].tile).is_greater(toll)
	assert_array(race.players[0].hand).is_empty()


func test_money_only_pays_at_a_toll() -> void:
	var race := _race(2)
	var money := _give(race, 0, "plata")
	assert_object(race.toll_money()).is_null()
	assert_bool(race.can_pay_with(money)).is_false()
	race.take_turn(money)
	assert_array(race.players[0].hand).is_equal([money])


func test_a_toll_not_paid_says_why() -> void:
	var race := _race(2)
	var toll := _first(race, BoardTile.TOLL)
	race.players[0].tile = toll
	race.players[0].board.tiles[toll].pay = 7
	var turn := race.take_turn()
	assert_bool(turn.stuck_at_toll()).is_true()
	assert_array(race.cards.toll_fails).contains([turn.toll_fail])
	assert_int(race.players[0].tile).is_equal(toll)
