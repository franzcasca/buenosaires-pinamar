extends GdUnitTestSuite

const FIXTURE: Array[String] = ["res://test/fixtures/tarjetas"]
const PRIVATE := "res://test/fixtures/tarjetas_privadas"
const DRAWS := 6000


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## How many of the draws from the fixture's luck deck came out good
func _good_draws(p_tilt: float) -> int:
	var rules := CardRules.load_rules(FIXTURE)
	var rng := _rng(7)
	var decks: Array[String] = [CardRules.LUCK]
	var good := 0
	for _i in DRAWS:
		if rules.draw(decks, rng, CatchUp.new(), p_tilt).kind == TileCard.GOOD:
			good += 1
	return good


func test_the_cards_of_content_load() -> void:
	var rules := CardRules.load_rules(CardRules.GENERIC)
	for deck_name: String in [CardRules.LUCK, CardRules.MISFORTUNE, CardRules.JAMMED]:
		assert_bool(rules.has_deck(deck_name)).is_true()
	for wheel in BoardTile.WHEELS:
		assert_bool(rules.has_deck(wheel)).override_failure_message("No deck '%s'" % wheel).is_true()
	assert_array(rules.hand.keys()).contains(["atajo", "termo", "auxilio", "plata", "pinchadura", "pis", "atasco"])
	assert_bool(rules.toll_fails.is_empty()).is_false()
	assert_bool(rules.gravel_signs.is_empty()).is_false()


func test_wrong_cards_are_skipped() -> void:
	var rules := CardRules.load_rules(FIXTURE)
	var texts: Array[String] = []
	for tile_card: TileCard in rules.decks[CardRules.LUCK]:
		texts.append(tile_card.text)
	assert_array(texts).is_equal(["Bueno", "Malo", "Plata"])
	assert_array(rules.decks.keys()).is_equal([CardRules.LUCK, CardRules.MISFORTUNE])
	assert_array(rules.hand.keys()).is_equal(["plata"])
	assert_str(rules.hand["plata"].name).is_equal("Plata de {acompañante}")
	assert_array(rules.toll_fails).is_equal(["Uno"])
	# Blank rows are left out
	assert_array(rules.gravel_signs).is_equal(["Pronto"])
	assert_str(rules.gravel_sign(_rng(1))).is_equal("Pronto")
	assert_str(CardRules.new().gravel_sign(_rng(1))).is_empty()


func test_skipped_rows_are_problems() -> void:
	var rules := CardRules.load_rules(FIXTURE)
	# 6 tile cards and 4 hand cards of the fixture are wrong
	assert_int(rules.skipped.size()).is_equal(10)
	assert_array(rules.problems()).is_equal(rules.skipped)
	assert_bool(rules.skipped.any(func(text: String) -> bool: return text.contains("tarjetas.csv, line 5"))).is_true()


func test_a_broken_two_form_word_is_a_problem() -> void:
	var rules := CardRules.new()
	rules.decks[CardRules.LUCK] = [
		TileCard.from_entry({"text": "{acompañante} vuelve {nuevo|nueva}"}),
		TileCard.from_entry({"text": "Vuelve {nuevo|nueva", "prompt": "{jugador} sale"}),
	]
	assert_array(rules.problems()).is_equal(["Text with a broken {a|b}: Vuelve {nuevo|nueva"])


func test_the_cards_of_content_have_no_problems() -> void:
	# The family's ones are checked by the smoke test
	assert_array(CardRules.load_rules(CardRules.GENERIC).problems()).is_empty()


func test_spanish_words_become_effects() -> void:
	var rules := CardRules.load_rules(FIXTURE)
	var first: TileCard = rules.decks[CardRules.LUCK][0]
	assert_str(first.kind).is_equal(TileCard.GOOD)
	assert_str(first.effect).is_equal(TileCard.MOVE)
	assert_int(first.value).is_equal(2)
	var second: TileCard = rules.decks[CardRules.LUCK][1]
	assert_str(second.effect).is_equal(TileCard.LOSE_TURN)
	assert_str(second.cause).is_equal("espera")
	var back: TileCard = rules.decks[CardRules.MISFORTUNE][0]
	assert_str(back.kind).is_equal(TileCard.BAD)
	assert_int(back.value).is_equal(-3)
	assert_float(back.weight).is_equal(0.5)
	var money := rules.hand["plata"]
	assert_str(money.target).is_equal(HandCard.HELD)
	assert_str(money.effect).is_equal(HandCard.PAY_TOLL)


