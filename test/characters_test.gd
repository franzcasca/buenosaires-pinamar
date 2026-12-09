extends GdUnitTestSuite

const FIXTURE := "res://test/fixtures/personajes/con_errores.json"


func test_the_generic_family_loads() -> void:
	var family := Characters.load_file(Characters.PATH)
	assert_int(family.size()).is_greater_equal(10)
	var rosa := Characters.find(family, "rosa")
	assert_str(rosa.name).is_equal("Rosa")
	assert_str(rosa.partner).is_equal("hector")
	assert_array(Characters.find(family, "benja").parents).is_equal(["diego", "sole"])
	assert_str(Characters.find(family, "nora").relation).is_equal("hermana de Rosa")
	assert_bool(rosa.feminine).is_true()
	assert_bool(Characters.find(family, "hector").feminine).is_false()
	# Everyone in the generic list says their gender
	for character in family:
		assert_bool(character.feminine or character.id in ["hector", "diego", "tomi", "benja"]).is_true()


func test_entries_with_mistakes_are_skipped() -> void:
	var found := Characters.load_file(FIXTURE)
	var ids: Array[String] = []
	for character in found:
		ids.append(character.id)
	assert_array(ids).is_equal(["ana", "beto", "caro"])
	assert_str(found[0].name).is_equal("Ana")
	assert_int(found[2].order).is_equal(1)
	# Without "genero", masculine
	assert_bool(found[0].feminine).is_false()


func test_the_first_list_with_characters_wins() -> void:
	var paths: Array[String] = ["res://test/fixtures/no_such.json", FIXTURE, Characters.PATH]
	assert_str(Characters.load_all(paths)[0].id).is_equal("ana")
	paths = ["res://test/fixtures/no_such.json", Characters.PATH]
	assert_str(Characters.load_all(paths)[0].id).is_equal("rosa")


func test_without_a_photo_the_face_path_is_empty() -> void:
	var character := Character.new()
	character.id = "nadie"
	assert_str(character.face_path("res://test/fixtures/no_such_dir")).is_empty()
