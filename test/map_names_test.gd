extends GdUnitTestSuite


func _names() -> MapNames:
	var boards: Array[Board] = [BoardBuilder.load_board("ruta2"), BoardBuilder.load_board("ruta11")]
	var names: MapNames = auto_free(MapNames.new())
	names.setup(MapLayout.build(boards), load("res://game/map/map_style.tres") as MapStyle)
	return names


func _texts_at(names: MapNames, zoom: float) -> Array[String]:
	names.show_at(zoom)
	var texts: Array[String] = []
	for i in names.shown:
		texts.append(names.names[i].text)
	return texts


func test_from_far_only_the_big_names() -> void:
	var names := _names()
	var texts := _texts_at(names, 0.35)
	assert_array(texts).contains(["Zona Norte", "Atalaya (Chascomús)", "Pipinas", "Pinamar", "Ruta 2", "Ruta 11"])
	assert_array(texts).not_contains(["La casa", "Peaje Samborombón", "Lezama"])


func test_mid_zoom_adds_the_tiles_and_hides_the_region() -> void:
	var names := _names()
	var texts := _texts_at(names, names.style.mid_zoom)
	assert_array(texts).contains(["Zona Norte", "Peaje Samborombón", "Peaje La Huella"])
	assert_array(texts).not_contains(["Pinamar", "Lezama"])


func test_near_zoom_adds_towns_without_a_tile() -> void:
	var names := _names()
	var texts := _texts_at(names, 4.0)
	assert_array(texts).contains(["Lezama", "Magdalena"])
	assert_array(texts).not_contains(["Ruta 11"])
	for i in names.shown:
		if names.names[i].text == "Lezama":
			assert_object(names.names[i].color).is_equal(names.style.minor_label)


func test_shown_names_never_overlap() -> void:
	var names := _names()
	for zoom: float in [0.35, 1.0, 4.0, 15.0]:
		names.show_at(zoom)
		var boxes: Array[Rect2] = []
		for n in names.shown.size():
			var entry := names.names[names.shown[n]]
			boxes.append(names.text_box(entry, entry.point * zoom, names.shown_left[n]))
		for a in boxes.size():
			for b in range(a + 1, boxes.size()):
				assert_bool(boxes[a].intersects(boxes[b])).is_false()


func test_each_place_is_named_once() -> void:
	var names := _names()
	var count := 0
	for entry in names.names:
		if entry.text == "Peaje Hudson":
			count += 1
	assert_int(count).is_equal(1)
