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


func _body(view: DepartureView) -> String:
	return (view.get_node("%Body") as Label).text


func _status(view: DepartureView, i: int) -> String:
	return ((view.get_node("%Summary").get_child(i) as Node).get_child(1) as Label).text


func test_after_the_summary_each_one_bets_in_secret() -> void:
	var view := _view()
	var next_button := view.get_node("%Next") as Button
	for i in 10:
		view.next()
	assert_str(_title(view)).is_equal("Así salen")
	assert_str(next_button.text).is_equal("A apostar")
	view.next()
	# The phone goes to Ana; everyone sees nobody bet yet
	assert_str(_title(view)).is_equal("Pasale el celu a Ana")
	assert_str(_status(view, 0)).is_equal("Ana: falta apostar")
	view.next()
	assert_str(_title(view)).is_equal("Ana, ¿quién llega primero?")
	var buttons := view.get_node("%Summary")
	assert_int(buttons.get_child_count()).is_equal(2)
	assert_str((buttons.get_child(1) as Button).text).is_equal("Beto")
	# "Listo" waits for a bet, and "next" does nothing meanwhile
	assert_bool(next_button.disabled).is_true()
	view.next()
	assert_str(_title(view)).is_equal("Ana, ¿quién llega primero?")
	# Ana taps Ana, then changes to Beto: the last one counts
	view.bet(0)
	view.bet(1)
	assert_int(view.race.players[0].bet).is_equal(1)
	assert_str(_body(view)).contains("Beto")
	assert_bool((buttons.get_child(1) as Button).button_pressed).is_true()
	assert_bool(next_button.disabled).is_false()
	view.next()
	# Beto sees that Ana bet, not on whom
	assert_str(_title(view)).is_equal("Pasale el celu a Beto")
	assert_str(_status(view, 0)).is_equal("Ana: ya apostó")
	assert_str(_status(view, 1)).is_equal("Beto: falta apostar")
	assert_str(_body(view)).not_contains("Beto.")
	view.next()
	view.bet(0)
	view.next()
	# Nobody plays until "A jugar"
	assert_str(_title(view)).is_equal("Ya apostaron todos")
	assert_str(next_button.text).is_equal("A jugar")
	assert_int(view.race.players[1].bet).is_equal(0)


func test_the_bet_faces_stay_inside_their_buttons() -> void:
	var view := _view()
	for i in 12:
		view.next()
	view.size = Vector2(540, 1200)
	await await_idle_frame()
	await await_idle_frame()
	for button: Button in view.get_node("%Summary").get_children():
		var face := button.get_child(0).get_child(0) as Control
		var inside := button.get_global_rect().grow(0.5).encloses(face.get_global_rect())
		assert_bool(inside).is_true()
