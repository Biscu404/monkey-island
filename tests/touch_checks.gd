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
		_guard_and_dash()
		_throw()
		_words()
		_drop_give_store()
		_tap_and_pinch()
		_talk_map_skills()
		_losing_the_screen()
		w.free()
	Touch.forced = false
	Keys.touch_down.clear()
	check(not Keys.touch and Keys.name_of("use") == "E", "without the touch layer prompts name the keys again")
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


## Ann as a test begins: fresh, empty-handed, on open ground with nothing about.
func _clear() -> void:
	_rest()
	ann.slots = [null, null]
	ann.sel = 0
	ann.sneaking = false
	ann.pos = w.map.test_ground
	w.disp["Ann"] = ann.pos
	w.S.ground.clear()
	w.S.stashes.clear()
	w.my_crouch_until = 0.0


## A tap: down and up again on the same spot.
func _tap(at: Vector2) -> void:
	_touch(0, at, true)
	_touch(0, at, false)
	Input.flush_buffered_events()   # Close presses Esc from inside the touch


## Where a place on the island is on the screen, with the view on Ann as the camera would have it.
func _on_screen(at: Vector2) -> Vector2:
	var view := Transform2D(0.0, Vector2(2, 2), 0.0, Vector2.ZERO)
	view.origin = w.get_viewport_rect().size / 2.0 - ann.pos * 2.0
	t.root.canvas_transform = view
	return view * at


func _guard_and_dash() -> void:
	_clear()
	var guard: Vector2 = w.touch.centre("guard")
	_touch(0, guard, true)
	_frame()
	check(ann.cs == "guard" and ann.want_guard, "Guard raises the shield while held")
	_drag(0, guard + Vector2(0, -90))
	_frame(0.5)
	check(w.touch.aim() == Vector2.UP and ann.want_aim.is_equal_approx(Vector2.UP), "dragging it turns the shield")
	_touch(0, guard, false)
	_frame()
	check(not ann.want_guard, "letting go lowers it")
	_clear()
	var hit: Vector2 = w.touch.centre("attack")
	_touch(0, hit, true)
	_drag(0, hit + Vector2(80, 0))
	_frame()
	_touch(1, guard, true)
	_frame()
	check(ann.cs == "guard" and not w.touch.pushed, "Guard during an attack calls it off")
	_touch(0, hit, false)
	_frame()
	check(ann.cs == "guard" and ann.want_guard, "and lifting the attack finger leaves the shield up")
	_touch(1, guard, false)
	Settings.values["access.guard_toggle"] = true
	_clear()
	_tap(guard)
	_frame()
	check(w.guard_on and ann.want_guard, "press on/off: a tap leaves it up")
	_touch(0, guard, true)
	_drag(0, guard + Vector2(90, 0))
	_touch(0, guard + Vector2(90, 0), false)
	_frame()
	check(w.guard_on and w.touch.aim() == Vector2.RIGHT, "a drag only turns it")
	_tap(guard)
	_frame()
	check(not w.guard_on and not ann.want_guard, "and a second tap lowers it")
	Settings.values.erase("access.guard_toggle")
	_clear()
	_tap(w.touch.centre("dash"))
	_frame()
	check(ann.cs == "step", "Dash dashes")
	_clear()
	var crouch: Vector2 = w.touch.centre("crouch")
	_tap(crouch)
	_frame(0.5)
	check(ann.sneaking and not Keys.down("crouch"), "a tap on Crouch stays crouched")
	_tap(crouch)
	_frame(0.5)
	check(not ann.sneaking, "and the next one stands up")


func _throw() -> void:
	_clear()
	check(not w.touch.shown("throw", w.touch.offers()), "with empty hands there is no Throw")
	ann.slots[0] = w._new_item("stone")
	var from: Vector2 = w.touch.centre("throw")
	_touch(0, from, true)
	_drag(0, from + Vector2(-170, 0))
	_frame()
	check(w.aiming and w.pointer().is_equal_approx(w.disp["Ann"] + Vector2.LEFT * 180.0), "holding Throw and dragging aims")
	_touch(0, from + Vector2(-120, 0), false)
	_frame()
	check(ann.cs == "throw" and ann.aim.is_equal_approx(Vector2.LEFT), "letting go throws that way")
	for call in ["cancel", "middle"]:
		_clear()
		ann.slots[0] = w._new_item("stone")
		_touch(0, from, true)
		_drag(0, from + Vector2(-120, 0))
		var end: Vector2 = w.touch.centre("cancel") if call == "cancel" else from
		_drag(0, end)
		_touch(0, end, false)
		_frame()
		check(ann.cs == "" and not w.aiming and ann.slots[0] != null, "letting go on the %s calls it off" % call)


## What each kind of hint turns into.
func _words() -> void:
	_clear()
	w._join_player(61, "Bob")
	var bob: Dictionary = w.S.players["Bob"]
	bob.pos = ann.pos + Vector2(20, 0)
	bob.down = true
	var can: Dictionary = w.touch.offers()
	check(can.use == ["rob"] and can.extras == [["revive", "Revive"], ["finish", "Finish off"]], "a downed survivor: rob, Revive, Finish off")
	_tap(w.touch.centre("extra1"))
	_frame()
	check(ann.act == "revive", "Revive revives")
	ann.act = ""
	bob.down = false
	ann.slots[0] = w._new_item("stone")
	can = w.touch.offers()
	check(can.give and can.plain.is_empty() and can.use.is_empty(), "somebody close and something in hand: Give, and no key letters")
	_tap(w.touch.centre("give"))
	_frame()
	check(ann.act == "give", "Give hands it over")
	ann.act = ""
	w.S.players.erase("Bob")
	w.disp.erase("Bob")
	_clear()
	ann.down = true
	ann.down_t = 0.0
	can = w.touch.offers()
	check(can.extras == [["revive", "Help"]], "down yourself: the Help button")
	ann.down = false
	check(Keys.name_of("use") == "Use" and Keys.fill("press {wheel}") == "press Make", "prompts name the buttons")


