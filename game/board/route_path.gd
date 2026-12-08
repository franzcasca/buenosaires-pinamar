## A route's real shape from OpenStreetMap, measured in route km.
## Loads content/routes/<id>.json and gives the point (lon, lat) at any km,
## so board tiles always fall on the drawn road.
class_name RoutePath
extends RefCounted

## Folder with the route files
const ROUTES_DIR := "res://content/routes"

## Like "ruta2"
var id: String
## Like "Ruta 2"
var name: String
## Length of the trip, as measured by the research
var total_km: float
## Real stops, sorted by km
var stops: Array[RouteStop] = []
## Real places along the road that name filler tiles, sorted by km: from
## "places", where an entry is a place of its own (id, name, kind, km) or
## {"stop": id}, a stop of this file
var places: Array[RouteStop] = []
## Gravel stretches: x is the first km, y the last
var gravel: Array[Vector2] = []
## Road points as (lon, lat)
var points: PackedVector2Array = PackedVector2Array()
## OpenStreetMap credit, shown on the map
var attribution: String
## Region number to its name, like 5: "Pinamar"
var region_names: Dictionary[int, String] = {}

## Km of each point in points, scaled so the last one is total_km
var _point_km: PackedFloat64Array = PackedFloat64Array()


## Loads a route by id, like "ruta2". Returns null (and reports why) on error.
static func load_route(route_id: String) -> RoutePath:
	return load_file("%s/%s.json" % [ROUTES_DIR, route_id])


## Loads a route file. Returns null (and reports why) on error.
static func load_file(path: String) -> RoutePath:
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		push_error("Route file missing or empty: %s" % path)
		return null
	var data: Variant = JSON.parse_string(text)
	if not data is Dictionary:
		push_error("Route file is not a JSON object: %s" % path)
		return null
	return from_dict(data as Dictionary)


## Builds a route from its parsed JSON. Returns null on error.
static func from_dict(data: Dictionary) -> RoutePath:
	var route := RoutePath.new()
	route.id = str(data.get("id", ""))
	route.name = str(data.get("name", ""))
	route.total_km = float(data.get("total_km", 0.0))
	var credit: Variant = data.get("attribution", {})
	if credit is Dictionary:
		route.attribution = str((credit as Dictionary).get("text", ""))
	for stop_data: Variant in data.get("stops", []):
		if stop_data is Dictionary:
			route.stops.append(RouteStop.from_dict(stop_data as Dictionary))
	route.stops.sort_custom(func(a: RouteStop, b: RouteStop) -> bool: return a.km < b.km)
	for place_data: Variant in data.get("places", []):
		if not place_data is Dictionary:
			continue
		var entry := place_data as Dictionary
		var place: RouteStop = route.find_stop(str(entry["stop"])) if entry.has("stop") else RouteStop.from_dict(entry)
		if place == null or place.id.is_empty() or place.name.is_empty() or place.km <= 0.0:
			push_warning("Route '%s': place skipped, needs a known stop or an id, a name and a km: %s" % [route.id, JSON.stringify(entry)])
			continue
		route.places.append(place)
	route.places.sort_custom(func(a: RouteStop, b: RouteStop) -> bool: return a.km < b.km)
	for region: Variant in data.get("regions", []):
		if region is Dictionary:
			route.region_names[int((region as Dictionary).get("id", 0))] = str((region as Dictionary).get("name", ""))
	for segment: Variant in data.get("segments", []):
		if segment is Dictionary and str((segment as Dictionary).get("surface", "")) == "ripio":
			var seg := segment as Dictionary
			route.gravel.append(Vector2(float(seg.get("from_km", 0.0)), float(seg.get("to_km", 0.0))))
	var geometry: Variant = data.get("geometry", {})
	if geometry is Dictionary:
		for coord: Variant in (geometry as Dictionary).get("coordinates", []):
			if coord is Array and (coord as Array).size() >= 2:
				route.points.append(Vector2(float(coord[0]), float(coord[1])))
	if route.id.is_empty() or route.total_km <= 0.0 or route.points.size() < 2:
		push_error("Route '%s' needs an id, total_km and a geometry" % route.id)
		return null
	route._measure()
	return route


## The stop with this id, or null
func find_stop(stop_id: String) -> RouteStop:
	for stop in stops:
		if stop.id == stop_id:
			return stop
	return null


## Region of a km: the region of the last stop at or before it
func region_at_km(km: float) -> int:
	var region := stops[0].region if not stops.is_empty() else 0
	for stop in stops:
		if stop.km > km:
			break
		region = stop.region
	return region


## Whether a km falls on a gravel stretch
func is_gravel(km: float) -> bool:
	for stretch in gravel:
		if km >= stretch.x and km <= stretch.y:
			return true
	return false


## Point (lon, lat) on the road at a km, clamped to the route
func position_at_km(km: float) -> Vector2:
	if km <= 0.0:
		return points[0]
	if km >= total_km:
		return points[points.size() - 1]
	var high := _point_km.bsearch(km)
	var low := high - 1
	var span := _point_km[high] - _point_km[low]
	var weight := (km - _point_km[low]) / span if span > 0.0 else 0.0
	return points[low].lerp(points[high], weight)


## The road from one km to another, as (lon, lat) points, both ends included
func points_between(from_km: float, to_km: float) -> PackedVector2Array:
	var result := PackedVector2Array([position_at_km(from_km)])
	for i in points.size():
		if _point_km[i] > from_km and _point_km[i] < to_km:
			result.append(points[i])
	result.append(position_at_km(to_km))
	return result


## Fills _point_km with the length along the line, scaled to total_km.
## Longitude is shortened by the cosine of the latitude so both axes are
## roughly the same unit.
func _measure() -> void:
	_point_km.resize(points.size())
	_point_km[0] = 0.0
	var length := 0.0
	for i in range(1, points.size()):
		var a := points[i - 1]
		var b := points[i]
		var lat_scale := cos(deg_to_rad((a.y + b.y) * 0.5))
		length += Vector2((b.x - a.x) * lat_scale, b.y - a.y).length()
		_point_km[i] = length
	if length <= 0.0:
		return
	for i in points.size():
		_point_km[i] = _point_km[i] / length * total_km
