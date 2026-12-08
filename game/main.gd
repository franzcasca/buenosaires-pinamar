## Entry scene. For now a placeholder title screen; the route choice and the
## board come in later phases (docs/PLAN.md).
class_name Main
extends Control

## Shown under the title until the real menu exists
const SUBTITLE := "Zona Norte - Pinamar, ida y vuelta"


func _ready() -> void:
	(%Subtitle as Label).text = SUBTITLE
