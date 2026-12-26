extends RefCounted
## How a campfire looks: low and big flames, embers, the charcoal heap and the short shows the host asks for with an
## fx ("charred", "steam", "scorch"). Only looks, kept by the client; nothing here is stored or sent.

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")

const LOW := preload("res://art/builds/fire_low.png")
const BIG := preload("res://art/builds/fire_big.png")
const EMBERS := preload("res://art/builds/fire_embers.png")
const LOG := preload("res://art/builds/fire_log.png")
const LOG_BLACK := preload("res://art/builds/fire_log_black.png")
const HEAPS := [preload("res://art/builds/charcoal_heap_1.png"), preload("res://art/builds/charcoal_heap_2.png"),
	preload("res://art/builds/charcoal_heap_3.png")]
const GLOWS := [preload("res://art/builds/charcoal_glow_1.png"), preload("res://art/builds/charcoal_glow_2.png"),
	preload("res://art/builds/charcoal_glow_3.png")]

const CHAR_SHOW := 1.6    # seconds the log takes to break and the heap to roll out
const STEAM_SHOW := 1.8
const SCORCH_SHOW := 0.45

var size := {}      # build id -> 0 (low) .. 1 (big), so a fire flares up or sinks
var shows := []     # {kind, id, pos, t}


func on_fx(f: Dictionary) -> void:
	if f.kind in ["charred", "steam", "scorch"]:
		shows.append({"kind": f.kind, "id": int(f.get("n", 0)), "pos": f.pos, "t": 0.0})


func step(dt: float, builds: Array) -> void:
	for s in shows:
		s.t += dt
	shows = shows.filter(func(s): return s.t < CHAR_SHOW + 0.4)
	for b in builds:
		if b.kind != "campfire":
			continue
		var want := 1.0 if b.get("big", false) and not b.out else 0.0
		size[b.id] = move_toward(float(size.get(b.id, want)), want, dt / T.FIRE_FLARE_SECS)


func _age(kind: String, id: int) -> float:
	for s in shows:
		if s.kind == kind and s.id == id:
			return s.t
	return -1.0


static func _pic(ci: CanvasItem, tex: Texture2D, foot: Vector2, grow := 1.0, tint := Color.WHITE) -> void:
	var s := tex.get_size() * 2.0 * grow
	ci.draw_texture_rect(tex, Rect2((foot - Vector2(s.x / 2.0, s.y)).round(), s), false, tint)


static func _frame(ci: CanvasItem, strip: Texture2D, foot: Vector2, t: float, grow: float) -> void:
	var w := strip.get_width() / 3.0
	var s := Vector2(w, strip.get_height()) * 2.0 * grow
	ci.draw_texture_rect_region(strip, Rect2((foot - Vector2(s.x / 2.0, s.y)).round(), s.round()),
		Rect2(w * (int(t * 8.0) % 3), 0.0, w, strip.get_height()))


## What burns in the ring, standing on the origin.
func ground(ci: CanvasItem, b: Dictionary, clock: float) -> void:
	var t := clock + float(b.id)
	var k: float = size.get(b.id, 0.0)
	var age := _age("charred", b.id)
	if not b.get("logs", []).is_empty():
		_pic(ci, LOG, Vector2(0, 6))
	if age >= 0.0 and age < 0.5:        # turns black...
		_pic(ci, LOG_BLACK, Vector2(0, 6))
	elif age >= 0.5 and age < 1.2:      # ...and breaks apart
		var apart := (age - 0.5) * 12.0
		var w := LOG_BLACK.get_width() / 2.0
		for side in [-1.0, 1.0]:
			var from := Rect2(0.0 if side < 0.0 else w, 0.0, w, LOG_BLACK.get_height())
			ci.draw_texture_rect_region(LOG_BLACK, Rect2(Vector2((-w * 2.0 if side < 0.0 else 0.0) + side * apart, -8.0 + apart * 0.6),
				from.size * 2.0), from, Color(1, 1, 1, 1.0 - (age - 0.5) / 0.7))
	if not b.out:
		if k < 1.0:
			_frame(ci, LOW, Vector2(0, 5), t, lerpf(1.0, 1.7, k) if k < 0.5 else 1.0)
		if k >= 0.5:
			_frame(ci, BIG, Vector2(0, 6), t, lerpf(0.65, 1.0, (k - 0.5) * 2.0))
	elif float(b.get("embers", 0.0)) > 0.0:
		_pic(ci, EMBERS, Vector2(0, 11), 1.0, Color(1, 1, 1, 0.82 + 0.18 * sin(t * 2.3)))
	var pieces := int(b.get("char", 0))
	if pieces > 0:
		var n := clampi(ceili(pieces / 2.0), 1, 3) - 1
		var roll := 1.0 if age < 0.0 else clampf((age - 0.6) / 0.8, 0.0, 1.0)
		var at := Vector2(0, lerpf(4.0, 16.0, roll))
		_pic(ci, HEAPS[n], at)
		if not b.get("doused", false):   # the edges breathe from orange to dark red
			var breath := 0.5 + 0.5 * sin(t * 1.4)
			_pic(ci, GLOWS[n], at, 1.0, Color("5e1f14").lerp(Color("ff9a2e"), breath))


