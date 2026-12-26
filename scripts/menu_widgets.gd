extends RefCounted
## The pieces the title menu, the settings window and the Esc menu share: hanging driftwood planks and their
## ropes, pixel-letter text, the on/off switch, the < value > box and the dark key caps. All real buttons.

const W = preload("res://scripts/menu_widgets.gd")
const Pix = preload("res://scripts/pix.gd")
const Ui = preload("res://scripts/ui_art.gd")
const UiTheme = preload("res://scripts/ui_theme.gd")
const DRIFT := preload("res://art/ui/drift.png")
const DRIFT_HOT := preload("res://art/ui/drift_hot.png")
const ROPE := preload("res://art/ui/rope.png")

const INK := Color("3b2f2f")
const SOFT := Color("7a6450")
const HEAD := Color("8a4a22")
const LIGHT := Color("f0e2c4")
const GOLD := Color("d9962e")
const FIELD := Color("f0e2c4")
const FIELD_RIM := Color("7a5236")


static func drift(hot: bool) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = DRIFT_HOT if hot else DRIFT
	sb.texture_margin_left = 48
	sb.texture_margin_right = 48
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	return sb


static func rope(ci: CanvasItem, x: float, from: float, to: float) -> void:
	ci.draw_texture_rect(ROPE, Rect2(x, from, 8.0, to - from), true)


## Pixel letters, or the normal font when a letter is missing. `at` is the top left of a 24 unit line.
static func write(ci: CanvasItem, at: Vector2, text: String, col: Color, edge := false) -> void:
	if Pix.has(text):
		Pix.draw(ci, at, text, col, edge)
	else:
		ci.draw_string(ThemeDB.fallback_font, at + Vector2(0, 19), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, col)


static func text_width(text: String) -> float:
	if Pix.has(text):
		return Pix.width(text)
	return ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x


static func wrapped(text: String, limit: float) -> Array:
	if Pix.has(text):
		return Pix.lines(text, limit)
	var out := [""]
	for word in text.split(" "):
		var both: String = word if out[-1] == "" else out[-1] + " " + word
		if text_width(both) <= limit or out[-1] == "":
			out[-1] = both
		else:
			out.append(word)
	return out


class Text extends Control:
	## A line, or wrapped lines, of pixel letters. `k` blows the letters up.
	var text := "": set = set_text
	var col: Color
	var edge := false
	var wrap := false
	var align := HORIZONTAL_ALIGNMENT_LEFT
	var k := 1

	func _init(t := "", c := INK, wraps := false) -> void:
		col = c
		wrap = wraps
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		text = t

	func set_text(t: String) -> void:
		text = t
		update_minimum_size()
		queue_redraw()

	func lines() -> Array:
		if not wrap:
			return [text]
		return W.wrapped(text, maxf(size.x, custom_minimum_size.x) / k)

	func _get_minimum_size() -> Vector2:
		var w: float = 0.0 if wrap else W.text_width(text) * k
		var n := lines().size() if text != "" else 0
		return Vector2(w, (n * 22 + 2 if n > 0 else 0) * k)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED and wrap:
			update_minimum_size()
			queue_redraw()

	func _draw() -> void:
		var all := lines()
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(k, k))
		for i in all.size():
			var line: String = all[i]
			var x := 0.0
			if align != HORIZONTAL_ALIGNMENT_LEFT:
				x = size.x / k - W.text_width(line)
				if align == HORIZONTAL_ALIGNMENT_CENTER:
					x = roundf(x / 2.0)
			W.write(self, Vector2(x, i * 22), line, col, edge)


