extends GdUnitTestSuite


func _race() -> Match:
	var players: Array[Player] = []
	for player_name in ["Ana", "Beto"]:
		var player := Player.new()
		player.name = player_name
		player.take_route(BoardBuilder.load_board("ruta2"))
		players.append(player)
	return Match.create(players, CatchUp.new(), null, {}, CardRules.new())


## A turn of player who kept in the race's history, from tile from to the
## tiles of path
func _turn(race: Match, who: int, from: int, path: Array[int]) -> MatchTurn:
	var turn := MatchTurn.new()
	turn.player = who
	turn.from_tile = from
	turn.path = path
	race.history.append(turn)
	return turn


func _first_of(board: Board, type: String) -> int:
	for tile in board.tiles:
		if tile.type == type:
			return tile.index
	return -1


func test_the_diary_starts_with_when_and_with_whom_they_left() -> void:
	var race := _race()
	var ana := race.players[0]
	ana.start_id = "martinez"
	for companion_name in ["Caro", "Dani"]:
		var companion := Character.new()
		companion.name = companion_name
		ana.companions.append(companion)
	var departure := Departure.new()
	departure.planned_day = 5
	departure.planned_hour = 10
	departure.day = 6
	departure.hour = 14
	departure.day_card = DepartureCard.new()
	departure.day_card.text = "Se rompió el lavarropas."
	departure.day_card.shift = 1
	departure.level = DepartureRules.HEAVY
	ana.departure = departure
	var starts: Array[StartPlace] = StartPlace.load_all()
	var first := TravelDiary.lines(race, 0, starts)[0]
	assert_str(first).starts_with("Salió de Martínez el ")
	assert_str(first).contains("a las 14 h con Caro y Dani.")
	assert_str(first).contains("Iba a salir el ")
	assert_str(first).contains("Se rompió el lavarropas.")
	assert_str(first).ends_with("Tráfico %s." % race.departures.level_name(DepartureRules.HEAVY))


func test_alone_and_without_a_departure() -> void:
	var race := _race()
	assert_str(TravelDiary.lines(race, 1)[0]).is_equal("Salió, sin acompañantes.")


func test_plain_rolls_are_left_out() -> void:
	var race := _race()
	_turn(race, 0, 0, [1, 2, 3])
	_turn(race, 1, 0, [1, 2])
	race.players[0].tile = 3
	var lines := TravelDiary.lines(race, 0)
	# The departure and where it stayed
	assert_int(lines.size()).is_equal(2)
	assert_str(lines[1]).ends_with("se quedó a %d casilleros de la casa." % race.players[0].tiles_left())


func test_a_card_says_where_and_what_it_did() -> void:
	var race := _race()
	var turn := _turn(race, 0, 0, [1, 2])
	turn.card = TileCard.new()
	turn.card.effect = TileCard.LOSE_TURN
	turn.card_text = "Se olvidaron el mate."
	turn.lost_turn = true
	var tile := race.players[0].board.tiles[2]
	var line := TravelDiary.lines(race, 0)[1]
	assert_str(line).starts_with("km %d" % roundi(tile.km))
	assert_str(line).ends_with(": Se olvidaron el mate.")


func test_a_mandatory_stop_and_a_toll_not_paid() -> void:
	var race := _race()
	var board := race.players[0].board
	var stop := _first_of(board, BoardTile.MANDATORY_STOP)
	_turn(race, 0, stop - 2, [stop - 1, stop])
	var toll := _first_of(board, BoardTile.TOLL)
	var stuck := _turn(race, 0, toll, [])
	stuck.toll_pay = 3
	stuck.toll_roll = 2
	stuck.toll_fail = "No encontraban la billetera."
	var lines := TravelDiary.lines(race, 0)
	assert_str(lines[1]).is_equal("%s: Parada obligatoria." % TravelDiary.place_text(board, stop))
	assert_str(lines[2]).is_equal("%s: sacó 2 y pedía 3. No encontraban la billetera. No pasó." % TravelDiary.place_text(board, toll))


