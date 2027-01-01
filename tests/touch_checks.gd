extends RefCounted
## Playing with fingers (scripts/touch.gd): two fingers at once, on three screen shapes. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const Touch = preload("res://scripts/touch.gd")
const Keys = preload("res://scripts/keys.gd")
const Settings = preload("res://scripts/settings.gd")
const T = preload("res://scripts/tune.gd")
const Craft = preload("res://scripts/craft.gd")
const Zones = preload("res://scripts/islands/zones.gd")
const Wheel = preload("res://scripts/wheel.gd")
const TableMenu = preload("res://scripts/table_menu.gd")
const Debug = preload("res://scripts/debug.gd")
const Layout = preload("res://scripts/touch_layout.gd")
const Editor = preload("res://scripts/touch_editor.gd")
const Hud = preload("res://scripts/hud.gd")
const SettingsWindow = preload("res://scripts/settings_window.gd")

const CFG := "user://selftest_touch.cfg"

const SAVE := "user://selftest_touch.save"

var t
var w
var ann: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	var was: Vector2i = t.root.size
	var was_path := Settings.path
	Settings.path = CFG   # never the player's own file
	DirAccess.remove_absolute(ProjectSettings.globalize_path(CFG))
	Layout.load_file()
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
		_wheel_by_finger()
		_walls_and_lines()
		_frame_into_wall()
		_home_by_finger()
		_table_by_finger()
		_losing_the_screen()
		_normal_layout(shape[1])
		w.free()
		w = _world()
		w.touch.safe_override = shape[1]
		_frame()
		_buttons_screen(shape[1])
		_own_layout_in_play(shape[1])
		w.free()
		w = _world()
		w.touch.safe_override = shape[1]
		_frame()
		_readable()
		w.free()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(CFG))
		Layout.load_file()
	_layout_file()
	_phone_switches()
	_trees_by_finger()
	Settings.path = was_path
	Settings.load_file()
	Layout.load_file()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(CFG))
	Touch.forced = false
	Keys.touch_down.clear()
	check(not Keys.touch and Keys.name_of("use") == "E", "without the touch layer prompts name the keys again")
	t.root.size = was
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


## Makes and places `kind` with the switch on: Make, the wheel, Place, Cancel.
func _put_down(kind: String) -> Dictionary:
	var had: int = w.S.builds.size()
	_take(kind)
	_tap(w.touch.centre("place"))
	_frame()
	_tap(w.touch.centre("stop"))
	_frame()
	return w.S.builds.back() if w.S.builds.size() > had else {}


## Each of `items` in the hand in turn, and a tap on Use.
func _give_by_finger(items: Array) -> void:
	for k in items:
		ann.slots = [w._new_item(k), null]
		ann.sel = 0
		_tap(w.touch.centre("use"))
		_done()


## The experimental building system, all of it by touch: gate, stone wall, roof, stockpile, improvement.
func _home_by_finger() -> void:
	for want in [["gate", ["plank", "plank", "rope"]], ["stone_wall", ["stone", "stone", "stone", "clay"]], ["log_wall", ["log", "log", "rope"]]]:
		_home_start()
		var b := _put_down("frame")
		check(not b.is_empty(), "a frame for a %s" % want[0])
		if b.is_empty():
			continue
		_give_by_finger(["branch", "branch"])
		_give_by_finger(want[1])
		check(b.kind == want[0] and b.done, "and Use turns it into a %s (%s %s)" % [want[0], b.kind, b.done])
		if want[0] == "log_wall":
			_give_by_finger(["plank", "vine"])
			check(b.get("fits", {}).values() == ["shelf"], "a shelf goes on the wall (%s)" % [b.get("fits", {})])
			_give_by_finger(["shell"])
			check(b.get("shelf", []).size() == 1, "and Use puts a thing on the shelf")
	_home_start()
	var held := _put_down("frame")
	if not held.is_empty():
		_give_by_finger(["branch", "branch"])
		var roof := _put_down("hut_roof")
		check(roof.get("kind", "") == "hut_roof", "a roof outline goes up by the frame (%s)" % [w.toasts])
		if not roof.is_empty():
			ann.pos = roof.pos + Vector2(0, 40)   # walked up under it
			w.disp["Ann"] = ann.pos
			_on_screen(ann.pos)
			_give_by_finger(["branch", "branch", "palm_leaf", "palm_leaf", "palm_leaf"])   # one leaf starts the frame's own cover
			check(roof.done, "and Use finishes the roof (%s)" % [roof.need])
	_home_start()
	var pile := _put_down("stockpile")
	check(pile.get("kind", "") == "stockpile", "a stockpile outline")
	if not pile.is_empty():
		_give_by_finger(["branch", "branch"])
		_give_by_finger(["log"])
		check(pile.done and pile.get("items", []).size() == 1, "Use finishes it and stores a log (%s %s)" % [pile.done, pile.get("items", [])])
	w.S.builds.clear()
	w.S.building = "old"


