extends Control
## The settings: five tabs hanging as planks on the left, a paper in a wooden frame on the right. The same
## window from the title menu and the Esc menu. Everything is a real button, so Tab, the arrows and Enter
## just work.

signal closed      # one step back
signal dismissed   # H: put everything away

const Settings = preload("res://scripts/settings.gd")
const Keys = preload("res://scripts/keys.gd")
const Lang = preload("res://scripts/lang.gd")
const UiTheme = preload("res://scripts/ui_theme.gd")
const UiScale = preload("res://scripts/ui_scale.gd")
const Widgets = preload("res://scripts/menu_widgets.gd")
const Touch = preload("res://scripts/touch.gd")
const TouchEditor = preload("res://scripts/touch_editor.gd")

const TABS := ["screen", "controls", "access", "language", "sound"]
const CONTROLS := 1
const BUTTONS := 5        # the sixth tab, only where fingers play
const TESTING := 6        # the seventh: what the phone test version lets you switch
const PENDING := Color("ead29a")

var admin := false      # show the admin keys
var may_admin := false
var tab := 0
var tabs: Array = []
var editor: CanvasLayer   # the Buttons screen, while it is open
var waiting := ""       # the action that is waiting for its new key
var tab_buttons: Array[Button] = []
var key_buttons := {}   # action id -> Button
var choices := {}       # setting key -> Widgets.Switch or Widgets.Picker
var rows := {}          # setting key -> the row that lights when its value waits
var back: Button
var normal_btn: Button
var apply_btn: Button
var pending := {}        # setting key -> the value picked and not yet applied
var scroll: ScrollContainer
var body: VBoxContainer
var note: Widgets.Text
var frame: PanelContainer
var title: Widgets.Text
var ropes: Control
var count: Widgets.Text
var content: VBoxContainer   # inside the paper: the rows, then the foot


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	theme = UiTheme.get_theme()
	ropes = Control.new()
	ropes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ropes.draw.connect(_draw_ropes)
	add_child(ropes)
	title = Widgets.Text.new(Lang.t("settings.title"), Color("ffd884"))
	title.k = 2
	title.edge = true
	add_child(title)
	tabs = TABS + (["buttons", "testing"] if Touch.wanted() else [])
	for i in tabs.size():
		var b := Widgets.Plank.new(Lang.t("settings.tab." + tabs[i]), 280.0)
		b.toggle_mode = true
		b.pressed.connect(show_tab.bind(i))
		add_child(b)
		b.visible = _there(i)
		tab_buttons.append(b)
	frame = PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiTheme.frame())
	add_child(frame)
	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", UiTheme.paper())
	frame.add_child(paper)
	content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	paper.add_child(content)
	scroll = ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(scroll)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 6)
	scroll.add_child(pad)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 0)
	pad.add_child(body)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 16)
	content.add_child(foot)
	normal_btn = Widgets.Wood.new("")
	normal_btn.pressed.connect(_back_to_normal)
	foot.add_child(normal_btn)
	note = Widgets.Text.new("", Widgets.SOFT, true)
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(note)
	count = Widgets.Text.new("", Widgets.HEAD)
	count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(count)
	apply_btn = Widgets.Wood.new(Lang.t("settings.apply"), 140.0)
	apply_btn.gold = true
	apply_btn.pressed.connect(apply)
	foot.add_child(apply_btn)
	back = Widgets.Plank.new(Lang.t("settings.back"), 280.0)
	back.pressed.connect(func(): closed.emit())
	add_child(back)
	Settings.bus.changed.connect(_on_changed)
	resized.connect(_place)
	_place()
	show_tab(tab if tab >= 0 and tab < tabs.size() else 0)


