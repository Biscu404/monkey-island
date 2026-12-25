extends Control
## The settings, four tabs on a paper in a wooden frame. The same window from the title menu and the Esc
## menu. Everything is a real button, so Tab, the arrows and Enter just work.

signal closed      # one step back
signal dismissed   # H: put everything away

const Settings = preload("res://scripts/settings.gd")
const Keys = preload("res://scripts/keys.gd")
const Lang = preload("res://scripts/lang.gd")
const UiTheme = preload("res://scripts/ui_theme.gd")
const UiScale = preload("res://scripts/ui_scale.gd")
const Ui = preload("res://scripts/ui_art.gd")

const TABS := ["screen", "controls", "access", "language"]
const CONTROLS := 1
const SIZE := Vector2(780, 540)

var admin := false      # show the admin keys
var may_admin := false
var tab := 0
var waiting := ""       # the action that is waiting for its new key
var tab_buttons: Array[Button] = []
var key_buttons := {}   # action id -> Button
var choices := {}       # setting key -> {value: Button}
var back: Button
var normal_btn: Button
var apply_btn: Button
var pending := {}        # setting key -> the value picked and not yet applied
var scroll: ScrollContainer
var body: VBoxContainer
var note: Label
var frame: PanelContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	theme = UiTheme.get_theme()
	frame = PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiTheme.frame())
	add_child(frame)
	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", UiTheme.paper())
	frame.add_child(paper)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	paper.add_child(col)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	col.add_child(top)
	for i in TABS.size():
		var b := _button(Lang.t("settings.tab." + TABS[i]), show_tab.bind(i))
		b.toggle_mode = true
		top.add_child(b)
		tab_buttons.append(b)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(gap)
	back = _button(Lang.t("settings.back"), func(): closed.emit())
	top.add_child(back)
	scroll = ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(scroll)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 6)
	scroll.add_child(pad)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	pad.add_child(body)
	var foot := HBoxContainer.new()
	col.add_child(foot)
	note = Label.new()
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.autowrap_mode = TextServer.AUTOWRAP_WORD
	foot.add_child(note)
	normal_btn = _button("", _back_to_normal)
	foot.add_child(normal_btn)
	apply_btn = _button(Lang.t("settings.apply"), apply)
	foot.add_child(apply_btn)
	Settings.bus.changed.connect(_on_changed)
	resized.connect(_place)
	_place()
	show_tab(tab if tab >= 0 else 0)


func _place() -> void:
	var s := SIZE.min(size - Vector2(12, 12))
	frame.position = ((size - s) / 2.0).floor()
	frame.size = s


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(96, 44)
	b.pressed.connect(cb)
	return b


func _label(text: String, width := 0.0) -> Label:
	var l := Label.new()
	l.text = text
	l.custom_minimum_size.x = width
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


func show_tab(i: int) -> void:
	tab = i
	waiting = ""
	Settings.set_value("ui.tab", i)
	for k in tab_buttons.size():
		tab_buttons[k].set_pressed_no_signal(k == i)
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	choices.clear()
	key_buttons.clear()
	note.text = ""
	_mark_apply()
	normal_btn.visible = i != 3
	normal_btn.text = Lang.t("settings.keys_normal" if i == CONTROLS else "settings.normal")
	match i:
		0: _screen_tab()
		1: _controls_tab()
		2: _access_tab()
		3: _language_tab()
	tab_buttons[i].grab_focus.call_deferred()


## A line with a name and one button for every value it can have.
func _choice(key: String, label: String, values: Array, names: Array) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	row.add_child(_label(label, 260))
	var group := ButtonGroup.new()
	choices[key] = {}
	for i in values.size():
		var b := _button(names[i], pick.bind(key, values[i]))
		b.toggle_mode = true
		b.button_group = group
		row.add_child(b)
		choices[key][values[i]] = b
	_mark(key)


func _mark(key: String) -> void:
	if not choices.has(key):
		return
	var v: Variant = pending[key] if pending.has(key) else _current(key)
	for value in choices[key]:
		choices[key][value].set_pressed_no_signal(value == v)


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
	apply_btn.visible = tab == 0 or tab == 2 or not pending.is_empty()
	apply_btn.disabled = pending.is_empty()


func _on_off(key: String, label: String) -> void:
	_choice(key, label, [false, true], [Lang.t("settings.off"), Lang.t("settings.on")])


