extends RefCounted
## How the water moves a swimmer (art-lab/swimming/swirls.js, rule for rule). Only the place, the server's clock in
## real seconds and whole numbers go in, so the server and every screen work out the same squares and swirls.
## `coast` is a Callable: units from the shore at a point. One function for each depth, so that a boat can cross later.

const T = preload("res://scripts/tune.gd")
const SW := T.SEA_SW
const M := 0xffffffff


## 0..1 from four whole numbers.
static func rnd(i: int, j: int, n: int, k: int) -> float:
	var h := (i * 374761393 + j * 668265263 + n * 1274126177 + k * 1103515245) & M
	h = ((h ^ (h >> 13)) * 1274126177) & M
	return ((h ^ (h >> 16)) & M) / 4294967296.0


## The swirl of one square of the deep water at time t, or {}.
static func swirl_of(i: int, j: int, t: float, coast: Callable) -> Dictionary:
	var life: float = SW.lifeMin + (SW.lifeMax - SW.lifeMin) * rnd(i, j, 0, 1)
	var clock := t + life * rnd(i, j, 0, 2)
	var n := int(floor(clock / life))
	var age := clock - n * life
	if rnd(i, j, n, 3) > 0.88:
		return {}
	var a := rnd(i, j, n, 4) * 6.2832
	var go: float = SW.drift * (age - life / 2.0)
	var r: float = SW.rMin + (SW.rMax - SW.rMin) * rnd(i, j, n, 5)
	var x: float = (i + 0.2 + 0.6 * rnd(i, j, n, 6)) * SW.cell + cos(a) * go
	var y: float = (j + 0.2 + 0.6 * rnd(i, j, n, 7)) * SW.cell + sin(a) * go
	var d: float = coast.call(Vector2(x, y))
	var past: float = d - SW.from - r * 0.6
	if past < 0.0:
		return {}
	var s: float = minf(1.0, minf(age / SW.grow, (life - age) / SW.grow)) * minf(1.0, past / 120.0) \
		* maxf(0.0, minf(1.0, (SW.calmTo - (d - SW.from)) / (SW.calmTo - SW.calmFrom)))
	if s <= 0.0:
		return {}
	return {"x": x, "y": y, "R": r, "s": s, "turn": -1.0 if rnd(i, j, n, 8) < 0.5 else 1.0, "end": life - age, "id": rnd(i, j, n, 9), "small": false}


## Very rarely a small one turns up in the middle water.
static func small_of(i: int, j: int, t: float, coast: Callable) -> Dictionary:
	var life := 10.0 + 4.0 * rnd(i, j, 0, 31)
	var clock := t + life * rnd(i, j, 0, 32)
	var n := int(floor(clock / life))
	var age := clock - n * life
	if rnd(i, j, n, 33) >= SW.smallOne:
		return {}
	var a := rnd(i, j, n, 34) * 6.2832
	var go := 22.0 * (age - life / 2.0)
	var x: float = (i + 0.5) * SW.cell + cos(a) * go
	var y: float = (j + 0.5) * SW.cell + sin(a) * go
	var d: float = coast.call(Vector2(x, y))
	if d < SW.smallFrom or d > SW.smallTo:
		return {}
	return {"x": x, "y": y, "R": SW.smallR[0] + (SW.smallR[1] - SW.smallR[0]) * rnd(i, j, n, 35), "s": minf(1.0, minf(age / SW.grow, (life - age) / SW.grow)),
		"turn": -1.0 if rnd(i, j, n, 36) < 0.5 else 1.0, "end": life - age, "id": rnd(i, j, n, 37), "small": true}


