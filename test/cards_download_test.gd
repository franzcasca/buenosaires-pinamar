extends GdUnitTestSuite

## Has the hand card "plata"
const FIXTURE: Array[String] = ["res://test/fixtures/tarjetas"]
const HAND := "id,nombre,para,efecto\nplata,Plata,sola,pagar peaje\nmapa,Mapa,uno,avanzar\n"
const TILES := "id,lista,texto,tipo,efecto,valor,carta,idea\nsuerte-001,suerte,Avanza,buena,avanzar,2,,\nsuerte-002,suerte,Te dan un mapa,buena,carta,,mapa,3\n"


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
