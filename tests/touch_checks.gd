extends RefCounted
## Playing with fingers (scripts/touch.gd): two fingers at once, on three screen shapes. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const Touch = preload("res://scripts/touch.gd")
const Keys = preload("res://scripts/keys.gd")
const Settings = preload("res://scripts/settings.gd")

const SAVE := "user://selftest_touch.save"

var t
var w
var ann: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	var was: Vector2i = t.root.size
	Touch.forced = false
	w = _world()
	check(w.touch == null, "without --touch no touch layer is made")
	w.free()
	Touch.forced = true
	# [the screen in units, the part clear of the camera hole]: 16:9, a long phone, 4:3, and 960 units of room
	for shape in [[Vector2i(1280, 720), Rect2(0, 0, 1280, 720)], [Vector2i(1600, 720), Rect2(0, 0, 1600, 720)],
			[Vector2i(1280, 960), Rect2(0, 0, 1280, 960)], [Vector2i(1280, 720), Rect2(160, 0, 960, 720)]]:
		t.root.size = shape[0]
		w = _world()
		w.touch.safe_override = shape[1]
		_frame()
		print("-- screen %s, clear %s" % [shape[0], shape[1]])
		_layout(shape[1])
		_walk_and_hit()
		_tap_and_call_off()
		_buttons()
		_losing_the_screen()
		w.free()
	Touch.forced = false
	Keys.touch_down.clear()
	t.root.size = was
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _world():
	var out = World.new()
	out.setup(true, "Ann", false)
	out.island_id = "small"
	out.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(out)
	out.set_physics_process(false)
	out.set_process(false)
	ann = out.S.players["Ann"]
	ann.pos = out.map.test_ground
	out.disp["Ann"] = ann.pos
	if out.touch != null:
		out.touch.set_process(false)
	return out


## One frame of the screen, then of the island.
func _frame(secs := 0.02) -> void:
	w.clock += secs
	w._fit_ui()
	w.touch._process(secs)
	w._physics_process(secs)


