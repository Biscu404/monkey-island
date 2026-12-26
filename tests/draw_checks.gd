extends RefCounted
## Pens, charcoal, your map and signs. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const Fire = preload("res://scripts/fire.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_draw.save"

var t          # the self-test (check)
var w
var ann: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	w = _world()
	_pens()
	_charcoal()
	_map()
	_map_tools()
	_signs()
	_saving()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _world(fresh := true):
	var out = World.new()
	out.setup(true, "Ann", false)
	out.island_id = "small"
	out.save_path = SAVE
	if fresh:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(out)
	out.set_physics_process(false)
	ann = out.S.players["Ann"]
	return out


# --- helpers -------------------------------------------------------------------

func _reset(a := "", b := "") -> void:
	w.drawing.clear()
	w.S.builds.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	w.map.walls.clear()
	w.S.speed = 1.0
	w.set_ap(true, 6)
	w.points["Ann"] = 40
	ann.pos = w.map.test_ground
	ann.act = ""
	ann.cs = ""
	ann.sel = 0
	ann.slots = [null if a == "" else w._new_item(a), null if b == "" else w._new_item(b)]


func _kind(i: int) -> String:
	return "" if ann.slots[i] == null else ann.slots[i].type


func _built(kind: String) -> Dictionary:
	var b := {"id": w.S.next_id, "kind": kind, "pos": ann.pos + Vector2(30, 0), "owner": "Ann", "cost": T.BUILDS[kind].cost.duplicate(), "need": {}, "done": false, "fuel": 0.0, "out": false, "paid": 0, "placed": w.S.time}
	w.S.next_id += 1
	w.S.builds.append(b)
	w._complete(b)
	return b


func _black(key: String) -> int:
	if not w.drawing.pics.has(key):
		return 0
	var n := 0
	for v in w.drawing.pics[key].pix:
		n += int(v != 0)
	return n


func _draw(a: Vector2i, b: Vector2i, size := 1, erase := false) -> void:
	w.drawing._on_stroke(1, a, b, size, erase)


# --- checks ----------------------------------------------------------------------

## Puts a blueprint of `kind` down and adds `parts` with E, one by one.
func _make(kind: String, parts: Array) -> void:
	_reset()
	w._on_build(1, kind, ann.pos + Vector2(30, 0))
	for k in parts:
		var at: int = w._free_slot(ann)
		ann.slots[at] = w._new_item(k)
		ann.sel = at
		w._on_cmd(1, "interact", 0)
		w._finish(ann)


func _pens() -> void:
	_make("pen", ["branch", "flint"])
	check(_kind(0) == "pen" and _kind(1) == "flint", "a branch and a flint make a pen, and you keep the flint")
	_make("pen_charcoal", ["pen", "charcoal"])
	check(_kind(0) == "pen_charcoal" and _kind(1) == "" and ann.slots[0].uses == T.PEN_PIXELS, "charcoal dips one pen and is used up")


func _charcoal() -> void:
	_reset("", "branch")
	var fire := _built("campfire")
	check(Fire.charcoal_in(fire) == 0, "a newly laid campfire has no charcoal")
	fire.out = false
	Fire.feed(fire, "log")
	w._burn(T.CHAR_CLOCK)
	w._burn(fire.fuel + 1.0)
	w._burn(T.EMBER_SECS)
	check(fire.out and Fire.charcoal_in(fire) == T.CHAR_PER_LOG, "a log on a campfire leaves charcoal")
	check(w.build_use(ann, fire).get("act", "") == "charcoal", "with an empty hand selected, E takes charcoal")
	check(Fire.finish(w, ann, "charcoal", fire.id) and _kind(0) == "charcoal" and _kind(1) == "branch", "the charcoal lands in the free slot")
	ann.slots[0] = null
	Fire.finish(w, ann, "charcoal", fire.id)
	ann.slots[0] = null
	check(Fire.charcoal_in(fire) == 0 and w.build_use(ann, fire).get("act", "") == "feed", "then it is empty, and takes wood again")


