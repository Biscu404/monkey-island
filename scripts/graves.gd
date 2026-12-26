extends RefCounted
## Burying the dead and the graves that are left. The host decides everything except how a grave looks.
## A grave is an entry of S.graves: {id, pos, name, days, since}, plus `visit` while it has a marker and `fall`
## once it has started to fall. The marker is a build ("grave_marker", its `grave` is the grave's id), so it is
## placed, filled, sealed and broken like any other, and its drawing travels like a flag's (drawing.gd).

const T = preload("res://scripts/tune.gd")

const MOUND := preload("res://art/things/grave_mound.png")
const HEAP := preload("res://art/things/grave_heap.png")
const BOARD := preload("res://art/builds/grave_marker.png")
const MOSS := preload("res://art/things/grave_moss.png")
const PUFFS := preload("res://art/things/grave_puffs.png")
const TOP := [3, 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 2, 3]   # the board's rounded top (tools/grave_art.py)
const INK := 0.88
const SHADE := Color(0.08, 0.055, 0.04, 0.2)
const BOARD_AT := Vector2(-16, -33)   # the board's top left corner, from the grave's spot

static var _mask := PackedByteArray()
static var _ink := {}    # cloth -> [picture texture it was made from, texture of the ink alone]

var w                    # the world
var fell := {}           # a screen: grave id -> the clock when its fall started here


## The pixels of a new board picture: see-through and closed to the pen outside the planks.
static func mask() -> PackedByteArray:
	if _mask.is_empty():
		_mask.resize(T.GRAVE_PIXELS.x * T.GRAVE_PIXELS.y)
		for y in T.GRAVE_PIXELS.y:
			for x in T.GRAVE_PIXELS.x:
				var hx: int = x / 2
				var hy: int = y / 2
				if hx < 1 or hx > 14 or hy <= TOP[hx] or TOP[hx - 1] > hy or TOP[hx + 1] > hy:
					_mask[y * T.GRAVE_PIXELS.x + x] = T.CLOTH_CUT
	return _mask


# --- bodies ---------------------------------------------------------------------------

## The body `nm` can take hold of or bury, or {}.
static func corpse_near(w, pos: Vector2, nm: String) -> Dictionary:
	var best := {}
	var far: float = T.INTERACT_RANGE
	for c in w.S.corpses:
		if c.get("by", "") != "" and c.by != nm:
			continue
		var d: float = pos.distance_to(where(w, c))
		if c.get("by", "") == nm:
			return c
		if d < far:
			far = d
			best = c
	return best


## Where a body lies: behind whoever drags it.
static func where(w, c: Dictionary) -> Vector2:
	var by: String = c.get("by", "")
	if by == "" or not w.S.players.has(by):
		return c.pos
	var p: Dictionary = w.S.players[by]
	return w.disp.get(by, p.pos) - Vector2(p.face * 22.0, 0)


static func dragging(w, p: Dictionary) -> Dictionary:
	var c: Dictionary = w._find_by_id(w.S.corpses, p.get("drag", 0))
	return c if c.get("by", "") == p.name else {}


## E on a body: take hold of it, or let go.
static func grab(w, p: Dictionary, id: int) -> void:
	if not dragging(w, p).is_empty():
		release(w, p)
		return
	var c: Dictionary = w._find_by_id(w.S.corpses, id)
	if c.is_empty() or p.pos.distance_to(where(w, c)) >= T.INTERACT_RANGE:
		return
	if c.get("by", "") != "":
		w._tell(p, "Someone else has them.")
		return
	c["by"] = p.name
	p["drag"] = c.id


static func release(w, p: Dictionary) -> void:
	var c := dragging(w, p)
	if not c.is_empty():
		var at: Vector2 = p.pos - Vector2(p.face * 22.0, 0)
		c.pos = at if w.map.walkable(at) else p.pos
		c.erase("by")
	p["drag"] = 0


