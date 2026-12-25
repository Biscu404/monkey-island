extends RefCounted
## Flags: cutting, sealing, saving and sending the cloth. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Drawing = preload("res://scripts/drawing.gd")

const SAVE := "user://selftest_flag.save"

var t
var w
var ann: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	w = _world()
	_cutting()
	_rules()
	_drawing_and_seal()
	_sending()
	_admin()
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


func _reset(a := "", b := "") -> void:
	w.drawing.clear()
	w.S.builds.clear()
	w.set_ap(true, 6)
	w.points["Ann"] = 40
	ann.pos = w.map.test_ground
	ann.act = ""
	ann.cs = ""
	ann.sel = 0
	ann.slots = [null if a == "" else w._new_item(a), null if b == "" else w._new_item(b)]


## A finished flag beside Ann.
func _flag() -> Dictionary:
	var b := {"id": w.S.next_id, "kind": "flag", "pos": ann.pos + Vector2(30, 0), "owner": "Ann", "cost": T.BUILDS.flag.cost.duplicate(), "need": {}, "done": true,
		"fuel": 0.0, "out": false, "paid": 0, "placed": w.S.time, "cloth": w.S.next_id + 1, "rev": 0}
	w.S.next_id += 2
	w.S.builds.append(b)
	return b


func _pic(b: Dictionary):
	return w.drawing.pics.get("cloth:%d" % b.cloth)


func _gone(pic) -> int:
	return 0 if pic == null else pic.pix.count(T.CLOTH_CUT)


func _line(points: Array) -> PackedVector2Array:
	return PackedVector2Array(points)


func _cutting() -> void:
	var p = Drawing.Picture.new(T.FLAG_PIXELS)
	var edge: Dictionary = p.cut_along(_line([Vector2(50, -3), Vector2(50, 50)]))
	check(edge.error == "" and edge.cut.size() == 14 * 44, "a line from edge to edge drops the outer part and the line")
	var corner: Dictionary = p.cut_along(_line([Vector2(54, -2), Vector2(66, 10)]))
	check(corner.error == "" and corner.cut.has(63) and not corner.cut.has(0) and corner.cut.size() < 200, "a corner comes off")
	var loop: Dictionary = p.cut_along(_line([Vector2(20, 10), Vector2(30, 10), Vector2(30, 20), Vector2(20, 20), Vector2(20, 10)]))
	check(loop.cut.size() == 11 * 11 and loop.cut.has(15 * 64 + 25), "a closed loop cuts a hole")
	var nothing: Dictionary = p.cut_along(_line([Vector2(20, 10), Vector2(40, 30)]))
	check(nothing.cut.is_empty() and nothing.error == "", "a line that separates nothing leaves no slit")
	var all: Dictionary = p.cut_along(_line([Vector2(2, -3), Vector2(2, 50)]))
	check(all.cut.is_empty() and all.error == "Too little cloth would be left.", "a line that would take everything is refused")
	var again = Drawing.Picture.new(T.FLAG_PIXELS, p.packed())
	check(again.cut_along(_line([Vector2(54, -2), Vector2(66, 10)])).cut == corner.cut, "the same line gives the same result on client and server")
	p.cut(corner.cut)
	var changed: Array = []
	p.stroke(Vector2i(60, 0), Vector2i(63, 3), 4, 1, 100, changed)
	p.stroke(Vector2i(0, 0), Vector2i(63, 0), 4, 0, 0, changed)
	check(p.pix[63] == T.CLOTH_CUT, "pens and eraser leave cut pixels cut")
	p.wipe()
	check(p.pix[63] == T.CLOTH_CUT and p.pix.count(0) == p.pix.size() - corner.cut.size(), "so does the wipe")


func _rules() -> void:
	var line := _line([Vector2(50, -3), Vector2(50, 50)])
	_reset("pen_charcoal", "snips")
	var b := _flag()
	w._use_build(ann, b)
	w.drawing._on_cut(1, line)
	check(_gone(_pic(b)) == 0, "a pen in hand cuts nothing")
	ann.sel = 1
	w.drawing.tick()
	w._use_build(ann, b)
	ann.pos = b.pos + Vector2(200, 0)
	w.drawing._on_cut(1, line)
	check(_gone(_pic(b)) == 0, "out of reach nothing is cut")
	ann.pos = b.pos - Vector2(30, 0)
	w.drawing._on_cut(1, line)
	check(_gone(_pic(b)) == 14 * 44 and ann.slots[1] != null, "snips cut, and do not wear out")
	ann.slots[1] = null
	w.drawing._on_cut(1, _line([Vector2(30, -3), Vector2(30, 50)]))
	check(_gone(_pic(b)) == 14 * 44, "without snips nothing is cut")
	_reset()
	for i in T.FLAG_MAX:
		w._on_build(1, "flag", ann.pos + Vector2(-60 + i * 50, 40))
		ann.pos = w.map.test_ground
	var mine: Array = w.S.builds.filter(func(f): return f.kind == "flag")
	check(mine.size() == T.FLAG_MAX and mine.all(func(f): return f.cloth != f.id and f.rev == 0), "a flag gets a cloth with its own number")
	check(w.place_error(ann, "flag", ann.pos + Vector2(0, -50)).begins_with("You already have 3 flags"), "at most three flags each")


