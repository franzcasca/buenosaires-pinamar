extends GdUnitTestSuite


func test_reads_columns_and_rows_with_commas() -> void:
	var table := CsvTable.parse("Lista, Texto ,peso\nsuerte,Ruta libre,2\nbaño,Cola larga,\n")
	assert_array(table.columns).is_equal(["lista", "texto", "peso"])
	assert_int(table.rows.size()).is_equal(2)
	assert_dict(table.rows[0]).is_equal({"lista": "suerte", "texto": "Ruta libre", "peso": "2"})
	assert_str(table.rows[1]["peso"]).is_empty()
	assert_array(table.lines).is_equal([2, 3])


func test_semicolons_win_when_the_header_uses_them() -> void:
	var table := CsvTable.parse("lista;texto\r\nsuerte;Avanzan 2, sin frenar\r\n")
	assert_array(table.columns).is_equal(["lista", "texto"])
	assert_str(table.rows[0]["texto"]).is_equal("Avanzan 2, sin frenar")


func test_quoted_cells_keep_commas_quotes_and_lines() -> void:
	var table := CsvTable.parse("texto,peso\n\"Dijo \"\"ya llegamos\"\", y no\",1\n\"Dos\nrenglones\",2\nEl \"Gordo\" pasa,3\n")
	assert_str(table.rows[0]["texto"]).is_equal("Dijo \"ya llegamos\", y no")
	assert_str(table.rows[1]["texto"]).is_equal("Dos\nrenglones")
	assert_str(table.rows[2]["texto"]).is_equal("El \"Gordo\" pasa")
	assert_array(table.lines).is_equal([2, 3, 5])


func test_empty_rows_are_left_out_and_short_rows_are_filled() -> void:
	var table := CsvTable.parse("a,b,c\n,,\n\nuno\n;;\n")
	assert_int(table.rows.size()).is_equal(2)
	assert_dict(table.rows[0]).is_equal({"a": "uno", "b": "", "c": ""})
	assert_str(table.rows[1]["a"]).is_equal(";;")


func test_extra_cells_and_unnamed_columns_are_ignored() -> void:
	var table := CsvTable.parse("a,,b\n1,x,2,de más\n")
	assert_dict(table.rows[0]).is_equal({"a": "1", "b": "2"})
	assert_bool(table.has_column("a")).is_true()
	assert_bool(table.has_column("c")).is_false()


func test_an_empty_text_gives_an_empty_table() -> void:
	var table := CsvTable.parse("")
	assert_array(table.columns).is_empty()
	assert_array(table.rows).is_empty()


func test_utf8_with_a_bom() -> void:
	var bytes := PackedByteArray([0xEF, 0xBB, 0xBF])
	bytes.append_array("texto\nbaño\n".to_utf8_buffer())
	var table := CsvTable.from_bytes(bytes)
	assert_array(table.columns).is_equal(["texto"])
	assert_str(table.rows[0]["texto"]).is_equal("baño")


func test_windows_1252_as_excel_saves_it() -> void:
	# "texto;nota\nbaño;“Ya”\n" in Windows-1252
	var bytes := PackedByteArray([
		0x74, 0x65, 0x78, 0x74, 0x6F, 0x3B, 0x6E, 0x6F, 0x74, 0x61, 0x0A,
		0x62, 0x61, 0xF1, 0x6F, 0x3B, 0x93, 0x59, 0x61, 0x94, 0x0A,
	])
	assert_bool(CsvTable.is_utf8(bytes)).is_false()
	var table := CsvTable.from_bytes(bytes)
	assert_str(table.rows[0]["texto"]).is_equal("baño")
	assert_str(table.rows[0]["nota"]).is_equal("“Ya”")


func test_is_utf8() -> void:
	assert_bool(CsvTable.is_utf8("acentos: áéíóú ñ €".to_utf8_buffer())).is_true()
	assert_bool(CsvTable.is_utf8(PackedByteArray([0xC3]))).is_false()
	assert_bool(CsvTable.is_utf8(PackedByteArray([0xC3, 0x41]))).is_false()


func test_to_number_takes_a_decimal_comma() -> void:
	assert_float(CsvTable.to_number("0,5")).is_equal(0.5)
	assert_float(CsvTable.to_number(" 2.5 ")).is_equal(2.5)
	assert_float(CsvTable.to_number("-2")).is_equal(-2.0)
	assert_float(CsvTable.to_number("+3")).is_equal(3.0)
	assert_float(CsvTable.to_number("", 1.0)).is_equal(1.0)
	assert_bool(is_nan(CsvTable.to_number("dos"))).is_true()


func test_load_file_reads_a_file_and_misses_none() -> void:
	var path := "user://csv_table_test.csv"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("texto;peso\nNafta;1\n")
	file.close()
	var table := CsvTable.load_file(path)
	assert_str(table.source).is_equal(path)
	assert_str(table.rows[0]["texto"]).is_equal("Nafta")
	assert_str(table.place(0)).is_equal(path + ", line 2")
	DirAccess.remove_absolute(path)
	assert_object(CsvTable.load_file("user://no_such_file.csv")).is_null()
