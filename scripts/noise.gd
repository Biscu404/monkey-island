extends Node
## Sounds you can see. The host decides who hears each noise and tells only them, apart from the 20 Hz snapshot.
## A listener gets the spot only if it is inside their own screen; otherwise just one of 16 directions. A noise
## never says who made it. The kinds, ranges and priorities are T.NOISE in tune.gd.

const T = preload("res://scripts/tune.gd")
const Traps = preload("res://scripts/traps.gd")

## Every sound this screen hears goes through here. Recordings plug in by connecting to it (one file per kind);
## strength is 1 (faint) to 3 (close), 0 for your own noise.
signal heard(kind: String, strength: int)

var w

# --- host ---
var now := 0.0           # seconds of play, for the repeat times
var recent := {}         # [kind, source] -> {id, at}
var next_id := 1
var step_next := {}      # name -> when their steps are looked at again

# --- this screen ---
var marks: Array = []    # {k, id, s, born, and "at" (a spot) or "d" (a direction)}
var own: Array = []      # {k, born}: the faint ripple round yourself

static var _art := {}

var test_every := 0.0    # --noise-test: ten made-up noises a second, for measuring the frame rate
var test_wait := 0.0


func _ready() -> void:
	if T.TEST_BUILD and OS.get_cmdline_user_args().has("--noise-test"):
		test_every = 0.1


# =====================================================================
#  Host
# =====================================================================

func tick(dt: float) -> void:
	now += dt
	if recent.size() > 200:
		for k in recent.keys():
			if now - recent[k].at > T.NOISE_FADE_SECS:
				recent.erase(k)


static func range_of(kind: String, maker: Dictionary) -> float:
	var far: float = T.NOISE[kind].range
	if maker.get("quiet_work", false) and kind in T.NOISE_QUIET_WORK:   # hook for the Quiet work skill
		far *= 0.5
	return far


## Is `pos` inside what `q` has on screen?
static func in_view(q: Dictionary, pos: Vector2) -> bool:
	var d: Vector2 = pos - q.pos
	return absf(d.x) <= T.NOISE_VIEW.x and absf(d.y) <= T.NOISE_VIEW.y


## What `q` is told about a noise at `pos` that carries `far`, or {} if they can't hear it.
static func event_for(q: Dictionary, kind: String, pos: Vector2, far: float, id: int) -> Dictionary:
	var d: float = q.pos.distance_to(pos)
	if d > far or d < float(T.NOISE[kind].get("from", 0.0)):
		return {}
	var out := {"k": kind, "s": 3 - mini(2, int(d / far * 3.0)), "id": id}
	if in_view(q, pos):
		out["at"] = pos
	else:
		out["d"] = posmod(roundi((pos - q.pos).angle() / (TAU / 16.0)), 16)
	return out


## The repeat key for this source, or -1 while it is too soon to sound again. Keys are plain numbers, new after a
## silence, so they say nothing about who it is.
func _key(kind: String, source: Variant) -> int:
	var at: Array = [kind, source]
	var last: Dictionary = recent.get(at, {})
	if not last.is_empty() and now - last.at < T.NOISE[kind].again - 0.001:
		return -1
	if last.is_empty() or now - last.at > T.NOISE_FADE_SECS:
		last = {"id": next_id}
		next_id += 1
		recent[at] = last
	last["at"] = now
	return last.id


func make(kind: String, pos: Vector2, maker := {}, skip: Array = []) -> void:
	if not w.is_host:
		return
	var def: Dictionary = T.NOISE[kind]
	var by_name: String = maker.get("name", "")
	var id := _key(kind, by_name if def.per == "maker" else Vector2i((pos / T.NOISE_PLACE).floor()))
	if id < 0:
		return
	var far := range_of(kind, maker)
	for q in w.S.players.values():
		if q.asleep or q.name == by_name or q.name in skip:
			continue
		var ev := event_for(q, kind, pos, far, id)
		if not ev.is_empty():
			send(q, ev)
	if def.loud and maker.has("peer"):
		send(maker, {"k": kind, "own": true})