## "" when a grave can be dug here.
static func ground_error(w, at: Vector2) -> String:
	if not w.map.decor.ground_at(at) in ["sand", "grass"] or not w.map.walkable(at) or w.map.is_water(at) \
			or (not w.map.deck.is_empty() and w.map.deck.has(w.Bridge.cell(at))):
		return "You can only dig a grave in grass or sand."
	for g in w.S.graves:
		if at.distance_to(g.pos) < T.GRAVE_APART:
			return "Too close to another grave."
	return ""


## E held with the digging stick beside a body: check, then start the work.
static func start_burying(w, p: Dictionary) -> void:
	var c := corpse_near(w, p.pos, p.name)
	if c.is_empty():
		return
	if w._held_type(p) != "digging_stick":
		w._tell(p, "You need a digging stick to bury someone.")
		return
	var why := ground_error(w, where(w, c))
	if why != "":
		w._tell(p, why)
		return
	w._start(p, "bury", T.BURY_SECS - T.HOLD_TAP, "Burying %s" % c.name, {"id": c.id})


static func bury(w, p: Dictionary, id: int) -> void:
	var c: Dictionary = w._find_by_id(w.S.corpses, id)
	if c.is_empty() or w._held_type(p) != "digging_stick" or p.pos.distance_to(where(w, c)) >= T.INTERACT_RANGE * 1.5:
		return
	if c.get("by", "") not in ["", p.name]:
		return
	var at: Vector2 = where(w, c).round()
	var why := ground_error(w, at)
	if why != "":
		w._tell(p, why)
		return
	w._wear_slot(p, w._sel(p))
	if c.get("by", "") == p.name:
		p["drag"] = 0
	w.S.corpses.erase(c)
	add(w, c.id, at, c.name, c.get("days", 0))
	w._tell(p, "You buried %s." % c.name)


static func add(w, id: int, at: Vector2, nm: String, days: int) -> Dictionary:
	var g := {"id": id, "pos": at, "name": nm, "days": days, "since": w.S.time}
	w.S.graves.append(g)
	return g


# --- markers --------------------------------------------------------------------------

static func marker_of(w, g: Dictionary) -> Dictionary:
	for b in w.S.builds:
		if b.kind == "grave_marker" and b.get("grave", 0) == g.id:
			return b
	return {}


static func grave_of(w, b: Dictionary) -> Dictionary:
	return w._find_by_id(w.S.graves, b.get("grave", 0))


## The mound without a marker (or an outline of one) nearest `at`, or {}.
static func free_mound(w, at: Vector2) -> Dictionary:
	var best := {}
	var far: float = T.INTERACT_RANGE
	for g in w.S.graves:
		var d: float = at.distance_to(g.pos)
		if d < far and marker_of(w, g).is_empty():
			far = d
			best = g
	return best


static func visit(w, b: Dictionary) -> void:
	var g := grave_of(w, b)
	if not g.is_empty() and not g.has("fall"):
		g["visit"] = w.S.time


static func falling(w, b: Dictionary) -> bool:
	return b.kind == "grave_marker" and grave_of(w, b).has("fall")


## Seconds since it started to fall.
static func fallen(w, g: Dictionary) -> float:
	return (w.S.time - float(g.fall)) / maxf(1.0, float(w.S.speed))


static func days_left(w, g: Dictionary) -> float:
	return T.GRAVE_DAYS - (w.S.time - float(g.get("visit", g.since))) / T.DAY


static func remove(w, g: Dictionary) -> void:
	var b := marker_of(w, g)
	if not b.is_empty():
		w.drawing.pics.erase("grave:%d" % b.cloth)
		w.S.builds.erase(b)
	w.S.graves.erase(g)


static func seen(w, at: Vector2) -> bool:
	for p in w.S.players.values():
		if not p.asleep and not p.down and absf(p.pos.x - at.x) < T.GRAVE_SEE.x and absf(p.pos.y - at.y) < T.GRAVE_SEE.y:
			return true
	return false