## Laid out on 1280x720. With bigger text or a small window there is less room: the planks get narrower, the
## paper takes what is left and scrolls inside.
func _place() -> void:
	var wide := size.x >= 1200.0 and size.y >= 700.0
	var left := 76.0 if wide else 8.0
	var width := 280.0 if wide else 232.0
	var room := Vector2(784, 600) if wide else Vector2(size.x - width - 32.0, size.y - 16.0)
	var origin := ((size - Vector2(1280, 720)) / 2.0).floor() if wide else Vector2.ZERO
	frame.size = room.min(Vector2(784, 600))
	frame.position = origin + (Vector2(416, 60) if wide else Vector2(left + width + 16.0, floorf((size.y - frame.size.y) / 2.0)))
	title.position = origin + Vector2(left + 20.0, 68.0 if wide else 8.0)
	var y := 164.0 if wide else 76.0
	var count_ := range(tabs.size()).filter(_there).size()
	var step := minf(72.0, 360.0 / count_) if wide else minf(64.0, (size.y - 148.0) / count_)
	var place := 0
	for i in tab_buttons.size():
		var b := tab_buttons[i]
		b.custom_minimum_size.x = width
		b.size = Vector2(width, 48)
		b.position = origin + Vector2(left + (20.0 if i == tab else 0.0), y + place * step)
		if _there(i):
			place += 1
	back.custom_minimum_size.x = width
	back.size = Vector2(width, 48)
	back.position = origin + Vector2(left, 524.0 if wide else size.y - 56.0)
	ropes.set_meta("x", [origin.x + left + 32.0, origin.x + left + width - 28.0])
	ropes.set_meta("y", [tab_buttons[0].position.y - 32.0, back.position.y + 8.0])
	ropes.queue_redraw()
	if tab == CONTROLS and not key_buttons.is_empty() and _columns() != _built_columns:
		show_tab(tab)


func _draw_ropes() -> void:
	if not ropes.has_meta("x"):
		return
	var y: Array = ropes.get_meta("y")
	for x in ropes.get_meta("x"):
		Widgets.rope(ropes, x, y[0], y[1])


## A phone has no keys to set: its Controls are the Buttons tab.
func _there(i: int) -> bool:
	return not (Touch.wanted() and tabs[i] == "controls")


func show_tab(i: int) -> void:
	if not _there(i):
		i = 0
	tab = i
	waiting = ""
	Settings.set_value("ui.tab", i)
	for k in tab_buttons.size():
		tab_buttons[k].set_pressed_no_signal(k == i)
		tab_buttons[k].picked = k == i
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	choices.clear()
	rows.clear()
	key_buttons.clear()
	note.text = ""
	_mark_apply()
	normal_btn.visible = i != 3 and i != BUTTONS
	normal_btn.label = Lang.t("settings.keys_normal" if i == CONTROLS else "settings.normal")
	normal_btn.custom_minimum_size.x = Widgets.text_width(normal_btn.label) + 40.0
	match i:
		0: _screen_tab()
		1: _controls_tab()
		2: _access_tab()
		3: _language_tab()
		4: _sound_tab()
		BUTTONS: _buttons_tab()
		TESTING: _testing_tab()
	_place()
	scroll.scroll_vertical = 0
	tab_buttons[i].grab_focus.call_deferred()


## A line: the name, one short grey line under it, and the control on the right.
func _choice(key: String, values: Array, names: Array) -> void:
	var row := PanelContainer.new()
	row.draw.connect(func():
		if pending.has(key):
			row.draw_rect(Rect2(Vector2.ZERO, row.size), PENDING)
			row.draw_rect(Rect2(0, 0, 4, row.size.y), Widgets.GOLD)
		for x in range(8, int(row.size.x) - 8, 8):
			row.draw_rect(Rect2(x, row.size.y - 2, 4, 2), Color(Widgets.SOFT, 0.45)))
	var pad := StyleBoxEmpty.new()
	pad.set_content_margin_all(6)
	pad.content_margin_left = 14
	row.add_theme_stylebox_override("panel", pad)
	body.add_child(row)
	rows[key] = row
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 12)
	row.add_child(line)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 2)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(words)
	words.add_child(Widgets.Text.new(Lang.t("settings." + key), Widgets.INK, true))
	words.add_child(Widgets.Text.new(Lang.t("settings." + key + ".sub"), Widgets.SOFT, true))
	var control: Control
	if Settings.DEFAULTS[key][1] == Settings.LEVELS:
		control = Widgets.Track.new(values, 260.0)
	elif values == [false, true] and names.is_empty():
		control = Widgets.Switch.new(Lang.t("settings.off"), Lang.t("settings.on"))
	else:
		control = Widgets.Picker.new(values, names, 260.0)
	control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	control.picked.connect(func(v): pick(key, v))
	line.add_child(control)
	choices[key] = control
	_mark(key)