## Somebody took a step: those close by who can't see them under the leaves hear it.
func stepped(p: Dictionary) -> void:
	if not T.NOISE_FOOTSTEPS or p.asleep or p.down or Traps.tied(p) or p.get("sneaking", false):
		return
	if now < step_next.get(p.name, 0.0) - 0.001:
		return
	step_next[p.name] = now + 0.25   # the leaf roof is not looked up 60 times a second
	if not w.map.decor.under_canopy(p.pos + Vector2(0, -16)):
		return
	step_next[p.name] = now + T.NOISE.step.again
	var id := _key("step", p.name)
	var far := range_of("step", p)
	for q in w.S.players.values():
		if q.asleep or q.name == p.name or q.peer == 0 or q.pos.distance_to(p.pos) > far:
			continue
		# the circle you see through the leaves only opens when you are under them yourself
		var circle: float = w.REVEAL_RADIUS if w.map.decor.under_canopy(q.pos + Vector2(0, -16)) else 0.0
		if q.pos.distance_to(p.pos) > circle + 6.0:
			send(q, event_for(q, "step", p.pos, far, id))


func send(q: Dictionary, ev: Dictionary) -> void:
	if q.peer == 0 or q.asleep or q.get("dummy", false):
		return
	if q.peer == 1:
		if not w.dedicated:
			hear(ev)
	elif q.peer in multiplayer.get_peers():
		cl_noise.rpc_id(q.peer, ev)


## A chip, crack or rattle marker, for those who have the spot on screen (it is not in the shared snapshot).
func show_fx(f: Dictionary) -> void:
	if not is_inside_tree():
		return
	for q in w.S.players.values():
		if not q.asleep and q.peer > 1 and q.peer in multiplayer.get_peers() and in_view(q, f.pos):
			cl_fx.rpc_id(q.peer, f)


@rpc("authority", "call_remote", "reliable")
func cl_noise(ev: Dictionary) -> void:
	hear(ev)


@rpc("authority", "call_remote", "reliable")
func cl_fx(f: Dictionary) -> void:
	w.near_fx.append(f)


# =====================================================================
#  This screen
# =====================================================================

func hear(ev: Dictionary) -> void:
	if ev.is_empty():
		return
	var kind: String = ev.k
	if ev.get("own", false):
		own = own.filter(func(m): return m.k != kind)
		own.append({"k": kind, "born": w.clock})
		heard.emit(kind, 0)
		return
	var m := ev.duplicate()
	m["born"] = w.clock
	marks = marks.filter(func(o): return o.id != m.id and w.clock - o.born < T.NOISE_FADE_SECS)
	marks.append(m)
	while marks.size() > T.NOISE_MARKS:   # the least important goes first, then the oldest
		var worst := 0
		for i in range(1, marks.size()):
			var a: int = T.NOISE[marks[i].k].prio
			var b: int = T.NOISE[marks[worst].k].prio
			if a < b or (a == b and marks[i].born < marks[worst].born):
				worst = i
		marks.remove_at(worst)
	heard.emit(kind, int(ev.s))


func _process(dt: float) -> void:
	if test_every <= 0.0 or w.S.is_empty() or not w.S.players.has(w.my_name):
		return
	test_wait -= dt
	if test_wait <= 0.0:
		test_wait = test_every
		var me: Dictionary = w.S.players[w.my_name]
		var kind: String = T.NOISE.keys()[randi() % T.NOISE.size()]
		var ev := {"k": kind, "s": randi_range(1, 3), "id": -randi()}
		if randf() < 0.5:
			ev["at"] = me.pos + Vector2(randf_range(-300, 300), randf_range(-180, 180))
		else:
			ev["d"] = randi() % 16
		hear(ev)


## A ring of square pixels.
static func _ring(ci: CanvasItem, centre: Vector2, r: float, col: Color, px: float, from := 0.0, to := TAU) -> void:
	var n := maxi(int((to - from) * r / (px * 1.6)), 4)
	for i in n:
		var at := centre + Vector2.from_angle(from + (to - from) * i / float(n)) * r
		ci.draw_rect(Rect2((at / px).floor() * px, Vector2(px, px)), col)


