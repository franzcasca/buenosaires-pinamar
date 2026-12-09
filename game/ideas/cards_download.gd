## Downloads the family's cards when the game opens: the Tarjetas and
## Cartas tabs of the sheet, published on the web as CSV. A file that
## reads well replaces the copy in user://contenido, which the next match
## uses (CardRules.DIRS). Without signal, or when what comes is wrong, the
## last copy stays; without one, the cards the game carries.
class_name CardsDownload
extends Node

## Every file came or gave up; saved are the files that replaced the copy
signal finished(saved: Array[String])

## Columns a downloaded file must have to be taken
const COLUMNS: Dictionary[String, Array] = {
	CardRules.HAND_FILE: ["id", "nombre"],
	CardRules.TILE_FILE: ["lista", "texto"],
}
## Key in content/private/ideas.json of the link of each file
const LINK_KEYS: Dictionary[String, String] = {
	CardRules.HAND_FILE: "cartas",
	CardRules.TILE_FILE: "tarjetas",
}
## Seconds before giving up on a file (the saved copy stays)
const TIMEOUT := 10.0

## File name to the address it is downloaded from
var links: Dictionary[String, String] = {}
## Where the files taken are saved (tests point it elsewhere)
var folder := CardRules.DOWNLOADED
## Folders whose hand cards check the tile cards when no good hand cards
## come
var dirs: Array[String] = CardRules.DIRS
## Does the GET: (url: String, done: Callable(result: int, code: int,
## body: PackedByteArray)) -> void. By default, HTTPRequest.
var transport: Callable

## Whether the game already started its download
static var _started := false

## File name to the bytes that came
var _downloads: Dictionary[String, PackedByteArray] = {}
var _waiting := 0


## Downloads the family's cards once per run of the game, hanging from the
## root so it outlives screens. Null when it does not: without a screen
## (tests, smoke test), already done, or without links.
static func start(tree: SceneTree) -> CardsDownload:
	if _started or DisplayServer.get_name() == "headless":
		return null
	var found := read_links()
	if found.is_empty():
		return null
	_started = true
	var download := CardsDownload.new()
	download.name = "CardsDownload"
	download.links = found
	tree.root.add_child.call_deferred(download)
	return download


## The links of the files in this file (git ignores it): file name to its
## address, only those that are there
static func read_links(path: String = IdeaConfig.PATH) -> Dictionary[String, String]:
	var found: Dictionary[String, String] = {}
	if not FileAccess.file_exists(path):
		return found
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary:
		return found
	for file in LINK_KEYS:
		var link := str((data as Dictionary).get(LINK_KEYS[file], "")).strip_edges()
		if not link.is_empty():
			found[file] = link
	return found


func _ready() -> void:
	if links.is_empty():
		_finish()
		return
	_waiting = links.size()
	var get_file := transport if transport.is_valid() else _download
	for file in links:
		get_file.call(links[file], _on_done.bind(file))


func _on_done(result: int, code: int, body: PackedByteArray, file: String) -> void:
	if result == HTTPRequest.RESULT_SUCCESS and code == 200:
		_downloads[file] = body
	else:
		push_warning("%s not downloaded: result %d, code %d" % [file, result, code])
	_waiting -= 1
	if _waiting == 0:
		_finish()


## Saves the files taken and goes away
func _finish() -> void:
	var saved: Array[String] = []
	var taken := accept(_downloads, dirs)
	if not taken.is_empty():
		DirAccess.make_dir_recursive_absolute(folder)
	for file in taken:
		if _save(file, taken[file]):
			saved.append(file)
	finished.emit(saved)
	queue_free()


## Writes a file beside its place and then moves it there, so a cut never
## leaves half a file
func _save(file: String, bytes: PackedByteArray) -> bool:
	var path := folder.path_join(file)
	var temporary := path + ".tmp"
	var out := FileAccess.open(temporary, FileAccess.WRITE)
	if out == null:
		push_warning("%s not saved: %s" % [path, error_string(FileAccess.get_open_error())])
		return false
	out.store_buffer(bytes)
	out.close()
	var error := DirAccess.rename_absolute(temporary, path)
	if error != OK:
		push_warning("%s not saved: %s" % [path, error_string(error)])
		DirAccess.remove_absolute(temporary)
		return false
	return true


func _download(url: String, done: Callable) -> void:
	var request := HTTPRequest.new()
	request.timeout = TIMEOUT
	add_child(request)
	request.request_completed.connect(
		func(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
			request.queue_free()
			done.call(result, code, body))
	var error := request.request(url)
	if error != OK:
		request.queue_free()
		done.call(HTTPRequest.RESULT_REQUEST_FAILED, 0, PackedByteArray())


## The downloaded files (file name to its bytes) that may replace the
## copy: those that read as CSV with their columns and give at least one
## good card. Wrong rows are skipped with a warning, here and when the game
## reads them. Tile cards are checked against the hand cards taken here,
## or else the ones read from p_dirs.
static func accept(downloads: Dictionary[String, PackedByteArray], p_dirs: Array[String] = CardRules.DIRS) -> Dictionary[String, PackedByteArray]:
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
			hand_table = CsvTable.load_last(p_dirs, CardRules.HAND_FILE)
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
