## Entry scene. For now a placeholder title screen with a button to the map;
## the route choice and the game come in later steps (docs/PLAN.md).
class_name Main
extends Control

## Shown under the title until the real menu exists
const SUBTITLE := "Zona Norte - Pinamar, ida y vuelta"
## Scene the map button opens
const MAP_SCENE := "res://game/map/map_view.tscn"


func _ready() -> void:
	(%Subtitle as Label).text = SUBTITLE
	(%MapButton as Button).pressed.connect(_on_map_pressed)


func _on_map_pressed() -> void:
	get_tree().change_scene_to_file(MAP_SCENE)
