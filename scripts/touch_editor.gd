extends CanvasLayer
## The Buttons screen: every phone button where it would be, over the game. Drag to move, tap to choose, then
## size, see-through and hide on the panel in the middle. Nothing is kept until Save.

signal closed

const Layout = preload("res://scripts/touch_layout.gd")
const Ui = preload("res://scripts/ui_art.gd")
const UiScale = preload("res://scripts/ui_scale.gd")
const Widgets = preload("res://scripts/menu_widgets.gd")

const HIT_SPARE := 8.0
const DRAG_SLACK := 8.0   # a finger that moved less than this only chose
const STEP := 0.1
const UNDO_KEEP := 40
const WALK := 220.0       # how fast the dummy walks while trying
const RED := Color("ff5a4a")

var all: Array            # the three layouts being worked on, a copy until Save
var current := 0
var chosen := ""
var past: Array = []      # [layout number, the layout as it was]
var trying := false
var safe_override := Rect2()

var root: Control
var panel: PanelContainer
var panel_at := Vector2.INF   # where the player dragged the panel, INF: the middle
var buttons := {}             # name -> Button, for the panel's state and the tests
var about: Widgets.Text
var stop_btn: Button
var hidden_layer: CanvasLayer   # the menu underneath, out of sight while this is open

var _drag_id := ""
var _drag_from := Vector2.ZERO
var _drag_off := Vector2.ZERO
var _dragged := false
var _panel_drag := false
var held := {}            # while trying: finger -> [id, where it is]
var dummy := Vector2.ZERO
var dummy_aim := Vector2.RIGHT


func _ready() -> void:
	layer = 10
	all = Layout.all.duplicate(true)
	current = Layout.current
	var up := get_parent()
	while up != null and not up is CanvasLayer:
		up = up.get_parent()
	if up != null:
		hidden_layer = up
		hidden_layer.visible = false
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.draw.connect(_draw_all)
	root.gui_input.connect(_on_gui)
	add_child(root)
	_make_panel()
	_refresh()


func _exit_tree() -> void:
	if is_instance_valid(hidden_layer):
		hidden_layer.visible = true


func layout() -> Dictionary:
	return all[current]


func room() -> Rect2:
	if safe_override.has_area():
		return safe_override
	return Layout.safe_area(root)


func rect_of(id: String) -> Rect2:
	return Layout.rect_of(layout(), id, room(), UiScale.factor())


# --- the panel ----------------------------------------------------------------

func _make_panel() -> void:
	panel = PanelContainer.new()
	panel.theme = preload("res://scripts/ui_theme.gd").get_theme()
	panel.add_theme_stylebox_override("panel", preload("res://scripts/ui_theme.gd").frame())
	panel.gui_input.connect(_on_panel_gui)
	root.add_child(panel)
	var edge := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		edge.add_theme_constant_override("margin_" + side, 12)
	panel.add_child(edge)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	edge.add_child(rows)
	about = Widgets.Text.new("", Widgets.LIGHT)
	rows.add_child(about)
	_row(rows, [["l0", "Layout 1", pick_layout.bind(0)], ["l1", "Layout 2", pick_layout.bind(1)], ["l2", "Layout 3", pick_layout.bind(2)]])
	_row(rows, [["normal", "Normal", start_from.bind("normal")], ["big", "Big buttons", start_from.bind("big")],
		["left", "Left-handed", start_from.bind("left")]])
	_row(rows, [["smaller", "Size -", resize.bind(-STEP)], ["bigger", "Size +", resize.bind(STEP)],
		["solid", "Solid +", see_through.bind(-STEP)], ["clear", "Clear +", see_through.bind(STEP)], ["hide", "Hide", toggle_hide]])
	_row(rows, [["undo", "Undo", undo], ["reset", "Reset this", reset_one], ["reset_all", "Reset all", reset_all]])
	_row(rows, [["try", "Try it", set_trying.bind(true)], ["save", "Save", save], ["leave", "Leave", leave]])
	stop_btn = Widgets.Wood.new("Stop trying", 220.0, 56.0)
	stop_btn.pressed.connect(set_trying.bind(false))
	root.add_child(stop_btn)
	buttons["stop"] = stop_btn


func _row(into: VBoxContainer, entries: Array) -> void:
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 10)
	into.add_child(line)
	for e in entries:
		var b := Widgets.Wood.new(e[1], 0.0, 52.0)
		b.pressed.connect(e[2])
		line.add_child(b)
		buttons[e[0]] = b


