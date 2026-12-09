extends GdUnitTestSuite


func _card(shift: int) -> DepartureCard:
	var card := DepartureCard.new()
	card.text = "test"
	card.shift = shift
	return card


func test_the_month_has_its_weekdays_and_holidays() -> void:
	var rules := DepartureRules.load_rules()
	assert_int(rules.days).is_equal(31)
	assert_str(rules.day_kind(1)).is_equal("monday")
	assert_str(rules.day_kind(2)).is_equal("weekday")
	assert_str(rules.day_kind(5)).is_equal("friday")
	assert_str(rules.day_kind(6)).is_equal("long_weekend")
	assert_str(rules.day_kind(13)).is_equal("weekend")
	assert_str(rules.day_kind(24)).is_equal("holidays")
	assert_str(rules.day_text(8)).is_equal("lunes 8 (feriado)")
	assert_str(rules.day_text(12)).is_equal("viernes 12")


func test_traffic_by_day_and_hour() -> void:
	var rules := DepartureRules.load_rules()
	assert_str(rules.traffic(6, 14)).is_equal(DepartureRules.JAMMED)
	assert_str(rules.traffic(24, 12)).is_equal(DepartureRules.JAMMED)
	assert_str(rules.traffic(6, 9)).is_equal(DepartureRules.HEAVY)
	assert_str(rules.traffic(6, 17)).is_equal(DepartureRules.HEAVY)
	assert_str(rules.traffic(5, 16)).is_equal(DepartureRules.HEAVY)
	assert_str(rules.traffic(15, 7)).is_equal(DepartureRules.HEAVY)
	assert_str(rules.traffic(2, 3)).is_equal(DepartureRules.LIGHT)
	assert_str(rules.traffic(2, 10)).is_equal(DepartureRules.NORMAL)
	assert_str(rules.traffic(5, 21)).is_equal(DepartureRules.NORMAL)
	assert_str(rules.level_name(DepartureRules.HEAVY)).is_equal("cargado")


func test_traffic_changes_the_die_by_region() -> void:
	var rules := DepartureRules.load_rules()
	assert_int(rules.die_change(DepartureRules.LIGHT, "ruta2", 2)).is_equal(1)
	assert_int(rules.die_change(DepartureRules.LIGHT, "ruta2", 3)).is_equal(0)
	assert_int(rules.die_change(DepartureRules.NORMAL, "ruta2", 1)).is_equal(0)
	assert_int(rules.die_change(DepartureRules.HEAVY, "ruta2", 1)).is_equal(-1)
	assert_int(rules.die_change(DepartureRules.HEAVY, "ruta2", 3)).is_equal(-1)
	assert_int(rules.die_change(DepartureRules.JAMMED, "ruta2", 4)).is_equal(0)
	# Ruta 11 is one level lighter on the road
	assert_int(rules.die_change(DepartureRules.HEAVY, "ruta11", 2)).is_equal(-1)
	assert_int(rules.die_change(DepartureRules.HEAVY, "ruta11", 3)).is_equal(0)
	assert_int(rules.die_change(DepartureRules.JAMMED, "ruta11", 3)).is_equal(-1)


func test_cards_move_the_day_then_the_hour() -> void:
	var rules := DepartureRules.load_rules()
	var departure := rules.apply(10, 8, _card(1), _card(-2))
	assert_int(departure.day).is_equal(11)
	assert_int(departure.hour).is_equal(6)
	assert_bool(departure.on_time()).is_false()
	# Late at night, the hour crosses into the next day
	departure = rules.apply(10, 23, _card(0), _card(3))
	assert_int(departure.day).is_equal(11)
	assert_int(departure.hour).is_equal(2)
	# Early in the morning, into the day before
	departure = rules.apply(10, 0, _card(0), _card(-1))
	assert_int(departure.day).is_equal(9)
	assert_int(departure.hour).is_equal(23)
	# The day stays inside the month
	assert_int(rules.apply(1, 8, _card(-1), _card(0)).day).is_equal(1)
	assert_int(rules.apply(31, 8, _card(1), _card(0)).day).is_equal(31)
	# Leaving on time on the long weekend at noon gets the jam
	departure = rules.apply(6, 13, _card(0), _card(0))
	assert_bool(departure.on_time()).is_true()
	assert_str(departure.level).is_equal(DepartureRules.JAMMED)