func test_a_private_file_replaces_the_generic_one() -> void:
	var dirs: Array[String] = [FIXTURE[0], PRIVATE]
	var rules := CardRules.load_rules(dirs)
	assert_array(rules.toll_fails).is_equal(["Privado"])
	assert_array(rules.hand.keys()).is_equal(["plata"])
	assert_int(rules.decks[CardRules.LUCK].size()).is_equal(3)


func test_the_download_wins_over_what_the_game_carries() -> void:
	assert_str(CardRules.DIRS.back()).is_equal(CardRules.DOWNLOADED)
	assert_array(CardRules.DIRS.slice(0, -1)).is_equal(CardRules.BUILT)


func test_cards_from_tables_check_the_hand_card_they_give() -> void:
	var hand := CsvTable.parse("id,nombre,para,efecto\nplata,Plata,sola,pagar peaje\n")
	var tiles := CsvTable.parse("lista,texto,tipo,efecto,carta\nsuerte,Te dan plata,buena,carta,plata\nsuerte,Te dan otra,buena,carta,nada\n")
	var rules := CardRules.from_tables(hand, tiles)
	assert_int(rules.decks[CardRules.LUCK].size()).is_equal(1)
	assert_int(rules.skipped.size()).is_equal(1)
	assert_bool(rules.toll_fails.is_empty()).is_true()


func test_a_row_with_a_broken_two_form_word_is_skipped() -> void:
	var hand := CsvTable.parse("id,nombre,texto,para\nplata,Plata,{Lo|La} salva,sola\nmapa,Mapa,{Lo|La salva,sola\n")
	var tiles := CsvTable.parse("lista,texto,consigna\nsuerte,Bien,\nsuerte,Bien,{jugador} {sale|sala\n")
	var rules := CardRules.from_tables(hand, tiles)
	assert_array(rules.hand.keys()).is_equal(["plata"])
	assert_int(rules.decks[CardRules.LUCK].size()).is_equal(1)
	assert_int(rules.skipped.size()).is_equal(2)
	assert_bool(rules.skipped[0].contains("broken {a|b}")).is_true()


func test_missing_files_give_no_cards() -> void:
	var dirs: Array[String] = ["res://test/fixtures/no_such_folder"]
	var rules := CardRules.load_rules(dirs)
	assert_bool(rules.decks.is_empty()).is_true()
	assert_bool(rules.hand.is_empty()).is_true()
	assert_str(rules.toll_fail(_rng(1))).is_equal("No le alcanza.")


func test_draw_from_an_empty_deck_is_null() -> void:
	var decks: Array[String] = ["nothing"]
	assert_object(CardRules.load_rules(FIXTURE).draw(decks, _rng(1), CatchUp.new(), 0.0)).is_null()


func test_good_cards_weigh_more_behind_and_less_ahead() -> void:
	var even := _good_draws(0.0)
	assert_int(even).is_between(int(DRAWS * 0.6), int(DRAWS * 0.73))
	assert_int(_good_draws(1.0)).is_greater(even + int(DRAWS * 0.05))
	assert_int(_good_draws(-1.0)).is_less(even - int(DRAWS * 0.05))


func test_no_catch_up_keeps_the_weights() -> void:
	var catch_up := CatchUp.new()
	catch_up.strength = 0.0
	assert_float(catch_up.kind_weight(TileCard.GOOD, 1.0)).is_equal(1.0)
	assert_float(catch_up.kind_weight(TileCard.BAD, -1.0)).is_equal(1.0)


func test_deal_picks_a_hand_card() -> void:
	var rules := CardRules.load_rules(CardRules.GENERIC)
	assert_str(rules.deal(_rng(1), CatchUp.new(), 0.0, "plata").id).is_equal("plata")
	assert_object(rules.deal(_rng(1), CatchUp.new(), 0.0, "nope")).is_null()
	assert_bool(rules.hand.has(rules.deal(_rng(3), CatchUp.new(), 0.5).id)).is_true()


