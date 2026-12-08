extends GdUnitTestSuite


func test_main_scene_shows_title_and_subtitle() -> void:
	var main: Main = auto_free((load("res://game/main.tscn") as PackedScene).instantiate())
	add_child(main)
	assert_str((main.get_node("%Title") as Label).text).contains("Pinamar")
	assert_str((main.get_node("%Subtitle") as Label).text).is_equal(Main.SUBTITLE)


func test_main_scene_has_a_button_to_the_map() -> void:
	var main: Main = auto_free((load("res://game/main.tscn") as PackedScene).instantiate())
	add_child(main)
	assert_str((main.get_node("%MapButton") as Button).text).is_equal("Ver el mapa")
	assert_bool(ResourceLoader.exists(Main.MAP_SCENE)).is_true()


func test_main_scene_has_a_button_to_play() -> void:
	var main: Main = auto_free((load("res://game/main.tscn") as PackedScene).instantiate())
	add_child(main)
	assert_str((main.get_node("%PlayButton") as Button).text).is_equal("Jugar")
	assert_bool(ResourceLoader.exists(Main.SETUP_SCENE)).is_true()
