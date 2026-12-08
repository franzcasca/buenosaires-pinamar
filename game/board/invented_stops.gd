## Invented stops: extra tiles added as data, without touching code.
## Each CSV file in content/paradas (and content/private/paradas) has one
## stop per row: nombre, ruta (ruta2, ruta11 or "las dos"), km, and
## optionally tipo (parada by default, camino or obligatoria), lista (the
## cards it draws, like nafta) and id. A stop with a mistake is reported
## with a warning and skipped.
class_name InventedStops
extends RefCounted

## Folders read by default, in order
const DIRS: Array[String] = ["res://content/paradas", "res://content/private/paradas"]
## Types an invented stop may have
const TYPES: Array[String] = [BoardTile.ROAD, BoardTile.STOP, BoardTile.MANDATORY_STOP]
## Words of 'tipo' to TYPES
const TYPE_WORDS: Dictionary[String, String] = {
	"parada": BoardTile.STOP, "camino": BoardTile.ROAD,
	"obligatoria": BoardTile.MANDATORY_STOP, "parada_obligatoria": BoardTile.MANDATORY_STOP,
}
## Words of 'ruta' (without spaces or "_") to route ids
const ROUTE_WORDS: Dictionary[String, Array] = {
	"ruta2": ["ruta2"], "2": ["ruta2"], "ruta11": ["ruta11"], "11": ["ruta11"],
	"lasdos": ["ruta2", "ruta11"], "ambas": ["ruta2", "ruta11"],
}
## Columns every file needs
const COLUMNS: Array[String] = ["nombre", "ruta", "km"]


## The invented stops of a route found in the CSV files of these folders.
## Missing folders are fine.
static func load_dirs(dirs: Array[String], route: RoutePath) -> Array[BoardAnchor]:
	var anchors: Array[BoardAnchor] = []
	for dir in dirs:
		if not DirAccess.dir_exists_absolute(dir):
			continue
		var files := Array(DirAccess.get_files_at(dir))
		files.sort()
		for file: String in files:
			if file.get_extension().to_lower() == "csv":
				anchors.append_array(load_file(dir.path_join(file), route))
	return anchors


## The invented stops of a route in one file
static func load_file(path: String, route: RoutePath) -> Array[BoardAnchor]:
	var anchors: Array[BoardAnchor] = []
	var table := CsvTable.load_file(path)
	for column in COLUMNS:
		if table == null or not table.has_column(column):
			push_warning("Invented stops skipped: %s needs the columns %s" % [path, ", ".join(PackedStringArray(COLUMNS))])
			return anchors
	for index in table.rows.size():
		var anchor := from_dict(_entry(table.rows[index]), route, table.place(index))
		if anchor != null:
			anchors.append(anchor)
	return anchors


## The entry from_dict reads, from a row of a CSV file
static func _entry(row: Dictionary) -> Dictionary:
	var entry := {"name": str(row.get("nombre", ""))}
	var route_word := CsvTable.to_word(str(row.get("ruta", ""))).replace("_", "")
	entry["route"] = ROUTE_WORDS.get(route_word, [route_word])
	var km := CsvTable.to_number(str(row.get("km", "")), NAN)
	if not is_nan(km):
		entry["km"] = km
	var type_word := CsvTable.to_word(str(row.get("tipo", "")))
	if not type_word.is_empty():
		entry["type"] = TYPE_WORDS.get(type_word, type_word)
	entry["wheel"] = CsvTable.to_word(str(row.get("lista", "")))
	var id := CsvTable.to_word(str(row.get("id", "")))
	if not id.is_empty():
		entry["id"] = id
	return entry


## The anchor of one invented stop for a route, or null when it is for
## another route or has a mistake (reported as a warning naming source)
static func from_dict(entry: Variant, route: RoutePath, source: String) -> BoardAnchor:
	if not entry is Dictionary:
		push_warning("Invented stop skipped (%s): not an object" % source)
		return null
	var data := entry as Dictionary
	var routes: Array[String] = []
	var route_data: Variant = data.get("route", "")
	if route_data is Array:
		for item: Variant in route_data:
			routes.append(str(item))
	else:
		routes.append(str(route_data))
	for route_id in routes:
		if route_id not in ["ruta2", "ruta11"]:
			push_warning("Invented stop skipped (%s): unknown route '%s' (ruta2 or ruta11)" % [source, route_id])
			return null
	if route.id not in routes:
		return null
	var km: Variant = data.get("km")
	if not (km is float or km is int) or float(km) <= 0.0 or float(km) >= route.total_km:
		push_warning("Invented stop skipped (%s): km must be a number between 0 and %.1f" % [source, route.total_km])
		return null
	var anchor := BoardAnchor.new()
	anchor.name = str(data.get("name", "")).strip_edges()
	anchor.id = str(data.get("id", anchor.name.to_lower().replace(" ", "_")))
	anchor.km = float(km)
	anchor.region = route.region_at_km(anchor.km)
	anchor.type = str(data.get("type", BoardTile.STOP))
	anchor.wheel = str(data.get("wheel", ""))
	anchor.invented = true
	var problem := anchor.check()
	if problem.is_empty() and anchor.type not in TYPES:
		problem = "type must be one of %s" % ", ".join(PackedStringArray(TYPES))
	if problem.is_empty() and route.find_stop(anchor.id) != null:
		problem = "id '%s' is taken by a real stop" % anchor.id
	if not problem.is_empty():
		push_warning("Invented stop skipped (%s): %s" % [source, problem])
		return null
	return anchor