func _drawing_and_seal() -> void:
	_reset("pen_charcoal", "resin")
	var b := _flag()
	w._use_build(ann, b)
	w.drawing._on_stroke(1, Vector2i(3, 3), Vector2i(8, 3), 1, false)
	check(_pic(b).pix[3 * 64 + 3] == 1 and b.rev == 0 and b.by == "Ann", "drawing on a flag; others are not told at once")
	w.drawing.close(1)
	check(b.rev == 1, "closing the screen tells the others")
	ann.sel = 1
	w._use_build(ann, b)
	check(b.get("sealed", false) and ann.slots[1] == null, "one resin seals it")
	ann.sel = 0
	ann.slots[1] = w._new_item("snips")
	w._use_build(ann, b)
	w.drawing._on_stroke(1, Vector2i(3, 9), Vector2i(8, 9), 1, false)
	w.drawing._on_wipe(1)
	ann.sel = 1
	w._use_build(ann, b)
	w.drawing._on_cut(1, _line([Vector2(50, -3), Vector2(50, 50)]))
	check(_pic(b).pix[9 * 64 + 3] == 0 and _pic(b).pix[3 * 64 + 3] == 1 and _gone(_pic(b)) == 0, "a sealed flag refuses pens, wipe and snips")
	w.drawing.close(1)


func _sending() -> void:
	_reset("pen_charcoal")
	var b := _flag()
	w._use_build(ann, b)
	w.drawing._on_stroke(1, Vector2i(3, 3), Vector2i(8, 3), 1, false)
	var without: int = w.snapshot().size()
	w.drawing.pics["cloth:%d" % b.cloth].pix.fill(1)
	check(absi(w.snapshot().size() - without) < 8, "snapshots carry no picture")
	w.drawing.close(1)
	w.drawing.wanted.clear()
	w.drawing.allow.clear()
	w.flags.kept.clear()
	w.flags.asked.clear()
	w.flags.got(b.cloth, 0, Drawing.Picture.new(T.FLAG_PIXELS))
	w.flags.texture_of(b)
	var at: float = w.flags.asked[b.cloth].at
	w.clock += 0.5
	w.flags.texture_of(b)
	check(w.flags.asked[b.cloth].at == at, "a screen asks once for a change, not every frame")
	w.drawing._on_want(1, b.cloth)
	check(w.flags.kept[b.cloth].rev == b.rev and w.flags.kept[b.cloth].pic.pix[0] == 1 and not w.flags.asked.has(b.cloth), "and gets the new picture without opening it")


func _admin() -> void:
	_reset()
	var Debug = load("res://scripts/debug.gd")
	Debug._flag_kit(w, ann)
	var b: Dictionary = w.S.builds[-1]
	var held: Array = ann.slots.filter(func(it): return it != null).map(func(it): return it.type)
	check(b.kind == "flag" and b.done and "snips" in held, "the debug menu places a finished flag with the things to try it")
	w.drawing._picture("cloth:%d" % b.cloth).pix.fill(1)
	w.drawing._picture("cloth:%d" % b.cloth).pix[63] = T.CLOTH_CUT
	Debug._clear_drawing(w, ann)
	check(_pic(b).pix.count(1) == 0 and _pic(b).pix[63] == T.CLOTH_CUT and b.rev == 1, "clear nearest drawing keeps the shape")


func _saving() -> void:
	_reset("pen_charcoal", "snips")
	var b := _flag()
	var broken := _flag()
	w.drawing._picture("cloth:%d" % broken.cloth)
	w.S.builds.erase(broken)
	ann.sel = 1
	w._use_build(ann, b)
	w.drawing._on_cut(1, _line([Vector2(50, -3), Vector2(50, 50)]))
	w.drawing.close(1)
	ann.sel = 0
	w._use_build(ann, b)
	w.drawing._on_stroke(1, Vector2i(3, 3), Vector2i(8, 3), 1, false)
	w.drawing.close(1)
	b["sealed"] = true
	w._save()
	var again = _world(false)
	var saved: Dictionary = again._find_by_id(again.S.builds, b.id)
	var pic = again.drawing.pics.get("cloth:%d" % b.cloth)
	check(pic != null and _gone(pic) == 14 * 44 and pic.pix[3 * 64 + 3] == 1 and saved.sealed and saved.rev == b.rev, "shape, drawing and seal are saved")
	check(not again.drawing.pics.has("cloth:%d" % broken.cloth), "a broken flag's picture leaves the save")
	again.queue_free()
