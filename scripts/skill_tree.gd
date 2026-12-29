extends Control
## The skills book (K): a field journal. The Survival page, with the camp that grows with the level, and one page
## for each of the seven skills. The pictures are in art/ui/skills_book (made in art-lab/skills-book); the layout
## is compose() in art-lab/skills-book/source/export.py. All positions here are in art pixels: one is 2 screen units.

const Keys = preload("res://scripts/keys.gd")
const T = preload("res://scripts/tune.gd")
const Sk = preload("res://scripts/skills.gd")
const Pix = preload("res://scripts/pix.gd")

const PX := 2.0
const BOOK := Vector2(640, 360)
const ART := "res://art/ui/skills_book/%s.png"
const PAGES := ["survival"] + Sk.ORDER   # in the order of the tabs

const INK := Color8(59, 47, 47)
const CHAR := Color8(46, 38, 36)
const SEP := Color8(110, 78, 58)
const SOFT := Color8(122, 100, 80)
const RUST := Color8(166, 64, 40)
const GREEN := Color8(46, 112, 52)

# the right edge of the text on the left and on the right page
const LEFT_END := 312
const RIGHT_END := 590

# what the survivor wrote under each skill
const NOTES := {
	"foraging": ["When I began I ate the", "first thing I found."],
	"fishing": ["When I began, half my", "casts came back empty."],
	"building": ["My first wall fell over", "before I let go of it."],
	"crafting": ["My first axe came apart", "on the first swing."],
	"fighting": ["I used to swing blindly."],
	"defence": ["When I began I flinched", "at everything."],
	"sneaking": ["Every twig on this island", "used to give me away."],
}

var world: Node              # the World, to read my XP
var page := "survival"
var _shown := []             # what the last drawing was made from
var _tex := {}               # pictures already shown; held here, or the drawing would lose them


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(queue_redraw)
	hide()


func toggle() -> void:
	visible = not visible
	if visible:
		page = "survival"
		queue_redraw()


func _process(_dt: float) -> void:
	if visible and _state() != _shown:
		queue_redraw()


func _me() -> Dictionary:
	if world == null or world.S.is_empty():
		return {}
	return world.S.players.get(world.my_name, {})


## Everything the open page depends on. The bonus time is shown in minutes only.
func _state() -> Array:
	var me := _me()
	var mine: Dictionary = me.get("var", {})
	return [page, int(me.get("sxp", 0)), me.get("xp", {}).duplicate(), mine.get("bonus", ""),
		ceili(mine.get("left", 0) / 60.0), mine.get("day", {}).duplicate(true), mine.get("reset", 0)]


func _input(event: InputEvent) -> void:
	if not visible or not (event is InputEventKey):
		return
	get_viewport().set_input_as_handled()   # the game behind doesn't get keys while this is open
	if not event.pressed or event.echo:
		return
	var i: int = PAGES.find(page)
	var k: Key = event.physical_keycode
	var action := Keys.of_event(event)
	if k == KEY_ESCAPE or k == KEY_TAB or action == "skills":
		toggle()
	elif k == KEY_UP or action == "up":
		page = PAGES[(i + PAGES.size() - 1) % PAGES.size()]
	elif k == KEY_DOWN or action == "down":
		page = PAGES[(i + 1) % PAGES.size()]


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		click(((event.position - _origin()) / PX).floor())
	accept_event()


## A click at `at`, in art pixels from the book's top left corner.
func click(at: Vector2) -> void:
	for id in PAGES:
		if tab_rect(id).has_point(at):
			page = id
			return
	if page == "survival":
		for i in Sk.ORDER.size():
			var p := _hand_at(i)
			if Rect2(p.x - 2, p.y - 6, 126, 27).has_point(at):
				page = Sk.ORDER[i]
				return
	if not Rect2(Vector2.ZERO, BOOK).has_point(at):
		toggle()


static func tab_rect(id: String) -> Rect2:
	var i := PAGES.find(id)
	return Rect2(600, 24, 38, 42) if i == 0 else Rect2(600, 74 + (i - 1) * 37, 38, 33)


## The number of the camp picture for a Survival level.
static func camp_of(level: int) -> int:
	@warning_ignore("integer_division")
	return clampi(level, 0, T.SURVIVOR_MAX) / 2 * 2


func _origin() -> Vector2:
	return ((size - BOOK * PX) / 2.0).round()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.45))
	_shown = _state()
	var o := _origin()
	for it in items():
		var at: Vector2 = o + it.at * PX
		if it.has("text"):
			Pix.draw(self, at, it.text, it.color, false, it.scale)
		else:
			if not _tex.has(it.pic):
				_tex[it.pic] = load(ART % it.pic)   # loaded when first shown
			var tex: Texture2D = _tex[it.pic]
			var part := Vector2(it.get("width", tex.get_width()), tex.get_height())
			draw_texture_rect_region(tex, Rect2(at, part * PX), Rect2(Vector2.ZERO, part))