func _home_start() -> void:
	_workshop()
	Debug._flag(ann, "free", false)
	w.points["Ann"] = 40
	ann["known"] = {"branch": true, "palm_leaf": true, "log": true, "stone": true, "plank": true}
	w.S.building = "new"
	w._index_walls()


## The phone test version: a saved island takes the switches' word, a PC's does not.
func _phone_switches() -> void:
	Touch.forced = true
	Settings.phone = true
	w = _world()
	check(w.S.building == "new" and Zones.thick_wanted(), "on a phone a new island has the new building and the thick forests")
	w.S.building = "old"
	w._save()
	w.free()
	w = _world(true)
	check(w.S.building == "new", "and so has an island saved before")
	Settings.set_value("test.building", false)
	check(w.S.building == "old", "the switch turns it off at once")
	Settings.set_value("test.building", true)
	check(w.S.building == "new", "and on")
	Settings.set_value("test.thick", false)
	check(not Zones.thick_wanted(), "thick forests can be switched off")
	Settings.set_value("test.thick", true)
	w.free()
	Settings.phone = false
	Settings.set_value("test.building", false)
	Settings.set_value("test.thick", false)
	w = _world()
	check(w.S.building == "old" and Zones.thick_wanted(), "a PC keeps today's building and always has the thick forests")
	w.free()
	Settings.values.erase("test.building")
	Settings.values.erase("test.thick")


func _world(keep := false, island := "small"):
	var out = World.new()
	out.setup(true, "Ann", false)
	out.island_id = island
	out.save_path = SAVE
	if not keep:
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


## Sector 1 on a phone: the new trees come down to the attack stick, and the forest switch changes what stands.
func _trees_by_finger() -> void:
	Touch.forced = true
	Settings.phone = true
	var trees := {}
	for thick in [true, false]:
		Settings.set_value("test.thick", thick)
		w = _world(false, "sector1")
		var count := 0
		var found := {}
		var step := 400.0
		for y in int(w.map.bounds.size.y / step):
			for x in int(w.map.bounds.size.x / step):
				var p: Vector2 = w.map.bounds.position + Vector2(x, y) * step
				var area: String = w.map.decor.zones.area(p)
				if not area in ["Old Forest", "The Pines"]:
					continue
				for tr in w.map.decor.trees_near(p, 200.0).filter(func(x): return w.map.inside(x.pos)):
					count += 1
					var kind: String = w.map.decor.tree_at(tr.key)[1]
					var want := "snapped" if kind == "snapped_tree" else ""
					if area == "Old Forest" and tr.size in ["big", "medium"]:
						want = tr.size
					if want != "" and not found.has(want):
						found[want] = tr
		trees[thick] = count
		if thick:
			check(found.size() == 3, "a snapped pine, and a big and a medium Old Forest tree (%s)" % [found.keys()])
			for want in found:
				_cut_by_finger(found[want], want)
		w.free()
	check(trees[true] > trees[false] * 1.2, "the switch still thins the forests (%s)" % [trees])
	Settings.values.erase("test.thick")
	Settings.phone = false