## Ripples on the island: at the spot of what you can see, and round yourself for your own loud noises.
## Drawn over the leaf roof. `centre`, `half` and `zoom` describe the screen.
func draw_world(ci: CanvasItem, centre: Vector2, half: Vector2, zoom: float) -> void:
	for m in marks:
		if not m.has("at") or absf(m.at.x - centre.x) * zoom > half.x or absf(m.at.y - centre.y) * zoom > half.y:
			continue
		var age: float = w.clock - m.born
		var rings := 2 if m.s == 1 else 3
		for i in rings:
			var k := (age - i * 0.1) / (T.NOISE_RIPPLE_SECS - 0.1 * (rings - 1))
			if k > 0.0 and k < 1.0:
				var col: Color = T.NOISE[m.k].color
				col.a = (0.5 + 0.17 * m.s) * (1.0 - k)
				var r: float = 6.0 + k * (22.0 + 8.0 * m.s)
				_ring(ci, m.at, r + 2.0, Color(0.1, 0.12, 0.14, col.a * 0.6), 2.0)
				_ring(ci, m.at, r, col, 2.0)
	var me: Vector2 = w.disp.get(w.my_name, Vector2.INF)
	for m in own:
		var k: float = (w.clock - m.born) / T.NOISE_RIPPLE_SECS
		if k < 1.0 and me != Vector2.INF:
			_ring(ci, me + Vector2(0, -8), 16.0 + k * 22.0, Color(1, 0.97, 0.88, 0.34 * (1.0 - k)), 2.0)


## Where the edge marks sit on a screen `size` big, clear of the boxes in `taken`: [{at, to, mark, fade}].
func edge_marks(size: Vector2, centre: Vector2, zoom: float, taken: Array) -> Array:
	var out: Array = []
	var half := size / 2.0
	var room := half - Vector2.ONE * T.NOISE_EDGE
	for m in marks:
		var age: float = w.clock - m.born
		if age >= T.NOISE_FADE_SECS:
			continue
		var to: Vector2
		if m.has("at"):
			var d: Vector2 = (m.at - centre) * zoom
			if absf(d.x) <= half.x and absf(d.y) <= half.y:
				continue   # on screen: the ripple on the spot shows it
			to = d.normalized()
		else:
			to = Vector2.from_angle(m.d * TAU / 16.0)
		var at := half + to * minf(room.x / maxf(absf(to.x), 0.001), room.y / maxf(absf(to.y), 0.001))
		var flat := absf(at.y - half.y) >= room.y - 0.5   # on the top or bottom edge: slide sideways
		for r in taken:
			at = _clear(at, r.grow(20.0), size, flat)
		# two from the same side stand next to each other, on whichever side has room
		var axis := 0 if flat else 1
		for n in 2 * T.NOISE_MARKS + 1:
			var spot := at
			spot[axis] += 38.0 * ((n + 1) / 2) * (1 if n % 2 == 1 else -1)
			if spot[axis] >= T.NOISE_EDGE and spot[axis] <= size[axis] - T.NOISE_EDGE \
					and not taken.any(func(r): return r.grow(20.0).has_point(spot)) \
					and not out.any(func(o): return spot.distance_to(o.at) < 37.5):
				at = spot
				break
		out.append({"at": at, "to": to, "mark": m, "fade": clampf((T.NOISE_FADE_SECS - age) / 1.0, 0.0, 1.0)})
	return out


static func _clear(at: Vector2, r: Rect2, size: Vector2, flat: bool) -> Vector2:
	if not r.has_point(at):
		return at
	var axis := 0 if flat else 1
	var low := r.position[axis] - 1.0
	var high := r.end[axis] + 1.0
	var near := low if at[axis] - low < high - at[axis] else high
	if near < T.NOISE_EDGE or near > size[axis] - T.NOISE_EDGE:
		near = high if near == low else low
	at[axis] = near
	return at


func draw_edge(ci: CanvasItem, size: Vector2, centre: Vector2, zoom: float, taken: Array) -> void:
	for e in edge_marks(size, centre, zoom, taken):
		var m: Dictionary = e.mark
		var alpha: float = [0.6, 0.8, 1.0][m.s - 1] * e.fade
		var at: Vector2 = e.at.round()
		var col: Color = T.NOISE[m.k].color
		ci.draw_circle(at, 20.0, Color(0.1, 0.15, 0.2, 0.72 * alpha))
		var to: Vector2 = e.to
		var side := to.orthogonal() * 6.0
		ci.draw_colored_polygon(PackedVector2Array([at + to * 30.0, at + to * 21.0 + side, at + to * 21.0 - side]), Color(1.0, 0.95, 0.82, alpha))
		ci.draw_texture_rect(symbol(m.k), Rect2(at - Vector2(16, 16), Vector2(32, 32)), false, Color(1, 1, 1, alpha))
		# one arc per step of strength, spreading inwards from the mark
		var back := (-to).angle()
		var pulse: float = fmod((w.clock - m.born) * 1.6, 1.0)
		for i in m.s:
			_ring(ci, at, 24.0 + i * 6.0 + pulse * 3.0, Color(col.r, col.g, col.b, alpha * (0.9 - i * 0.2)), 2.0, back - 0.6, back + 0.6)


