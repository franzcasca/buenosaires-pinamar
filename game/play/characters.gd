## The list of characters: the family in content/private/personajes.json
## (git ignores it) or, without it, the generic family of
## content/personajes.json. An entry without id or name, or with an id
## already listed, is reported and skipped.
class_name Characters
extends RefCounted

## The generic family, in the repo
const PATH := "res://content/personajes.json"
## The real family, kept out of the repo
const PRIVATE_PATH := "res://content/private/personajes.json"


## The characters of the private list when it has any, else the generic ones
static func load_all(paths: Array[String] = [PRIVATE_PATH, PATH]) -> Array[Character]:
	for path in paths:
		if not FileAccess.file_exists(path):
			continue
		var found := load_file(path)
		if not found.is_empty():
			return found
	push_error("No characters in %s" % ", ".join(PackedStringArray(paths)))
	return []


## The characters of one file, in its order; empty when it is broken
static func load_file(path: String) -> Array[Character]:
	var found: Array[Character] = []
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or not (data as Dictionary).get("personajes") is Array:
		push_warning("Characters skipped: %s has no 'personajes' list" % path)
		return found
	var ids: Array[String] = []
	for entry: Variant in (data as Dictionary)["personajes"]:
		var character := Character.from_entry(entry)
		if character == null:
			push_warning("Character skipped in %s: needs 'id' and 'nombre'" % path)
			continue
		if character.id in ids:
			push_warning("Character skipped in %s: id '%s' is repeated" % [path, character.id])
			continue
		ids.append(character.id)
		found.append(character)
	return found


## The character with this id, or null
static func find(list: Array[Character], id: String) -> Character:
	for character in list:
		if character.id == id:
			return character
	return null