func test_rolls_follow_the_card_weights() -> void:
	var rules := DepartureRules.load_rules()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var same_day := 0
	var same_hour := 0
	var rolls := 2000
	for i in rolls:
		var departure := rules.roll(rng, 15, 10)
		assert_int(absi(departure.day - 15)).is_less_equal(1)
		same_day += int(departure.day_card.shift == 0)
		same_hour += int(departure.hour_card.shift == 0)
	assert_float(float(same_day) / rolls).is_between(0.55, 0.65)
	assert_float(float(same_hour) / rolls).is_between(0.35, 0.45)


func test_wrong_cards_are_skipped() -> void:
	assert_object(DepartureCard.from_row({"corre": "1"})).is_null()
	assert_object(DepartureCard.from_row({"texto": "Hola", "corre": "dos"})).is_null()
	var card := DepartureCard.from_row({"texto": "Hola", "corre": "-1", "peso": "3"})
	assert_int(card.shift).is_equal(-1)
	assert_float(card.weight).is_equal(3.0)


func test_the_cards_of_content_load() -> void:
	var rules := DepartureRules.load_rules()
	assert_int(rules.day_cards.size()).is_greater(2)
	assert_int(rules.hour_cards.size()).is_greater(2)


func test_cards_come_from_the_last_folder_and_wrong_ones_are_skipped() -> void:
	var dirs: Array[String] = ["res://content", "res://test/fixtures/salidas"]
	var rules := DepartureRules.load_rules(DepartureRules.PATH, dirs)
	assert_int(rules.day_cards.size()).is_equal(2)
	assert_str(rules.day_cards[0].text).is_equal("Mismo día")
	assert_float(rules.day_cards[0].weight).is_equal(7.0)
	assert_int(rules.day_cards[1].shift).is_equal(1)
	assert_float(rules.day_cards[1].weight).is_equal(1.0)
	assert_int(rules.hour_cards.size()).is_equal(1)
	assert_int(rules.hour_cards[0].shift).is_equal(-1)
	assert_float(rules.hour_cards[0].weight).is_equal(0.5)
	assert_int(rules.days).is_equal(31)


## Percent of the weight of these cards that moves the departure later, keeps
## it or moves it earlier
func _shares(cards: Array[DepartureCard]) -> Array[int]:
	var total := 0.0
	var later := 0.0
	var same := 0.0
	for card in cards:
		total += card.weight
		if card.shift > 0:
			later += card.weight
		elif card.shift == 0:
			same += card.weight
	return [roundi(later * 100 / total), roundi(same * 100 / total), roundi((total - later - same) * 100 / total)]


func test_the_chances_are_the_ones_in_the_gdd() -> void:
	var rules := DepartureRules.load_rules(DepartureRules.PATH, ["res://content"] as Array[String])
	# GDD, "Salida y tráfico": later, on time, earlier
	assert_array(_shares(rules.day_cards)).is_equal([30, 60, 10])
	assert_array(_shares(rules.hour_cards)).is_equal([45, 40, 15])
	var biggest := 0
	for card in rules.hour_cards:
		biggest = maxi(biggest, card.shift)
	assert_int(biggest).is_equal(5)


func test_a_level_shifts_between_light_and_jammed() -> void:
	var rules := DepartureRules.new()
	assert_str(rules.shift(DepartureRules.NORMAL, -1)).is_equal(DepartureRules.LIGHT)
	assert_str(rules.shift(DepartureRules.LIGHT, -1)).is_equal(DepartureRules.LIGHT)
	assert_str(rules.shift(DepartureRules.HEAVY, 1)).is_equal(DepartureRules.JAMMED)
	assert_str(rules.shift(DepartureRules.JAMMED, 2)).is_equal(DepartureRules.JAMMED)


func test_a_resort_moves_one_level_at_most_with_the_weights() -> void:
	var rules := DepartureRules.load_rules()
	assert_array(rules.resort_weights).is_equal([0.3, 0.5, 0.2])
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var found: Dictionary[String, int] = {}
	for i in 1000:
		var level := rules.resort(DepartureRules.NORMAL, rng)
		found[level] = found.get(level, 0) + 1
	assert_bool(found.has(DepartureRules.JAMMED)).is_false()
	assert_int(found[DepartureRules.LIGHT]).is_between(250, 350)
	assert_int(found[DepartureRules.NORMAL]).is_between(450, 550)
	assert_int(found[DepartureRules.HEAVY]).is_between(150, 250)