func test_a_drawn_card_rests_before_coming_out_again() -> void:
	var rules := CardRules.load_rules(FIXTURE)
	# The luck deck has 3 cards: a rest of 5 is cut to 2
	rules.rest = 5
	var decks: Array[String] = [CardRules.LUCK]
	var rng := _rng(4)
	var drawn: Array[TileCard] = []
	for _i in 30:
		drawn.append(rules.draw(decks, rng, CatchUp.new(), 0.0))
	for index in range(2, drawn.size()):
		var window := [drawn[index - 2], drawn[index - 1], drawn[index]]
		assert_int(window.count(drawn[index])).override_failure_message("Repeated at %d" % index).is_equal(1)


func test_a_resting_card_comes_out_when_only_it_is_left() -> void:
	var rules := CardRules.load_rules(FIXTURE)
	rules.rest = 2
	var decks: Array[String] = [CardRules.LUCK]
	var first := rules.draw(decks, _rng(1), CatchUp.new(), 0.0)
	var skip: Array[String] = []
	for tile_card: TileCard in rules.decks[CardRules.LUCK]:
		if tile_card != first:
			skip.append(tile_card.effect)
	assert_object(rules.draw(decks, _rng(2), CatchUp.new(), 0.0, skip)).is_same(first)


func test_a_dealt_hand_card_rests_too() -> void:
	var rules := CardRules.load_rules(CardRules.GENERIC)
	rules.rest = 4
	var rng := _rng(5)
	var dealt: Array[HandCard] = [rules.deal(rng, CatchUp.new(), 0.0, "auxilio")]
	for _i in 40:
		dealt.append(rules.deal(rng, CatchUp.new(), 0.0))
	for index in range(1, dealt.size()):
		var last := dealt.slice(maxi(index - 4, 0), index)
		assert_bool(dealt[index] in last).override_failure_message("Repeated at %d" % index).is_false()


func test_the_rest_comes_from_the_rules() -> void:
	assert_int(Match.load_card_rest()).is_equal(4)


func test_texts_name_the_player_and_a_companion() -> void:
	var player := Player.new()
	player.name = "Ana"
	var text := "{jugador} y {acompañante}: {acompañante}"
	assert_str(CardRules.say(text, player, _rng(1))).is_equal("Ana y Ana: Ana")
	var tomi := Character.new()
	tomi.name = "Tomi"
	player.companions.append(tomi)
	assert_str(CardRules.say(text, player, _rng(1))).is_equal("Ana y Tomi: Tomi")


func test_words_agree_with_the_companion() -> void:
	var player := Player.new()
	player.name = "Ana"
	player.feminine = true
	var text := "{acompañante} vuelve como {nuevo|nueva}."
	# Alone, with the player
	assert_str(CardRules.say(text, player, _rng(1))).is_equal("Ana vuelve como nueva.")
	var tomi := Character.new()
	tomi.name = "Tomi"
	player.companions.append(tomi)
	assert_str(CardRules.say(text, player, _rng(1))).is_equal("Tomi vuelve como nuevo.")
	var vale := Character.new()
	vale.name = "Vale"
	vale.feminine = true
	assert_str(CardRules.say(text, player, _rng(1), vale)).is_equal("Vale vuelve como nueva.")
	# A text without the companion agrees with the one given, like the
	# outcome after a prompt that named them
	assert_str(CardRules.say("Sale {cansado|cansada}.", player, _rng(1), vale)).is_equal("Sale cansada.")


func test_agree_picks_one_form_of_each_word() -> void:
	assert_str(CardRules.agree("{El|La} {primero|primera}, {lo|la} salvan.", true)).is_equal("La primera, la salvan.")
	assert_str(CardRules.agree("{El|La} {primero|primera}, {lo|la} salvan.", false)).is_equal("El primero, lo salvan.")
	# The names and a word with one form stay
	assert_str(CardRules.agree("{acompañante} y {jugador} {sola}", true)).is_equal("{acompañante} y {jugador} {sola}")
	assert_str(CardRules.agree("{|s}", true)).is_equal("s")


