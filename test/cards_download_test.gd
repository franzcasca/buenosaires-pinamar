extends GdUnitTestSuite

## Has the hand card "plata"
const FIXTURE: Array[String] = ["res://test/fixtures/tarjetas"]
const HAND := "id,nombre,para,efecto\nplata,Plata,sola,pagar peaje\nmapa,Mapa,uno,avanzar\n"
const TILES := "id,lista,texto,tipo,efecto,valor,carta,idea\nsuerte-001,suerte,Avanza,buena,avanzar,2,,\nsuerte-002,suerte,Te dan un mapa,buena,carta,,mapa,3\n"
const FOLDER := "user://test_contenido"


func _files(hand: String, tiles: String) -> Dictionary[String, PackedByteArray]:
	var files: Dictionary[String, PackedByteArray] = {}
	if not hand.is_empty():
		files[CardRules.HAND_FILE] = hand.to_utf8_buffer()
	if not tiles.is_empty():
		files[CardRules.TILE_FILE] = tiles.to_utf8_buffer()
	return files


func test_good_files_are_taken() -> void:
	var files := _files(HAND, TILES)
	var taken := CardsDownload.accept(files, FIXTURE)
	assert_array(taken.keys()).contains_exactly_in_any_order([CardRules.HAND_FILE, CardRules.TILE_FILE])
	assert_bool(taken[CardRules.TILE_FILE] == files[CardRules.TILE_FILE]).is_true()


func test_a_web_page_is_not_taken() -> void:
	var page := "<!DOCTYPE html><html><head><title>Google Sheets</title></head><body>Sign in, please</body></html>"
	assert_bool(CardsDownload.accept(_files(page, page), FIXTURE).is_empty()).is_true()


func test_a_file_without_its_columns_is_not_taken() -> void:
	var tiles := "id,texto,efecto\nsuerte-001,Avanza,avanzar\n"
	assert_bool(CardsDownload.accept(_files("", tiles), FIXTURE).is_empty()).is_true()


func test_a_file_with_only_wrong_rows_is_not_taken() -> void:
	var hand := "id,nombre,para,efecto\n,Sin id,sola,pagar peaje\n"
	var tiles := "lista,texto,efecto,valor\nsuerte,Avanza,volar,2\nsuerte,Avanza,avanzar,dos\n"
	assert_bool(CardsDownload.accept(_files(hand, tiles), FIXTURE).is_empty()).is_true()


func test_an_empty_file_is_not_taken() -> void:
	assert_bool(CardsDownload.accept(_files(" ", " "), FIXTURE).is_empty()).is_true()


func test_a_wrong_row_among_good_ones_is_skipped_but_the_file_is_taken() -> void:
	var tiles := TILES + "suerte-003,suerte,Vuelve {nuevo|nueva,buena,avanzar,1,,\n"
	var taken := CardsDownload.accept(_files(HAND, tiles), FIXTURE)
	assert_bool(taken.has(CardRules.TILE_FILE)).is_true()
	var rules := CardRules.from_tables(CsvTable.parse(HAND), CsvTable.from_bytes(taken[CardRules.TILE_FILE]))
	assert_int(rules.decks[CardRules.LUCK].size()).is_equal(2)
	assert_int(rules.skipped.size()).is_equal(1)


func test_tile_cards_are_checked_against_the_new_hand_cards() -> void:
	var hand := "id,nombre,para,efecto\nplata,Plata,sola,pagar peaje\n"
	var tiles := "lista,texto,tipo,efecto,carta\nsuerte,Te dan un mapa,buena,carta,mapa\n"
	var taken := CardsDownload.accept(_files(hand, tiles), FIXTURE)
	assert_array(taken.keys()).is_equal([CardRules.HAND_FILE])


func test_without_new_hand_cards_tiles_are_checked_against_the_saved_ones() -> void:
	var tiles := "lista,texto,tipo,efecto,carta\nsuerte,Te dan plata,buena,carta,plata\n"
	var taken := CardsDownload.accept(_files("<html>", tiles), FIXTURE)
	assert_array(taken.keys()).is_equal([CardRules.TILE_FILE])



## Addresses the fake transport got, and its callbacks to answer them
var _urls: Array[String] = []
var _answers: Array[Callable] = []
var _saved: Array[String] = []