func _mark(key: String) -> void:
	if not choices.has(key):
		return
	choices[key].show_value(pending[key] if pending.has(key) else _current(key))
	rows[key].queue_redraw()


## What the game is using now.
func _current(key: String) -> Variant:
	var v: Variant = Settings.get_value(key)
	if key == "screen.fullscreen" and Settings.windows:
		v = Settings.is_fullscreen()
	if key == "screen.monitor" and (v < 0 or v >= DisplayServer.get_screen_count()):
		v = DisplayServer.window_get_current_screen()
	return v


## A choice only waits here: nothing changes until Apply, and leaving the window drops it.
func pick(key: String, v: Variant) -> void:
	if v == _current(key):
		pending.erase(key)
	else:
		pending[key] = v
	_mark(key)
	_mark_apply()


func apply() -> void:
	var picked := pending.duplicate()
	pending.clear()
	for key in picked:
		Settings.set_value(key, picked[key])
		_mark(key)
	_mark_apply()


func _mark_apply() -> void:
	apply_btn.disabled = pending.is_empty()
	apply_btn.visible = tab == 0 or tab == 2 or tab == 4 or not pending.is_empty()
	apply_btn.queue_redraw()
	var n := pending.size()
	count.text = "" if n == 0 else Lang.t("settings.change") if n == 1 else Lang.t("settings.changes") % n


func _on_off(key: String) -> void:
	_choice(key, [false, true], [])


func _screen_tab() -> void:
	if not Touch.wanted():   # a phone has one screen and is always all of it
		_on_off("screen.fullscreen")
		var monitors := DisplayServer.get_screen_count()
		if monitors > 1:
			var at := range(monitors)
			_choice("screen.monitor", at, at.map(func(m): return str(m + 1)))
		_on_off("screen.vsync")
	_choice("screen.max_fps", Settings.FPS_CHOICES,
		Settings.FPS_CHOICES.map(func(f): return str(f) if f > 0 else Lang.t("settings.screen.no_limit")))
	_on_off("screen.show_fps")


func _access_tab() -> void:
	var height := DisplayServer.window_get_size().y if Settings.windows else 1 << 20
	_choice("access.ui_scale", Settings.UI_SCALES, Settings.UI_SCALES.map(func(p): return "%d%%" % p))
	var sizes: Widgets.Picker = choices["access.ui_scale"]
	for p in Settings.UI_SCALES:
		if not UiScale.fits(p, height):
			sizes.off[p] = true
			note.text = Lang.t("settings.access.too_small")
	_mark("access.ui_scale")
	_choice("access.shake", Settings.SHAKES, Settings.SHAKES.map(func(s): return Lang.t("settings.access.shake_" + s)))
	_on_off("access.calm")
	_on_off("access.colours")
	_choice("access.waves", [true, false], [Lang.t("settings.access.waves_moving"), Lang.t("settings.access.waves_still")])
	var how := [Lang.t("settings.access.hold"), Lang.t("settings.access.toggle")]
	_choice("access.guard_toggle", [false, true], how)
	_choice("access.sprint_toggle", [false, true], how)


func _sound_tab() -> void:
	for key in ["sound.volume", "sound.effects", "sound.background", "sound.music"]:
		_choice(key, Settings.LEVELS, [])
	_on_off("sound.mute")


func _language_tab() -> void:
	Lang.load_table()
	for code in Lang.columns:
		var b := Widgets.Wood.new("* " + Lang.t("lang." + code), 260.0)
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		body.add_child(b)
	body.add_child(_spacer(12))
	body.add_child(Widgets.Text.new(Lang.t("settings.language.more"), Widgets.SOFT, true))


func _testing_tab() -> void:
	_on_off("test.building")
	_on_off("test.thick")


func _buttons_tab() -> void:
	body.add_child(Widgets.Text.new(Lang.t("settings.buttons.about"), Widgets.INK, true))
	body.add_child(_spacer(16))
	var b := Widgets.Wood.new(Lang.t("settings.buttons.open"), 300.0)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.pressed.connect(open_editor)
	body.add_child(b)


func open_editor() -> void:
	if editor != null:
		return
	editor = TouchEditor.new()
	editor.closed.connect(func():
		editor.queue_free()
		editor = null)
	add_child(editor)