func _drop_give_store() -> void:
	_clear()
	ann.slots[0] = w._new_item("stone")
	_tap(w.touch.centre("drop"))
	_frame()
	check(ann.slots[0] == null and w.S.ground.size() == 1, "Drop drops what is in the hand")
	_clear()
	w.S.stashes.append({"id": 9000, "kind": "leaf_stash", "pos": ann.pos + Vector2(24, 0), "owner": "Ann", "items": []})
	ann.slots[0] = w._new_item("stone")
	var can: Dictionary = w.touch.offers()
	check(can.store and not can.give and can.use.has("take"), "by a stash: Use takes, Store stores")
	_tap(w.touch.centre("give"))   # store stands in give's place when there is nobody
	_frame()
	check(ann.act == "store", "Store stores")
	ann.act = ""


func _tap_and_pinch() -> void:
	_clear()
	var stone: Vector2 = ann.pos + Vector2(30, -10)
	w.S.ground.append({"id": 9001, "pos": stone, "item": w._new_item("stone")})
	var at := _on_screen(stone)
	_touch(0, at, true)
	_touch(0, at, false)
	_frame()
	check(ann.act == "ground" and ann.cs == "", "tapping a thing in reach takes it and swings nothing")
	check(w.pointer() == Touch.NOWHERE, "and nothing stays pointed at")
	_clear()
	var near: Vector2 = ann.pos + Vector2(-30, 10)
	w.S.ground.append({"id": 9003, "pos": near, "item": w._new_item("stone")})
	var low := _on_screen(near)
	if w.touch.role_at(low) == "move":
		_tap(low)
		_frame()
		check(ann.act == "ground" and w.touch.walk == Vector2.ZERO, "a tap on the walking side takes it too")
	_clear()
	var far: Vector2 = ann.pos + Vector2(120, 0)
	w.S.ground.append({"id": 9002, "pos": far, "item": w._new_item("stone")})
	_tap(_on_screen(far))
	_frame()
	check(ann.act == "" and ann.slots[0] == null, "a thing out of reach stays")
	_clear()
	var one: Vector2 = w.touch.safe_rect().get_center() + Vector2(0, -60)
	var other: Vector2 = one + Vector2(120, 0)
	var zoom: float = w.zoom_target
	_touch(0, one, true)
	_touch(1, other, true)
	_drag(1, other + Vector2(-60, 0))
	check(w.zoom_target < zoom, "two fingers coming together look from further off")
	_drag(1, other + Vector2(20, 0))
	check(is_equal_approx(w.zoom_target, zoom), "and apart, closer again")
	_touch(0, one, false)
	_touch(1, other, false)


func _talk_map_skills() -> void:
	_clear()
	_tap(w.touch.centre("chat"))
	check(w.chat.visible, "Talk opens the line to type in")
	_frame()
	check(w.chat.get_global_rect().end.y < w.get_viewport_rect().size.y * 0.3, "at the top, clear of the keyboard")
	_tap(w.touch.centre("close"))
	_frame()
	check(not w.chat.visible, "Close shuts the chat line")
	_tap(w.touch.centre("skills"))
	check(w.skill_ui.visible, "Skills opens them")
	_frame()
	_tap(w.touch.centre("close"))
	_frame()
	check(not w.skill_ui.visible and w.pause == null, "Close shuts them")
	_tap(w.touch.centre("map"))
	_frame()
	check(w.drawing.is_open(), "Map opens your map")
	_tap(w.touch.centre("close"))
	_frame()
	check(not w.drawing.is_open(), "Close shuts the map")
	w.open_menu()
	var debug: Array = w.pause.planks.filter(func(b): return b.get_meta("text") == "Debug menu")
	check(debug.size() == 1, "the menu has the debug menu for the host")
	_close_menu()
	_frame()


## No frame is ever drawn here, so a closed menu has to be freed by hand or it goes on eating keys.
func _close_menu() -> void:
	var old: Node = w.pause
	w.close_menu()
	old.free()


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
	var ids := ["move", "attack", "use", "guard", "dash", "throw", "extra1", "extra2", "crouch", "drop", "give", "store", "chat", "map", "skills", "menu"]
	var inside := true
	var apart := true
	for a in ids:
		var r: float = w.touch.radius(a)
		inside = inside and screen.encloses(Rect2(w.touch.centre(a) - Vector2(r, r), Vector2(r, r) * 2.0))
		for b in ids:
			if a < b and w.touch.centre(a).distance_to(w.touch.centre(b)) < r + w.touch.radius(b):
				apart = false
	check(inside, "every button is on the screen")
	for a in ids:
		for b in ids:
			if a < b and w.touch.centre(a).distance_to(w.touch.centre(b)) < w.touch.radius(a) + w.touch.radius(b):
				print("   overlap: ", a, " ", b)
	check(apart, "no two buttons overlap")
	var to_screen: Transform2D = w.hud.get_global_transform_with_canvas()
	var free := true
	for i in ann.slots.size():
		var slot: Rect2 = to_screen * w.slot_rect(i, ann.slots.size(), w.hud.size)
		free = free and screen.encloses(slot)
		for id in ids:
			var c: Vector2 = w.touch.centre(id)
			if c.distance_to(c.clamp(slot.position, slot.end)) < w.touch.radius(id):
				print("   on a slot: ", id)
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
	_close_menu()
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