func _refresh() -> void:
	var has := chosen != ""
	var e: Dictionary = Layout.entry(layout(), chosen) if has else {}
	var part := chosen in Layout.HUD_PARTS
	if has:
		var size: float = e.s if not part or layout().set.has(chosen) else 1.0
		about.text = "%s   size %d%%" % [Layout.NAMES[chosen], roundi(size * 100)]
		if not part:
			about.text += "   see-through %d%%" % roundi(e.t * 100)
	else:
		about.text = "Drag to move. Tap one to change it."
	for k in ["smaller", "bigger", "reset"]:
		buttons[k].disabled = not has
	for k in ["solid", "clear"]:
		buttons[k].disabled = not has or part
	buttons.hide.disabled = not has or chosen in Layout.NO_HIDE
	buttons.hide.label = "Show" if has and not e.on else "Hide"
	buttons.undo.disabled = past.is_empty()
	for i in Layout.LAYOUTS:
		buttons["l%d" % i].gold = i == current
	for base in Layout.BASES:
		buttons[base].gold = layout().base == base
	for b in buttons.values():
		b.queue_redraw()
	panel.visible = not trying
	stop_btn.visible = trying
	root.queue_redraw()


func _process(dt: float) -> void:
	panel.reset_size()
	var view := root.size
	var at := (view - panel.size) / 2.0 if not panel_at.is_finite() else panel_at
	panel.position = Layout.inside(Rect2(Vector2.ZERO, view), at + panel.size / 2.0, panel.size / 2.0) - panel.size / 2.0
	stop_btn.position = Vector2((view.x - stop_btn.size.x) / 2.0, 16.0)
	if trying:
		_walk(dt)
	root.queue_redraw()