func _map() -> void:
	_reset()
	w.drawing.ask_map()
	check(w.drawing.is_open() and not w.drawing.screen.can_write and _black("map:Ann") == 0, "your map can always be looked at")
	_draw(Vector2i(5, 5), Vector2i(20, 5))
	check(_black("map:Ann") == 0, "no drawing without a dipped pen")
	_reset("pen")
	w.drawing.ask_map()
	check(not w.drawing.screen.can_write, "a dry pen doesn't draw")
	_reset("pen_charcoal")
	w.drawing.ask_map()
	_draw(Vector2i(10, 10), Vector2i(19, 10))
	check(w.drawing.screen.can_write and _black("map:Ann") == 10 and ann.slots[0].uses == T.PEN_PIXELS - 2 and ann.slots[0].ink_spent == 2, "ten fine pixels use two and a half ink units")
	_draw(Vector2i(10, 10), Vector2i(19, 10))
	check(ann.slots[0].uses == T.PEN_PIXELS - 2 and ann.slots[0].ink_spent == 2, "drawing over black costs nothing")
	_draw(Vector2i(10, 30), Vector2i(10, 30), 4)
	check(ann.slots[0].uses == T.PEN_PIXELS - 6 and ann.slots[0].ink_spent == 2, "the big size uses the pen up faster")
	_draw(Vector2i(10, 30), Vector2i(10, 30), 4, true)
	check(_black("map:Ann") == 10 and ann.slots[0].uses == T.PEN_PIXELS - 6 and ann.slots[0].ink_spent == 2, "erasing is free")
	_draw(Vector2i(0, 0), Vector2i(5000, 0), 7)
	check(_black("map:Ann") == 10, "a size that doesn't exist is refused")
	ann.slots[0].uses = 1
	_draw(Vector2i(100, 100), Vector2i(150, 100))
	check(_black("map:Ann") == 12 and _kind(0) == "" and w.drawing.is_open() and not w.drawing.screen.can_write, "the pen breaks when it is used up, and the map stays open to look at")
	check(not w.S.has("pics"), "pictures are not in the snapshots")
	_reset("pen_charcoal")
	w.drawing.ask_map()
	_draw(Vector2i(1, 1), Vector2i(1, 1))
	w.drawing.interrupt(ann, "Bob")
	check(not w.drawing.is_open() and _black("map:Ann") == 1, "a hit closes the screen and the drawing stays")
	_reset("pen_charcoal")
	ann.pos = w.map.test_ground
	w.drawing.ask_map()
	ann.down = true
	w.drawing.tick()
	ann.down = false
	check(not w.drawing.is_open(), "going down closes it")


func _click(s, at: Vector2, button: int, down := true) -> void:
	var e := InputEventMouseButton.new()
	e.position = at
	e.button_index = button
	e.pressed = down
	s._gui_input(e)
	w._unhandled_input(e)


