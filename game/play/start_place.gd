## A place in Zona Norte where a family leaves from, from
## content/routes/partidas.json. It only changes where the car is drawn on the
## start tile.
class_name StartPlace
extends RefCounted

## Start places file
const PATH := "res://content/routes/partidas.json"

## Unique id, like "martinez"
var id: String
## Name shown in the game
var name: String
## Where it is, as (lon, lat)
var pos: Vector2
## Whether it is chosen when nobody picks
var is_default: bool


## Every start place, default first
static func load_all(path: String = PATH) -> Array[StartPlace]:
	var places: Array[StartPlace] = []
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary:
		push_error("Start places missing or not a JSON object: %s" % path)
		return places
	for entry: Variant in (data as Dictionary).get("starts", []):
		if not entry is Dictionary:
			continue
		var values := entry as Dictionary
		var place := StartPlace.new()
		place.id = str(values.get("id", ""))
		place.name = str(values.get("name", place.id))
		place.is_default = bool(values.get("default", false))
		var coords: Variant = values.get("pos", [])
		if coords is Array and (coords as Array).size() >= 2:
			place.pos = Vector2(float(coords[0]), float(coords[1]))
		if place.id.is_empty():
			push_warning("A start place without id in %s" % path)
			continue
		places.append(place)
	places.sort_custom(func(a: StartPlace, b: StartPlace) -> bool: return a.is_default and not b.is_default)
	return places


## The place with this id in a list, or null
static func find(places: Array[StartPlace], place_id: String) -> StartPlace:
	for place in places:
		if place.id == place_id:
			return place
	return null
