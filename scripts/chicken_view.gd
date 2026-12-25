extends RefCounted
## Drawing only: the pen and what is in it, the chicken in somebody's arms, sleepy z's, loose feathers and hearts.
## It reads what every screen is sent and nothing in the game reads it back.

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const Animals = preload("res://scripts/animals.gd")
const Night = preload("res://scripts/night.gd")
const Chickens = preload("res://scripts/chickens.gd")

const HOME := [Vector2(-24, 6), Vector2(2, 14), Vector2(22, 4)]
const ROOST := [Vector2(14, -3), Vector2(26, 0), Vector2(36, -3)]
const NEST := Vector2(26, -5)
const SAD_TINT := Color(0.78, 0.8, 0.82)
const SICK_TINT := Color(0.66, 0.72, 0.66)
const LAY_SIT := 1.0
const LAY_HOP := 0.7

static var _laid := {}   # pen id -> {eggs, at}: when an egg appeared in a nest, on this screen


## A finished pen, hens and all.
static func pen(w, b: Dictionary) -> void:
	Art.build(w, Vector2.ZERO, "chicken_pen")
	var eggs: int = b.get("eggs", []).size()
	var seen: Dictionary = _laid.get(b.id, {"eggs": eggs, "at": -9.0})
	if eggs > seen.eggs:
		seen.at = w.clock
	seen.eggs = eggs
	_laid[b.id] = seen
	var since: float = w.clock - seen.at
	if since >= 0.0 and since < LAY_SIT:
		eggs -= 1
	if eggs > 0:
		_picture(w, "pen_nest_%d" % mini(eggs, 3), Vector2(14, -18))
	_picture(w, "pen_bowl_food_%d" % _level(b.get("food", 0), T.PEN_BERRIES), Vector2(-38, 0))
	_picture(w, "pen_bowl_water_%d" % _level(b.get("water", 0), T.PEN_DRINKS), Vector2(-14, 0))
	var petter := {}
	for p in w.S.players.values():
		if p.act == "pen_pet" and p.act_target.get("id", -1) == b.id:
			petter = p
	var night := Night.is_night(w.S)
	var hens: Array = b.get("hens", [])
	for i in hens.size():
		var h: Dictionary = hens[i]
		var k := i % 3
		var off: Vector2 = ROOST[k] if night else HOME[k]
		var tag := "sleep"
		var t: float = w.clock + i
		var face := 1.0
		var tint := Color.WHITE
		if h.bad >= Chickens.DEAD:
			off = HOME[k]
			tag = "dead"
			t = 0.0
		elif not petter.is_empty() and petter.act_target.get("hen", -1) == h.id:
			var to: Vector2 = petter.pos - b.pos
			off = to.clamp(Vector2(-38, -18), Vector2(38, 22))
			face = 1.0 if to.x >= off.x else -1.0
			tag = "wiggle"
		elif h.bad >= Chickens.SICK:
			off = HOME[k]
			tint = SICK_TINT
		elif since >= 0.0 and since < LAY_SIT + LAY_HOP and b.get("laid", -1) == h.id:
			off = NEST
			tag = "sleep" if since < LAY_SIT else "happy_hop"
			t = since if since < LAY_SIT else since - LAY_SIT
		elif b.get("alarm", false):
			off = HOME[k] + Vector2(sin(w.clock * 7.0 + k * 2.0) * 9.0, 0)
			tag = "flap"
			face = 1.0 if cos(w.clock * 7.0 + k * 2.0) > 0.0 else -1.0
		elif not night:
			var sad: bool = h.bad == Chickens.SAD
			var span := 12.0 if sad else 6.0   # a sad one is slow
			var u: float = w.clock / span + h.id * 0.37
			var turn := int(u)
			var walk := clampf(fposmod(u, 1.0) * 3.0, 0.0, 1.0)
			var from := _wander(h.id, turn)
			var to := _wander(h.id, turn + 1)
			off = HOME[k] + from.lerp(to, walk)
			face = 1.0 if to.x >= from.x else -1.0
			tag = "walk" if walk < 1.0 else ("idle" if sad or turn % 2 == 0 else "peck")
			if sad:
				tint = SAD_TINT
		Animals.draw_frame(w, "chicken", tag, t, b.pos + off, face, tint)
		w._local(b.pos)
		if tag == "sleep" and h.bad < Chickens.SICK:
			zed(w, off, w.clock + h.id)
		if tag == "wiggle":
			_hearts(w, off, petter.act_t / maxf(petter.act_len, 0.01), 1 if h.bad == Chickens.SAD else 3)
	Art.build_layer(w, Vector2.ZERO, "chicken_pen", "chicken_pen_front")
	var me: Vector2 = w.disp.get(w.my_name, Vector2.INF)
	if b.get("lack", "") != "" and me.distance_to(b.pos) < T.PEN_ICON_DIST:
		_picture(w, "pen_need_" + b.lack, Vector2(-14, -84 + sin(w.clock * 3.0) * 2.0))


