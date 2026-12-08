## Turns (lon, lat) points into map pixels, north up. Longitude is shortened
## by the cosine of the middle latitude, so a km measures the same in x and y.
class_name MapProjection
extends RefCounted

## Km in one degree of latitude
const KM_PER_DEGREE := 111.32
## Map pixels in one km, before any camera zoom
const PIXELS_PER_KM := 10.0

## The (lon, lat) drawn at the map's (0, 0)
var origin: Vector2
## Cosine of the origin's latitude
var lon_scale: float = 1.0


## A projection centered on the box around these points
static func centered_on(points: PackedVector2Array) -> MapProjection:
	var projection := MapProjection.new()
	if points.is_empty():
		return projection
	var box := Rect2(points[0], Vector2.ZERO)
	for point in points:
		box = box.expand(point)
	projection.origin = box.get_center()
	projection.lon_scale = cos(deg_to_rad(projection.origin.y))
	return projection


## A projection centered on the roads of these routes
static func for_routes(routes: Array[RoutePath]) -> MapProjection:
	var points := PackedVector2Array()
	for route in routes:
		points.append_array(route.points)
	return centered_on(points)


## Map pixel of a (lon, lat) point
func to_map(lon_lat: Vector2) -> Vector2:
	var scale := KM_PER_DEGREE * PIXELS_PER_KM
	return Vector2((lon_lat.x - origin.x) * lon_scale * scale, -(lon_lat.y - origin.y) * scale)


## Map pixels of many (lon, lat) points
func to_map_all(points: PackedVector2Array) -> PackedVector2Array:
	var mapped := PackedVector2Array()
	mapped.resize(points.size())
	for i in points.size():
		mapped[i] = to_map(points[i])
	return mapped


## The box around these points, in map pixels
func bounds(points: PackedVector2Array) -> Rect2:
	if points.is_empty():
		return Rect2()
	var box := Rect2(to_map(points[0]), Vector2.ZERO)
	for point in points:
		box = box.expand(to_map(point))
	return box
