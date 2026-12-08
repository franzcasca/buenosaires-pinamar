extends GdUnitTestSuite


func test_main_scene_shows_title_and_subtitle() -> void:
	var main: Main = auto_free((load("res://game/main.tscn") as PackedScene).instantiate())
	add_child(main)
	assert_str((main.get_node("%Title") as Label).text).contains("Pinamar")
	assert_str((main.get_node("%Subtitle") as Label).text).is_equal(Main.SUBTITLE)