func _cut_by_finger(tree: Dictionary, what: String) -> void:
	_clear()
	ann.pos = tree.pos + Vector2(-(tree.block + 28.0), 0)
	w.disp["Ann"] = ann.pos
	_on_screen(ann.pos)
	ann.slots = [w._new_item("stone_axe"), null]
	var hit: Vector2 = w.touch.centre("attack")
	for i in 60:
		ann.stam = 100.0
		w.points["Ann"] = 99
		if i == 12:   # one survivor cuts half a giant from a side: round to the other
			ann.pos = tree.pos + Vector2(tree.block + 28.0, 0)
			w.disp["Ann"] = ann.pos
			_on_screen(ann.pos)
		var side := signf(tree.pos.x - ann.pos.x)
		ann.fought = 0.0
		ann.slots[0] = w._new_item("stone_axe")
		_touch(0, hit, true)
		_drag(0, hit + Vector2(80 * side, 0))
		_frame()
		_touch(0, hit + Vector2(80 * side, 0), false)
		for f in 30:
			_frame(0.1)
			if ann.cs == "":
				break
		if w.S.cut.has(tree.key) or w.S.big.has(tree.key) or not w.S.falls.is_empty():
			break
	var down: bool = w.S.cut.has(tree.key) or w.S.big.has(tree.key) or not w.S.falls.is_empty()
	if what == "big":   # it takes two axes: one survivor gets it half way
		check(float(w.S.chips.get(tree.key, {}).get("by", {}).get("Ann", 0.0)) > 0.0, "the attack stick chops the big tree")
	else:
		check(down, "the attack stick cuts the %s tree down (%s)" % [what, w.S.chips.get(tree.key, {})])
	w.S.falls.clear()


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
	check(Keys.fill("Someone planted this palm. Hold E to pull it up.") == "Someone planted this palm. Hold Use to pull it up.",
			"the host's messages name buttons, not keys")
	check(Keys.fill("Press {use}: planks and rope.") == "Tap Use: planks and rope.", "and nothing says press a key")
	_clear()
	check(not w.touch.shown("use", w.touch.offers()), "nothing to use: no Use button")
	check(w.touch.role_at(w.touch.centre("use")) != "use", "and its place takes no finger")
	w.S.ground.append({"id": 9100, "pos": ann.pos + Vector2(20, 0), "item": {"type": "branch", "born": 0.0}})
	can = w.touch.offers()
	check(w.touch.shown("use", can) and Touch.verb(can.use[0]) == "Pick up", "by a branch the button says Pick up")
	check(Touch.verb("hold: untie the gate") == "Untie" and Touch.verb("drink (3)") == "Drink"
			and Touch.verb("the flat rock") == "Use", "the button's word is what it does")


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
	var ids := ["move", "attack", "use", "guard", "dash", "throw", "extra1", "extra2", "crouch", "drop", "give", "store", "chat", "map", "skills", "menu", "build"]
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
	w.S.ground.append({"id": 9101, "pos": ann.pos + Vector2(20, 0), "item": {"type": "branch", "born": 0.0}})
	_touch(0, use, true)
	check(Keys.down("use") and ann.cs == "", "Use holds the key down and swings nothing")
	_touch(0, use, false)
	check(not Keys.down("use"), "and lets it go")
	_clear()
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


## Ann with nothing built, everything known and free to make.
func _workshop() -> void:
	_clear()
	w.S.builds.clear()
	w.toasts.clear()
	if w.S.has("plants"):
		w.S.plants.clear()
	w.plants.clear()
	w.S.building = "old"
	Debug._flag(ann, "free", true)
	ann.aim = Vector2.LEFT   # inland: the sea is just to the right of the test ground
	ann.face = -1.0
	w.my_aim = Vector2.LEFT
	_on_screen(ann.pos)   # the view: two screen units to one of the island