# --- What is on the open page ----------------------------------------------------
# A list of {pic, at, width?} and {text, at, color, scale}, so it can be checked without a screen.

func items() -> Array:
	var out := [_pic("book_" + page, 0, 0)]
	var me := _me()
	if page == "survival":
		_survival(out, me)
	else:
		_skill(out, me, page)
	return out


func _survival(out: Array, me: Dictionary) -> void:
	var sxp := int(me.get("sxp", 0))
	var lv := Sk.survivor_level(sxp)
	var last := lv >= T.SURVIVOR_MAX
	out.append(_text(38, 24, "Survival", CHAR, 3))
	out.append(_text(200, 48, "my camp so far", SEP))
	out.append(_pic("camp_%02d" % camp_of(lv), 22, 56))
	_level(out, lv)
	if not last:
		var have := sxp - Sk.survivor_xp_for(lv)
		var need := Sk.survivor_xp_for(lv + 1) - Sk.survivor_xp_for(lv)
		_xp_number(out, 218, have, need)
		_xp_stroke(out, 242, float(have) / need)
	out.append(_text(108, 256, "%d things each refill" % Sk.refill(lv), INK))
	for at in T.SURVIVOR_REFILL_AT:
		if at > lv:
			out.append(_text(108, 270, "%d at level %d" % [Sk.refill(at), at], GREEN))
			break
	out.append(_text(108, 288, "If I die I keep %d%%" % roundi(Sk.keep_share(sxp) * 100.0), SEP))
	out.append(_text(40, 310, "The camp changes as I do.", SOFT))
	out.append(_text(334, 26, "What changed in me", CHAR, 2))
	out.append(_text(334, 192, "What my hands know", CHAR, 2))
	var now := Sk.bonuses(lv)
	var next := Sk.bonuses(lv + 1)
	for i in now.size():
		@warning_ignore("integer_division")
		var p := Vector2(336 + i % 2 * 134, 66 + i / 2 * 40)
		var w := int(Pix.width(now[i][1]) / PX)
		out.append(_text(p.x, p.y, now[i][0], SEP))
		out.append(_text(p.x, p.y + 15, now[i][1], CHAR))
		if not last:
			out.append(_pic("arrow_green", p.x + w + 2, p.y + 12))
			out.append(_text(p.x + w + 30, p.y + 15, next[i][1], GREEN))
	var xp: Dictionary = me.get("xp", {})
	for i in Sk.ORDER.size():
		var id: String = Sk.ORDER[i]
		var p := _hand_at(i)
		out.append(_pic("mark_" + id, p.x - 1, p.y - 2))
		out.append(_text(p.x + 22, p.y + 1, Sk.SKILLS[id].name, INK))
		out.append(_text(p.x + 96, p.y - 6, str(Sk.skill_level(xp, id)), CHAR, 2))


## Where the i-th skill stands under "What my hands know".
static func _hand_at(i: int) -> Vector2:
	@warning_ignore("integer_division")
	return Vector2(336 + i % 2 * 134, 230 + i / 2 * 27)


