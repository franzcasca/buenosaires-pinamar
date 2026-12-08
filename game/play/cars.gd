## The four car pieces a player can pick, one per player: their picture
## (game/play/cars/) and the color that goes with it, also behind the face.
class_name Cars
extends RefCounted

## Car ids, in the order the setup offers them
const IDS: Array[String] = ["red", "blue", "yellow", "green"]
## Name of each car, as players see it
const NAMES: Dictionary[String, String] = {
	"red": "Rojo",
	"blue": "Azul",
	"yellow": "Amarillo",
	"green": "Verde",
}
## Color of each car, taken from its picture
const COLORS: Dictionary[String, Color] = {
	"red": Color(0.86, 0.12, 0.08),
	"blue": Color(0.05, 0.42, 0.78),
	"yellow": Color(0.92, 0.68, 0.0),
	"green": Color(0.15, 0.58, 0.16),
}
## Folder of the pictures, one PNG per id
const DIR := "res://game/play/cars"


## Picture of a car, or null for an unknown id
static func texture(id: String) -> Texture2D:
	if id not in IDS:
		return null
	return load("%s/%s.png" % [DIR, id]) as Texture2D


## Color of a car; grey for an unknown id
static func color(id: String) -> Color:
	return COLORS.get(id, Color.GRAY)


## The first car not in taken, or empty when all four are
static func first_free(taken: Array[String]) -> String:
	for id in IDS:
		if id not in taken:
			return id
	return ""