static func _puff(ci: CanvasItem, at: Vector2, grow: float, col: Color) -> void:
	var s := Art.SMOKE.get_size() * grow
	ci.draw_texture_rect(Art.SMOKE, Rect2(at - s / 2.0, s), false, col)


static func _column(ci: CanvasItem, from: Vector2, t: float, puffs: int, high: float, grow: float, alpha: float) -> void:
	for i in puffs:
		var k := fmod(t * 0.3 + float(i) / puffs, 1.0)
		_puff(ci, from + Vector2(sin(k * 6.0 + i) * 7.0, -k * high), grow * (1.0 + 1.6 * k), Color(1, 1, 1, alpha * (1.0 - k)))


static func _sparks(ci: CanvasItem, t: float, n: int, high: float, fade: float) -> void:
	for i in n:
		var k := fmod(t * 0.9 + i * 0.37, 1.0)
		var at := Vector2(sin(i * 4.7 + k * 5.0) * (5.0 + 22.0 * k), -10.0 - k * high)
		ci.draw_rect(Rect2(at.round(), Vector2(2, 2)), Color(1.0, 0.75 - 0.4 * k, 0.25, fade * (1.0 - k)))


## Smoke and sparks over the leaf roof, at the fire's own place (draw transform already set).
func air(ci: CanvasItem, b: Dictionary, clock: float) -> void:
	var t := clock + float(b.id)
	if not b.out:
		var k: float = size.get(b.id, 0.0)
		_column(ci, Vector2(0, lerpf(-16.0, -34.0, k)), t, 3 if k < 0.5 else 5, lerpf(60.0, 110.0, k), lerpf(0.7, 1.7, k), lerpf(0.35, 0.65, k))
		if k >= 0.5 and fmod(t, 2.6) < 0.8:   # a spark now and then
			_sparks(ci, fmod(t, 2.6), 2, 50.0, 1.0)
	elif float(b.get("embers", 0.0)) > 0.0:
		_column(ci, Vector2(0, -8), t, 3, 60.0, 0.6, 0.3)


## The shows: a dark cough of smoke and sparks, white steam, and the flash and smoke of somebody burned.
func air_shows(ci: CanvasItem) -> void:
	for s in shows:
		ci.draw_set_transform(s.pos)
		var a: float = s.t
		if s.kind == "charred" and a >= 0.5:
			var k := clampf((a - 0.5) / 1.4, 0.0, 1.0)
			for i in 6:
				_puff(ci, Vector2(sin(i * 2.4) * (8.0 + 18.0 * k), -18.0 - k * 80.0 - (i % 3) * 9.0), 2.2 + 2.0 * k,
					Color(0.14, 0.13, 0.13, 0.95 * (1.0 - k)))
			_sparks(ci, k, 14, 70.0, 1.0 - k)
		elif s.kind == "steam" and a < STEAM_SHOW:
			var k := a / STEAM_SHOW
			for i in 7:
				_puff(ci, Vector2(sin(i * 2.1) * (6.0 + 26.0 * k), -6.0 - k * 70.0 - (i % 4) * 8.0), 2.0 + 2.4 * k,
					Color(1.9, 1.95, 2.0, 0.9 * (1.0 - k)))
		elif s.kind == "scorch" and a < SCORCH_SHOW:
			var k := a / SCORCH_SHOW
			ci.draw_rect(Rect2(-12, -30, 24, 34), Color(1.0, 0.5, 0.1, 0.5 * (1.0 - k)))
			for i in 3:
				_puff(ci, Vector2((i - 1) * 8.0, 6.0 - k * 22.0), 1.0 + k, Color(0.5, 0.5, 0.5, 0.8 * (1.0 - k)))
	ci.draw_set_transform(Vector2.ZERO)
