## The window of "Tengo una idea": the idea, who has it, "Enviar" and
## "Cancelar". It sits at the top of the screen so the phone's keyboard
## doesn't cover it. "Cancelar" (and back) clears the idea and closes it.
class_name IdeaPanel
extends ColorRect

## "Enviar" with an idea and its author (a character id)
signal sent(text: String, author: String)

## First entry of the author list, picked when nobody is
const NOBODY := "¿Quién sos?"


func _ready() -> void:
	visible = false
	(%IdeaText as TextEdit).text_changed.connect(_refresh)
	(%Author as OptionButton).item_selected.connect(func(_index: int) -> void: _refresh())
	(%Send as Button).pressed.connect(send)
	(%Cancel as Button).pressed.connect(cancel)
	_refresh()


## Opens with these characters to pick the author from, p_author_id picked
## (nobody when it isn't one of them)
func open(characters: Array[Character], p_author_id: String) -> void:
	var list := %Author as OptionButton
	list.clear()
	list.add_item(NOBODY)
	list.set_item_metadata(0, "")
	for character in characters:
		list.add_item(character.name)
		list.set_item_metadata(list.item_count - 1, character.id)
		if character.id == p_author_id:
			list.select(list.item_count - 1)
	visible = true
	_refresh()
	(%IdeaText as TextEdit).grab_focus()


## The idea written, without spaces around it
func idea() -> String:
	return (%IdeaText as TextEdit).text.strip_edges()


## Id of the author picked, or empty
func author_id() -> String:
	var list := %Author as OptionButton
	if list.selected < 0:
		return ""
	return str(list.get_item_metadata(list.selected))


## Sends the idea (with its author) and closes, if both are there
func send() -> void:
	if idea().is_empty() or author_id().is_empty():
		return
	sent.emit(idea(), author_id())
	cancel()


## Clears the idea and closes
func cancel() -> void:
	(%IdeaText as TextEdit).text = ""
	visible = false
	_refresh()


func _refresh() -> void:
	(%Send as Button).disabled = idea().is_empty() or author_id().is_empty()
