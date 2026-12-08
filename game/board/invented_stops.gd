## Invented stops: extra tiles added as data, without touching code.
## Each JSON file in content/paradas (and content/private/paradas) holds
## {"stops": [...]}, each stop with name, route (an id or a list of ids), km,
## and optionally type (stop by default), wheel and id. A stop with a mistake
## is reported with a warning and skipped.
class_name InventedStops
extends RefCounted

## Folders read by default, in order
const DIRS: Array[String] = ["res://content/paradas", "res://content/private/paradas"]
## Types an invented stop may have
const TYPES: Array[String] = [BoardTile.ROAD, BoardTile.STOP, BoardTile.MANDATORY_STOP]


## The invented stops of a route found in the JSON files of these folders.
## Missing folders are fine.
static func load_dirs(dirs: Array[String], route: RoutePath) -> Array[BoardAnchor]:
	var anchors: Array[BoardAnchor] = []
	for dir in dirs:
		if not DirAccess.dir_exists_absolute(dir):
			continue
		var files := Array(DirAccess.get_files_at(dir))
		files.sort()
		for file: String in files:
			if file.get_extension().to_lower() == "json":
				anchors.append_array(load_file(dir.path_join(file), route))
	return anchors


## The invented stops of a route in one file
static func load_file(path: String, route: RoutePath) -> Array[BoardAnchor]:
	var anchors: Array[BoardAnchor] = []
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		push_warning("Invented stops skipped: %s, line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return anchors
	var data: Variant = json.data
	if not data is Dictionary or not (data as Dictionary).get("stops") is Array:
		push_warning("Invented stops skipped: %s is not a JSON object with a 'stops' list" % path)
		return anchors
	var number := 0
	for entry: Variant in (data as Dictionary)["stops"]:
		number += 1
		var anchor := from_dict(entry, route, "%s, stop %d" % [path, number])
		if anchor != null:
			anchors.append(anchor)
	return anchors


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