func test_every_text_of_the_content_reads_whole_for_anyone() -> void:
	var rules := CardRules.load_rules(CardRules.GENERIC)
	var texts: Array[String] = []
	for deck_name in rules.decks:
		for card: TileCard in rules.decks[deck_name]:
			texts.append_array([card.text, card.prompt])
	for hand_card: HandCard in rules.hand.values():
		texts.append_array([hand_card.name, hand_card.text])
	var player := Player.new()
	player.name = "Ana"
	for feminine in [false, true]:
		player.feminine = feminine
		for text in texts:
			var said := CardRules.say(text, player, _rng(1))
			assert_bool(said.contains("{") or said.contains("}") or said.contains("|")).override_failure_message(said).is_false()
	# The one that showed it when playing
	var bath: Array[String] = texts.filter(func(text: String) -> bool: return text.contains("se lava la cara"))
	assert_str(CardRules.say(bath[0], player, _rng(1))).is_equal("Ana se lava la cara y vuelve como nueva. Nada más.")


func test_a_dealt_card_keeps_its_name() -> void:
	var money := CardRules.load_rules(CardRules.GENERIC).hand["plata"]
	var dealt := money.dealt("Plata de Tomi")
	assert_str(dealt.name).is_equal("Plata de Tomi")
	assert_str(dealt.effect).is_equal(HandCard.PAY_TOLL)
	assert_str(money.name).is_equal("Plata de {acompañante}")


## Rules with a luck deck of these rows of tarjetas.csv
func _luck_rules(rows: Array[Dictionary]) -> CardRules:
	var rules := CardRules.new()
	var cards: Array[TileCard] = []
	for row in rows:
		cards.append(TileCard.from_row(row))
	rules.decks[CardRules.LUCK] = cards
	return rules


func test_a_card_of_once_comes_out_once_in_a_match() -> void:
	var rules := _luck_rules([
		{"texto": "Rara", "una_vez": "sí"},
		{"texto": "Común"},
	])
	var rng := _rng(3)
	var decks: Array[String] = [CardRules.LUCK]
	var odd := 0
	for _i in 200:
		if rules.draw(decks, rng, CatchUp.new(), 0.0).text == "Rara":
			odd += 1
	assert_int(odd).is_equal(1)


func test_a_deck_of_spent_cards_of_once_draws_none() -> void:
	var rules := _luck_rules([{"texto": "Rara", "una_vez": "si"}])
	var decks: Array[String] = [CardRules.LUCK]
	assert_object(rules.draw(decks, _rng(1), CatchUp.new(), 0.0)).is_not_null()
	assert_object(rules.draw(decks, _rng(1), CatchUp.new(), 0.0)).is_null()


func test_once_reads_si_no_or_empty() -> void:
	assert_bool(TileCard.from_row({"texto": "A", "una_vez": "Sí"}).once).is_true()
	assert_bool(TileCard.from_row({"texto": "A", "una_vez": "no"}).once).is_false()
	assert_bool(TileCard.from_row({"texto": "A"}).once).is_false()
	var problem: Array[String] = []
	assert_object(TileCard.from_row({"texto": "A", "una_vez": "tal vez"}, problem)).is_null()
	assert_str(problem[0]).contains("una_vez")


func test_a_range_in_valor_moves_a_number_at_random() -> void:
	var forward := TileCard.from_row({"texto": "A", "efecto": "avanzar", "valor": "1-3"})
	assert_int(forward.value).is_equal(1)
	assert_int(forward.value_to).is_equal(3)
	var back := TileCard.from_row({"texto": "A", "efecto": "volver", "valor": "2 – 1"})
	assert_int(back.value).is_equal(-1)
	assert_int(back.value_to).is_equal(-2)
	var rng := _rng(5)
	var seen: Dictionary[int, bool] = {}
	for _i in 100:
		seen[forward.roll_value(rng)] = true
	assert_array(seen.keys()).contains_exactly_in_any_order([1, 2, 3])
	var fixed := TileCard.from_row({"texto": "A", "efecto": "avanzar", "valor": "2"})
	assert_int(fixed.roll_value(rng)).is_equal(2)


func test_a_range_is_only_for_moving() -> void:
	var problem: Array[String] = []
	assert_object(TileCard.from_row({"texto": "A", "efecto": "tráfico", "valor": "1-2"}, problem)).is_null()
	assert_str(problem[0]).contains("range")
