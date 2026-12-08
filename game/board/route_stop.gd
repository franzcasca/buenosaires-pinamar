## A real place along a route, as listed in content/routes/*.json.
class_name RouteStop
extends RefCounted

## Unique within its route, like "atalaya"
var id: String
## Name shown in the game
var name: String
## What it is: start, town, toll, junction, mandatory_stop, grill, ...
var kind: String
## Distance from the start of the route
var km: float
## Region number (1 is Zona Norte, 5 is Pinamar)
var region: int
## Where it is, as (lon, lat), from OpenStreetMap
var pos: Vector2


## Builds a stop from its JSON dictionary
static func from_dict(data: Dictionary) -> RouteStop:
	var stop := RouteStop.new()
	stop.id = str(data.get("id", ""))
	stop.name = str(data.get("name", ""))
	stop.kind = str(data.get("kind", ""))
	stop.km = float(data.get("km", 0.0))
	stop.region = int(data.get("region", 0))
	var coords: Variant = data.get("pos", [])
	if coords is Array and (coords as Array).size() >= 2:
		stop.pos = Vector2(float(coords[0]), float(coords[1]))
	return stop