func _touch(index: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = at
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _drag(index: int, at: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = at
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _rest() -> void:
	ann.cs = ""
	ann.buf = ""
	ann.want_strike = false
	ann.want_guard = false
	ann.guard_cd = 0.0
	ann.stam = 100.0
	ann.act = ""
	w.touch.kept_until = 0.0


func _layout(screen: Rect2) -> void:
	var ids := ["move", "attack", "use", "menu"]
	var inside := true
	var apart := true
	for a in ids:
		var r: float = w.touch.radius(a)
		inside = inside and screen.encloses(Rect2(w.touch.centre(a) - Vector2(r, r), Vector2(r, r) * 2.0))
		for b in ids:
			if a < b and w.touch.centre(a).distance_to(w.touch.centre(b)) < r + w.touch.radius(b):
				apart = false
	check(inside, "every button is on the screen")
	check(apart, "no two buttons overlap")
	var to_screen: Transform2D = w.hud.get_global_transform_with_canvas()
	var free := true
	for i in ann.slots.size():
		var slot: Rect2 = to_screen * w.slot_rect(i, ann.slots.size(), w.hud.size)
		free = free and screen.encloses(slot)
		for id in ids:
			var c: Vector2 = w.touch.centre(id)
			free = free and c.distance_to(c.clamp(slot.position, slot.end)) >= w.touch.radius(id)
	check(free, "the item slots are clear of the buttons")


func _walk_and_hit() -> void:
	_rest()
	var stick: Vector2 = w.touch.centre("move") + Vector2(10, -10)
	_touch(0, stick, true)
	_drag(0, stick + Vector2(-90, 0))
	_frame()
	check(ann.input.is_equal_approx(Vector2.LEFT) and not ann.shift, "the left stick walks")
	check(ann.aim.is_equal_approx(Vector2.LEFT), "you face the way you walk")
	_drag(0, stick + Vector2(-170, 0))
	_frame()
	check(ann.shift, "past the ring is a sprint")
	_drag(0, stick + Vector2(-90, 0))
	_frame()
	check(not ann.shift, "back inside is a walk")
	var hit: Vector2 = w.touch.centre("attack")
	_touch(1, hit, true)
	_frame()
	check(ann.cs == "", "a finger resting on the attack stick does nothing yet")
	_drag(1, hit + Vector2(80, 0))
	_frame()
	check(ann.cs == "wind" and ann.want_strike, "pushing it starts an attack while the other finger walks")
	check(ann.aim.is_equal_approx(Vector2.RIGHT) and ann.input.is_equal_approx(Vector2.LEFT), "it points its own way, against the walk")
	_touch(1, hit + Vector2(80, 0), false)
	_frame()
	check(not ann.want_strike and ann.aim.is_equal_approx(Vector2.RIGHT), "letting go hits the way it was pushed")
	_touch(0, stick, false)
	_frame()
	check(ann.input == Vector2.ZERO, "lifting the walking finger stands still")


func _tap_and_call_off() -> void:
	_rest()
	var hit: Vector2 = w.touch.centre("attack")
	_touch(0, hit, true)
	_touch(0, hit, false)
	_frame()
	check(ann.cs == "wind" and ann.want_strike, "a tap strikes")
	_frame(0.15)
	check(not ann.want_strike, "and lets go by itself")
	_rest()
	_touch(0, hit, true)
	_drag(0, hit + Vector2(0, -80))
	_drag(0, hit)
	_frame()
	_touch(0, hit, false)
	_frame()
	check(ann.cs == "" and not ann.want_strike and not ann.want_guard, "back to the middle and let go calls it off")


func _buttons() -> void:
	_rest()
	var use: Vector2 = w.touch.centre("use")
	_touch(0, use, true)
	check(Keys.down("use") and ann.cs == "", "Use holds the key down and swings nothing")
	_touch(0, use, false)
	check(not Keys.down("use"), "and lets it go")
	var to_screen: Transform2D = w.hud.get_global_transform_with_canvas()
	var slot: Vector2 = to_screen * w.slot_rect(1, ann.slots.size(), w.hud.size).get_center()
	var stick: Vector2 = w.touch.centre("move") + Vector2(10, -10)
	_touch(0, stick, true)
	_drag(0, stick + Vector2(0, -90))
	_touch(1, slot, true)
	_touch(1, slot, false)
	_frame()
	check(ann.sel == 1 and ann.cs == "", "a second finger picks a slot while the first walks")
	check(ann.input.is_equal_approx(Vector2.UP), "and the walk goes on")
	_touch(0, stick, false)
	var menu: Vector2 = w.touch.centre("menu")
	_touch(0, menu, true)
	check(w.pause == null, "Menu waits for the finger to lift")
	_touch(0, menu, false)
	check(w.pause != null and ann.cs == "", "Menu opens the menu")
	_frame()
	check(Input.emulate_mouse_from_touch, "in a menu a finger is the mouse")
	w.close_menu()
	_frame()
	check(not Input.emulate_mouse_from_touch, "back on the island it isn't")
	var click := InputEventMouseButton.new()
	click.device = InputEvent.DEVICE_ID_EMULATION
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	w._unhandled_input(click)
	check(ann.cs == "", "a finger on a menu never swings")
	check(w.pointer() == Touch.NOWHERE, "with fingers on the island nothing is pointed at")


func _losing_the_screen() -> void:
	_rest()
	var stick: Vector2 = w.touch.centre("move") + Vector2(10, -10)
	var hit: Vector2 = w.touch.centre("attack")
	_touch(0, stick, true)
	_drag(0, stick + Vector2(170, 0))
	_touch(1, hit, true)
	_drag(1, hit + Vector2(0, 80))
	w.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_frame()
	check(ann.input == Vector2.ZERO and not ann.shift and ann.cs != "wind" and not ann.want_strike and Keys.touch_down.is_empty(),
		"losing the screen lets go of everything and hits nobody")
	_drag(0, stick + Vector2(-170, 0))
	_frame()
	check(ann.input == Vector2.ZERO, "the old fingers do nothing more")
	_touch(0, stick, false)
	_touch(1, hit, false)
	_rest()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	w.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(FileAccess.file_exists(SAVE), "leaving the app saves the island")
