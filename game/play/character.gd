## Someone a player can be, or take along as a companion: a member of the
## family from content/personajes.json (or the private list).
class_name Character
extends RefCounted

## Unique in the list, like "rosa"; also the name of their photo
var id: String
## Name shown in the game
var name: String
## abuela, abuelo, hijo, nieto or otro
var role: String
## Id of their partner, or empty
var partner: String
## Ids of their parents
var parents: Array[String] = []
## Place among their siblings, from 1; 0 when not given
var order: int
## Free text for whoever has no role in the family tree, like "hermana de Rosa"
var relation: String
## Whether the words that name them take the feminine form; from "genero"
## ("f" or "m"), masculine when missing
var feminine := false


## A character from an entry of the list (Spanish keys), or null when it has
## no id or no name
static func from_entry(entry: Variant) -> Character:
	if not entry is Dictionary:
		return null
	var data := entry as Dictionary
	var character := Character.new()
	character.id = str(data.get("id", "")).strip_edges()
	character.name = str(data.get("nombre", "")).strip_edges()
	if character.id.is_empty() or character.name.is_empty():
		return null
	character.role = str(data.get("rol", ""))
	character.partner = str(data.get("pareja", ""))
	var listed: Variant = data.get("padres", [])
	if listed is Array:
		for parent: Variant in listed:
			character.parents.append(str(parent))
	character.order = int(data.get("orden", 0))
	character.relation = str(data.get("relacion", ""))
	character.feminine = str(data.get("genero", "")).strip_edges().to_lower().begins_with("f")
	return character


## Path of their photo in a folder (<id>.png, .jpg...), or empty
func face_path(dir: String = Faces.DIR) -> String:
	for extension in Faces.EXTENSIONS:
		var path := "%s/%s.%s" % [dir, id, extension]
		if ResourceLoader.exists(path):
			return path
	return ""