## Host, every step.
static func tick(w) -> void:
	for p in w.S.players.values():
		if p.get("drag", 0) != 0 and (p.asleep or p.down or w.Traps.tied(p) or dragging(w, p).is_empty()):
			release(w, p)
	for c in w.S.corpses:   # whoever had it is gone
		if c.get("by", "") != "" and w.S.players.get(c.by, {}).get("drag", 0) != c.id:
			c.erase("by")
	var newest := {}
	var marked: Array = []
	for g in w.S.graves.duplicate():
		if g.has("fall"):
			if fallen(w, g) >= T.GRAVE_FALL_SECS:
				remove(w, g)
			continue
		var b := marker_of(w, g)
		if b.is_empty() or not b.done:
			if g.has("visit"):   # the marker was broken: the mound stays a while
				g.erase("visit")
				g.since = w.S.time
			if w.S.time - g.since >= T.GRAVE_BARE_DAYS * T.DAY:
				remove(w, g)
			continue
		if not g.has("visit"):
			g["visit"] = w.S.time
			newest = g
		marked.append(g)
		var left := days_left(w, g)
		if left <= -T.GRAVE_LATE_DAYS:
			remove(w, g)
		elif left <= 0.0 and seen(w, g.pos):
			g["fall"] = w.S.time
	while marked.size() > T.GRAVE_MAX:
		var oldest := {}
		for g in marked:
			if g.id != newest.get("id", -1) and (oldest.is_empty() or g.visit < oldest.visit):
				oldest = g
		marked.erase(oldest)
		remove(w, oldest)


# --- how it looks ---------------------------------------------------------------------

func _puff(at: Vector2, size: float, frame: int) -> void:
	var s := maxf(2.0, roundf(size / 2.0) * 2.0)
	w.draw_texture_rect_region(PUFFS, Rect2((at - Vector2(s, s) / 2.0).round(), Vector2(s, s)), Rect2(frame * 8, 0, 8, 8))


## The drawing alone, as see-through pixels, from the picture the flags keep.
func _ink_of(b: Dictionary) -> Texture2D:
	if int(b.get("rev", 0)) == 0:
		return null
	var tex: Texture2D = w.flags.texture_of(b)
	var cloth: int = b.cloth
	var have: Array = _ink.get(cloth, [])
	if not have.is_empty() and have[0] == tex:
		return have[1]
	var pic = w.flags.kept.get(cloth, {}).get("pic")
	if pic == null:
		return null
	var img := Image.create_empty(pic.wide, pic.high, false, Image.FORMAT_RGBA8)
	for i in pic.pix.size():
		var v: int = pic.pix[i]
		if v != 0 and v != T.CLOTH_CUT:
			img.set_pixel(i % pic.wide, i / pic.wide, Color(T.DYES[mini(v, T.DYES.size()) - 1].color, INK))
	var ink := ImageTexture.create_from_image(img)
	if _ink.size() > T.FLAG_TEXTURES:
		_ink.clear()
	_ink[cloth] = [tex, ink]
	return ink


## The board's top `rows` pixels with what is on it, its top left corner at `at`.
func _board(b: Dictionary, at: Vector2, rows: int, old: bool, shade := Color.WHITE) -> void:
	w.draw_texture_rect_region(BOARD, Rect2(at, Vector2(32, rows)), Rect2(0, 0, 16, rows / 2.0), shade)
	var ink := _ink_of(b)
	if ink != null:
		var high := mini(rows, T.GRAVE_PIXELS.y)
		w.draw_texture_rect_region(ink, Rect2(at, Vector2(32, high)), Rect2(0, 0, 32, high), shade)
	if old:
		w.draw_texture_rect_region(MOSS, Rect2(at, Vector2(32, rows)), Rect2(0, 0, 16, rows / 2.0), shade)
	if b.get("sealed", false):   # resin catches the light
		w.draw_rect(Rect2(at + Vector2(6, 4), Vector2(2, 12)), Color(1.0, 0.95, 0.7, 0.55))


