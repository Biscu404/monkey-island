extends Control
## The skill tree window (K). Left: the 8 skills with level and XP bar.
## Right: the chosen skill's 20 levels as a path of steps, perks and milestones.
## Hover or click a level to read what it gives.

const T = preload("res://scripts/tune.gd")
const Sk = preload("res://scripts/skills.gd")
const Art = preload("res://scripts/art.gd")

const BG := Color(0.09, 0.13, 0.14, 0.94)
const CARD := Color(1, 1, 1, 0.05)
const CARD_ON := Color(1, 1, 1, 0.13)
const BORDER := Color("b8955f")
const CREAM := Color("f1e4c6")
const DIM := Color("9aa39f")
const LOCKED := Color("4d595c")
const GOLD := Color("e3bf6a")

var world: Node              # the World, to read my XP
var skill := "fishing"       # selected skill id
var hovered := -1            # level under the mouse
var pinned := -1             # level clicked
var hovered_card := ""
var t := 0.0

# layout, rebuilt every draw
var panel := Rect2()
var cards := {}              # id -> Rect2
var nodes := {}              # level -> Vector2
var test_btn := Rect2()
var close_btn := Rect2()


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	hide()


func toggle() -> void:
	visible = not visible
	pinned = -1
	hovered = -1


func _process(dt: float) -> void:
	if visible:
		t += dt
		queue_redraw()


# ---------------------------------------------------------------------
#  Data
# ---------------------------------------------------------------------

func _my_xp() -> Dictionary:
	if world == null or world.S.is_empty():
		return {}
	var me: Dictionary = world.S.players.get(world.my_name, {})
	return me.get("xp", {})


func _xp(id: String) -> int:
	return int(_my_xp().get(id, 0))


func _can_test() -> bool:
	# only on your own offline island: the island server owns real XP
	return world != null and world.is_host and not world.dedicated


func _add_test_xp(amount: int) -> void:
	var me: Dictionary = world.S.players.get(world.my_name, {})
	if me.is_empty():
		return
	if not me.has("xp"):
		me["xp"] = {}
	var cur := int(me.xp.get(skill, 0))
	if Sk.total_xp(me.xp) >= Sk.XP_CAP or cur >= Sk.xp_for_level(Sk.MAX_LEVEL):
		world._toast("At the skill cap. (Fading skills comes later.)" if cur < Sk.xp_for_level(Sk.MAX_LEVEL) else "%s is already maxed." % Sk.SKILLS[skill].name)
		return
	var lv: Array = Sk.add_xp(me.xp, skill, amount)
	if lv[1] > lv[0]:
		world._toast("%s %d!  %s" % [Sk.SKILLS[skill].name, lv[1], Sk.SKILLS[skill].levels[lv[1] - 1][1]])


# ---------------------------------------------------------------------
#  Input
# ---------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not visible or not (event is InputEventKey):
		return
	get_viewport().set_input_as_handled()   # the game behind doesn't get keys while this is open
	if not event.pressed or event.echo:
		return
	var i: int = Sk.ORDER.find(skill)
	match event.physical_keycode:
		KEY_K, KEY_ESCAPE, KEY_TAB: toggle()
		KEY_UP, KEY_W: _select(Sk.ORDER[(i + Sk.ORDER.size() - 1) % Sk.ORDER.size()])
		KEY_DOWN, KEY_S: _select(Sk.ORDER[(i + 1) % Sk.ORDER.size()])
		KEY_LEFT, KEY_A: pinned = clampi(_shown_level() - 1, 1, Sk.MAX_LEVEL)
		KEY_RIGHT, KEY_D: pinned = clampi(_shown_level() + 1, 1, Sk.MAX_LEVEL)


func _select(id: String) -> void:
	skill = id
	pinned = -1


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		hovered = -1
		hovered_card = ""
		for lv in nodes:
			if event.position.distance_to(nodes[lv]) < 20:
				hovered = lv
		for id in cards:
			if cards[id].has_point(event.position):
				hovered_card = id
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if close_btn.has_point(event.position) or not panel.has_point(event.position):
			toggle()
			return
		for id in cards:
			if cards[id].has_point(event.position):
				_select(id)
				return
		for lv in nodes:
			if event.position.distance_to(nodes[lv]) < 20:
				pinned = lv
				return
		if _can_test() and test_btn.has_point(event.position):
			_add_test_xp(100 if not event.shift_pressed else 1000)
	accept_event()


