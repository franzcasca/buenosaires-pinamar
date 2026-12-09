extends GdUnitTestSuite


func _fade(swapped: Array[String]) -> ScreenFade:
	var fade: ScreenFade = auto_free(ScreenFade.new())
	fade.switch = func(path: String) -> void: swapped.append(path)
	add_child(fade)
	return fade


func test_starts_clear() -> void:
	var fade := _fade([])
	assert_float(fade.darkness()).is_equal(0.0)
	assert_bool(fade.is_busy()).is_false()


func test_darkens_swaps_once_and_lightens_again() -> void:
	var swapped: Array[String] = []
	var fade := _fade(swapped)
	fade.change_to("res://a.tscn")
	# A double tap while it runs is ignored
	fade.change_to("res://b.tscn")
	assert_bool(fade.is_busy()).is_true()
	await await_millis(int(ScreenFade.DURATION * 1000.0) + 60)
	assert_array(swapped).is_equal(["res://a.tscn"])
	await await_millis(int(ScreenFade.DURATION * 1000.0) + 60)
	assert_bool(fade.is_busy()).is_false()
	assert_float(fade.darkness()).is_equal(0.0)