## Draws the grave. The world's transform is at the grave's spot when called, and is left there.
func draw(g: Dictionary) -> void:
	var at: Vector2 = g.pos
	var t := -1.0
	if g.has("fall"):
		if not fell.has(g.id):
			fell[g.id] = w.clock - fallen(w, g)   # late arrivals see the rest of it
		t = w.clock - fell[g.id]
	var b := marker_of(w, g)
	if not b.is_empty() and not b.done:
		b = {}
	var dust := (t - 2.4) / 1.3
	if dust < 0.3:
		w.draw_colored_polygon(PackedVector2Array([Vector2(-28, 7), Vector2(-20, 14), Vector2(24, 14), Vector2(33, 6), Vector2(24, 0)]), SHADE)
		w.draw_texture_rect(MOUND, Rect2(-30, -13, 60, 26), false)
		if not b.is_empty():
			_standing(g, b, t)
	if dust >= 0.0 and dust < 1.0:
		var rnd := RandomNumberGenerator.new()
		rnd.seed = g.id
		var spread := 1.0 - pow(1.0 - minf(1.0, dust * 1.5), 3.0)
		var grown := minf(1.0, 0.45 + dust * 3.0) * (1.0 - maxf(0.0, dust - 0.45) * 1.7)
		var frame := 0 if dust < 0.55 else 1 if dust < 0.7 else 2 if dust < 0.85 else 3
		for i in 26:
			var a := rnd.randf() * TAU
			var far := rnd.randf_range(0.35, 1.0) * spread
			var size := rnd.randf_range(2.0, 5.6) * grown * 4.0
			if size >= 3.0:
				_puff(Vector2(cos(a) * 52.0 * far, sin(a) * 20.0 * far - 18.0 * dust * far), size, frame)


func _standing(g: Dictionary, b: Dictionary, t: float) -> void:
	var at: Vector2 = g.pos
	var old := days_left(w, g) <= T.GRAVE_DAYS - T.GRAVE_OLD_DAYS
	if t < 2.4 and t >= 2.0:   # tipping forward over the grave
		var k := cos(pow((t - 2.0) / 0.4, 2.0) * deg_to_rad(158.0))
		var high := maxf(3.0 / 30.0, absf(k))
		if k >= 0.0:
			w.draw_set_transform(at + Vector2(0, -3), 0.0, Vector2(1, high))
			_board(b, Vector2(-16, -30), 30, old)
		else:
			w.draw_set_transform(at + Vector2(0, -13), 0.0, Vector2(1, -high))
			_board(b, Vector2(-16, -30 ), 30, old, Color(0.78, 0.74, 0.7))
		w._local(at)
		return
	if t >= 2.4:   # flat, with one small bounce
		var hop := roundf(maxf(0.0, sin((t - 2.4) / 0.18 * PI)) * 3.0) if t < 2.58 else 0.0
		w.draw_set_transform(at + Vector2(0, -13 - hop), 0.0, Vector2(1, -cos(deg_to_rad(158.0))))
		_board(b, Vector2(-16, -30), 30, old, Color(0.78, 0.74, 0.7))
		w._local(at)
		return
	var lean := deg_to_rad(7.0) if old else 0.0
	if t >= 0.0:   # rocking around its foot, more and more, then upright for a breath
		lean = 0.0 if t > 1.82 else sin(t * 10.4) * deg_to_rad(lerpf(2.0, 13.0, t / 2.0))
	w.draw_colored_polygon(PackedVector2Array([Vector2(14, -10), Vector2(16, 2), Vector2(29, 0), Vector2(24, -9)]), SHADE)
	w.draw_set_transform(at + Vector2(0, 3), lean)
	_board(b, BOARD_AT - Vector2(0, 3), 42, old)
	w._local(at)
	w.draw_texture_rect(HEAP, Rect2(-20, -10, 40, 12), false)
