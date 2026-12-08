extends GdUnitTestSuite

const FIXTURE := "res://test/fixtures/tarjetas/con_errores.json"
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
	var rules := CardRules.load_rules()
	for deck_name: String in [CardRules.LUCK, CardRules.MISFORTUNE, CardRules.JAMMED]:
		assert_bool(rules.has_deck(deck_name)).is_true()
	for wheel in BoardTile.WHEELS:
		assert_bool(rules.has_deck(wheel)).override_failure_message("No deck '%s'" % wheel).is_true()
	assert_array(rules.hand.keys()).contains(["shortcut", "flask", "spare", "money", "flat", "pee", "jam"])
	assert_bool(rules.toll_fails.is_empty()).is_false()


func test_wrong_cards_are_skipped() -> void:
	var rules := CardRules.load_rules(FIXTURE)
	var texts: Array[String] = []
	for tile_card: TileCard in rules.decks[CardRules.LUCK]:
		texts.append(tile_card.text)
	assert_array(texts).is_equal(["Bueno", "Malo", "Plata"])
	assert_bool(rules.decks.has("broken")).is_false()
	assert_array(rules.hand.keys()).is_equal(["money"])
	assert_array(rules.toll_fails).is_equal(["Uno"])
	var first: TileCard = rules.decks[CardRules.LUCK][0]
	assert_str(first.effect).is_equal(TileCard.MOVE)
	assert_int(first.value).is_equal(2)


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
	var rules := CardRules.load_rules()
	assert_str(rules.deal(_rng(1), CatchUp.new(), 0.0, "money").id).is_equal("money")
	assert_object(rules.deal(_rng(1), CatchUp.new(), 0.0, "nope")).is_null()
	assert_bool(rules.hand.has(rules.deal(_rng(3), CatchUp.new(), 0.5).id)).is_true()


func test_texts_name_the_player_and_a_companion() -> void:
	var player := Player.new()
	player.name = "Ana"
	var text := "{jugador} y {acompañante}: {acompañante}"
	assert_str(CardRules.say(text, player, _rng(1))).is_equal("Ana y Ana: Ana")
	var tomi := Character.new()
	tomi.name = "Tomi"
	player.companions.append(tomi)
	assert_str(CardRules.say(text, player, _rng(1))).is_equal("Ana y Tomi: Tomi")


func test_a_dealt_card_keeps_its_name() -> void:
	var money := CardRules.load_rules().hand["money"]
	var dealt := money.dealt("Plata de Tomi")
	assert_str(dealt.name).is_equal("Plata de Tomi")
	assert_str(dealt.effect).is_equal(HandCard.PAY_TOLL)
	assert_str(money.name).is_equal("Plata de {acompañante}")