func _done() -> void:
	for i in 200:
		_frame(0.1)
		if ann.act == "" and ann.cs == "":
			return


func _hud_to_screen(at: Vector2) -> Vector2:
	return w.hud.get_global_transform_with_canvas() * at


## Make, then the thing on the wheel twice.
func _take(id: String) -> void:
	_tap(w.touch.centre("build"))
	_frame()
	var groups: Array = Craft.wheel(w)
	for g in groups.size():
		if id in groups[g].ids:
			_tap(_hud_to_screen(Wheel.layout(w.hud.size, w.wheel_group, groups).tabs[g].get_center()))
			for it in Wheel.layout(w.hud.size, g, groups).items:
				if it.id == id:
					_tap(_hud_to_screen(it.at))
					_tap(_hud_to_screen(it.at))
	_frame()


## A finger slid across the free island, by `by` of the island's units.
func _slide(by: Vector2) -> void:
	var from: Vector2 = w.touch.safe_rect().get_center() + Vector2(40, -90)
	_touch(0, from, true)
	_drag(0, from + by * 2.0)
	_touch(0, from + by * 2.0, false)
	_frame()


func _wheel_by_finger() -> void:
	_workshop()
	_tap(w.touch.centre("build"))
	_frame()
	check(w.wheel_open and Input.emulate_mouse_from_touch, "Make opens the wheel")
	var groups: Array = Craft.wheel(w)
	var l := Wheel.layout(w.hud.size, w.wheel_group, groups)
	var first: Dictionary = l.items[0]
	_tap(_hud_to_screen(first.at))
	check(w.wheel_open and w.wheel_pick == first.id and w.build_mode == "", "a first tap shows the thing's label")
	var make := Wheel.make_rect(w.hud.size, w.wheel_group, groups)
	check(w.touch.safe_rect().encloses(Rect2(_hud_to_screen(make.position), make.size * w.ui_layer().scale.x)), "its Make button is on the screen")
	_tap(_hud_to_screen(make.get_center()))
	check(not w.wheel_open and (w.build_mode == first.id or first.id == "plant"), "Make picks it")
	_frame()
	_tap(w.touch.centre("stop"))
	_frame()
	check(w.build_mode == "" and w.pointer() == Touch.NOWHERE, "Cancel puts the outline away")
	_tap(w.touch.centre("build"))
	_frame()
	var group: int = w.wheel_group
	var mid := _hud_to_screen(l.centre)
	_touch(0, mid + Vector2(80, 0), true)
	_drag(0, mid + Vector2(-80, 0))
	_touch(0, mid + Vector2(-80, 0), false)
	Input.flush_buffered_events()
	check(w.wheel_open and w.wheel_group == posmod(group + 1, groups.size()) and w.wheel_pick == "", "a swipe turns to the next group")
	_tap(w.touch.centre("close"))
	_frame()
	check(not w.wheel_open and w.pause == null, "Close shuts the wheel, and only the wheel")
	_tap(w.touch.centre("build"))
	_frame()
	_touch(0, w.touch.centre("attack"), true)
	_touch(0, w.touch.centre("attack"), false)
	Input.flush_buffered_events()
	_frame()
	check(not w.wheel_open and ann.cs == "", "a tap outside shuts it and swings nothing")


