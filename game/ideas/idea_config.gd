## Where "Tengo una idea" sends ideas: a Google Form filled from the game,
## read from content/private/ideas.json (git ignores it). Without that file
## the button does not show.
class_name IdeaConfig
extends RefCounted

## The family's form, kept out of the repo
const PATH := "res://content/private/ideas.json"

## Address of the form (its formResponse page)
var form: String
## Field of the form for the idea, like "entry.123"
var idea_entry: String
## Field of the form for its author
var author_entry: String
## Id of the sheet the answers land on
var sheet: String


## The form of this file, or null when there is none or it lacks the form or
## one of its two fields
static func load_from(path: String = PATH) -> IdeaConfig:
	if not FileAccess.file_exists(path):
		return null
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary:
		push_warning("Ideas off: %s is not a JSON object" % path)
		return null
	var entry := data as Dictionary
	var config := IdeaConfig.new()
	config.form = str(entry.get("form", "")).strip_edges()
	config.idea_entry = str(entry.get("idea", "")).strip_edges()
	config.author_entry = str(entry.get("autor", "")).strip_edges()
	config.sheet = str(entry.get("planilla", "")).strip_edges()
	if config.form.is_empty() or config.idea_entry.is_empty() or config.author_entry.is_empty():
		push_warning("Ideas off: %s needs 'form', 'idea' and 'autor'" % path)
		return null
	return config