func _spacer(height: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = height
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


var _built_columns := 0


func _columns() -> int:
	return 2 if frame.size.x >= 680.0 else 1


func _controls_tab() -> void:
	note.text = Lang.t("settings.controls.hint")
	_built_columns = _columns()
	var sides := HBoxContainer.new()
	sides.add_theme_constant_override("separation", 24)
	body.add_child(sides)
	var cols: Array[VBoxContainer] = []
	for i in _built_columns:
		var c := VBoxContainer.new()
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.add_theme_constant_override("separation", 4)
		sides.add_child(c)
		cols.append(c)
	for group in Keys.GROUPS:
		var c: VBoxContainer = cols[0 if _built_columns == 1 or group in ["moving", "fighting"] else 1]
		_heading(c, Lang.t("keys.group." + group))
		for r in Keys.TABLE:
			if r[1] != group:
				continue
			var id: String = r[0]
			var line := HBoxContainer.new()
			c.add_child(line)
			var l := Widgets.Text.new(Lang.t("keys." + id), Widgets.INK)
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			line.add_child(l)
			var b := Widgets.KeyCap.new()
			b.label = Keys.name_of(id)
			b.pressed.connect(_wait_for.bind(id))
			b.name = id
			line.add_child(b)
			key_buttons[id] = b
	_heading(body, Lang.t("keys.group.fixed"))
	var fixed := ["keys.fixed.also", "keys.fixed.menu", "keys.fixed.talk", "keys.fixed.full"]
	if may_admin:
		fixed.append("keys.fixed.f1")
	fixed.append("keys.fixed.zoom")
	if admin:
		fixed.append_array(["keys.fixed.speed", "keys.fixed.points", "keys.fixed.jump"])
	for key in fixed:
		body.add_child(Widgets.Text.new(Lang.t(key), Widgets.SOFT, true))


func _heading(to: Control, text: String) -> void:
	to.add_child(_spacer(6))
	to.add_child(Widgets.Text.new(text, Widgets.HEAD))
	var line := ColorRect.new()
	line.color = Color(Widgets.HEAD, 0.5)
	line.custom_minimum_size.y = 2
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	to.add_child(line)


func _wait_for(id: String) -> void:
	_show_keys()
	waiting = id
	key_buttons[id].waiting = true
	key_buttons[id].label = Lang.t("settings.controls.press")


func _show_keys() -> void:
	waiting = ""
	for id in key_buttons:
		key_buttons[id].waiting = false
		key_buttons[id].label = Keys.name_of(id)


## Give the waiting action this key or button.
func take(code: int) -> void:
	if not Keys.may_bind(code):
		note.text = Lang.t("settings.controls.kept")
		return
	var id := waiting
	var other := Settings.bind(id, code)
	_show_keys()
	note.text = Lang.t("settings.controls.hint")
	if other != "" and key_buttons.has(other):
		for b in [key_buttons[id], key_buttons[other]]:
			b.modulate = Color(1.7, 1.45, 0.6)
			create_tween().tween_property(b, "modulate", Color.WHITE, 0.9).set_delay(0.3)


func _back_to_normal() -> void:
	if tab == CONTROLS:
		Settings.reset_keys()
		_show_keys()
		return
	var mine: String = {0: "screen.", 2: "access.", 4: "sound.", TESTING: "test."}[tab]
	for key in Settings.DEFAULTS:
		if key.begins_with(mine):
			pick(key, Settings.DEFAULTS[key][0])


func _on_changed(key: String) -> void:
	pending.erase(key)   # changed from outside (Alt+Enter): what is real wins
	_mark(key)
	_mark_apply()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or editor != null:
		return
	var press := (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed() and not event.is_echo()
	if waiting != "":
		if press:
			if event is InputEventKey and event.physical_keycode == KEY_ESCAPE:
				_show_keys()
			else:
				take(Keys.code_of(event))
			get_viewport().set_input_as_handled()
		return
	if not press or not event is InputEventKey:
		return
	if event.physical_keycode == KEY_ESCAPE:
		closed.emit()
	elif tab == CONTROLS and Keys.of_event(event) == "help":
		dismissed.emit()
	else:
		return
	get_viewport().set_input_as_handled()
