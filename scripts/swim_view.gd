extends RefCounted
## A survivor in the water on this screen: wading and swimming, the see-through body, rings, wake and the swirls of
## the deep water. Drawn as art-lab/swimming/page.html does it. 1 art pixel = 2 world units, the foot at (16, 24).

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const Pose = preload("res://scripts/pose.gd")
const Swim = preload("res://scripts/swim_art.gd")
const Currents = preload("res://scripts/currents.gd")

const FOAM := Color8(237, 247, 237)
const LIGHT := Color8(158, 208, 200)
const SEA := Color8(58, 120, 128)
const DEEP_LINE := Color8(20, 60, 72)
const STAND := Vector2i(10, 7)   # where today's 12 x 17 figure sits in a 32 x 32 frame


## Hands the swirls on this screen to the sea shader.
static func swirls(w, screen: Rect2) -> void:
	var map = w.map
	if map.shore == null or w.S.is_empty():
		return
	var list: Array = []
	var mid: Vector2 = screen.get_center()
	if screen.size.x < 4000.0 and map.shore.coast(mid) > T.SEA_SW.smallFrom - screen.size.length() / 2.0:
		list = Currents.near(mid, screen.size / 2.0 + Vector2(240, 240), w.sea_time(), map.shore.coast, w.S.get("called_swirl", {})) \
			.filter(func(s): return map.new_water(Vector2(s.x, s.y)))
	map.set_swirls(list)


## Draws a standing or swimming survivor who is in the water (at the origin). False: not in the water, draw as always.
static func draw(w, nm: String, p: Dictionary, at: Vector2, lying: bool, moving: bool, pose: Dictionary) -> bool:
	var map = w.map
	var drift: Dictionary = p.get("drift", {})
	var under: bool = drift.get("faint", false) and drift.t < drift.wait
	var far: float = map.water_dist(at)
	if not under and (far <= 0.0 or lying or not drift.is_empty()):
		w.swimmers.erase(nm)
		return false
	var v: Dictionary = w.swimmers.get_or_add(nm, {"swim": map.swimming(at), "push": -1.0, "dir": 1, "mode": "tread", "at": 0.0,
		"clock": w.clock, "marks": [], "far": 0.0, "pos": at})
	var dt: float = clampf(w.clock - v.clock, 0.0, 0.1)
	v.clock = w.clock
	var swim: bool = map.swimming(at) or under
	var sink := lerpf(T.SINK_LEAST, T.SINK_MOST, clampf(far / T.WADE_DEPTH, 0.0, 1.0)) \
		+ (T.SINK_SWIM - T.SINK_MOST) * clampf((far - T.WADE_DEPTH) / (T.SINK_SWIM_AT - T.WADE_DEPTH), 0.0, 1.0)
	var input: Vector2 = p.input
	var side := absf(input.x) > absf(input.y) * 0.85
	if swim != v.swim and moving and side and not under:
		v.push = 0.0
		v.dir = 1 if swim else -1
	v.swim = swim
	if v.push >= 0.0:
		v.push += dt
		if v.push > 0.5:
			v.push = -1.0
	var flow := Vector2.ZERO
	if swim and not under:
		flow = Currents.push(at, w.sea_time(), map.shore.coast, w.S.get("called_swirl", {}))
	var tossed: bool = flow.length() > (T.TOSSED_OFF if v.mode == "tossed" else T.TOSSED_ON)
	var mode := "tossed" if tossed else ("tread" if not moving else ("side" if side else "front"))
	if mode != v.mode:
		v.mode = mode
		v.at = 0.0
	v.at += dt
	var face: float = signf(flow.x) if tossed and absf(flow.x) > 40.0 else p.face
	var tired := 0
	for limit in T.SWIM_TIRED:
		if p.get("stam", 100.0) <= limit:
			tired += 1

	var cells := {}
	var head := Vector2i.ZERO
	var frame := {}
	if under:
		frame = _frame("under", drift.t)
	elif v.push >= 0.0:
		var k := mini(3, int(v.push * 8.0))
		var a: Dictionary = Swim.ANIMS["push"]
		k = k if v.dir > 0 else 3 - k
		frame = {"rows": a.frames[k], "head": a.head[k]}
	elif swim:
		var name_: String = v.mode
		if tired > 1 or tired == 1 and int(v.at * 6.0 / 8.0) % 2 == 1:
			name_ = "tired_%d" % tired
		frame = _frame(name_, v.at)
	if frame.is_empty():   # wading: today's figure
		var step := int(fmod(w.walk.get(nm, 0.0) / 4.0, 4.0)) if moving else 0
		if pose.is_empty():
			var rows: Array = Art.BODY + Art.LEGS[step]
			var bob := -1 if step % 2 == 1 else 0
			for j in rows.size():
				for i in rows[j].length():
					if rows[j][i] != ".":
						cells[STAND + Vector2i(i, j + bob)] = rows[j][i]
		else:
			var posed: Dictionary = Pose.cells(pose, Art.LEGS)
			for c in posed:
				cells[STAND + c] = posed[c]
	else:
		for j in frame.rows.size():
			var row: String = frame.rows[j]
			for i in row.length():
				if row[i] != ".":
					cells[Vector2i(i, j)] = row[i]
		head = Vector2i(frame.head[0], frame.head[1])

	_wake(w, v, at, dt, far > 60.0 and not under, flow, map.shore.coast(at), sink)
	var wy := -sink
	var lively := tired > 0 and swim
	var cx := face * 2.0 if swim and v.mode == "side" and moving else 0.0
	_rings(w, Vector2(cx, wy), -1, 11 if lively else 7, 0.9 if lively else 0.5)
	_figure(w, cells, p, face, sink)
	_rings(w, Vector2(cx, wy), 1, 11 if lively else 7, 0.9 if lively else 0.5)
	return true


