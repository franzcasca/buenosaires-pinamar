## Entry scene: the game box cover, with buttons to play and to look at the map.
class_name Main
extends Control

## Scene the map button opens
const MAP_SCENE := "res://game/map/map_view.tscn"
## Scene the play button opens
const SETUP_SCENE := "res://game/play/setup_view.tscn"
## Where the box ends and the table's wood starts, as a fraction of the
## cover image's height. The buttons go below it so they don't hide the art.
const COVER_WOOD_TOP := 0.922
## Where the table's wood ends at the bottom of the cover image.
const COVER_WOOD_BOTTOM := 0.998


func _ready() -> void:
	(%PlayButton as Button).pressed.connect(_on_play_pressed)
	(%MapButton as Button).pressed.connect(_on_map_pressed)
	GoBack.attach(self, get_tree().quit)
	resized.connect(_place_buttons)
	_place_buttons()
	_send_waiting_ideas()
	CardsDownload.start(get_tree())


## Ideas saved without signal go as the game opens (only if the family's
## form is there and something is waiting)
func _send_waiting_ideas() -> void:
	var config := IdeaConfig.load_from()
	if config != null and FileAccess.file_exists(IdeaSender.QUEUE_PATH):
		IdeaSender.shared(get_tree(), config)


## The rectangle where the cover image is drawn, inside this control.
func cover_rect() -> Rect2:
	var texture_size := (%Cover as TextureRect).texture.get_size()
	var scale_factor := minf(size.x / texture_size.x, size.y / texture_size.y)
	var drawn := texture_size * scale_factor
	return Rect2((size - drawn) / 2.0, drawn)


## Centers the row of buttons on the wood strip under the box.
func _place_buttons() -> void:
	var buttons := %Buttons as Control
	var cover := cover_rect()
	var wood_middle := cover.position.y \
			+ cover.size.y * (COVER_WOOD_TOP + COVER_WOOD_BOTTOM) / 2.0
	var height := buttons.get_combined_minimum_size().y
	buttons.position = Vector2(0.0, wood_middle - height / 2.0)
	buttons.size = Vector2(size.x, height)


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(SETUP_SCENE)


func _on_map_pressed() -> void:
	get_tree().change_scene_to_file(MAP_SCENE)