func _skill(out: Array, me: Dictionary, id: String) -> void:
	var xp: Dictionary = me.get("xp", {})
	var mine: Dictionary = me.get("var", {})
	var bars: Array = Sk.BARS.get(id, [id])
	var lv := Sk.skill_level(xp, id)
	out.append(_text(38, 24, Sk.SKILLS[id].name, CHAR, 3))
	out.append(_pic("painting_" + id, 26, 60))
	_level(out, lv)

	var y := 234
	if bars.size() > 1:   # two bars, each with its own line for today
		for bar in bars:
			var l := Sk.bar_level(xp, bar)
			out.append(_text(108, y - 4, "%s %d" % [Sk.title(bar), l], CHAR))
			if l < Sk.bar_max(bar):
				var have := int(xp.get(bar, 0)) - Sk.xp_for_level(l)
				var need := Sk.xp_to_next(l)
				var s := "%d of %d XP" % [have, need]
				out.append(_text(298 - int(Pix.width(s) / PX), y - 4, s, RUST))
				_xp_stroke(out, y + 10, float(have) / need)
				if l >= T.XP_DAY_FREE_LEVEL:
					out.append(_text(108, y + 20, _day_line(mine, bar), SEP))
			y += 42
		out.append(_text(108, y, NOTES[id][0], INK))
	else:
		if lv < Sk.bar_max(id):
			var have := int(xp.get(id, 0)) - Sk.xp_for_level(lv)
			var need := Sk.xp_to_next(lv)
			_xp_number(out, y, have, need)
			_xp_stroke(out, y + 24, float(have) / need)
			if lv >= T.XP_DAY_FREE_LEVEL:
				out.append(_text(108, y + 36, _day_line(mine, id), SEP))
		if mine.get("bonus", "") == id:
			out.append(_text(108, y + 50, "+%d%% XP for %d min" % [roundi(T.XP_BONUS * 100), ceili(mine.left / 60.0)], GREEN))
		out.append(_text(108, y + 66, NOTES[id][0], INK))
		out.append(_text(108, y + 80, NOTES[id][1], INK))

	var title := "Level %d" % lv
	out.append(_text(334, 26, title, CHAR, 2))
	if lv < Sk.bar_max(bars[0]):
		var x := 334 + int(Pix.width(title) / PX) * 2 + 8
		out.append(_pic("arrow_green", x, 30))
		out.append(_text(x + 34, 26, str(lv + 1), GREEN, 2))

	var now := Sk.stats(xp, id)
	var next := Sk.stats(xp, id, 1)
	var first := Sk.stats({}, id)
	var step: int = {3: 84, 4: 66, 5: 53}.get(now.size(), 265 / now.size())
	for i in now.size():
		var at := 66 + i * step
		out.append(_text(336, at, now[i][0], CHAR))
		var s: String = "first day " + first[i][1]
		out.append(_text(586 - int(Pix.width(s) / PX), at, s, SEP))
		out.append(_text(340, at + 16, now[i][1], CHAR, 2))
		if not _at_top(xp, id, i):
			var wide := int(Pix.width(next[i][1]) / PX) * 2
			var ring := "s" if wide <= 36 else ("m" if wide <= 60 else "l")
			out.append(_pic("arrow_rust", 428, at + 19))
			out.append(_text(476, at + 16, next[i][1], GREEN, 2))
			@warning_ignore("integer_division")
			out.append(_pic("ring_next_" + ring, 476 + wide / 2 - 60, at + 9))
		if i < now.size() - 1:
			out.append(_pic("row_line", 335, at + step - 9))


## True when stat `i` of a skill has no next level left. Fighting: two melee stats, two ranged, then the shared ones.
static func _at_top(xp: Dictionary, id: String, i: int) -> bool:
	if not Sk.BARS.has(id):
		return Sk.skill_level(xp, id) >= Sk.bar_max(id)
	if i < 4:
		var bar: String = Sk.BARS[id][0 if i < 2 else 1]
		return Sk.bar_level(xp, bar) >= Sk.bar_max(bar)
	return Sk.skill_level(xp, id) >= Sk.bar_max(Sk.BARS[id][0])


## The big level number in its red ring.
func _level(out: Array, n: int) -> void:
	var digits := str(n).length()
	out.append(_pic("ring_level_%d" % digits, 66 - (40 if digits == 1 else 50), 198))
	out.append(_text(66 - int(Pix.width(str(n)) / PX) * 2, 218, str(n), CHAR, 4))
	@warning_ignore("integer_division")
	out.append(_text(66 - int(Pix.width("level") / PX) / 2, 288, "level", INK))


func _xp_number(out: Array, y: int, have: int, need: int) -> void:
	out.append(_text(108, y, str(have), RUST, 2))
	out.append(_text(108 + int(Pix.width(str(have)) / PX) * 2 + 6, y + 7, "of %d XP" % need, INK))


## The thin line, the ink up to your share and the green tip at its end.
func _xp_stroke(out: Array, y: int, share: float) -> void:
	var a := 2 + int(160 * clampf(share, 0.0, 1.0))
	out.append(_pic("xp_line", 108, y))
	var ink := _pic("xp_ink", 108, y)
	ink["width"] = a
	out.append(ink)
	if a + 9 < 166:
		out.append(_pic("xp_tip", 108 + a - 1, y))


## What today has left of full XP in `bar`, as the host told it.
func _day_line(mine: Dictionary, bar: String) -> String:
	var d: Array = mine.get("day", {}).get(bar, [100, int(T.XP_DAY_LEVELS * 10)])
	if d[0] >= 100:
		return "Full XP for %.1f more levels today" % (d[1] / 10.0)
	var m := int(mine.get("reset", 0))
	@warning_ignore("integer_division")
	var left := "%d h %d min" % [m / 60, m % 60] if m >= 60 else "%d min" % m
	return "%d%% XP. Full again in %s" % [d[0], left]


static func _pic(name: String, x: float, y: float) -> Dictionary:
	return {"pic": name, "at": Vector2(x, y)}


static func _text(x: float, y: float, s: String, col: Color, k := 1) -> Dictionary:
	return {"text": s, "at": Vector2(x, y), "color": col, "scale": k}