func _shown_level() -> int:
	if hovered > 0:
		return hovered
	if pinned > 0:
		return pinned
	return mini(Sk.level_of(_xp(skill)) + 1, Sk.MAX_LEVEL)


# ---------------------------------------------------------------------
#  Drawing
# ---------------------------------------------------------------------

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.45))
	var w := minf(size.x - 60, 1140)
	var h := minf(size.y - 50, 630)
	panel = Rect2((size - Vector2(w, h)) / 2.0, Vector2(w, h))
	Art.round_rect(self, panel, BG, 16, BORDER, 3)
	var p := panel.position

	# header
	_label(p + Vector2(28, 44), "Skills", 28, CREAM)
	var total := Sk.total_xp(_my_xp())
	_label(p + Vector2(130, 42), "Total XP %s / %s   Fishing levels 1-4 work now (fish at the jetty). The rest is the plan." % [_num(total), _num(Sk.XP_CAP)], 14, DIM)
	close_btn = Rect2(p + Vector2(w - 52, 16), Vector2(34, 34))
	Art.round_rect(self, close_btn, Color(1, 1, 1, 0.08), 8)
	Art.text(self, close_btn.get_center() + Vector2(0, 7), "X", 18, CREAM, Color(0, 0, 0, 0))
	_label(p + Vector2(w - 196, 40), "K or Esc to close", 12, DIM)

	_draw_cards(p + Vector2(18, 66))
	_draw_skill(Rect2(p + Vector2(300, 66), Vector2(w - 320, h - 80)))


func _draw_cards(at: Vector2) -> void:
	cards.clear()
	var y := at.y
	for id in Sk.ORDER:
		var s: Dictionary = Sk.SKILLS[id]
		var xp := _xp(id)
		var lv := Sk.level_of(xp)
		var r := Rect2(Vector2(at.x, y), Vector2(266, 62))
		cards[id] = r
		var on: bool = id == skill
		Art.round_rect(self, r, CARD_ON if on else (Color(1, 1, 1, 0.08) if id == hovered_card else CARD), 10, s.color if on else Color(0, 0, 0, 0), 2 if on else 0)
		_icon(r.position + Vector2(30, 31), id, 19, lv > 0 or on)
		_label(r.position + Vector2(60, 26), s.name, 17, CREAM)
		_label(r.position + Vector2(210, 26), "Lv %d" % lv, 15, GOLD if lv >= 10 else CREAM)
		# xp bar towards the next level
		var bar := Rect2(r.position + Vector2(60, 38), Vector2(190, 8))
		Art.round_rect(self, bar, Color(0, 0, 0, 0.35), 4)
		var f := 1.0 if lv >= Sk.MAX_LEVEL else float(xp - Sk.xp_for_level(lv)) / Sk.xp_to_next(lv)
		if f > 0.01:
			Art.round_rect(self, Rect2(bar.position, Vector2(maxf(8, bar.size.x * f), 8)), s.color, 4)
		y += 68