func _walls_and_lines() -> void:
	_workshop()
	_take("leaf_wall")
	check(w.build_mode == "leaf_wall", "a wall is picked off the wheel")
	var start: Vector2 = w.pointer()
	check(start.is_equal_approx(w.disp["Ann"] + ann.aim.normalized() * 52.0), "its outline appears in front of you")
	check(not w.touch.shown("attack", w.touch.offers()) and w.touch.role_at(w.touch.centre("place")) == "place", "Place stands where Attack was")
	_slide(Vector2(-10, -T.WALL_SIZE * 2.0))
	check(w.pointer().is_equal_approx(start + Vector2(-10, -T.WALL_SIZE * 2.0)) and w.S.builds.is_empty(), "a drag slides it by as much, and places nothing")
	for i in 5:
		_tap(w.touch.centre("place"))
		_frame()
		_slide(Vector2(0, T.WALL_SIZE))
	var at: Array = w.S.builds.map(func(b): return b.pos)
	var row: bool = at.size() == 5
	for i in range(1, at.size()):
		row = row and is_equal_approx(at[i].x, at[0].x) and is_equal_approx(at[i].y - at[i - 1].y, T.WALL_SIZE)
	check(row and w.build_mode == "leaf_wall", "a row of five walls: drag, Place, and the outline stays out (%s)" % [at])
	_tap(w.touch.centre("stop"))
	_workshop()
	w.S.alarms.clear()
	_take("shell_alarm")
	_tap(w.touch.centre("place"))
	_frame()
	check(w.line_from.is_finite() and w.build_mode == "shell_alarm", "a line: Place sets one end")
	_slide(Vector2(-20, 70))
	_tap(w.touch.centre("place"))
	_frame()
	check(w.build_mode == "" and w.S.get("alarms", []).size() == 1, "and Place again sets the other")
	_workshop()
	var plants: int = w.S.get("plants", []).size()
	ann.slots[0] = w._new_item("berries")
	_take("plant")
	check(w.build_mode == "plant", "Plant is picked with something that grows in the hand")
	_tap(w.touch.centre("place"))
	_done()
	check(w.build_mode == "" and w.S.get("plants", []).size() == plants + 1, "and Place plants it")


func _frame_into_wall() -> void:
	_workshop()
	w.S.building = "new"
	_take("frame")
	_tap(w.touch.centre("place"))
	_tap(w.touch.centre("stop"))
	_frame()
	check(w.S.builds.size() == 1 and w.S.builds[0].kind == "frame", "a frame is placed")
	if w.S.builds.is_empty():
		return
	var b: Dictionary = w.S.builds[0]
	for i in 2:
		ann.slots[0] = w._new_item("branch")
		_tap(w.touch.centre("use"))
		_done()
	check(b.done, "Use puts the two branches in")
	for i in 12:
		if b.kind != "frame" and b.done:
			break
		ann.slots[0] = w._new_item("palm_leaf" if i == 0 else "fibre")
		ann.sel = 0
		if i == 1:   # dragged out of its slot onto the outline
			var slot := _hud_to_screen(w.slot_rect(0, ann.slots.size(), w.hud.size).get_center())
			var to := _on_screen(b.pos)
			_touch(0, slot, true)
			_drag(0, to)
			check(w.drag_slot == 0, "a thing can be dragged out of its slot")
			_touch(0, to, false)
			_done()
			check(ann.slots[0] == null and w.drag_slot == -1, "and dropped on an outline")
		else:
			_tap(w.touch.centre("use"))
			_done()
	check(b.kind == "leaf_wall" and b.done, "leaves turn the frame into a wall (%s)" % b.kind)
	w.S.building = "old"


