extends GdUnitTestSuite


func _setup() -> SetupView:
	var view: SetupView = auto_free((load("res://game/play/setup_view.tscn") as PackedScene).instantiate())
	add_child(view)
	return view


func test_starts_with_two_players_on_different_routes() -> void:
	var view := _setup()
	assert_int(view.player_count()).is_equal(2)
	var players := view.chosen_players()
	assert_str(players[0].board.route.id).is_equal("ruta2")
	assert_str(players[1].board.route.id).is_equal("ruta11")
	assert_str(players[0].name).is_equal("Jugador 1")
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
	first.route_id = "ruta11"
	view.set_player_count(3)
	assert_str(view.chosen_players()[0].board.route.id).is_equal("ruta11")


func test_the_train_shows_cancelled_with_its_dates() -> void:
	var view := _setup()
	assert_bool((view.get_node("%Train") as Control).visible).is_true()
	assert_str((view.get_node("%TrainName") as Label).text).contains("Tren")
	assert_str((view.get_node("%TrainDates") as Label).text).is_equal("Suspendido el 1/4/2025, cancelado el 6/4/2026")
	assert_str((view.get_node("%Stamp") as Label).text).is_equal("CANCELADO")


func test_start_places_come_from_content() -> void:
	var places := StartPlace.load_all()
	assert_int(places.size()).is_greater_equal(2)
	assert_str(places[0].id).is_equal("martinez")
	assert_object(StartPlace.find(places, "san_isidro")).is_not_null()


func test_faces_without_photos_are_colors() -> void:
	assert_array(Faces.photos("res://test/fixtures/no_such_dir")).is_empty()
	assert_object(Faces.texture("")).is_null()
	assert_that(Faces.color(4)).is_equal(Faces.color(0))