func _draw_skill(area: Rect2) -> void:
	var s: Dictionary = Sk.SKILLS[skill]
	var xp := _xp(skill)
	var lv := Sk.level_of(xp)
	var p := area.position
	var w := area.size.x

	# title and status
	_icon(p + Vector2(26, 26), skill, 24, true)
	_label(p + Vector2(62, 36), s.name, 30, CREAM)
	var status := "Level %d" % lv
	if lv >= Sk.MAX_LEVEL:
		status += "   Mastered. Title: %s" % s.title
	else:
		status += "   %s / %s XP to level %d" % [_num(xp - Sk.xp_for_level(lv)), _num(Sk.xp_to_next(lv)), lv + 1]
	if lv >= 10 and s.badge != "":
		status += "   Badge: %s" % s.badge
	_label(p + Vector2(62 + _w(s.name, 30) + 18, 35), status, 15, GOLD if lv >= 10 else DIM)
	_para(p + Vector2(4, 70), w - 8, s.blurb, 14, CREAM)
	_para(p + Vector2(4, 96), w - 8, "Level 0: " + s.start, 13, DIM)

	# the 20 levels: two rows of 10
	nodes.clear()
	var gap := w / 10.0
	for row in 2:
		var y := p.y + 172 + row * 112
		var x0 := p.x + gap * 0.5
		var x1 := p.x + gap * 9.5
		draw_line(Vector2(x0, y), Vector2(x1, y), LOCKED, 4)
		var done := clampi(lv - row * 10, 0, 10)
		if done > 1:
			draw_line(Vector2(x0, y), Vector2(x0 + gap * (done - 1), y), s.color, 4)
		for i in 10:
			var level := row * 10 + i + 1
			nodes[level] = Vector2(p.x + gap * (i + 0.5), y)
	# link row 1 to row 2 on the left with a faint bend
	var a: Vector2 = nodes[10]
	var b: Vector2 = nodes[11]
	draw_polyline(PackedVector2Array([a, a + Vector2(gap * 0.4, 0), a + Vector2(gap * 0.4, 56), Vector2(b.x - gap * 0.4, a.y + 56), Vector2(b.x - gap * 0.4, b.y), b]), s.color if lv >= 11 else LOCKED, 2)
	var shown := _shown_level()
	for level in nodes:
		_node(nodes[level], level, s.levels[level - 1], level <= lv, level == lv + 1, level == shown, s.color)

	# details of the shown level
	var d: Array = s.levels[shown - 1]
	var box := Rect2(p + Vector2(0, 350), Vector2(w, area.size.y - 386))
	Art.round_rect(self, box, Color(1, 1, 1, 0.05), 12, s.color if shown <= lv else Color(1, 1, 1, 0.12), 2)
	var kind_name: String = {"step": "Step", "perk": "Perk", "milestone": "Milestone"}[d[0]]
	_label(box.position + Vector2(20, 34), "Level %d   %s" % [shown, kind_name], 14, GOLD if d[0] == "milestone" else DIM)
	_label(box.position + Vector2(20, 64), d[1], 24, CREAM)
	_para(box.position + Vector2(20, 96), box.size.x - 230, d[2], 16, CREAM)
	var have: String
	if shown <= lv:
		have = "Unlocked"
	else:
		have = "Needs %s more XP" % _num(Sk.xp_for_level(shown) - xp)
	_label(box.position + Vector2(box.size.x - 190, 34), have, 14, s.color.lightened(0.3) if shown <= lv else DIM)
	var built := Sk.is_built(skill, shown)
	_label(box.position + Vector2(box.size.x - 190, 56), "In the game now" if built else "Planned, not in the game yet", 12, GOLD if built else DIM)
	test_btn = Rect2()
	if _can_test():
		test_btn = Rect2(box.position + Vector2(box.size.x - 190, box.size.y - 52), Vector2(172, 36))
		Art.round_rect(self, test_btn, Color(1, 1, 1, 0.1), 8, BORDER, 1)
		Art.text(self, test_btn.get_center() + Vector2(0, 5), "+100 XP (practice)", 13, CREAM, Color(0, 0, 0, 0))

	# legend
	var ly := area.end.y - 14
	_star(Vector2(p.x + 10, ly - 5), 8, GOLD)
	_label(Vector2(p.x + 24, ly), "Milestone (5, 10, 15, 20)", 12, DIM)
	_diamond(Vector2(p.x + 214, ly - 5), 7, CREAM)
	_label(Vector2(p.x + 228, ly), "Perk (3, 7, 12, 17)", 12, DIM)
	draw_circle(Vector2(p.x + 372, ly - 5), 5, DIM)
	_label(Vector2(p.x + 384, ly), "Step: one number gets better", 12, DIM)
	_label(Vector2(p.x + w - 250, ly), "Up/Down skill   Left/Right level", 12, DIM)