func before_test() -> void:
	_urls.clear()
	_answers.clear()
	_saved.clear()
	_clean()


func after_test() -> void:
	_clean()


func _clean() -> void:
	for file: String in [CardRules.HAND_FILE, CardRules.TILE_FILE, "links.json"]:
		DirAccess.remove_absolute(FOLDER.path_join(file))
	DirAccess.remove_absolute(FOLDER)


## A download of both files into FOLDER that waits for _answer
func _download() -> CardsDownload:
	var download := CardsDownload.new()
	download.links = {CardRules.HAND_FILE: "https://x/cartas", CardRules.TILE_FILE: "https://x/tarjetas"}
	download.folder = FOLDER
	download.dirs = FIXTURE
	download.transport = func(url: String, done: Callable) -> void:
		_urls.append(url)
		_answers.append(done)
	download.finished.connect(func(saved: Array[String]) -> void: _saved.assign(saved))
	add_child(download)
	return download


func _answer(result: int, code: int, text: String) -> void:
	(_answers.pop_front() as Callable).call(result, code, text.to_utf8_buffer())


func _saved_text(file: String) -> String:
	return FileAccess.get_file_as_string(FOLDER.path_join(file))


func test_both_files_are_asked_for_at_once() -> void:
	_download()
	assert_array(_urls).contains_exactly_in_any_order(["https://x/cartas", "https://x/tarjetas"])
	assert_bool(DirAccess.dir_exists_absolute(FOLDER)).is_false()


func test_files_that_come_well_are_saved() -> void:
	_download()
	_answer(HTTPRequest.RESULT_SUCCESS, 200, HAND)
	_answer(HTTPRequest.RESULT_SUCCESS, 200, TILES)
	assert_array(_saved).contains_exactly_in_any_order([CardRules.HAND_FILE, CardRules.TILE_FILE])
	assert_str(_saved_text(CardRules.TILE_FILE)).is_equal(TILES)
	assert_bool(FileAccess.file_exists(FOLDER.path_join(CardRules.TILE_FILE + ".tmp"))).is_false()
	var dirs: Array[String] = [FIXTURE[0], FOLDER]
	assert_int(CardRules.load_rules(dirs).decks[CardRules.LUCK].size()).is_equal(2)


func test_without_signal_the_saved_copy_stays() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var old := FileAccess.open(FOLDER.path_join(CardRules.TILE_FILE), FileAccess.WRITE)
	old.store_string("lista,texto\nsuerte,Vieja\n")
	old.close()
	_download()
	_answer(HTTPRequest.RESULT_CANT_RESOLVE, 0, "")
	_answer(HTTPRequest.RESULT_TIMEOUT, 0, "")
	assert_array(_saved).is_empty()
	assert_str(_saved_text(CardRules.TILE_FILE)).is_equal("lista,texto\nsuerte,Vieja\n")


func test_a_google_error_or_a_wrong_file_keeps_the_copy() -> void:
	_download()
	_answer(HTTPRequest.RESULT_SUCCESS, 404, HAND)
	_answer(HTTPRequest.RESULT_SUCCESS, 200, "<html><body>Sign in</body></html>")
	assert_array(_saved).is_empty()
	assert_bool(FileAccess.file_exists(FOLDER.path_join(CardRules.HAND_FILE))).is_false()


func test_one_good_file_is_saved_without_the_other() -> void:
	_download()
	_answer(HTTPRequest.RESULT_CANT_CONNECT, 0, "")
	_answer(HTTPRequest.RESULT_SUCCESS, 200, "lista,texto,efecto,valor\nsuerte,Avanza,avanzar,2\n")
	assert_array(_saved).is_equal([CardRules.TILE_FILE])


func test_the_links_come_from_the_ideas_file() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var path := FOLDER.path_join("links.json")
	var out := FileAccess.open(path, FileAccess.WRITE)
	out.store_string('{"form": "https://f", "tarjetas": " https://t ", "cartas": ""}')
	out.close()
	var links := CardsDownload.read_links(path)
	assert_dict(links).is_equal({CardRules.TILE_FILE: "https://t"})
	assert_bool(CardsDownload.read_links(FOLDER.path_join("none.json")).is_empty()).is_true()


func test_nothing_is_downloaded_without_a_screen() -> void:
	assert_object(CardsDownload.start(get_tree())).is_null()