func _table_by_finger() -> void:
	_workshop()
	Debug._flag(ann, "free", false)
	ann["known"] = {"fibre": true}
	ann["made"] = {}
	var table := {"id": w.S.next_id, "kind": "crafting_table", "pos": ann.pos + Vector2(40, 0), "owner": "Ann", "cost": T.BUILDS.crafting_table.cost.duplicate(), "need": {},
		"parts": [], "paid": 0, "placed": w.S.time, "done": true, "fuel": 0.0, "out": false}
	w.S.next_id += 1
	w.S.builds.append(table)
	ann.slots = [w._new_item("fibre"), w._new_item("fibre")]
	_frame()
	_tap(w.touch.centre("use"))
	_frame()
	check(w.table_id == table.id, "Use opens the table")
	var l := TableMenu.layout(w, table, w.hud.size, "rope", 2)
	var screen := Rect2(_hud_to_screen(l.panel.position), l.panel.size * w.ui_layer().scale.x)
	check(w.touch.safe_rect().grow(1.0).encloses(screen), "the whole menu is on the screen (%s)" % screen)
	for c in l.cards:
		if c.id == "rope":
			_tap(_hud_to_screen(c.rect.get_center()))
	_tap(_hud_to_screen(l.slots[0].get_center()))
	_done()
	check(table.on.size() == 1, "a tap on a slot puts the part on")
	_touch(0, _hud_to_screen(l.slots[1].get_center()), true)
	_drag(0, _hud_to_screen(l.board.get_center()))
	_touch(0, _hud_to_screen(l.board.get_center()), false)
	Input.flush_buffered_events()
	_done()
	check(table.on.is_empty() and table.ready.size() == 1 and table.ready[0].type == "rope", "a drag onto the table does too, and the rope is made")
	l = TableMenu.layout(w, table, w.hud.size, "rope", 2)
	_tap(_hud_to_screen(l.ready[0].get_center()) if not l.ready.is_empty() else Vector2.ZERO)
	_done()
	check(ann.slots.any(func(it): return it != null and it.type == "rope"), "a tap takes it")
	_tap(w.touch.centre("close"))
	_frame()
	check(w.table_id == 0 and w.pause == null, "Close shuts the table")
	w.S.builds.clear()


## The three starts have nothing on top of anything, on every screen shape.
func _normal_layout(room: Rect2) -> void:
	for base in Layout.BASES:
		var over: Array = Layout.overlaps({"base": base, "set": {}}, room, 1.5)
		check(over.is_empty(), "%s: nothing overlaps (%s)" % [base, over])
		for id in Layout.EDITABLE:
			var box := Layout.rect_of({"base": base, "set": {}}, id, room, 1.5)
			check(room.grow(0.5).encloses(box), "%s: %s is on the screen (%s)" % [base, id, box])


func _drag_item(e, id: String, to: Vector2) -> void:
	var from: Vector2 = e.rect_of(id).get_center()
	e.press(from)
	e.drag(from.lerp(to, 0.5))
	e.drag(to)
	e.release()