func _node(c: Vector2, level: int, d: Array, have: bool, next: bool, shown: bool, col: Color) -> void:
	var fill := col if have else Color("2b3638")
	var edge := col.lightened(0.35) if have else (CREAM if next else LOCKED)
	if shown:
		draw_circle(c, 24, Color(1, 1, 1, 0.08))
	if next:
		draw_arc(c, 21 + sin(t * 4.0) * 2.0, 0, TAU, 32, Color(CREAM, 0.5), 2, true)
	match d[0]:
		"milestone":
			_star(c, 19, edge)
			_star(c, 15, GOLD if have else fill)
		"perk":
			_diamond(c, 14, edge)
			_diamond(c, 11, fill)
		_:
			draw_circle(c, 9, edge)
			draw_circle(c, 7, fill)
	Art.text(self, c + Vector2(0, -26), str(level), 12, CREAM if have or next else DIM, Color(0, 0, 0, 0))
	if d[0] != "step":
		Art.text(self, c + Vector2(0, 38), d[1], 11, CREAM if have else DIM, Color(0, 0, 0, 0))


# ---------------------------------------------------------------------
#  Little drawing helpers
# ---------------------------------------------------------------------

func _label(at: Vector2, s: String, sz: int, col: Color) -> void:
	draw_string(ThemeDB.fallback_font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)


func _para(at: Vector2, width: float, s: String, sz: int, col: Color) -> void:
	draw_multiline_string(ThemeDB.fallback_font, at, s, HORIZONTAL_ALIGNMENT_LEFT, width, sz, 3, col)


func _w(s: String, sz: int) -> float:
	return Art.text_width(s, sz)


func _num(n: int) -> String:
	var s := str(n)
	return s if n < 1000 else s.substr(0, s.length() - 3) + "," + s.substr(s.length() - 3)


func _star(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2 + i * PI / 5
		pts.append(c + Vector2.from_angle(a) * (r if i % 2 == 0 else r * 0.48))
	draw_colored_polygon(pts, col)


func _diamond(c: Vector2, r: float, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)]), col)


## A small round badge with a simple picture for each skill.
func _icon(c: Vector2, id: String, r: float, lit: bool) -> void:
	var col: Color = Sk.SKILLS[id].color
	draw_circle(c, r, col if lit else col.darkened(0.55))
	var ink := Color(0.1, 0.12, 0.12, 0.85)
	var k := r / 19.0
	match id:
		"fishing":
			_ellipse(c + Vector2(-2, 0) * k, 9 * k, 5 * k, ink)
			draw_colored_polygon(PackedVector2Array([c + Vector2(6, 0) * k, c + Vector2(12, -6) * k, c + Vector2(12, 6) * k]), ink)
		"gathering":
			draw_circle(c + Vector2(0, 3) * k, 8 * k, ink)
			draw_line(c + Vector2(0, -5) * k, c + Vector2(4, -12) * k, ink, 2.5 * k)
		"scavenging":
			draw_rect(Rect2(c + Vector2(-9, -5) * k, Vector2(18, 13) * k), ink)
			draw_rect(Rect2(c + Vector2(-4, -9) * k, Vector2(8, 4) * k), ink, false, 2 * k)
		"hunting":
			draw_line(c + Vector2(-10, 10) * k, c + Vector2(8, -8) * k, ink, 2.5 * k)
			draw_colored_polygon(PackedVector2Array([c + Vector2(11, -11) * k, c + Vector2(3, -8) * k, c + Vector2(8, -3) * k]), ink)
		"fighting":
			draw_line(c + Vector2(-9, -9) * k, c + Vector2(9, 9) * k, ink, 3 * k)
			draw_line(c + Vector2(9, -9) * k, c + Vector2(-9, 9) * k, ink, 3 * k)
		"medicine":
			draw_rect(Rect2(c + Vector2(-3, -10) * k, Vector2(6, 20) * k), ink)
			draw_rect(Rect2(c + Vector2(-10, -3) * k, Vector2(20, 6) * k), ink)
		"sneaking":
			_ellipse(c + Vector2(0, 2) * k, 11 * k, 5 * k, ink)
			draw_circle(c + Vector2(0, 2) * k, 3 * k, col if lit else col.darkened(0.55))
		"endurance":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, 10) * k, c + Vector2(-10, -1) * k, c + Vector2(-5, -8) * k, c + Vector2(0, -3) * k, c + Vector2(5, -8) * k, c + Vector2(10, -1) * k]), ink)


func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 20:
		pts.append(c + Vector2(cos(i * TAU / 20) * rx, sin(i * TAU / 20) * ry))
	draw_colored_polygon(pts, col)