## The swirls whose squares touch a box of `half` size round `at`. `called` is one an admin asked for, or {}.
static func near(at: Vector2, half: Vector2, t: float, coast: Callable, called := {}) -> Array:
	var out: Array = []
	var c: float = SW.cell
	for j in range(int(floor((at.y - half.y) / c)) - 1, int(floor((at.y + half.y) / c)) + 2):
		for i in range(int(floor((at.x - half.x) / c)) - 1, int(floor((at.x + half.x) / c)) + 2):
			var s := swirl_of(i, j, t, coast)
			if s.is_empty():
				s = small_of(i, j, t, coast)
			if not s.is_empty() and s.s > 0.0:
				out.append(s)
	if not called.is_empty():
		var k: float = t - called.t0
		if k >= 0.0 and k < 11.0:
			out.push_front({"x": called.x - k * 8.0, "y": called.y, "R": 80.0, "s": minf(1.0, minf(k / 1.6, (11.0 - k) / 1.6)),
				"turn": 1.0, "end": 11.0 - k, "id": 0.37, "small": true})
	return out


static func tile_of(i: int, j: int, t: float) -> float:
	var life: float = SW.tileMin + (SW.tileMax - SW.tileMin) * rnd(i, j, 0, 21)
	var clock := t + life * rnd(i, j, 0, 22)
	var n := int(floor(clock / life))
	var k := minf(1.0, (clock - n * life) / 1.2)
	return _way(i, j, n - 1) * (1.0 - k) + _way(i, j, n) * k


static func _way(i: int, j: int, m: int) -> float:
	return (1.0 if rnd(i, j, m, 23) < SW.tileOut else -1.0) * (0.55 + 0.45 * rnd(i, j, m, 24))


## The invisible squares before the dark water: above 0 pushes you deeper. `d` is the distance from the shore.
static func tile_push(at: Vector2, t: float, d: float) -> float:
	if d <= SW.tileFrom or d >= SW.from + SW.tileGone:
		return 0.0
	var g: float = minf(1.0, (d - SW.tileFrom) / (SW.from - SW.tileFrom))
	var fade: float = 1.0 if d < SW.from else 1.0 - (d - SW.from) / SW.tileGone
	var x: float = at.x / SW.tile - 0.5
	var y: float = at.y / SW.tile - 0.5
	var i := int(floor(x))
	var j := int(floor(y))
	var u := smoothstep(0.3, 0.7, x - i)
	var w := smoothstep(0.3, 0.7, y - j)
	var v := (tile_of(i, j, t) * (1.0 - u) + tile_of(i + 1, j, t) * u) * (1.0 - w) + (tile_of(i, j + 1, t) * (1.0 - u) + tile_of(i + 1, j + 1, t) * u) * w
	var hard: float = SW.tilePush + (SW.tileDeep - SW.tilePush) * g if v > 0.0 else SW.tilePush
	return v * g * fade * hard


## How the water moves you at `at`, units a second.
static func push(at: Vector2, t: float, coast: Callable, called := {}) -> Vector2:
	var d: float = coast.call(at)
	var past: float = d - SW.from
	if d <= SW.smallFrom - 200.0 and called.is_empty():
		return Vector2.ZERO
	var v := Vector2.ZERO
	var edge := clampf(past / 100.0, 0.0, 1.0)
	for s in near(at, Vector2.ONE, t, coast, called):
		if past <= 0.0 and not s.small:
			continue
		var dx: float = at.x - s.x
		var dy: float = (at.y - s.y) / SW.flat
		var l := sqrt(dx * dx + dy * dy)
		if l == 0.0:
			l = 1.0
		var r: float = l / s.R
		if r > 1.5:
			continue
		var f: float = (r / 0.65 if r < 0.65 else maxf(0.0, (1.5 - r) / 0.85)) * s.s * (SW.smallSpin if s.small else SW.spin * edge)
		var out: float = 0.75 if s.end < 2.2 else -0.12   # round and a little in; when it dies it throws you out
		v.x += (-dy / l * s.turn + dx / l * out) * f
		v.y += (dx / l * s.turn + dy / l * out) * f * SW.flat
	v = v.limit_length(SW.most)
	if d <= SW.smallFrom - 200.0:
		return v
	var e := 8.0
	var g := Vector2(coast.call(at + Vector2(e, 0)) - coast.call(at - Vector2(e, 0)), coast.call(at + Vector2(0, e)) - coast.call(at - Vector2(0, e)))
	var back: float = (SW.pull + SW.pullMore * past) * edge - tile_push(at, t, d)
	return v - (g.normalized() if g != Vector2.ZERO else Vector2.ZERO) * back
