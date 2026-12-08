## A table read from a CSV file written by hand or saved from a spreadsheet:
## the first row names the columns and every other row is one entry. Takes
## "," or ";" (or a tab) between cells, picked from the first row, with or
## without a BOM, and reads a file that is not UTF-8 as Windows-1252, the
## way Excel saves it. Cells may be quoted ("a, b") with "" for a quote.
class_name CsvTable
extends RefCounted

## What may go between cells; the most used one in the first row wins
const DELIMITERS: Array[String] = [",", ";", "\t"]
## Windows-1252 bytes 0x80 to 0x9F as Unicode (0xFFFD where it has none)
const _CP1252: Array[int] = [
	0x20AC, 0xFFFD, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021,
	0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0xFFFD, 0x017D, 0xFFFD,
	0xFFFD, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014,
	0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0xFFFD, 0x017E, 0x0178,
]

## Column names of the first row, trimmed and in lower case
var columns: Array[String] = []
## One dictionary per row: column name to its trimmed text ("" when the
## row has no cell there). Rows with every cell empty are left out.
var rows: Array[Dictionary] = []
## Line of the file where each row starts, for warnings
var lines: Array[int] = []
## Where the table was read from, for warnings
var source: String


## Reads a CSV file; null when it does not exist
static func load_file(path: String) -> CsvTable:
	if not FileAccess.file_exists(path):
		return null
	return from_bytes(FileAccess.get_file_as_bytes(path), path)


## The table of this file from the last of these folders that has it, so
## one in content/private replaces the generic one; empty (with a warning)
## when none has it
static func load_last(dirs: Array[String], file: String) -> CsvTable:
	for index in range(dirs.size() - 1, -1, -1):
		var table := load_file(dirs[index].path_join(file))
		if table != null:
			return table
	push_warning("No %s in %s" % [file, ", ".join(PackedStringArray(dirs))])
	return CsvTable.new()


## A table from the bytes of a CSV file, UTF-8 (with or without a BOM) or
## Windows-1252
static func from_bytes(bytes: PackedByteArray, p_source: String = "") -> CsvTable:
	if bytes.size() >= 3 and bytes[0] == 0xEF and bytes[1] == 0xBB and bytes[2] == 0xBF:
		bytes = bytes.slice(3)
	var text := bytes.get_string_from_utf8() if is_utf8(bytes) else _from_cp1252(bytes)
	return parse(text, p_source)


## A table from the text of a CSV file
static func parse(text: String, p_source: String = "") -> CsvTable:
	var table := CsvTable.new()
	table.source = p_source
	var starts: Array[int] = []
	var records := _split(text, _delimiter(text), starts)
	if records.is_empty():
		push_warning("%s is empty" % p_source)
		return table
	for cell in records[0]:
		var column := cell.strip_edges().to_lower()
		if not column.is_empty() and column in table.columns:
			push_warning("%s: column '%s' twice, the first one counts" % [p_source, column])
		table.columns.append(column)
	for index in range(1, records.size()):
		var cells := records[index]
		var row: Dictionary[String, String] = {}
		var empty := true
		for number in cells.size():
			var cell := cells[number].strip_edges()
			if not cell.is_empty():
				empty = false
			if number >= table.columns.size():
				if not cell.is_empty():
					push_warning("%s, line %d: '%s' is past the last column" % [p_source, starts[index], cell])
				continue
			var column := table.columns[number]
			if not column.is_empty() and not row.has(column):
				row[column] = cell
		if empty:
			continue
		for column in table.columns:
			if not column.is_empty() and not row.has(column):
				row[column] = ""
		table.rows.append(row)
		table.lines.append(starts[index])
	return table


## Whether the table has this column
func has_column(column: String) -> bool:
	return column in columns


## "file, line N" for the row at this index, for warnings
func place(index: int) -> String:
	return "%s, line %d" % [source, lines[index]]


## The number in a cell, with "," or "." for decimals: fallback when the
## cell is empty, NAN when it is not a number
static func to_number(text: String, fallback: float = 0.0) -> float:
	var clean := text.strip_edges().replace(",", ".")
	if clean.is_empty():
		return fallback
	if clean.begins_with("+"):
		clean = clean.substr(1)
	return clean.to_float() if clean.is_valid_float() else NAN


## A word of a cell as the code compares it: trimmed, in lower case and
## with "_" for spaces, so "Perder turno" is "perder_turno"
static func to_word(text: String) -> String:
	return "_".join(text.strip_edges().to_lower().split(" ", false))


## Whether these bytes are valid UTF-8
static func is_utf8(bytes: PackedByteArray) -> bool:
	var index := 0
	while index < bytes.size():
		var byte := bytes[index]
		var more := 0
		if byte < 0x80:
			more = 0
		elif byte >= 0xC2 and byte <= 0xDF:
			more = 1
		elif byte >= 0xE0 and byte <= 0xEF:
			more = 2
		elif byte >= 0xF0 and byte <= 0xF4:
			more = 3
		else:
			return false
		if index + more >= bytes.size():
			return false
		for offset in range(1, more + 1):
			if (bytes[index + offset] & 0xC0) != 0x80:
				return false
		index += more + 1
	return true


## The text of Windows-1252 bytes
static func _from_cp1252(bytes: PackedByteArray) -> String:
	var codes := PackedInt32Array()
	codes.resize(bytes.size())
	for index in bytes.size():
		var byte := bytes[index]
		codes[index] = _CP1252[byte - 0x80] if byte >= 0x80 and byte <= 0x9F else byte
	var text := ""
	for code in codes:
		text += String.chr(code)
	return text


## The delimiter used most in the first line, outside quotes ("," on a tie)
static func _delimiter(text: String) -> String:
	var counts: Dictionary[String, int] = {}
	var quoted := false
	for character in text:
		if character == "\n" and not quoted:
			break
		if character == "\"":
			quoted = not quoted
		elif not quoted and character in DELIMITERS:
			counts[character] = counts.get(character, 0) + 1
	var best := DELIMITERS[0]
	for delimiter in DELIMITERS:
		if counts.get(delimiter, 0) > counts.get(best, 0):
			best = delimiter
	return best


## The records of the text, each a list of cells; starts gets the line
## where each one starts
static func _split(text: String, delimiter: String, starts: Array[int]) -> Array[PackedStringArray]:
	var records: Array[PackedStringArray] = []
	var cells := PackedStringArray()
	var cell := ""
	var quoted := false
	var was_quoted := false
	var line := 1
	var start := 1
	var index := 0
	var size := text.length()
	while index < size:
		var character := text[index]
		if quoted:
			if character == "\"":
				if index + 1 < size and text[index + 1] == "\"":
					cell += "\""
					index += 1
				else:
					quoted = false
			else:
				if character == "\n":
					line += 1
				cell += character
		elif character == "\"" and cell.is_empty() and not was_quoted:
			quoted = true
			was_quoted = true
		elif character == delimiter:
			cells.append(cell)
			cell = ""
			was_quoted = false
		elif character == "\n" or character == "\r":
			if character == "\r" and index + 1 < size and text[index + 1] == "\n":
				index += 1
			cells.append(cell)
			records.append(cells)
			starts.append(start)
			cells = PackedStringArray()
			cell = ""
			was_quoted = false
			line += 1
			start = line
		else:
			cell += character
		index += 1
	if not cell.is_empty() or not cells.is_empty() or was_quoted:
		cells.append(cell)
		records.append(cells)
		starts.append(start)
	return records
