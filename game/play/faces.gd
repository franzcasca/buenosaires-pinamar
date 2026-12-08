## The players' faces: family photos from content/private/caras/ (git
## ignores them), and a color for each player, shown alone when there is no
## photo.
class_name Faces
extends RefCounted

## Folder of the photos
const DIR := "res://content/private/caras"
## Photo file types
const EXTENSIONS: Array[String] = ["png", "jpg", "jpeg", "webp"]
## Each player's color, in turn order
const COLORS: Array[Color] = [
	Color(0.85, 0.1, 0.55),
	Color(0.1, 0.6, 0.6),
	Color(0.5, 0.3, 0.75),
	Color(0.35, 0.6, 0.1),
]
## Points of the drawn circle
const CIRCLE_POINTS := 40


## Paths of every photo in DIR, sorted
static func photos(dir: String = DIR) -> Array[String]:
	var found: Array[String] = []
	if not DirAccess.dir_exists_absolute(dir):
		return found
	for file in ResourceLoader.list_directory(dir):
		if file.get_extension().to_lower() in EXTENSIONS:
			found.append("%s/%s" % [dir, file])
	found.sort()
	return found


## The texture of a photo, or null when there is none or it fails to load
static func texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


## Color of the player at this turn position
static func color(index: int) -> Color:
	return COLORS[index % COLORS.size()]


## Draws a face on a canvas: the photo cut round (its middle square) or the
## color with the name's first letter, inside a ring
static func draw(canvas: CanvasItem, center: Vector2, radius: float, photo: Texture2D, fill: Color, letter: String, font: Font, ring_width: float) -> void:
	if photo == null:
		canvas.draw_circle(center, radius, fill)
		if not letter.is_empty() and font != null:
			var size := int(radius * 1.1)
			var text_size := font.get_string_size(letter, HORIZONTAL_ALIGNMENT_CENTER, -1, size)
			var baseline := center + Vector2(-text_size.x / 2.0, font.get_ascent(size) - text_size.y / 2.0)
			canvas.draw_string(font, baseline, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color.WHITE)
	else:
		var points := PackedVector2Array()
		var uvs := PackedVector2Array()
		var image_size := photo.get_size()
		var side := minf(image_size.x, image_size.y)
		var half := Vector2(side, side) / image_size / 2.0
		for i in CIRCLE_POINTS:
			var direction := Vector2.from_angle(TAU * i / CIRCLE_POINTS)
			points.append(center + direction * radius)
			uvs.append(Vector2(0.5, 0.5) + direction * half)
		canvas.draw_polygon(points, PackedColorArray([Color.WHITE]), uvs, photo)
	canvas.draw_arc(center, radius, 0.0, TAU, CIRCLE_POINTS, fill.darkened(0.3) if photo == null else fill, ring_width, true)