func _map_tools() -> void:
	_reset("pen_charcoal")
	var d = w.drawing
	var s = d.screen
	var old := PackedByteArray()
	old.resize(256 * 160)
	old[0] = 1
	old[-1] = 1
	d.from_save({"map:Ann": old.compress(FileAccess.COMPRESSION_DEFLATE)})
	d.ask_map()
	var edge: Vector2i = (T.MAP_PIXELS - T.MAP_OLD) / 2
	var far: Vector2i = edge + T.MAP_OLD - Vector2i.ONE
	check(_black("map:Ann") == 8 and s.picture.pix[edge.y * T.MAP_PIXELS.x + edge.x] == 1 and s.picture.pix[far.y * T.MAP_PIXELS.x + far.x] == 1, "the first map doubles both ways and lands in the middle of the bigger paper")
	var was := PackedByteArray()
	was.resize(T.MAP_OLD.x * T.MAP_OLD.y)
	was[0] = 3
	var grown = d.Picture.new(T.MAP_PIXELS, was.compress(FileAccess.COMPRESSION_DEFLATE))
	check(grown.pix.size() == T.MAP_PIXELS.x * T.MAP_PIXELS.y and grown.pix[(T.MAP_PIXELS.y - T.MAP_OLD.y) / 2 * T.MAP_PIXELS.x + (T.MAP_PIXELS.x - T.MAP_OLD.x) / 2] == 3 and grown.pix.count(3) == 1, "a map from the smaller paper keeps its drawing, centred")
	s._press("size1")
	var camera = w.zoom_target
	ann.admin_mode = true
	for level in [1, 2, 4, 8]:
		var c: Rect2 = s._canvas()
		var cursor := c.position + c.size * Vector2(0.35, 0.6)
		var before: Vector2i = s._pixel(cursor)
		var pixels: PackedByteArray = s.picture.pix.duplicate()
		if level > 1:
			_click(s, cursor, MOUSE_BUTTON_WHEEL_UP)
		check(s._level() == level and s._pixel(cursor) == before and s.picture.pix == pixels, "zoom anchors and preserves ink %dx" % level)
		s._press("colour%d" % level)
		for corner in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]:
			_click(s, c.get_center(), MOUSE_BUTTON_MIDDLE)
			var motion := InputEventMouseMotion.new()
			motion.position = c.get_center() + (Vector2.ONE - corner * 2) * 20000
			s._gui_input(motion)
			_click(s, motion.position, MOUSE_BUTTON_MIDDLE, false)
			var at: Vector2 = c.position + Vector2.ONE + (c.size - Vector2.ONE * 2) * corner
			var px: Vector2i = s._pixel(at)
			check(px == Vector2i(corner) * (T.MAP_PIXELS - Vector2i.ONE), "pan reaches corner")
			_click(s, at, MOUSE_BUTTON_LEFT)
			_click(s, at, MOUSE_BUTTON_LEFT, false)
			check(d.pics["map:Ann"].pix[px.y * T.MAP_PIXELS.x + px.x] == level, "colour lands at corner")
			_click(s, at, MOUSE_BUTTON_RIGHT)
			_click(s, at, MOUSE_BUTTON_RIGHT, false)
			check(d.pics["map:Ann"].pix[px.y * T.MAP_PIXELS.x + px.x] == 0, "corner erases")
	check(camera == w.zoom_target and ann.sel == 0, "navigation leaves admin camera and slot unchanged")
	ann.admin_mode = false
	_click(s, s._canvas().get_center(), MOUSE_BUTTON_WHEEL_DOWN)
	check(s._level() == 4, "wheel zooms out")
	s._press("fit")
	check(s._level() == 1 and s.origin == Vector2.ZERO, "fit restores full view")
	s._press("eraser")
	s._press("colour6")
	check(s.erasing, "changing colour preserves eraser")
	s._press("pen")
	_click(s, s._canvas().get_center(), MOUSE_BUTTON_LEFT)
	for key in [KEY_M, KEY_ESCAPE, KEY_M]:
		var e := InputEventKey.new()
		e.physical_keycode = key
		e.pressed = true
		w._unhandled_input(e)
		check(not d.is_open(), "map closed")
		d.ask_map()
		check(s._level() == 1 and s.picture.pix[T.MAP_PIXELS.y / 2 * T.MAP_PIXELS.x + T.MAP_PIXELS.x / 2] == 6, "reopen fitted in colour")
	d.close(1)
	d.move_map("Ann", "Bob")
	var bob: Dictionary = w._new_survivor("Bob", ann.pos, 7)
	bob.slots[0] = w._new_item("pen_charcoal")
	w.S.players["Bob"] = bob
	w.peer_names[7] = "Bob"
	d._on_open(7, "map", 0)
	var pt: Vector2i = T.MAP_PIXELS / 2
	var mid := pt.y * T.MAP_PIXELS.x + pt.x
	d._on_stroke(7, pt, pt, 1, false, 3)
	check(not d.pics.has("map:Ann") and d.pics["map:Bob"].pix[mid] == 6, "map transfers with colour, ordinary peer cannot use palette")
	d._on_stroke(7, pt, pt, 1, false)
	check(d.pics["map:Bob"].pix[mid] == 1, "normal peer can use charcoal")
	d.close(7)
	w.S.players.erase("Bob")
	w.peer_names.erase(7)