# --- the symbols ------------------------------------------------------------------
# 16 x 16 each: "#" is the kind's colour, "+" its light, "-" its shade. A dark outline is added around them.

const SYMBOLS := {
	"help": [
		"................", ".......##.......", "....##.##.##....", "....##.##.##....",
		"....##.##.##.##.", "....##.##.##.##.", "....##.##.##.##.", "....###########.",
		".##.###########.", ".###+##########.", "..##++########..", "...#++########..",
		"....#########...", ".....#######....", ".....#######....", "................"],
	"fall": [
		"................", "..........+++...", "........++####..", ".......+#######.",
		".......########.", "........###--##.", "..++....--#--#..", "......---.......",
		"..++.---........", "....---.........", "...---..........", "................",
		"..-.--..........", "..----..........", "..----..........", "................"],
	"plank": [
		"................", "................", "................", "................",
		"++++++...+++++++", "#####...########", "####...#########", "#-###...###-####",
		"######...#######", "#####...########", "------..--------", "................",
		"......+...+.....", ".....+......+...", "................", "................"],
	"can": [
		"................", ".......--.......", "......-..-......", "....++++++++....",
		"...++++++++++...", "...----------...", "...#+#######-...", "...#+#######-...",
		"...----------...", "...#+#######-...", "...#+#######-...", "...----------...",
		"...##########...", "....--------....", "................", "................"],
	"shell": [
		"................", "................", ".....++++++.....", "...++#+##+#++...",
		"..+##-#++#-##+..", ".+#-#-#++#-#-#+.", ".##-#-#++#-#-##.", ".###-##++##-###.",
		"..##-##++##-##..", "...##-#++#-##...", "....##-++-##....", ".....##++##.....",
		"....--------....", "....--....--....", "................", "................"],
	"axe": [
		"................", "........++......", ".......++##.....", "......++####....",
		".....++######...", "......#######-..", ".......####--...", "........#--.....",
		".......---......", "......---.......", ".....---........", "....---.........",
		"...---..........", "..---...........", ".--.............", "................"],
	"fight": [
		"................", ".++..........++.", ".+##........##+.", "..###......###..",
		"...###....###...", "....###..###....", ".....######.....", "......####......",
		"......####......", ".....######.....", "..--###..###--..", "..---#....#---..",
		"...---....---...", "..---.----.---..", ".--..........--.", "................"],
	"talk": [
		"................", "................", "...++++++++++...", "..++########++..",
		".+############+.", ".##############.", ".##############.", ".##############.",
		".##############.", "..############..", "...##########...", "....###.........",
		"....##..........", "....#...........", "................", "................"],
	"step": [
		"................", ".........+.+.+..", "........+.......", ".........+###...",
		"........#####...", "........#####...", ".........###....", ".+.+.+...##.....",
		".......+.###....", "..+###...###....", ".#####..........", ".#####..........",
		"..###...........", "..##............", "..###...........", "..###..........."],
}


static func symbol(kind: String) -> Texture2D:
	var shape: String = T.NOISE[kind].shape
	var key := shape + kind
	if not _art.has(key):
		var col: Color = T.NOISE[kind].color
		var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
		var rows: Array = SYMBOLS[shape]
		var tones := {"#": col, "+": col.lightened(0.45), "-": col.darkened(0.35)}
		for y in 16:
			for x in 16:
				if tones.has(rows[y][x]):
					img.set_pixel(x, y, tones[rows[y][x]])
		var lined: Image = img.duplicate()
		for y in 16:
			for x in 16:
				if img.get_pixel(x, y).a > 0.0:
					continue
				for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					var n: Vector2i = Vector2i(x, y) + d
					if n.x >= 0 and n.x < 16 and n.y >= 0 and n.y < 16 and img.get_pixel(n.x, n.y).a > 0.0:
						lined.set_pixel(x, y, Color("1c2430"))
		_art[key] = ImageTexture.create_from_image(lined)
	return _art[key]
