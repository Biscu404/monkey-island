extends CanvasLayer
## Playing with fingers: a walking stick on the left, an attack stick on the right, Use, Menu and the item
## slots. Made only on a phone, or with `--touch`. A button does exactly what its key does (world._act and
## friends), so no rule lives here. While a menu is open the layer steps aside and fingers act as the mouse.

const Keys = preload("res://scripts/keys.gd")
const T = preload("res://scripts/tune.gd")
const Ui = preload("res://scripts/ui_art.gd")

## Where nothing is pointed at: a mouse place left over from a menu must not keep choosing a target.
const NOWHERE := Vector2(-1000000, -1000000)

## [corner, x, y, across] in units of a 720 high screen, from the corner of the safe area.
const PLACES := {
	"move": ["bl", 190.0, -190.0, 240.0],
	"attack": ["br", -155.0, -155.0, 200.0],
	"use": ["br", -325.0, -85.0, 112.0],
	"menu": ["tr", -455.0, 48.0, 68.0],
	"close": ["bl", 80.0, -52.0, 84.0],
}
const DEAD := 30.0          # the attack stick's middle
const WALK_DEAD := 0.2      # of the walking stick's radius
const SPRINT_ON := 1.15     # past the ring: sprint ...
const SPRINT_OFF := 1.0     # ... until the thumb is back inside it
const TOUCH_SPARE := 10.0   # a button is a little easier to hit than it looks
const AIM_KEEP := 0.35      # the hit keeps its direction this long after the stick is let go
const TAP_STRIKE := 0.1     # a tap on the attack stick holds the strike this long

static var forced := false   # the tests' switch

var world
var pad: Control
var fingers := {}            # finger index -> {role, from, at}
var safe_override := Rect2() # the tests' camera hole
var walk := Vector2.ZERO     # -1..1 either way, 0 in the middle
var sprinting := false
var move_centre := Vector2.ZERO
var pushed := false          # the attack stick has left its middle in this touch
var push_dir := Vector2.ZERO # the last way it was pushed, zero in the middle
var kept_dir := Vector2.ZERO
var kept_until := 0.0
var tap_up_at := -1.0


static func wanted() -> bool:
	return forced or OS.has_feature("mobile") or OS.get_cmdline_user_args().has("--touch")


func _ready() -> void:
	layer = 3   # over the HUD, under the Esc menu
	pad = Control.new()
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pad.draw.connect(_draw_pad)
	add_child(pad)
	Input.emulate_mouse_from_touch = false


func _exit_tree() -> void:
	drop_all()
	Input.emulate_mouse_from_touch = true


## The part of the screen clear of the camera hole and rounded corners.
func safe_rect() -> Rect2:
	var full := Rect2(Vector2.ZERO, pad.get_viewport_rect().size)
	if safe_override.has_area():
		return safe_override
	if not OS.has_feature("mobile"):
		return full
	var area := DisplayServer.get_display_safe_area()
	var window := Vector2(DisplayServer.window_get_size())
	if not area.has_area() or window.x <= 0.0 or window.y <= 0.0:
		return full
	var k := full.size / window
	var clear := Rect2(Vector2(area.position) * k, Vector2(area.size) * k).intersection(full)
	return clear if clear.has_area() else full


func centre(id: String) -> Vector2:
	var p: Array = PLACES[id]
	var room := safe_rect()
	var from := Vector2(room.end.x if p[0][1] == "r" else room.position.x, room.end.y if p[0][0] == "b" else room.position.y)
	return from + Vector2(p[1], p[2])


func radius(id: String) -> float:
	return PLACES[id][3] / 2.0


## Are the fingers on the island (no menu, wheel, table or drawing in the way)?
func playing() -> bool:
	return world.pause == null and not world.wheel_open and world.table_id == 0 and not world.skill_ui.visible \
		and not world.drawing.is_open() and not world.chat.visible and not world.admin_map \
		and not (world.debug_ui != null and world.debug_ui.visible) and not world.S.is_empty()


## A menu that has no Close of its own on a phone gets ours.
func _close_shown() -> bool:
	return world.pause == null and not world.S.is_empty() and not playing()


