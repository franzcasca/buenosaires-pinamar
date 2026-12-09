extends GdUnitTestSuite


func _setup() -> SetupView:
	var view: SetupView = auto_free((load("res://game/play/setup_view.tscn") as PackedScene).instantiate())
	# The generic family, also where the private list exists
	view.character_paths = [Characters.PATH]
	add_child(view)
	return view


func test_starts_with_two_players_without_a_route() -> void:
	var view := _setup()
	assert_int(view.player_count()).is_equal(2)
	var players := view.chosen_players()
	assert_bool(players[0].has_route()).is_false()
	assert_bool(players[1].has_route()).is_false()
	# Each player is a different character, the first ones of the list
	assert_str(players[0].name).is_equal("Rosa")
	assert_str(players[0].character_id).is_equal("rosa")
	assert_str(players[1].name).is_equal("Héctor")
	# Each one's gender comes from their character
	assert_bool(players[0].feminine).is_true()
	assert_bool(players[1].feminine).is_false()
	assert_array(players[0].companions).is_empty()
	assert_str(players[0].start_id).is_equal("martinez")
	assert_that(players[0].color).is_not_equal(players[1].color)


func test_player_count_stays_between_one_and_four() -> void:
	var view := _setup()
	view.set_player_count(9)
	assert_int(view.player_count()).is_equal(4)
	assert_bool((view.get_node("%More") as Button).disabled).is_true()
	view.set_player_count(0)
	assert_int(view.player_count()).is_equal(1)
	assert_bool((view.get_node("%Less") as Button).disabled).is_true()


func test_fewer_players_keep_the_first_choices() -> void:
	var view := _setup()
	view.set_player_count(4)
	var first := view.get_node("%Rows").get_child(0) as PlayerRow
	first.start_id = "san_isidro"
	view.set_player_count(3)
	assert_str(view.chosen_players()[0].start_id).is_equal("san_isidro")


func test_the_mode_picks_the_boards_of_the_race() -> void:
	var view := _setup()
	assert_str(view.mode).is_equal(BoardBuilder.FULL)
	var race := view.make_race()
	assert_int(race.boards["ruta2"].size()).is_equal(80)
	assert_int(race.boards["ruta11"].size()).is_equal(92)
	assert_str(race.players[0].board.route.id).is_equal("ruta2")
	view.set_mode(BoardBuilder.QUICK)
	var pressed := 0
	for button: Node in view.get_node("%Modes").get_children():
		if (button as Button).button_pressed:
			pressed += 1
			assert_str(button.get_meta("mode") as String).is_equal(BoardBuilder.QUICK)
	assert_int(pressed).is_equal(1)
	assert_int(view.make_race().boards["ruta2"].size()).is_equal(40)


func test_start_places_come_from_content() -> void:
	var places := StartPlace.load_all()
	assert_int(places.size()).is_greater_equal(2)
	assert_str(places[0].id).is_equal("martinez")
	assert_object(StartPlace.find(places, "san_isidro")).is_not_null()


func test_faces_without_photos_are_colors() -> void:
	assert_array(Faces.photos("res://test/fixtures/no_such_dir")).is_empty()
	assert_object(Faces.texture("")).is_null()
	assert_that(Faces.color(4)).is_equal(Faces.color(0))


func _row(view: SetupView, at: int) -> PlayerRow:
	return view.get_node("%Rows").get_child(at) as PlayerRow


## Whether a character's item is greyed out in a list
func _disabled(list: OptionButton, id: String) -> bool:
	for item in list.item_count:
		if str(list.get_item_metadata(item)) == id:
			return list.is_item_disabled(item)
	return false


func test_companions_ride_along_up_to_four() -> void:
	var view := _setup()
	var row := _row(view, 0)
	assert_bool(row.add_companion("tomi")).is_true()
	assert_bool(row.add_companion("")).is_true()
	var player := view.chosen_players()[0]
	assert_int(player.companions.size()).is_equal(2)
	assert_str(player.companions[0].name).is_equal("Tomi")
	# "" takes the first one nobody has: not Rosa or Héctor (players), not Tomi
	assert_str(player.companions[1].id).is_equal("laura")
	assert_bool(row.add_companion("juli")).is_true()
	assert_bool(row.add_companion("nora")).is_true()
	assert_bool(row.add_companion("vale")).is_false()
	assert_bool(row.remove_companion("tomi")).is_true()
	assert_array(row.companion_ids()).is_equal(["laura", "juli", "nora"])


func test_nobody_rides_in_two_cars() -> void:
	var view := _setup()
	var first := _row(view, 0)
	var second := _row(view, 1)
	# Héctor plays in the second car, Tomi rides in the first
	assert_bool(first.add_companion("hector")).is_false()
	assert_bool(first.add_companion("tomi")).is_true()
	assert_bool(second.add_companion("tomi")).is_false()
	assert_bool(first.add_companion("tomi")).is_false()
	# The second car's lists grey out Rosa and Tomi, not Laura
	var who := second.find_children("*", "OptionButton", true, false)[0] as OptionButton
	assert_bool(_disabled(who, "rosa")).is_true()
	assert_bool(_disabled(who, "tomi")).is_true()
	assert_bool(_disabled(who, "laura")).is_false()
	# A third player gets someone free
	view.set_player_count(3)
	assert_str(_row(view, 2).character_id).is_equal("laura")


func test_playing_someone_who_rode_along_takes_them_out_of_the_seat() -> void:
	var view := _setup()
	var row := _row(view, 0)
	row.add_companion("tomi")
	row.pick_character("tomi")
	assert_str(row.character_id).is_equal("tomi")
	assert_array(row.companion_ids()).is_empty()
	assert_str(view.chosen_players()[0].name).is_equal("Tomi")


func test_each_player_takes_a_car_nobody_has() -> void:
	var view := _setup()
	var first := _row(view, 0)
	var second := _row(view, 1)
	# Cars go in order to whoever signs up
	assert_str(first.car_id).is_equal("red")
	assert_str(second.car_id).is_equal("blue")
	# The first player's car is taken for the second
	assert_bool(second.pick_car("red")).is_false()
	assert_bool(second.pick_car("green")).is_true()
	view.set_player_count(3)
	assert_str(_row(view, 2).car_id).is_equal("blue")
	# A dropped player's car is free again
	view.set_player_count(2)
	assert_bool(first.pick_car("blue")).is_true()
	var players := view.chosen_players()
	assert_str(players[0].car).is_equal("blue")
	assert_that(players[0].color).is_equal(Cars.color("blue"))
	assert_str(players[1].car).is_equal("green")