static func _level(n: int, most: int) -> int:
	return 0 if n <= 0 else (1 if n * 2 <= most else 2)


static func _wander(id: int, turn: int) -> Vector2:
	var roll := hash(Vector2i(id, turn))
	return Vector2(roll % 21 - 10, (roll / 21) % 9 - 4)


static func _picture(ci: CanvasItem, file: String, at: Vector2) -> void:
	var tex: Texture2D = Art._layer(file)
	ci.draw_texture_rect(tex, Rect2(at.round(), tex.get_size() * 2.0), false)


## The chicken in the arms of `p`, who stands at `at`. Leaves the canvas at `at`.
static func held(w, ci: CanvasItem, p: Dictionary, at: Vector2) -> void:
	var h: Dictionary = p.get("hen", {})
	if h.is_empty():
		return
	var upset: float = h.upset
	var stage := Chickens.stage(upset)
	var hard: bool = upset >= T.HEN_HARD
	var off := Vector2(9.0 * p.face, -7.0)
	if p.get("sneaking", false):
		off.y += 7.0
	if p.get("rocking", false):
		off.x += roundf(sin(w.clock * 7.0) * 3.0)
	if hard:
		off.x += 1.0 if int(w.clock * 20.0) % 2 == 0 else -1.0
	var tag: String = ["sleep", "idle", "flap"][stage]
	var t: float = w.clock * (2.0 if hard else 1.0)
	var face: float = p.face
	if stage == 1 and fposmod(w.clock, 1.6) > 0.8:   # looking around
		face = -face
	Animals.draw_frame(ci, "chicken", tag, t, at + off, face)
	ci.draw_set_transform(at)
	ci.draw_rect(Rect2(off + Vector2(2.0 * p.face - 2.0, -5.0), Vector2(5, 4)), Color("e8b48a"))   # the hand round it
	if stage == 0:
		zed(ci, off, w.clock + h.id)
	elif stage == 2:
		for i in 3:
			var k := fposmod(w.clock * 1.3 + i * 0.33, 1.0)
			var out := Vector2((i - 1) * 16.0 * k, -14.0 - 10.0 * k + 26.0 * k * k)
			ci.draw_rect(Rect2((off + out).round(), Vector2(3, 2)), Color(0.96, 0.94, 0.88, 1.0 - k))


## A small "z" now and then, above a sleeping chicken whose feet are at `at`.
static func zed(ci: CanvasItem, at: Vector2, t: float) -> void:
	var k := fposmod(t, 4.0)
	if k < 1.4:
		Art.text(ci, at + Vector2(8.0 + 3.0 * k, -18.0 - 8.0 * k), "z", 12, Color(1, 1, 1, 1.0 - k / 1.8))


static func _hearts(ci: CanvasItem, at: Vector2, done: float, count: int) -> void:
	for i in count:
		var k := done * 1.8 - 0.25 - i * 0.3
		if k <= 0.0 or k >= 1.0:
			continue
		var c := at + Vector2((i - (count - 1) / 2.0) * 11.0, -24.0 - 20.0 * k)
		var col := Color(0.86, 0.38, 0.45, 1.0 - k * k)
		ci.draw_rect(Rect2(c + Vector2(-4, -3), Vector2(3, 3)), col)
		ci.draw_rect(Rect2(c + Vector2(1, -3), Vector2(3, 3)), col)
		ci.draw_rect(Rect2(c + Vector2(-4, -1), Vector2(8, 3)), col)
		ci.draw_rect(Rect2(c + Vector2(-2, 2), Vector2(4, 2)), col)