func _on_panel_gui(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_panel_drag = event.pressed
	elif event is InputEventMouseMotion and _panel_drag:
		panel_at = panel.position + event.relative


# --- changing things ------------------------------------------------------------

func _keep_past() -> void:
	past.append([current, layout().duplicate(true)])
	if past.size() > UNDO_KEEP:
		past.pop_front()


## The chosen item's entry, made the player's own so it can be changed.
func _own(id: String) -> Dictionary:
	var set_now: Dictionary = layout().set
	if not set_now.has(id):
		var e := Layout.base_entry(layout().base, id)
		if id in Layout.HUD_PARTS:
			e = Layout.moved(e, room(), rect_of(id).get_center())   # measured from where the HUD has it now
		set_now[id] = e
	return set_now[id]


func pick_layout(i: int) -> void:
	current = i
	chosen = ""
	_refresh()


func start_from(base: String) -> void:
	_keep_past()
	all[current] = {"base": base, "set": {}}
	_refresh()


func resize(by: float) -> void:
	if chosen == "":
		return
	_keep_past()
	var e := _own(chosen)
	e.s = clampf(snappedf(e.s + by, STEP), Layout.SIZE_MIN, Layout.SIZE_MAX)
	_refresh()


func see_through(by: float) -> void:
	if chosen == "" or chosen in Layout.HUD_PARTS:
		return
	_keep_past()
	var e := _own(chosen)
	e.t = clampf(snappedf(e.t + by, STEP), 0.0, Layout.SEE_MAX)
	_refresh()


func toggle_hide() -> void:
	if chosen == "" or chosen in Layout.NO_HIDE:
		return
	_keep_past()
	var e := _own(chosen)
	e.on = not e.on
	_refresh()


func reset_one() -> void:
	if chosen == "" or not layout().set.has(chosen):
		return
	_keep_past()
	layout().set.erase(chosen)
	_refresh()


func reset_all() -> void:
	start_from("normal")


func undo() -> void:
	if past.is_empty():
		return
	var was: Array = past.pop_back()
	current = was[0]
	all[current] = was[1]
	_refresh()


func save() -> void:
	Layout.all = all.duplicate(true)
	Layout.current = current
	Layout.save_file()
	closed.emit()


func leave() -> void:
	closed.emit()


# --- dragging -----------------------------------------------------------------

## What lies under a finger: of two on top of each other, the smaller one.
func item_at(at: Vector2) -> String:
	var best := ""
	var best_area := INF
	for id in Layout.EDITABLE:
		var box := rect_of(id)
		var hit: bool
		if id in Layout.HUD_PARTS:
			hit = box.grow(HIT_SPARE).has_point(at)
		else:
			hit = at.distance_to(box.get_center()) <= box.size.x / 2.0 + HIT_SPARE
		if hit and box.get_area() < best_area:
			best = id
			best_area = box.get_area()
	return best


func _on_gui(event: InputEvent) -> void:
	if trying:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			press(event.position)
		else:
			release()
	elif event is InputEventMouseMotion and _drag_id != "":
		drag(event.position)


func press(at: Vector2) -> void:
	chosen = item_at(at)
	_drag_id = chosen
	_dragged = false
	_drag_from = at
	if chosen != "":
		_drag_off = rect_of(chosen).get_center() - at
	_refresh()


func drag(at: Vector2) -> void:
	if _drag_id == "" or (not _dragged and at.distance_to(_drag_from) < DRAG_SLACK):
		return
	if not _dragged:
		_dragged = true
		_keep_past()
	var half := rect_of(_drag_id).size / 2.0
	var mid := Layout.inside(room(), at + _drag_off, half)
	_own(_drag_id)
	layout().set[_drag_id] = Layout.moved(layout().set[_drag_id], room(), mid)
	_refresh()


func release() -> void:
	_drag_id = ""


# --- try it -------------------------------------------------------------------

func set_trying(on: bool) -> void:
	trying = on
	chosen = ""
	_drag_id = ""
	held.clear()
	dummy = room().get_center()
	dummy_aim = Vector2.RIGHT
	_refresh()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		if trying:
			set_trying(false)
		else:
			leave()
		get_viewport().set_input_as_handled()
		return
	if not trying:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			var id := item_at(event.position)
			if id != "" and Layout.entry(layout(), id).on:
				held[event.index] = [id, event.position]
		else:
			held.erase(event.index)
	elif event is InputEventScreenDrag and held.has(event.index):
		held[event.index][1] = event.position


## Which way the held stick `id` is pushed, zero in its middle or when nobody holds it.
func _pushed(id: String) -> Vector2:
	for h in held.values():
		if h[0] == id:
			var box := rect_of(id)
			var v: Vector2 = (h[1] - box.get_center()) / (box.size.x / 2.0)
			return v.limit_length(1.0) if v.length() > 0.2 else Vector2.ZERO
	return Vector2.ZERO


func _walk(dt: float) -> void:
	var go := _pushed("move")
	if go != Vector2.ZERO:
		dummy = Layout.inside(room(), dummy + go.normalized() * WALK * dt, Vector2(24, 40))
		dummy_aim = go.normalized()
	var aim := _pushed("attack")
	if aim != Vector2.ZERO:
		dummy_aim = aim.normalized()


# --- drawing ------------------------------------------------------------------

func _word(at: Vector2, text: String, big: int, col: Color) -> void:
	var font := ThemeDB.fallback_font
	var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
	var from := (at + Vector2(-wide / 2.0, big * 0.35)).round()
	root.draw_string_outline(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, big, 5, Color(Ui.INK, col.a))
	root.draw_string(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, big, col)


func _ring(at: Vector2, r: float, col: Color) -> void:
	for i in 48:
		var p := (at + Vector2.from_angle(TAU * i / 48.0) * r).snapped(Vector2(4, 4))
		root.draw_rect(Rect2(p - Vector2(4, 4), Vector2(8, 8)), col)


func _draw_all() -> void:
	root.draw_rect(Rect2(Vector2.ZERO, root.size), Color(0.05, 0.08, 0.14, 0.3 if trying else 0.45))
	var red := {}
	for pair in Layout.overlaps(layout(), room(), UiScale.factor()):
		red[pair[0]] = true
		red[pair[1]] = true
	var down: Array = held.values().map(func(h): return h[0])
	for id in Layout.EDITABLE:
		var e := Layout.entry(layout(), id)
		if trying and not e.on:
			continue
		var part: bool = id in Layout.HUD_PARTS
		var box := rect_of(id)
		var mid := box.get_center()
		var alpha: float = 1.0 - (0.0 if part else e.t)
		var tint := Color(1.3, 1.2, 0.9) if id in down else Color(1, 1, 1)
		root.draw_texture_rect(Ui.TRAY, box, false, Color(tint, (0.8 if e.on else 0.35) * alpha))
		if not e.on:   # hidden: striped
			var w := box.size.x
			for x in range(12, int(w * 2.0), 16):
				var a := box.position + Vector2(minf(x, w), maxf(x - w, 0.0))
				var b := box.position + Vector2(maxf(x - box.size.y, 0.0), minf(x, box.size.y))
				root.draw_line(a, b, Color(Ui.INK, 0.6), 4.0)
		_word(mid, Layout.NAMES[id], 20 if box.size.x > 100.0 else 15, Color(Ui.LIGHT, maxf(alpha, 0.4)))
		if not trying:
			if id == chosen:
				_ring(mid, box.size.x / 2.0 + 6.0, Ui.GOLD)
			elif red.has(id):
				_ring(mid, box.size.x / 2.0 + 2.0, RED)
	if trying:
		_draw_dummy(down)


## A plain picture of you: walks with the stick, points where the attack stick is pushed, says what is held.
func _draw_dummy(down: Array) -> void:
	var at := dummy.snapped(Vector2(4, 4))
	root.draw_rect(Rect2(at + Vector2(-12, -8), Vector2(24, 32)), Color("b5563a"))
	root.draw_rect(Rect2(at + Vector2(-12, -32), Vector2(24, 24)), Color("e0a878"))
	root.draw_rect(Rect2(at + Vector2(-12, -36), Vector2(24, 8)), Ui.INK)
	for i in range(3, 7):
		var p := (at + dummy_aim * i * 12.0).snapped(Vector2(4, 4))
		root.draw_rect(Rect2(p - Vector2(4, 4), Vector2(8, 8)), Color(Ui.GOLD, 1.1 - i * 0.12))
	var names := down.map(func(id): return Layout.NAMES[id])
	_word(at + Vector2(0, -56), ", ".join(names), 22, Ui.GOLD)