class Plank extends Button:
	## A hanging driftwood plank with its shadow. It lights up under the mouse, with the focus, or when `picked`.
	var label := "": set = set_label
	var picked := false: set = set_picked
	var shadow := StyleBoxTexture.new()

	func _init(t: String, width: float, height := 48.0) -> void:
		label = t
		custom_minimum_size = Vector2(width, height)
		size = custom_minimum_size
		for look in ["normal", "disabled"]:
			add_theme_stylebox_override(look, W.drift(false))
		for look in ["hover", "pressed", "hover_pressed"]:
			add_theme_stylebox_override(look, W.drift(true))
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		shadow = W.drift(false)
		shadow.modulate_color = Color(0.08, 0.055, 0.094, 0.35)
		var behind := Control.new()
		behind.show_behind_parent = true
		behind.mouse_filter = Control.MOUSE_FILTER_IGNORE
		behind.draw.connect(func(): behind.draw_style_box(shadow, Rect2(Vector2(4, 6), size)))
		add_child(behind)
		focus_entered.connect(_relook)
		focus_exited.connect(_relook)
		mouse_entered.connect(_relook)
		mouse_exited.connect(_relook)

	func set_label(t: String) -> void:
		label = t
		queue_redraw()

	func set_picked(on: bool) -> void:
		picked = on
		_relook()

	func lit() -> bool:
		return picked or has_focus() or is_hovered()

	func _relook() -> void:
		if has_theme_stylebox_override("normal"):
			add_theme_stylebox_override("normal", W.drift(lit()))
		queue_redraw()

	func _draw() -> void:
		var at := Vector2(roundf((size.x - W.text_width(label)) / 2.0), roundf(size.y / 2.0) - 12.0)
		W.write(self, at, label, INK if lit() else LIGHT, not lit())


class Wood extends Button:
	## A small wooden button with pixel letters. `gold` gives it the rim of something waiting to be done.
	var label := "": set = set_label
	var gold := false

	func _init(t: String, width := 0.0, height := 44.0) -> void:
		label = t
		custom_minimum_size = Vector2(maxf(width, W.text_width(t) + 40.0), height)

	func set_label(t: String) -> void:
		label = t
		queue_redraw()

	func _draw() -> void:
		if gold and not disabled:
			draw_rect(Rect2(Vector2.ZERO, size).grow(4.0), GOLD, false, 4.0)
		var light := not (is_hovered() or button_pressed)
		var col: Color = LIGHT if light else INK
		if disabled:
			col.a = 0.6
		var at := Vector2(roundf((size.x - W.text_width(label)) / 2.0), roundf(size.y / 2.0) - 12.0)
		W.write(self, at, label, col, light and not disabled)


class Switch extends Button:
	## On or off, with the word beside it. Press to flip.
	signal picked(value)
	var value := false
	var words: Array

	func _init(off: String, on: String) -> void:
		words = [off, on]
		flat = true
		custom_minimum_size = Vector2(176, 44)
		for look in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			add_theme_stylebox_override(look, StyleBoxEmpty.new())
		pressed.connect(func(): picked.emit(not value))

	func show_value(v: Variant) -> void:
		value = v
		queue_redraw()

	func _draw() -> void:
		var x := size.x - 92.0
		var y := roundf(size.y / 2.0) - 20.0
		draw_style_box(UiTheme.tab_box(false), Rect2(x, y, 88, 40))
		if value:
			draw_rect(Rect2(x + 4, y + 6, 76, 26), Color("6f8d50"))
		draw_style_box(UiTheme.tab_box(true), Rect2(x + (44.0 if value else 0.0), y, 44, 40))
		var word: String = words[int(value)]
		W.write(self, Vector2(x - 12.0 - W.text_width(word), y + 8), word, INK if value else SOFT)