static func _frame(name_: String, t: float) -> Dictionary:
	var a: Dictionary = Swim.ANIMS[name_]
	var i: int = int(t * a.fps) % a.frames.size() if a.loop else mini(a.frames.size() - 1, int(t * a.fps))
	return {"rows": a.frames[i], "head": a.head[i]}


static func _px(w, x: int, y: int, col: Color, alpha: float, wob := 0) -> void:
	w.draw_rect(Rect2((x + wob) * 2.0, y * 2.0, 2, 2), Color(col, alpha))


## The figure with everything under the waterline drawn see-through over the sea.
static func _figure(w, cells: Dictionary, p: Dictionary, face: float, sink: float) -> void:
	var col: Color = p.color
	var shirt := Color.from_hsv(col.h, col.s * 0.45, col.v * 0.62)
	var pal: Dictionary = Art.SKIN.duplicate()
	pal["T"] = shirt
	pal["t"] = shirt.darkened(0.22)
	pal["m"] = Color8(60, 28, 26)
	pal["q"] = Color8(98, 72, 57)
	var wl := int(round(Swim.FOOT.y - sink / 2.0))
	var t: float = w.clock
	var hurt := clampf(p.hurt * 2.4, 0.0, 0.8)
	var X := func(i: int) -> int: return Swim.FOOT.x - i - 1 if face < 0 else i - Swim.FOOT.x
	for c in cells:
		var ch: String = cells[c]
		if ch == "W" or ch == "w":   # foam moves with the waterline and is never dimmed
			_px(w, X.call(c.x), c.y - Swim.FOOT.y + wl - Swim.WATER_ROW, FOAM if ch == "W" else LIGHT, 0.95 if ch == "W" else 0.8)
			continue
		var colour: Color = pal[ch]
		if hurt > 0.0:
			colour = colour.lerp(Color(0.8, 0.15, 0.1), hurt)
		if c.y >= wl:
			var k: int = c.y - wl
			var alpha := (0.42 if ch == "O" or ch == "q" else 0.64) - 0.04 * k
			if alpha <= 0.02:
				continue
			var wob := int(round(sin(t * 2.3 + c.y * 0.75) * 0.62)) if k > 1 else 0
			_px(w, X.call(c.x), c.y - Swim.FOOT.y, colour.lerp(SEA, 0.3), alpha, wob)
			continue
		_px(w, X.call(c.x), c.y - Swim.FOOT.y, colour, 1.0)
	for c in cells:   # the bright line where the water touches the body
		if c.y != wl - 1 or cells[c] in ["W", "w"]:
			continue
		var s := _hash(c.x, int(floor(t * 3.0)))
		if s > 0.2:
			_px(w, X.call(c.x), wl - Swim.FOOT.y, FOAM if s > 0.85 else LIGHT, 0.75 if s > 0.85 else 0.6)
		for d in [-1, 1]:
			if not cells.has(c + Vector2i(d, 0)):
				_px(w, X.call(c.x + d), wl - Swim.FOOT.y, LIGHT, 0.55)


