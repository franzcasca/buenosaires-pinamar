## Listens for "back": the Android back button or gesture, and Escape on a
## PC. Each screen adds one with what back does there; while there is one,
## back no longer closes the game by itself.
class_name GoBack
extends Node

## What back does on the screen that added this node
var action: Callable


## Adds a listener to the given screen that calls p_action on back
static func attach(screen: Node, p_action: Callable) -> GoBack:
	var node := GoBack.new()
	node.name = "GoBack"
	node.action = p_action
	screen.add_child(node)
	return node


func _ready() -> void:
	get_tree().set_quit_on_go_back(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		request()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		request()


## Does what back does on this screen
func request() -> void:
	if action.is_valid():
		action.call()
