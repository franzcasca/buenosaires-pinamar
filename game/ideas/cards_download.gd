## Downloads the family's cards when the game opens: the Tarjetas and
## Cartas tabs of the sheet, published on the web as CSV. A file that
## reads well replaces the copy in user://contenido, which the next match
## uses (CardRules.DIRS). Without signal, or when what comes is wrong, the
## last copy stays; without one, the cards the game carries.
class_name CardsDownload
extends Node

## Columns a downloaded file must have to be taken
const COLUMNS: Dictionary[String, Array] = {
	CardRules.HAND_FILE: ["id", "nombre"],
	CardRules.TILE_FILE: ["lista", "texto"],
}


## The downloaded files (file name to its bytes) that may replace the
## copy: those that read as CSV with their columns and give at least one
## good card. Wrong rows are skipped with a warning, here and when the game
## reads them. Tile cards are checked against the hand cards taken here,
## or else the ones read from dirs.
static func accept(downloads: Dictionary[String, PackedByteArray], dirs: Array[String] = CardRules.DIRS) -> Dictionary[String, PackedByteArray]:
	var taken: Dictionary[String, PackedByteArray] = {}
	var hand_table: CsvTable = null
	if downloads.has(CardRules.HAND_FILE):
		var table := _read(CardRules.HAND_FILE, downloads[CardRules.HAND_FILE])
		if table != null and not CardRules.from_tables(table, null).hand.is_empty():
			taken[CardRules.HAND_FILE] = downloads[CardRules.HAND_FILE]
			hand_table = table
		elif table != null:
			push_warning("Downloaded %s not taken: no good hand card" % CardRules.HAND_FILE)
	if downloads.has(CardRules.TILE_FILE):
		var table := _read(CardRules.TILE_FILE, downloads[CardRules.TILE_FILE])
		if hand_table == null:
			hand_table = CsvTable.load_last(dirs, CardRules.HAND_FILE)
		if table != null and not CardRules.from_tables(hand_table, table).decks.is_empty():
			taken[CardRules.TILE_FILE] = downloads[CardRules.TILE_FILE]
		elif table != null:
			push_warning("Downloaded %s not taken: no good card" % CardRules.TILE_FILE)
	return taken


## The table of a downloaded file, or null (with a warning) when it is not
## a CSV with the columns of that file, like a web page sent instead
static func _read(file: String, bytes: PackedByteArray) -> CsvTable:
	var table := CsvTable.from_bytes(bytes, "downloaded " + file)
	for column: String in COLUMNS[file]:
		if not table.has_column(column):
			push_warning("Downloaded %s not taken: no '%s' column" % [file, column])
			return null
	return table