static func _hash(a: float, b := 0.0) -> float:
	var x := sin(a * 127.1 + b * 311.7) * 43758.5453
	return x - floorf(x)


## Rings spreading from the body; half = -1 behind it, 1 in front of it.
static func _rings(w, centre: Vector2, half: int, most: int, speed: float) -> void:
	var c := (centre / 2.0).round()
	for k in 2:
		var ph := fmod(w.clock * speed + k / 2.0, 1.0)
		var id := int(floor(w.clock * speed + k / 2.0)) + k * 9
		var rx := 8.0 + most * ph
		var ry := 2.4 + most * 0.36 * ph
		var m := int(ceil(rx * 5.0))
		var last := Vector2i(9999, 9999)
		for i in m:
			var a := float(i) / m * TAU
			var q := Vector2i((c + Vector2(cos(a) * rx, sin(a) * ry)).round())
			if (1 if q.y > c.y else -1) != half or q == last:
				continue
			last = q
			if _hash(floor(a * 3.2), id) < ph * 0.6 + 0.38:
				continue
			_px(w, q.x, q.y, LIGHT, 0.75 - 0.5 * ph)
			_px(w, q.x, q.y + 1, DEEP_LINE, 0.2 * (1.0 - ph))


## Marks left on the water that drift apart and fade.
static func _wake(w, v: Dictionary, at: Vector2, dt: float, on: bool, flow: Vector2, coast: float, sink: float) -> void:
	var vel: Vector2 = (at - v.pos) / maxf(dt, 0.001)
	v.pos = at
	for m in v.marks:
		m.a += dt
		if coast > T.SEA_SW.from:
			m.at += flow * dt
	v.marks = v.marks.filter(func(m): return m.a < 1.5)
	if on and vel.length() > 10.0 and dt > 0.0:
		v.far += vel.length() * dt
		if v.far > 2.4:
			v.far = 0.0
			v.marks.append({"at": at + Vector2(0, 2.0 - sink), "n": vel.orthogonal().normalized(), "a": 0.0, "id": randf()})
	for m in v.marks:
		var k: float = m.a / 1.5
		if m.id < k * 0.75:
			continue
		var s := 4.0 + 8.0 * k
		var rel: Vector2 = (m.at - at) / 2.0
		for q in [-1, 1]:
			var x := int(round(rel.x + m.n.x * s * q))
			var y := int(round(rel.y + m.n.y * s * q * 0.62))
			var a := 0.75 * (1.0 - k * 0.75)
			_px(w, x, y, FOAM if k < 0.2 else LIGHT, a)
			_px(w, x + (q if absf(m.n.x) > 0.7 else 1), y, LIGHT, a * 0.7)
			_px(w, x, y + 1, DEEP_LINE, 0.16 * (1.0 - k))
