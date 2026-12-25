extends RefCounted
## The one look of every menu button and label: wood and paper, and a plain outline round what is picked.

const Ui = preload("res://scripts/ui_art.gd")

static var _theme: Theme


static func _wood(tex: Texture2D, margin: int, pad: float) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.set_texture_margin_all(margin)
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	sb.set_content_margin_all(pad)
	return sb


## The small wooden button, plain or light, for things drawn by hand (the switch).
static func tab_box(light: bool) -> StyleBoxTexture:
	return _wood(Ui.TAB_ON if light else Ui.TAB, 8, 8)


static func outline(col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = col
	sb.set_border_width_all(3)
	sb.set_expand_margin_all(4)
	return sb


static func frame() -> StyleBoxTexture:
	return _wood(Ui.FRAME, 20, 14)


static func paper() -> StyleBoxTexture:
	return _wood(Ui.PAPER, 8, 14)


static func get_theme() -> Theme:
	if _theme != null:
		return _theme
	_theme = Theme.new()
	_theme.default_font_size = 16
	for type in ["Button"]:
		_theme.set_stylebox("normal", type, _wood(Ui.TAB, 8, 8))
		for look in ["hover", "pressed", "hover_pressed"]:
			_theme.set_stylebox(look, type, _wood(Ui.TAB_ON, 8, 8))
		var off := _wood(Ui.TAB, 8, 8)
		off.modulate_color = Color(1, 1, 1, 0.45)
		_theme.set_stylebox("disabled", type, off)
		_theme.set_stylebox("focus", type, outline(Ui.INK))
		_theme.set_color("font_color", type, Ui.LIGHT)
		_theme.set_color("font_focus_color", type, Ui.LIGHT)
		_theme.set_color("font_disabled_color", type, Ui.LIGHT)
		for c in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			_theme.set_color(c, type, Ui.INK)
	_theme.set_color("font_color", "Label", Ui.INK)
	return _theme
