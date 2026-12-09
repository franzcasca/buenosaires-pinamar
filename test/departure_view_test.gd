extends GdUnitTestSuite


func _view(race: Match = null) -> DepartureView:
	Match.next = race
	var view: DepartureView = auto_free((load("res://game/play/departure_view.tscn") as PackedScene).instantiate())
	add_child(view)
	return view


func _title(view: DepartureView) -> String:
	return (view.get_node("%Title") as Label).text


func test_opens_a_demo_race_without_setup() -> void:
	var view := _view()
	assert_int(view.race.players.size()).is_equal(2)
	assert_object(Match.next).is_null()
	assert_str(_title(view)).is_equal("Pasale el celu a Ana")
	assert_bool((view.get_node("%Picker") as Control).visible).is_false()


func test_the_calendar_starts_on_monday_the_first() -> void:
	var view := _view()
	var grid := view.get_node("%Calendar")
	# 7 weekday initials, then day 1 right away (no blanks)
	assert_str((grid.get_child(0) as Label).text).is_equal("L")
	assert_str((grid.get_child(7) as Button).text).is_equal("1")
	assert_int(grid.get_child_count()).is_equal(7 + 31)


func test_each_one_picks_in_secret_then_everyone_rolls() -> void:
	var view := _view()
	view.next()
	assert_bool((view.get_node("%Picker") as Control).visible).is_true()
	view.pick(6, 14)
	assert_str((view.get_node("%Plan") as Label).text).contains("sábado 6")
	assert_str((view.get_node("%Plan") as Label).text).contains("atascado")
	view.next()
	# The phone goes to the next player, and the picker hides
	assert_str(_title(view)).is_equal("Pasale el celu a Beto")
	assert_bool((view.get_node("%Picker") as Control).visible).is_false()
	view.next()
	assert_int(view.picked_day).is_equal(DepartureView.DEFAULT_DAY)
	view.pick(2, 3)
	view.next()
	# Everyone looks: Ana rolls the day, then the hour
	assert_str(_title(view)).is_equal("La salida de Ana")
	assert_object(view.race.players[0].departure).is_null()
	view.next()
	var ana := view.race.players[0].departure
	assert_int(ana.planned_day).is_equal(6)
	assert_int(ana.planned_hour).is_equal(14)
	assert_str((view.get_node("%Body") as Label).text).contains(ana.day_card.text)
	view.next()
	assert_str((view.get_node("%Body") as Label).text).contains(ana.hour_card.text)
	view.next()
	assert_str(_title(view)).is_equal("La salida de Beto")
	view.next()
	view.next()
	view.next()
	assert_str(_title(view)).is_equal("Así salen")
	assert_int(view.get_node("%Summary").get_child_count()).is_equal(2)
	var beto := view.race.players[1].departure
	assert_int(beto.planned_day).is_equal(2)
	assert_str(beto.level).is_equal(view.rules().traffic(beto.day, beto.hour))


func test_after_the_summary_each_one_bets_who_arrives_first() -> void:
	var view := _view()
	for i in 10:
		view.next()
	assert_str(_title(view)).is_equal("Así salen")
	assert_str((view.get_node("%Next") as Button).text).is_equal("A apostar")
	view.next()
	assert_str(_title(view)).is_equal("Ana, ¿quién llega primero?")
	assert_bool((view.get_node("%Next") as Control).visible).is_false()
	var buttons := view.get_node("%Summary")
	assert_int(buttons.get_child_count()).is_equal(2)
	assert_str((buttons.get_child(1) as Button).text).is_equal("Beto")
	# Ana bets on Beto, then it is Beto's turn to bet
	(buttons.get_child(1) as Button).pressed.emit()
	assert_int(view.race.players[0].bet).is_equal(1)
	assert_str(_title(view)).is_equal("Beto, ¿quién llega primero?")
	assert_int(view.race.players[1].bet).is_equal(-1)
