extends RefCounted
## "Text and menu size": how much the HUD layer and the menus are blown up. Never how much island you see.

const Settings = preload("res://scripts/settings.gd")

## The lowest window a size still fits, in real pixels.
const NEEDS := {100: 0, 125: 600, 150: 720}


static func fits(percent: int, window_height: int) -> bool:
	return window_height >= NEEDS.get(percent, 0)


static func factor(window_height := -1) -> float:
	if window_height < 0:
		window_height = DisplayServer.window_get_size().y if Settings.windows else 1 << 20
	var want: int = Settings.get_value("access.ui_scale")
	while want > 100 and not fits(want, window_height):
		want -= 25
	return want / 100.0


## Blow `layer` up by `f` and give `root` the room that is left, in its own units.
static func fit(layer: CanvasLayer, root: Control, f: float) -> void:
	if layer.scale.x != f:
		layer.scale = Vector2(f, f)
	var room := (root.get_viewport_rect().size / f).floor()
	if root.size != room:
		root.position = Vector2.ZERO
		root.size = room