func _screen_tab() -> void:
	_on_off("screen.fullscreen", Lang.t("settings.screen.fullscreen"))
	var monitors := DisplayServer.get_screen_count()
	if monitors > 1:
		var at := range(monitors)
		_choice("screen.monitor", Lang.t("settings.screen.monitor"), at, at.map(func(m): return str(m + 1)))
	_on_off("screen.vsync", Lang.t("settings.screen.vsync"))
	_choice("screen.max_fps", Lang.t("settings.screen.max_fps"), Settings.FPS_CHOICES,
		Settings.FPS_CHOICES.map(func(f): return str(f) if f > 0 else Lang.t("settings.screen.no_limit")))
	_on_off("screen.show_fps", Lang.t("settings.screen.show_fps"))


func _access_tab() -> void:
	var height := DisplayServer.window_get_size().y if Settings.windows else 1 << 20
	_choice("access.ui_scale", Lang.t("settings.access.ui_scale"), Settings.UI_SCALES,
		Settings.UI_SCALES.map(func(p): return "%d%%" % p))
	for p in Settings.UI_SCALES:
		if not UiScale.fits(p, height):
			choices["access.ui_scale"][p].disabled = true
			note.text = Lang.t("settings.access.too_small")
	_choice("access.shake", Lang.t("settings.access.shake"), Settings.SHAKES,
		Settings.SHAKES.map(func(s): return Lang.t("settings.access.shake_" + s)))
	_on_off("access.calm", Lang.t("settings.access.calm"))
	_on_off("access.colours", Lang.t("settings.access.colours"))
	var how := [Lang.t("settings.access.hold"), Lang.t("settings.access.toggle")]
	_choice("access.guard_toggle", Lang.t("settings.access.guard"), [false, true], how)
	_choice("access.sprint_toggle", Lang.t("settings.access.sprint"), [false, true], how)


func _language_tab() -> void:
	Lang.load_table()
	for code in Lang.columns:
		var b := _button("✓ " + Lang.t("lang." + code), func(): pass)
		b.toggle_mode = true
		b.set_pressed_no_signal(true)
		b.pressed.connect(func(): b.set_pressed_no_signal(true))
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		b.custom_minimum_size.x = 220
		body.add_child(b)
	body.add_child(_label(Lang.t("settings.language.more")))


func _controls_tab() -> void:
	note.text = Lang.t("settings.controls.hint")
	for group in Keys.GROUPS:
		body.add_child(_heading(Lang.t("keys.group." + group)))
		var grid := GridContainer.new()
		grid.columns = 2 if size.x < 700 else 4
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 10)
		body.add_child(grid)
		for r in Keys.TABLE:
			if r[1] != group:
				continue
			var id: String = r[0]
			var l := _label(Lang.t("keys." + id), 200)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD
			l.add_theme_font_size_override("font_size", 14)
			grid.add_child(l)
			var b := _button(Keys.name_of(id), _wait_for.bind(id))
			b.custom_minimum_size.x = 130
			b.name = id
			grid.add_child(b)
			key_buttons[id] = b
	body.add_child(_heading(Lang.t("keys.group.fixed")))
	var fixed := ["keys.fixed.also", "keys.fixed.menu", "keys.fixed.talk", "keys.fixed.full"]
	if may_admin:
		fixed.append("keys.fixed.f1")
	fixed.append("keys.fixed.zoom")
	if admin:
		fixed.append_array(["keys.fixed.speed", "keys.fixed.points", "keys.fixed.jump"])
	for key in fixed:
		var l := _label(Lang.t(key))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
		body.add_child(l)


func _heading(text: String) -> Label:
	var l := _label(text)
	l.add_theme_font_size_override("font_size", 20)
	return l


func _wait_for(id: String) -> void:
	_show_keys()
	waiting = id
	key_buttons[id].text = Lang.t("settings.controls.press")


func _show_keys() -> void:
	waiting = ""
	for id in key_buttons:
		key_buttons[id].text = Keys.name_of(id)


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
	var mine := "screen." if tab == 0 else "access."
	for key in Settings.DEFAULTS:
		if key.begins_with(mine):
			pick(key, Settings.DEFAULTS[key][0])


func _on_changed(key: String) -> void:
	pending.erase(key)   # changed from outside (Alt+Enter): what is real wins
	_mark(key)
	_mark_apply()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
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