func _signs() -> void:
	_reset("pen_charcoal")
	var sign := _built("sign")
	var key := "sign:%d" % sign.id
	check(w.find_target(ann.pos, "Ann").get("id", -1) == sign.id, "E finds a finished sign")
	w._use_build(ann, sign)
	check(w.drawing.screen.can_write and w.drawing.screen.picture.wide == T.SIGN_PIXELS.x, "E with a dipped pen draws on the sign")
	_draw(Vector2i(2, 2), Vector2i(6, 2))
	w.drawing._on_stroke(1, Vector2i.ZERO, Vector2i.ZERO, 1, false, 2)
	check(_black(key) == 5 and ann.slots[0].uses == T.PEN_PIXELS - 5, "sign keeps ink cost and refuses host colours")
	# somebody else
	var bob: Dictionary = w._new_survivor("Bob", ann.pos, 7)
	bob.slots[0] = w._new_item("pen_charcoal")
	w.S.players["Bob"] = bob
	w.peer_names[7] = "Bob"
	w.drawing._on_open(7, "sign", sign.id)
	check(not w.drawing.views[7].write, "one person draws on a sign at a time")
	w.drawing._on_stroke(7, Vector2i(30, 30), Vector2i(31, 30), 1, false)
	check(_black(key) == 5, "the one looking can't draw")
	w.drawing.close(1)
	check(w.drawing.views[7].write, "when the first closes it, the next may draw")
	ann.slots = [null, null]
	w._use_build(ann, sign)
	check(w.drawing.is_open() and not w.drawing.screen.can_write and w.drawing.screen.picture.pix[2 * T.SIGN_PIXELS.x + 2] == 1, "without a pen you see the same drawing")
	ann.pos += Vector2(400, 0)
	w.drawing.tick()
	check(not w.drawing.is_open(), "walking away closes it")
	w.S.builds.erase(sign)
	w.drawing.tick()
	check(not w.drawing.views.has(7) and not w.drawing.to_save().has(key), "a broken sign takes its drawing with it")
	w.S.players.erase("Bob")
	w.peer_names.erase(7)


func _saving() -> void:
	_reset("pen_charcoal")
	var sign := _built("sign")
	w._use_build(ann, sign)
	_draw(Vector2i(3, 3), Vector2i(8, 3))
	w.drawing.ask_map()
	w.drawing._on_stroke(1, Vector2i(40, 40), Vector2i(49, 40), 1, false, 7)
	w.drawing.close(1)
	ann.slots[0].uses = 500
	w._save()
	var again = _world(false)
	check(again.drawing.pics.has("map:Ann") and again.drawing.pics["map:Ann"].pix[40 * T.MAP_PIXELS.x + 40] == 7 and again.drawing.pics["sign:%d" % sign.id].pix[3 * T.SIGN_PIXELS.x + 3] == 1, "maps and signs are saved with the island")
	check(again.S.players["Ann"].slots[0].uses == 500 and not again.S.has("pics"), "so is the wear on a pen")
	again._die(again.S.players["Ann"], "test")
	check(again.drawing.pics.has("map:Ann"), "you keep your map when you die")
	again.queue_free()
	# an island saved before drawing
	var old: Dictionary = str_to_var(FileAccess.get_file_as_string(SAVE))
	old.erase("pics")
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(var_to_str(old))
	f.close()
	again = _world(false)
	check(again.drawing.pics.is_empty() and again.S.players.has("Ann"), "old saves load")
	again.queue_free()