## What a finger landing at `at` takes hold of.
func role_at(at: Vector2) -> String:
	for id in ["menu", "use", "attack"]:
		if at.distance_to(centre(id)) <= radius(id) + TOUCH_SPARE:
			return "" if _taken(id) else id
	var me: Dictionary = world.S.get("players", {}).get(world.my_name, {})
	if not me.is_empty():
		var to_screen: Transform2D = world.hud.get_global_transform_with_canvas()
		for i in me.slots.size():
			if (to_screen * world.slot_rect(i, me.slots.size(), world.hud.size)).grow(4.0).has_point(at):
				return "slot%d" % (i + 1)
	var room := safe_rect()
	if not _taken("move") and at.x < room.position.x + room.size.x * 0.45 and at.y > room.position.y + room.size.y * 0.3:
		return "move"
	return ""


func _taken(role: String) -> bool:
	return fingers.values().any(func(f): return f.role == role)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_down(event.index, event.position)
		elif fingers.has(event.index):
			_up(event.index, event.position, event.canceled)
	elif event is InputEventScreenDrag and fingers.has(event.index):
		_drag(event.index, event.position)


func _down(index: int, at: Vector2) -> void:
	var role := ""
	if playing():
		role = role_at(at)
		get_viewport().set_input_as_handled()
	elif _close_shown() and at.distance_to(centre("close")) <= radius("close") + TOUCH_SPARE:
		role = "close"
		get_viewport().set_input_as_handled()
	fingers[index] = {"role": role, "from": at, "at": at}
	match role:
		"move":
			var room := safe_rect().grow(-radius("move"))
			move_centre = at.clamp(room.position, room.end)
			fingers[index].from = move_centre
			_drag(index, at)
		"attack":
			pushed = false
			push_dir = Vector2.ZERO
		"use":
			Keys.touch_down["use"] = true
			world._act("use", null)
		_:
			if role.begins_with("slot"):
				world._act(role, null)


func _drag(index: int, at: Vector2) -> void:
	var f: Dictionary = fingers[index]
	f.at = at
	match f.role:
		"move":
			var v: Vector2 = (at - move_centre) / radius("move")
			walk = v.limit_length(1.0) if v.length() > WALK_DEAD else Vector2.ZERO
			sprinting = v.length() > (SPRINT_OFF if sprinting else SPRINT_ON)
		"attack":
			var v: Vector2 = at - f.from
			if v.length() <= DEAD:
				push_dir = Vector2.ZERO
				return
			push_dir = v.normalized()
			kept_dir = push_dir
			world.aim_now(push_dir)
			if not pushed:
				pushed = true
				_finish_tap()
				world._send_cmd("strike_down")


func _up(index: int, at: Vector2, canceled: bool) -> void:
	if not canceled:
		_drag(index, at)
	var role: String = fingers[index].role
	fingers.erase(index)
	match role:
		"move":
			walk = Vector2.ZERO
			sprinting = false
		"attack":
			if pushed and (push_dir == Vector2.ZERO or canceled):
				_call_off()
			elif pushed:
				world._send_cmd("strike_up")
				kept_until = world.clock + AIM_KEEP
			elif not canceled and playing():   # a tap: hit where you face
				_finish_tap()
				world._send_cmd("strike_down")
				tap_up_at = world.clock + TAP_STRIKE
			pushed = false
			push_dir = Vector2.ZERO
		"use":
			Keys.touch_down.erase("use")
		"menu":
			if not canceled and at.distance_to(centre("menu")) <= radius("menu") + TOUCH_SPARE and playing():
				world.open_menu()
		"close":
			if not canceled and at.distance_to(centre("close")) <= radius("close") + TOUCH_SPARE:
				world.back()


## What right click does during an attack.
func _call_off() -> void:
	world._send_cmd("guard_down")
	world._send_cmd("guard_up")
	kept_until = 0.0


func _finish_tap() -> void:
	if tap_up_at >= 0.0:
		tap_up_at = -1.0
		world._send_cmd("strike_up")


## Let go of every finger: the app lost the screen, or a menu took it.
func drop_all() -> void:
	if world == null or world.my_name == "" or world.S.is_empty():
		fingers.clear()
	else:
		if pushed:
			_call_off()
		_finish_tap()
		for f in fingers.values():
			f.role = ""
	pushed = false
	push_dir = Vector2.ZERO
	kept_until = 0.0
	walk = Vector2.ZERO
	sprinting = false
	Keys.touch_down.clear()