class Picker extends HBoxContainer:
	## One value in a box with < and > beside it. It stops at both ends and skips values that can't be.
	signal picked(value)
	var values: Array
	var names: Array
	var off := {}          # values that can't be picked now
	var value: Variant
	var left: Wood
	var right: Wood
	var box: Control

	func _init(v: Array, n: Array, width := 240.0) -> void:
		values = v
		names = n
		value = v[0]
		add_theme_constant_override("separation", 4)
		left = Wood.new("<", 40, 40)
		right = Wood.new(">", 40, 40)
		left.custom_minimum_size.x = 40
		right.custom_minimum_size.x = 40
		box = Control.new()
		box.custom_minimum_size = Vector2(width - 88.0, 40)
		box.draw.connect(_draw_box)
		add_child(left)
		add_child(box)
		add_child(right)
		left.pressed.connect(step.bind(-1))
		right.pressed.connect(step.bind(1))

	func next(d: int) -> int:
		var i := values.find(value) + d
		while i >= 0 and i < values.size():
			if not off.has(values[i]):
				return i
			i += d
		return -1

	func step(d: int) -> void:
		var i := next(d)
		if i >= 0 and not left.disabled:
			show_value(values[i])
			picked.emit(value)

	func show_value(v: Variant) -> void:
		value = v
		left.modulate.a = 1.0 if next(-1) >= 0 else 0.45
		right.modulate.a = 1.0 if next(1) >= 0 else 0.45
		box.queue_redraw()

	func set_greyed(on: bool) -> void:
		left.disabled = on
		right.disabled = on
		modulate.a = 0.5 if on else 1.0

	func _draw_box() -> void:
		var r := Rect2(Vector2(0, 2), box.size - Vector2(0, 4))
		box.draw_rect(r, FIELD)
		box.draw_rect(r, FIELD_RIM, false, 2.0)
		var i := values.find(value)
		var text: String = names[i] if i >= 0 else str(value)
		W.write(box, Vector2(roundf((box.size.x - W.text_width(text)) / 2.0), roundf(box.size.y / 2.0) - 12.0), text, INK)


class Track extends Control:
	## A number on a track, in the same box as the others: click or drag, or the left and right keys.
	signal picked(value)
	var values: Array
	var value: Variant
	var held := false

	func _init(v: Array, width := 240.0) -> void:
		values = v
		value = v[0]
		custom_minimum_size = Vector2(width, 44)
		focus_mode = Control.FOCUS_ALL
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)

	func show_value(v: Variant) -> void:
		value = v
		queue_redraw()

	func _choose(i: int) -> void:
		var v: Variant = values[clampi(i, 0, values.size() - 1)]
		if v != value:
			show_value(v)
			picked.emit(v)

	## The track: left of it the knob's room, right of it the number.
	func _track() -> Rect2:
		return Rect2(12, size.y / 2.0 - 6.0, size.x - 92.0, 12)

	func _at(x: float) -> void:
		var r := _track()
		_choose(roundi((x - r.position.x) / r.size.x * (values.size() - 1)))

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			held = event.pressed
			if held:
				grab_focus()
				_at(event.position.x)
		elif event is InputEventMouseMotion and held:
			_at(event.position.x)
		elif event.is_action_pressed("ui_left", true):
			_choose(values.find(value) - 1)
		elif event.is_action_pressed("ui_right", true):
			_choose(values.find(value) + 1)
		else:
			return
		accept_event()

	func _draw() -> void:
		var r := _track()
		var share := float(values.find(value)) / (values.size() - 1)
		draw_rect(r, FIELD)
		draw_rect(Rect2(r.position, Vector2(roundf(r.size.x * share), r.size.y)), Color("6f8d50"))
		draw_rect(r, GOLD if has_focus() else FIELD_RIM, false, 2.0)
		draw_style_box(UiTheme.tab_box(true), Rect2(r.position.x + roundf(r.size.x * share) - 10.0, size.y / 2.0 - 16.0, 20, 32))
		W.write(self, Vector2(size.x - W.text_width("%d%%" % value), size.y / 2.0 - 12.0), "%d%%" % value, INK)


class KeyCap extends Button:
	## A key as a dark cap; gold while it waits for its new key.
	var label := "": set = set_label
	var waiting := false

	func _init() -> void:
		flat = true
		for look in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			add_theme_stylebox_override(look, StyleBoxEmpty.new())

	func set_label(t: String) -> void:
		label = t
		custom_minimum_size = Vector2(maxf(40.0, W.text_width(t) + 20.0), 38)
		queue_redraw()

	func _draw() -> void:
		var r := Rect2(0, 2, size.x, 32)
		draw_rect(r, GOLD if waiting else INK)
		draw_rect(Rect2(0, 30, size.x, 4), HEAD if waiting else Color("1c1418"))
		if is_hovered() and not waiting:
			draw_rect(r, GOLD, false, 2.0)
		W.write(self, Vector2(roundf((size.x - W.text_width(label)) / 2.0), 4), label, INK if waiting else LIGHT)
