extends Control
## The skills window (K), plain for now. Left: the eight skills with level and XP bar.
## Right: the survivor level with its next reward, and the chosen skill's numbers now and at the next level.

const T = preload("res://scripts/tune.gd")
const Sk = preload("res://scripts/skills.gd")
const UiArt = preload("res://scripts/ui_art.gd")
const Pix = preload("res://scripts/pix.gd")

const SIZE := Vector2(760, 500)
const ROW := 50.0

var world: Node              # the World, to read my XP
var skill := "foraging"      # the chosen skill

# layout, rebuilt every draw
var panel := Rect2()
var rows := {}               # id -> Rect2


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hide()


func toggle() -> void:
	visible = not visible


func _process(_dt: float) -> void:
	if visible:
		queue_redraw()


func _me() -> Dictionary:
	if world == null or world.S.is_empty():
		return {}
	return world.S.players.get(world.my_name, {})


func _input(event: InputEvent) -> void:
	if not visible or not (event is InputEventKey):
		return
	get_viewport().set_input_as_handled()   # the game behind doesn't get keys while this is open
	if not event.pressed or event.echo:
		return
	var i: int = Sk.ORDER.find(skill)
	match event.physical_keycode:
		KEY_K, KEY_ESCAPE, KEY_TAB: toggle()
		KEY_UP, KEY_W: skill = Sk.ORDER[(i + Sk.ORDER.size() - 1) % Sk.ORDER.size()]
		KEY_DOWN, KEY_S: skill = Sk.ORDER[(i + 1) % Sk.ORDER.size()]


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not panel.has_point(event.position):
			toggle()
		for id in rows:
			if rows[id].has_point(event.position):
				skill = id
	accept_event()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.45))
	panel = Rect2(((size - SIZE) / 2.0).round(), SIZE)
	UiArt.frame(self, panel.grow(14.0))
	UiArt.paper(self, panel)
	var p := panel.position
	var me := _me()
	var xp: Dictionary = me.get("xp", {})

	# the eight skills
	rows.clear()
	var y := p.y + 16.0
	for id in Sk.ORDER:
		var r := Rect2(Vector2(p.x + 14.0, y), Vector2(250.0, ROW - 4.0))
		rows[id] = r
		if id == skill:
			draw_rect(r, Color(0, 0, 0, 0.12))
			draw_rect(r, UiArt.INK, false, 2.0)
		var lv := Sk.skill_level(xp, id)
		_text(r.position + Vector2(10, 2), Sk.SKILLS[id].name)
		_right(Vector2(r.end.x - 10.0, r.position.y + 2.0), str(lv))
		if Sk.BARS.has(id):   # two thin bars: melee over ranged
			_bar(Rect2(r.position + Vector2(10, 28), Vector2(230, 5)), _towards(xp, "melee"), Sk.SKILLS[id].color)
			_bar(Rect2(r.position + Vector2(10, 36), Vector2(230, 5)), _towards(xp, "ranged"), Sk.SKILLS[id].color)
		else:
			_bar(Rect2(r.position + Vector2(10, 30), Vector2(230, 8)), _towards(xp, id), Sk.SKILLS[id].color)
		y += ROW

	# the survivor level
	var at := p + Vector2(292, 20)
	var sxp := int(me.get("sxp", 0))
	var slv := Sk.survivor_level(sxp)
	_text(at, "Survivor level %d" % slv)
	var share := 1.0
	if slv < T.SURVIVOR_MAX:
		share = float(sxp - Sk.survivor_xp_for(slv)) / (Sk.survivor_xp_for(slv + 1) - Sk.survivor_xp_for(slv))
	_bar(Rect2(at + Vector2(0, 28), Vector2(450, 8)), share, UiArt.GOLD)
	if slv < T.SURVIVOR_MAX:
		var next := "Level %d: +%d action points" % [slv + 1, T.SURVIVOR_AP]
		if T.SURVIVOR_REFILLS.has(slv + 1):
			next += ", refills give %d" % T.SURVIVOR_REFILLS[slv + 1]
		_soft(at + Vector2(0, 42), next)
	draw_rect(Rect2(at + Vector2(0, 74), Vector2(450, 2)), UiArt.INK_SOFT)

	# the chosen skill
	at = p + Vector2(292, 108)
	_text(at, "%s %d" % [Sk.SKILLS[skill].name, Sk.skill_level(xp, skill)])
	at.y += 30.0
	var maxed := true
	for bar in Sk.BARS.get(skill, [skill]):
		var lv := Sk.bar_level(xp, bar)
		var line: String = (Sk.title(bar) + " %d   " % lv) if Sk.BARS.has(skill) else ""
		if lv >= Sk.bar_max(bar):
			line += "Highest level"
		else:
			maxed = false
			line += "%d / %d XP" % [int(xp.get(bar, 0)) - Sk.xp_for_level(lv), Sk.xp_to_next(lv)]
		_soft(at, line)
		at.y += 24.0
	at.y += 8.0
	_soft(at, "Now")
	if not maxed:
		_soft(at + Vector2(360, 0), "Next")
	at.y += 28.0
	var now := Sk.stats(xp, skill)
	var next := Sk.stats(xp, skill, 1)
	for i in now.size():
		_text(at, now[i][0])
		_right(at + Vector2(350, 0), now[i][1])
		if not maxed:
			_right(at + Vector2(440, 0), next[i][1])
		at.y += 28.0
	_soft(p + Vector2(292, SIZE.y - 34), Sk.SKILLS[skill].blurb)


## How far a bar is towards its next level, 0..1.
func _towards(xp: Dictionary, bar: String) -> float:
	var lv := Sk.bar_level(xp, bar)
	return 1.0 if lv >= Sk.bar_max(bar) else float(int(xp.get(bar, 0)) - Sk.xp_for_level(lv)) / Sk.xp_to_next(lv)


func _bar(r: Rect2, share: float, col: Color) -> void:
	draw_rect(r, Color(0, 0, 0, 0.25))
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(share, 0.0, 1.0), r.size.y)), col)


func _text(at: Vector2, s: String) -> void:
	Pix.draw(self, at, s, UiArt.INK, false)


func _soft(at: Vector2, s: String) -> void:
	Pix.draw(self, at, s, UiArt.INK_SOFT, false)


func _right(at: Vector2, s: String) -> void:
	Pix.draw(self, at - Vector2(Pix.width(s), 0), s, UiArt.INK, false)