## Which way the survivor should face: the attack stick, then the hit still landing, then the way you walk.
## Zero: stay as you are.
func aim() -> Vector2:
	if pushed:
		return push_dir if push_dir != Vector2.ZERO else kept_dir
	if world.clock < kept_until:
		return kept_dir
	return walk.normalized()


func _process(_dt: float) -> void:
	if tap_up_at >= 0.0 and world.clock >= tap_up_at:
		_finish_tap()
	var on := playing()
	if not on and (pushed or walk != Vector2.ZERO or not Keys.touch_down.is_empty()):
		drop_all()
	# Godot gets this wrong if it changes under a finger, so it waits for all of them to lift
	if fingers.is_empty() and Input.emulate_mouse_from_touch == on:
		Input.emulate_mouse_from_touch = not on
	pad.queue_redraw()


## The words on the Use button, without the key's letter.
func use_words() -> String:
	var me: Dictionary = world.S.get("players", {}).get(world.my_name, {})
	if me.is_empty():
		return ""
	var mark := Keys.name_of("use") + ": "
	for part in world._hint(me).split(" · "):
		if part.begins_with(mark):
			return part.substr(mark.length())
	return ""


# --- the pictures: plain wood with a word on it until the real buttons are drawn ---------------------

func _wood(at: Vector2, r: float, held: bool) -> void:
	var box := Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0).abs()
	pad.draw_texture_rect(Ui.TRAY, box, false, Color(1.3, 1.2, 0.9, 0.9) if held else Color(1, 1, 1, 0.75))


func _word(at: Vector2, text: String, big := 18, col: Color = Ui.LIGHT) -> void:
	var font := ThemeDB.fallback_font
	var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
	var from := (at + Vector2(-wide / 2.0, big * 0.35)).round()
	pad.draw_string_outline(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, big, 5, Ui.INK)
	pad.draw_string(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, big, col)


## A ring of pixel blocks.
func _ring(at: Vector2, r: float, alpha: float) -> void:
	for i in 40:
		var p := (at + Vector2.from_angle(TAU * i / 40.0) * r).snapped(Vector2(4, 4))
		pad.draw_rect(Rect2(p - Vector2(4, 4), Vector2(8, 8)), Color(Ui.INK, alpha))


func _draw_pad() -> void:
	if _close_shown():
		_wood(centre("close"), radius("close"), _taken("close"))
		_word(centre("close"), "Close")
	if not playing():
		return
	var at := move_centre if _taken("move") else centre("move")
	_ring(at, radius("move"), 0.55 if _taken("move") else 0.3)
	_wood(at + walk * radius("move"), 44.0, sprinting)
	_word(at + walk * radius("move"), "Run" if sprinting else "Walk")

	var hit := centre("attack")
	_ring(hit, radius("attack"), 0.55 if _taken("attack") else 0.3)
	var knob := hit + push_dir * (radius("attack") - 44.0)
	_wood(knob, 52.0, pushed)
	_word(knob, "Attack", 20)
	if pushed and push_dir != Vector2.ZERO:
		_wedge(push_dir)

	_wood(centre("use"), radius("use"), Keys.touch_down.has("use"))
	_word(centre("use"), "Use", 22)
	var words := use_words()
	if words != "":
		_word(centre("use") + Vector2(-10, -radius("use") - 18.0), words, 17, Ui.GOLD)
	_wood(centre("menu"), radius("menu"), _taken("menu"))
	_word(centre("menu"), "Menu", 16)


## Where the hit will go, in blocks on the ground in front of you.
func _wedge(dir: Vector2) -> void:
	if not world.disp.has(world.my_name):
		return
	var to_screen: Transform2D = pad.get_viewport().get_canvas_transform()
	var me: Vector2 = world.disp[world.my_name] + Vector2(0, -4)
	for row in range(1, 5):
		for i in range(-row, row + 1):
			var p: Vector2 = to_screen * (me + dir.rotated(i * 0.14) * (14.0 + row * 11.0))
			p = p.snapped(Vector2(3, 3))
			pad.draw_rect(Rect2(p - Vector2(3, 3), Vector2(6, 6)), Color(Ui.GOLD, 0.85 - row * 0.12))
