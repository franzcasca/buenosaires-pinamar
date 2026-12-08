extends GdUnitTestSuite


func test_main_scene_shows_the_box_cover() -> void:
	var main: Main = auto_free((load("res://game/main.tscn") as PackedScene).instantiate())
	add_child(main)
	assert_object((main.get_node("%Cover") as TextureRect).texture).is_not_null()


func test_the_cover_fits_whole_without_stretching() -> void:
	var main: Main = auto_free((load("res://game/main.tscn") as PackedScene).instantiate())
	add_child(main)
	var cover := main.get_node("%Cover") as TextureRect
	assert_int(cover.stretch_mode).is_equal(TextureRect.STRETCH_KEEP_ASPECT_CENTERED)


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