func _buttons_screen(room: Rect2) -> void:
	var window = SettingsWindow.new()
	t.root.add_child(window)
	check(window.tabs.size() == 7 and window.tabs[5] == "buttons" and window.tabs[6] == "testing", "the settings have a Buttons tab and a Testing tab")
	window.show_tab(5)
	window.open_editor()
	var e = window.editor
	e.safe_override = room
	var mid := room.get_center()
	var before: Vector2 = e.rect_of("dash").get_center()
	_drag_item(e, "dash", mid)
	check(e.chosen == "dash" and e.rect_of("dash").get_center().distance_to(mid) < 1.0, "a button is dragged where the finger goes")
	e.undo()
	check(e.rect_of("dash").get_center().distance_to(before) < 1.0, "Undo puts it back")
	e.press(before)
	e.drag(before + Vector2(3, 0))
	e.release()
	check(e.layout().set.is_empty(), "a tap chooses and moves nothing")
	var r: float = e.rect_of("dash").size.x
	for i in 20:
		e.resize(0.1)
	check(is_equal_approx(e.rect_of("dash").size.x, r * 2.0), "size stops at 200%")
	for i in 20:
		e.resize(-0.1)
	check(is_equal_approx(e.rect_of("dash").size.x, r * 0.5), "size stops at 50%")
	for i in 20:
		e.see_through(0.1)
	check(is_equal_approx(e.layout().set.dash.t, 0.9), "see-through stops at 90%")
	e.toggle_hide()
	check(not e.layout().set.dash.on, "a button can be hidden")
	for id in ["attack", "use", "move", "menu"]:
		e.chosen = id
		e.toggle_hide()
		check(Layout.entry(e.layout(), id).on, "%s cannot be hidden" % id)
	e.chosen = "dash"
	e.reset_one()
	check(not e.layout().set.has("dash"), "Reset this button")
	_drag_item(e, "dash", room.end + Vector2(500, 500))
	check(room.grow(0.5).encloses(e.rect_of("dash")), "nothing leaves the screen")
	_drag_item(e, "dash", e.rect_of("use").get_center())
	check(Layout.overlaps(e.layout(), room, 1.5).has(["use", "dash"]), "two on top of each other are found")
	e.reset_all()
	check(e.layout().set.is_empty() and e.layout().base == "normal", "Reset all")
	e.pick_layout(1)
	e.start_from("left")
	check(e.rect_of("attack").get_center().x < mid.x and e.rect_of("move").get_center().x > mid.x, "Left-handed swaps the thumbs")
	e.pick_layout(2)
	e.start_from("big")
	check(e.rect_of("use").size.x > e.rect_of("dash").size.x * 1.0, "Big buttons are bigger")
	e.pick_layout(0)
	for id in Layout.HUD_PARTS:
		var was: Rect2 = e.rect_of(id)
		_drag_item(e, id, mid + Vector2(0, 40))
		check(e.rect_of(id).get_center().distance_to(mid + Vector2(0, 40)) < 1.0 and e.rect_of(id).size.is_equal_approx(was.size), "%s can be moved" % id)
		e.resize(0.5)
		check(e.rect_of(id).size.is_equal_approx(was.size * 1.5), "%s can be resized" % id)
		e.reset_one()
	# trying: two fingers, nothing reaches the island
	e.set_trying(true)
	var aim_before: Vector2 = e.dummy_aim
	var stick: Vector2 = e.rect_of("move").get_center()
	_touch_in(e, 0, stick + Vector2(0, -80), true)
	_touch_in(e, 1, e.rect_of("dash").get_center(), true)
	var at: Vector2 = e.dummy
	e._walk(0.1)
	check(e.held.size() == 2 and e.dummy.y < at.y and e.dummy_aim != aim_before, "Try it: the dummy walks while another button is held")
	_touch_in(e, 0, stick, false)
	_touch_in(e, 1, stick, false)
	e.set_trying(false)
	e.leave()
	check(window.editor == null and not Layout.active().set.has("dash") and Layout.active().base == "normal", "Leave without saving keeps nothing")
	window.open_editor()
	e = window.editor
	e.safe_override = room
	_drag_item(e, "dash", mid)
	e.chosen = "crouch"
	e.toggle_hide()
	_drag_item(e, "slots", Vector2(mid.x, room.position.y + 60))
	_drag_item(e, "bars", Vector2(mid.x, room.end.y - 60))
	_drag_item(e, "clock", Vector2(room.position.x + 100, mid.y))
	e.save()
	check(window.editor == null and Layout.active().set.has("dash"), "Save keeps it")
	window.free()


func _touch_in(e, index: int, at: Vector2, pressed: bool) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = index
	ev.position = at
	ev.pressed = pressed
	e._input(ev)


## The saved layout is what the game uses, also read again from the file.
func _own_layout_in_play(room: Rect2) -> void:
	Layout.load_file()
	_frame()
	var mid := room.get_center()
	check(w.touch.centre("dash").distance_to(mid) < 1.0 and w.touch.role_at(mid) == "dash", "the moved button is where it was put")
	check(not w.touch.shown("crouch", w.touch.offers()) and w.touch.role_at(Layout.centre({"base": "normal", "set": {}}, "crouch", room)) != "crouch", "a hidden button is gone")
	var me: Dictionary = w.S.players["Ann"]
	var to_screen: Transform2D = w.hud.get_global_transform_with_canvas()
	var slot: Rect2 = to_screen * w.slot_rect(0, me.slots.size(), w.hud.size)
	check(slot.get_center().y < room.position.y + 100.0 and w.touch.role_at(slot.get_center()) == "slot1", "the moved slots take a tap")
	w._panels_key()
	var bars: Rect2 = to_screen * (Hud.place["bars"] * Rect2(Hud.NEEDS.position * T.UI_SCALE, Hud.NEEDS.size * T.UI_SCALE))
	check(bars.get_center().distance_to(Vector2(mid.x, room.end.y - 60)) < 3.0, "the bars board is drawn where it was put (%s)" % bars)
	var clock: Rect2 = to_screen * (Hud.place["clock"] * Rect2(Vector2(w.hud.size.x - (12.0 + Hud.CLOCK_SIZE.x) * T.UI_SCALE, 12.0 * T.UI_SCALE), Hud.CLOCK_SIZE * T.UI_SCALE))
	check(clock.get_center().distance_to(Vector2(room.position.x + 100, mid.y)) < 3.0, "and the clock (%s)" % clock)


