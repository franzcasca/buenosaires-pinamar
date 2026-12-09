## Brief fade between blocks of the game (title, who travels, calendar,
## race, map): the screen darkens, the next scene loads and it lightens
## again. It lives under the root, so it outlasts the scene it replaces.
class_name ScreenFade
extends CanvasLayer

## Seconds the screen takes to darken, and the same again to lighten
const DURATION := 0.18
## Drawn above every screen and panel
const LAYER := 100

## What swaps the scene: takes the path and returns when the new scene is
## in. Tests replace it so they don't leave the test runner.
var switch: Callable = _switch

var _curtain: ColorRect
var _busy := false


## Goes to the scene at path with a fade. While a fade is running, it does
## nothing, so a double tap doesn't load the scene twice.
static func go(tree: SceneTree, path: String) -> void:
	var fade := tree.root.get_node_or_null("ScreenFade") as ScreenFade
	if fade == null:
		fade = ScreenFade.new()
		fade.name = "ScreenFade"
		tree.root.add_child(fade)
	fade.change_to(path)


func _init() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_curtain = ColorRect.new()
	_curtain.name = "Curtain"
	_curtain.color = Color.BLACK
	_curtain.modulate.a = 0.0
	_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_curtain.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_curtain)


## True while the screen is darkening, changing or lightening
func is_busy() -> bool:
	return _busy


## How dark the screen is, from 0 (clear) to 1 (black)
func darkness() -> float:
	return _curtain.modulate.a


## Darkens, swaps to the scene at path and lightens. Taps are blocked
## meanwhile.
func change_to(path: String) -> void:
	if _busy:
		return
	_busy = true
	_curtain.mouse_filter = Control.MOUSE_FILTER_STOP
	var dark := create_tween()
	dark.tween_property(_curtain, "modulate:a", 1.0, DURATION)
	await dark.finished
	await switch.call(path)
	var light := create_tween()
	light.tween_property(_curtain, "modulate:a", 0.0, DURATION)
	await light.finished
	_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false


func _switch(path: String) -> void:
	var tree := get_tree()
	if tree.change_scene_to_file(path) == OK:
		await tree.scene_changed