func test_the_route_picked_and_the_arrival() -> void:
	var race := _race()
	race.boards = BoardBuilder.load_boards()
	var board := race.players[0].board
	var fork := board.fork_tile().index
	var picked := _turn(race, 0, fork, [])
	picked.route_picked = "ruta11"
	var last := board.size() - 1
	var won := _turn(race, 0, last - 2, [last - 1, last])
	won.won = true
	won.at_round = 12
	race.players[0].tile = last
	var lines := TravelDiary.lines(race, 0)
	assert_str(lines[1]).ends_with("siguió por la %s." % race.boards["ruta11"].route.name)
	assert_str(lines[2]).ends_with("¡llegó a la casa, en la ronda 12!")
	assert_int(lines.size()).is_equal(3)


func test_cards_played_show_for_both_cars() -> void:
	var race := _race()
	var flat := HandCard.new()
	flat.name = "Pinchadura"
	flat.effect = HandCard.LOSE_TURN
	flat.target = HandCard.OTHER
	var turn := _turn(race, 1, 4, [])
	turn.by = 0
	turn.played = flat
	turn.lost_turn = true
	assert_str(TravelDiary.lines(race, 0)[1]).is_equal("Le jugó Pinchadura a Beto.")
	assert_str(TravelDiary.lines(race, 1)[1]).ends_with("Ana le jugó Pinchadura. Perdió un turno.")


func test_a_card_tells_what_its_text_does_not() -> void:
	var race := _race()
	var turn := _turn(race, 0, 0, [1])
	turn.card = TileCard.new()
	turn.card.effect = TileCard.CARD
	turn.card_text = "Les regalan una carta."
	turn.gained = HandCard.new()
	turn.gained.name = "Atajo"
	assert_str(TravelDiary.lines(race, 0)[1]).ends_with("Les regalan una carta. Gana la carta Atajo.")


func test_a_card_with_a_prompt_tells_it_first() -> void:
	var race := _race()
	var turn := _turn(race, 0, 0, [1])
	turn.card = TileCard.new()
	turn.card_prompt = "Se viene una nube negra."
	turn.card_text = "Llovizna. Nada más."
	assert_str(TravelDiary.lines(race, 0)[1]).ends_with(": Se viene una nube negra. Llovizna. Nada más.")


func test_a_toll_paid_and_a_card_are_two_lines() -> void:
	var race := _race()
	var board := race.players[0].board
	var toll := _first_of(board, BoardTile.TOLL)
	var turn := _turn(race, 0, toll, [toll + 1])
	turn.toll_pay = 3
	turn.toll_roll = 5
	turn.card = TileCard.new()
	turn.card_text = "Un perro los saluda."
	var lines := TravelDiary.lines(race, 0)
	assert_str(lines[1]).is_equal("%s: pasó con un 5." % TravelDiary.place_text(board, toll))
	assert_str(lines[2]).is_equal("%s: Un perro los saluda." % TravelDiary.place_text(board, toll + 1))


func test_the_traffic_changes_where_it_was_rolled_again() -> void:
	var race := _race()
	var board := race.players[0].board
	var crotto := board.find_tile("esquina_de_crotto").index
	var heavier := _turn(race, 0, crotto - 1, [crotto, crotto + 1])
	heavier.traffic_from = DepartureRules.NORMAL
	heavier.traffic_to = DepartureRules.HEAVY
	var same := _turn(race, 0, crotto + 1, [crotto + 2])
	same.traffic_from = DepartureRules.HEAVY
	same.traffic_to = DepartureRules.HEAVY
	race.players[0].tile = crotto + 2
	var lines := TravelDiary.lines(race, 0)
	assert_array(lines).contains(["%s: Se cargó el tráfico: ahora cargado." % TravelDiary.place_text(board, crotto)])
	# Staying the same is not worth telling
	assert_int(lines.size()).is_equal(3)


func test_the_diary_ends_with_the_bet() -> void:
	var race := _race()
	assert_str(TravelDiary.bet_text(race, 0)).is_empty()
	race.players[0].bet = 1
	race.players[1].bet = 1
	assert_str(TravelDiary.bet_text(race, 0)).is_equal("Apostó que llegaba primero Beto.")
	race.winners = [1]
	var lines := TravelDiary.lines(race, 0)
	assert_str(lines[lines.size() - 1]).is_equal("Apostó que llegaba primero Beto: acertó.")
	assert_str(TravelDiary.bet_text(race, 1)).is_equal("Apostó que llegaba primero su auto: acertó.")
	race.winners = [0]
	assert_str(TravelDiary.bet_text(race, 1)).is_equal("Apostó que llegaba primero su auto: no acertó.")
