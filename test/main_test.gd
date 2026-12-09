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
	var map_button := main.get_node("%MapButton") as Button
	assert_str(map_button.text).is_empty()
	assert_object(map_button.icon).is_not_null()
	assert_str(map_button.tooltip_text).is_equal("Ver el mapa")
	assert_bool(ResourceLoader.exists(Main.MAP_SCENE)).is_true()


func test_the_buttons_sit_on_the_wood_below_the_box() -> void:
	var main: Main = auto_free((load("res://game/main.tscn") as PackedScene).instantiate())
	add_child(main)
	main.set_anchors_preset(Control.PRESET_TOP_LEFT)
	for screen: Vector2 in [Vector2(720, 1280), Vector2(720, 1560), Vector2(900, 1280)]:
		main.size = screen
		var cover := main.cover_rect()
		var buttons := (main.get_node("%Buttons") as Control).get_rect()
		assert_float(buttons.position.y).is_greater_equal(
				cover.position.y + cover.size.y * Main.COVER_WOOD_TOP)
		assert_float(buttons.end.y).is_less_equal(cover.end.y)


func test_main_scene_has_a_button_to_play() -> void:
	var main: Main = auto_free((load("res://game/main.tscn") as PackedScene).instantiate())
	add_child(main)
	assert_str((main.get_node("%PlayButton") as Button).text).is_equal("Jugar")
	assert_bool(ResourceLoader.exists(Main.SETUP_SCENE)).is_true()