## A broken or old settings file never breaks the buttons.
## The skills book fits, the drawing screen works with fingers, and a phone has no key settings.
func _readable() -> void:
	_clear()
	w._act("skills", null)
	_frame()
	check(w.ui_root.size.x >= 1280.0 and w.ui_root.size.y >= 720.0, "the whole skills book is on the screen")
	w._act("skills", null)
	ann.slots = [{"type": "pen_quill", "born": 0.0, "uses": 900}, null]
	w.S.builds.append({"kind": "sign", "id": 9001, "pos": ann.pos + Vector2(20, 0), "done": true, "owner": "Ann"})
	w.drawing._on_open(1, "sign", 9001)
	_frame()
	var screen = w.drawing.screen
	check(screen.visible and screen.can_write, "a sign opens to be drawn on")
	var at: Vector2 = screen.get_global_transform_with_canvas() * screen._canvas().get_center()
	var full: int = screen.left
	_touch(0, at, true)
	_touch(1, at + Vector2(80, 0), true)
	_drag(0, at + Vector2(40, 0))
	_touch(1, at + Vector2(80, 0), false)
	_touch(0, at + Vector2(40, 0), false)
	check(screen.left == full, "two fingers draw nothing")
	_tap(at)
	check(screen.left < full, "one tap draws a dot")
	var big: bool = screen._buttons().all(func(b): return b[2].size.y >= 48.0)
	check(big and not screen._buttons().is_empty(), "the drawing buttons are big enough for a finger")
	screen.close()
	var window = SettingsWindow.new()
	t.root.add_child(window)
	var controls: int = window.tabs.find("controls")
	window.show_tab(controls)
	check(not window.tab_buttons[controls].visible and window.tab != controls, "a phone has no key settings")
	window.free()


func _layout_file() -> void:
	var f := FileAccess.open(CFG, FileAccess.WRITE)
	f.store_string("[[[ not a settings file")
	f.close()
	Layout.load_file()
	check(Layout.current == 0 and Layout.active().set.is_empty(), "a broken file gives the normal layout")
	var cf := ConfigFile.new()
	cf.set_value("touch", "current", 7)
	cf.set_value("touch", "layout0", {"base": "sideways", "set": {"dash": {"c": "br", "x": -400.0, "y": -400.0, "s": 9.0, "t": 0.0, "on": true},
		"use": {"c": "br", "x": "far"}, "menu": {"c": "tr", "x": -50, "y": 50, "s": 1, "t": 0, "on": false}, "gone": 3}})
	cf.save(CFG)
	Layout.load_file()
	var set_now: Dictionary = Layout.active().set
	check(Layout.current == 0 and Layout.active().base == "normal" and set_now.keys() == ["dash", "menu"], "what is wrong in the file is left out")
	check(set_now.dash.s == 2.0 and set_now.menu.on, "and what is out of range is pulled in")
	# an old file: a button it never heard of stands at its normal place, the others stay
	var room := Rect2(0, 0, 1280, 720)
	check(Layout.centre(Layout.active(), "guard", room) == Layout.centre({"base": "normal", "set": {}}, "guard", room), "an unsaved button is at its normal place")
	var narrow := Rect2(0, 0, 960, 720)
	check(narrow.encloses(Layout.rect_of(Layout.active(), "dash", narrow, 1.5)), "a layout from a wide phone fits a narrow one")
