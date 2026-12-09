extends GdUnitTestSuite

const OK := "res://test/fixtures/ideas/ok.json"


func _panel() -> IdeaPanel:
	var panel: IdeaPanel = auto_free((load("res://game/ideas/idea_panel.tscn") as PackedScene).instantiate())
	add_child(panel)
	return panel


func _family() -> Array[Character]:
	var family: Array[Character] = []
	family.append(Character.from_entry({"id": "rosa", "nombre": "Rosa"}))
	family.append(Character.from_entry({"id": "tito", "nombre": "Tito"}))
	return family


func test_reads_the_form_and_its_fields() -> void:
	var config := IdeaConfig.load_from(OK)
	assert_str(config.form).is_equal("https://example.com/form/formResponse")
	assert_str(config.idea_entry).is_equal("entry.111")
	assert_str(config.author_entry).is_equal("entry.222")
	assert_str(config.sheet).is_equal("hoja-de-prueba")


func test_without_the_file_or_a_field_ideas_are_off() -> void:
	assert_object(IdeaConfig.load_from("res://test/fixtures/ideas/no_existe.json")).is_null()
	assert_object(IdeaConfig.load_from("res://test/fixtures/ideas/sin_autor.json")).is_null()


func test_opens_with_the_author_picked_and_send_off_until_there_is_an_idea() -> void:
	var panel := _panel()
	assert_bool(panel.visible).is_false()
	panel.open(_family(), "tito")
	assert_bool(panel.visible).is_true()
	assert_str(panel.author_id()).is_equal("tito")
	var send := panel.get_node("%Send") as Button
	assert_bool(send.disabled).is_true()
	var text := panel.get_node("%IdeaText") as TextEdit
	text.text = "  "
	text.text_changed.emit()
	assert_bool(send.disabled).is_true()
	text.text = "Un perro en la ruta"
	text.text_changed.emit()
	assert_bool(send.disabled).is_false()


func test_an_unknown_author_waits_for_someone_to_be_picked() -> void:
	var panel := _panel()
	panel.open(_family(), "")
	var text := panel.get_node("%IdeaText") as TextEdit
	text.text = "Un perro en la ruta"
	text.text_changed.emit()
	assert_str(panel.author_id()).is_empty()
	assert_bool((panel.get_node("%Send") as Button).disabled).is_true()
	var list := panel.get_node("%Author") as OptionButton
	assert_str(list.get_item_text(0)).is_equal(IdeaPanel.NOBODY)
	list.select(1)
	list.item_selected.emit(1)
	assert_str(panel.author_id()).is_equal("rosa")
	assert_bool((panel.get_node("%Send") as Button).disabled).is_false()


func test_cancel_clears_the_idea_and_closes() -> void:
	var panel := _panel()
	panel.open(_family(), "rosa")
	(panel.get_node("%IdeaText") as TextEdit).text = "Un perro en la ruta"
	panel.cancel()
	assert_bool(panel.visible).is_false()
	panel.open(_family(), "rosa")
	assert_str(panel.idea()).is_empty()


func test_send_gives_the_idea_and_its_author_and_closes() -> void:
	var panel := _panel()
	var got: Array[String] = []
	panel.sent.connect(func(idea: String, author: String) -> void: got.append_array([idea, author]))
	panel.open(_family(), "rosa")
	(panel.get_node("%IdeaText") as TextEdit).text = " Un perro en la ruta \n"
	panel.send()
	assert_array(got).is_equal(["Un perro en la ruta", "rosa"])
	assert_bool(panel.visible).is_false()
	assert_str(panel.idea()).is_empty()
