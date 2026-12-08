## Entry scene: the game box cover, with buttons to play and to look at the map.
class_name Main
extends Control

## Scene the map button opens
const MAP_SCENE := "res://game/map/map_view.tscn"
## Scene the play button opens
const SETUP_SCENE := "res://game/play/setup_view.tscn"


func _ready() -> void:
	(%PlayButton as Button).pressed.connect(_on_play_pressed)
	(%MapButton as Button).pressed.connect(_on_map_pressed)
	GoBack.attach(self, get_tree().quit)


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(SETUP_SCENE)


func _on_map_pressed() -> void:
	get_tree().change_scene_to_file(MAP_SCENE)
