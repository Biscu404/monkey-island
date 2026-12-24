extends RefCounted
## Night: the sky clock, how dark it is, and what draws the dark. S.sky counts real seconds (never world
## seconds, so the time speed does not change it) and the host owns it. The rules are static functions that
## only need S; one instance per screen holds the three layers it draws. Numbers are in tune.gd.

const T = preload("res://scripts/tune.gd")
const Fire = preload("res://scripts/fire.gd")
const Shade = preload("res://scripts/night.gdshader")
const DIAL := preload("res://art/ui/sun.png")   # the clock's round window: its wooden rim is kept

var w                      # the world
var dark: Node2D           # one rectangle over the view, multiplied
var haze: Node2D           # sunrise and sunset colour, added
var signs: Node2D          # fight signs, above the dark
var leaf := 0.0            # 0..1, how far the light round you has shrunk under the leaves
var warm := 3              # frames drawn with plain white at the start, so the shader is ready before the first sunset
var look_now := {"near": Color.WHITE, "edge": Color.WHITE, "haze": Color.BLACK, "night": 0.0}   # colours() for this frame
var lights_now := PackedVector4Array()

static var _dial_step := -1
static var _dial_tex: ImageTexture
static var _rim: Image


# --- the sky clock ---------------------------------------------------------------

static func cycle() -> float:
	var sum := 0.0
	for l in T.SKY_LOOKS:
		sum += l[1]
	return sum


## Where in the round we are, 0 .. cycle().
static func at(S: Dictionary) -> float:
	return fposmod(float(S.get("sky", T.SKY_START)), cycle())


## `secs` real seconds, 0 while the island is paused.
static func tick(S: Dictionary, secs: float) -> void:
	if secs > 0.0:
		S["sky"] = float(S.get("sky", T.SKY_START)) + secs * (T.SKY_FAST if S.get("sky_fast", false) else 1.0)


## When each look begins: {sunrise: 0, day: ..., sunset: ..., night: ...}
static func starts() -> Dictionary:
	var out := {}
	var from := 0.0
	for l in T.SKY_LOOKS:
		out[l[0]] = from
		from += l[1]
	return out


static func look(S: Dictionary) -> String:
	var t := at(S)
	var from := 0.0
	for l in T.SKY_LOOKS:
		from += l[1]
		if t < from:
			return l[0]
	return T.SKY_LOOKS[-1][0]


static func is_night(S: Dictionary) -> bool:
	return look(S) == "night"


## 0 while it is light, rising to 1 at the end of sunset, 1 all night, falling back at the start of sunrise.
static func darkness(S: Dictionary) -> float:
	var t := at(S)
	var s := starts()
	if t < T.SKY_FADE:
		return 1.0 - t / T.SKY_FADE
	var fall: float = s.night - T.SKY_FADE
	if t <= fall:
		return 0.0
	return minf((t - fall) / T.SKY_FADE, 1.0)


## How far a survivor sees, in world units.
static func sight(S: Dictionary) -> float:
	var d := darkness(S)
	return INF if d <= 0.0 else lerpf(T.SIGHT_DUSK, T.SIGHT_NIGHT, d)


## Jump to the moment each look shows best (the F1 buttons).
static func jump(S: Dictionary, name: String) -> void:
	var s := starts()
	var to := {"sunrise": T.SKY_FADE, "day": s.day, "sunset": s.night - T.SKY_FADE, "night": s.night}
	if to.has(name):
		S["sky"] = floorf(float(S.get("sky", 0.0)) / cycle()) * cycle() + float(to[name])


# --- colours ---------------------------------------------------------------------

## What the world is multiplied with right now (near you, and at the edges), the haze added on top, and
## how much of it is the night look (0 .. 1).
static func colours(S: Dictionary) -> Dictionary:
	var s := starts()
	var f := T.SKY_FADE
	var plain := func(c: Color, hz := Color.BLACK) -> Array: return [c, c, hz, 0.0]
	var night: Array = [T.NIGHT_NEAR, T.NIGHT_EDGE, Color.BLACK, 1.0]
	var keys: Array = [
		[0.0, night],
		[f * 0.5, plain.call(T.SKY_DUSK)],
		[f, plain.call(T.SKY_SUNRISE, T.HAZE_SUNRISE)],
		[s.day, plain.call(Color.WHITE)],
		[s.sunset, plain.call(Color.WHITE)],
		[s.night - f, plain.call(T.SKY_SUNSET, T.HAZE_SUNSET)],
		[s.night - f * 0.5, plain.call(T.SKY_DUSK)],
		[s.night, night],
		[cycle(), night],
	]
	var t := at(S)
	var i := 1
	while i < keys.size() - 1 and t > keys[i][0]:
		i += 1
	var a: Array = keys[i - 1]
	var b: Array = keys[i]
	var k := clampf((t - a[0]) / maxf(b[0] - a[0], 0.001), 0.0, 1.0)
	var x: Array = a[1]
	var y: Array = b[1]
	return {"near": x[0].lerp(y[0], k), "edge": x[1].lerp(y[1], k), "haze": x[2].lerp(y[2], k), "night": lerpf(x[3], y[3], k)}


static func is_plain(c: Dictionary) -> bool:
	return c.near.is_equal_approx(Color.WHITE) and c.edge.is_equal_approx(Color.WHITE)


# --- light -----------------------------------------------------------------------

## [x, y, radius, strength] of every light that reaches `view`, nearest to `centre` first, at most NIGHT_MAX_LIGHTS.
static func lights(world, view: Rect2, centre: Vector2) -> PackedVector4Array:
	var found: Array = []   # [distance, Vector4]
	var add := func(pos: Vector2, radius: float) -> void:
		if view.grow(radius).has_point(pos):
			found.append([centre.distance_squared_to(pos), Vector4(pos.x, pos.y, radius, 1.0)])
	var S: Dictionary = world.S
	for b in S.builds:
		if world.fire_lit(b) or Fire.burning(b):
			add.call(b.pos, T.FIRE_LIGHT)
	for st in S.stashes:
		if Fire.burning(st):
			add.call(st.pos, T.FIRE_LIGHT)
	for g in S.ground:
		if g.item.type == "torch_lit":
			add.call(g.pos, T.TORCH_NIGHT_LIGHT)
	for nm in S.players:
		var p: Dictionary = S.players[nm]
		if p.slots.any(func(it): return it != null and it.type == "torch_lit") and not world._hidden_from_me(nm):
			add.call(world.disp.get(nm, p.pos), T.TORCH_NIGHT_LIGHT)
	found.sort_custom(func(a, b): return a[0] < b[0])
	var out := PackedVector4Array()
	for i in mini(found.size(), T.NIGHT_MAX_LIGHTS):
		out.append(found[i][1])
	return out


## Near colour and the two distances, slid between open ground and under the leaves. `d` is night_colours().night.
static func around(c: Dictionary, under: float) -> Dictionary:
	return {
		"near": c.near.lerp(T.LEAF_NEAR, under * c.night),
		"near_r": lerpf(T.NIGHT_NEAR_FULL, T.LEAF_NEAR_FULL, under),
		"edge_r": lerpf(T.NIGHT_EDGE_AT, T.LEAF_EDGE_AT, under),
	}


# --- drawing ---------------------------------------------------------------------

## Adds the layers. Call after everything that should darken, and before the names.
func make(world) -> void:
	w = world
	dark = Node2D.new()
	dark.z_index = 5
	var m := ShaderMaterial.new()
	m.shader = Shade
	m.set_shader_parameter("light_color", T.LIGHT_COLOR)
	m.set_shader_parameter("steps", float(T.NIGHT_STEPS))
	m.set_shader_parameter("light_steps", float(T.LIGHT_STEPS))
	dark.material = m
	dark.draw.connect(func(): dark.draw_rect(w._view_rect(), Color.WHITE))
	w.add_child(dark)
	haze = Node2D.new()
	haze.z_index = 5
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	haze.material = add
	haze.draw.connect(func(): haze.draw_rect(w._view_rect(), look_now.haze))
	w.add_child(haze)
	signs = Node2D.new()
	signs.z_index = 5
	signs.draw.connect(func(): w._draw_signs_above(signs))
	w.add_child(signs)


## Is the dark layer over the world this frame? While it is, fight signs are drawn above it.
func on() -> bool:
	return dark != null and dark.visible


## Once a frame. `shown` is false on the zoomed-out map.
func update(dt: float, shown: bool) -> void:
	var S: Dictionary = w.S
	var here: bool = shown and not S.is_empty() and w.disp.has(w.my_name)
	look_now = colours(S) if here else colours({"sky": starts().day})
	var plain := is_plain(look_now)
	if warm > 0 and here:
		warm -= 1
		dark.visible = true
		haze.visible = true
	else:
		dark.visible = here and not plain   # full daylight draws nothing at all
		haze.visible = here and not look_now.haze.is_equal_approx(Color.BLACK)
	signs.visible = dark.visible
	if not dark.visible and not haze.visible:
		return
	var me: Vector2 = w.disp[w.my_name]
	if dark.visible:
		var under: bool = look_now.night > 0.0 and w.map.decor.under_canopy(me + Vector2(0, -16))
		leaf = move_toward(leaf, 1.0 if under else 0.0, dt / T.LEAF_SLIDE)
		var a := around(look_now, leaf)
		lights_now = lights(w, w._view_rect(), me) if not plain else PackedVector4Array()
		var m: ShaderMaterial = dark.material
		m.set_shader_parameter("centre", me + Vector2(0, -16))
		m.set_shader_parameter("near_color", a.near)
		m.set_shader_parameter("edge_color", look_now.edge)
		m.set_shader_parameter("near_r", a.near_r)
		m.set_shader_parameter("edge_r", a.edge_r)
		m.set_shader_parameter("light_count", lights_now.size())
		if not lights_now.is_empty():
			m.set_shader_parameter("lights", lights_now)
		dark.queue_redraw()
		signs.queue_redraw()
	if haze.visible:
		haze.queue_redraw()


# --- the little sky in the clock's window -----------------------------------------

## Changes about every half minute, which is often enough for a slow sun.
static func sky_step(S: Dictionary) -> int:
	return int(at(S) / T.SKY_PICTURE_SECS)


static func sky_picture(S: Dictionary) -> Texture2D:
	var step := sky_step(S)
	if step == _dial_step and _dial_tex != null:
		return _dial_tex
	_dial_step = step
	var img := paint_sky((step + 0.5) * T.SKY_PICTURE_SECS)
	if _dial_tex == null:
		_dial_tex = ImageTexture.create_from_image(img)
	else:
		_dial_tex.update(img)
	return _dial_tex


## Our own pixel art, 26 x 26 art pixels at twice the size, inside the rim of the clock's window:
## the sun rising over the sea, standing high, turning orange and sinking, then the moon and stars.
static func paint_sky(t: float) -> Image:
	if _rim == null:
		_rim = DIAL.get_image()
		if _rim.is_compressed():
			_rim.decompress()
		_rim.convert(Image.FORMAT_RGBA8)
	var img: Image = _rim.duplicate()
	var name := look({"sky": t})
	var from: float = starts()[name]
	var secs := 0.0
	for l in T.SKY_LOOKS:
		if l[0] == name:
			secs = l[1]
	var p := clampf((fposmod(t, cycle()) - from) / secs, 0.0, 1.0)
	var top := Color("7fb4d9")
	var low := Color("b7dbe6")
	var sea := Color("3f7f9c")
	var glint := Color("8fc4d2")
	var body := Vector2.ZERO
	var disc := Color("fde29a")
	var ring := Color("e8bd5e")
	match name:
		"sunrise":
			top = Color("7d6f9e").lerp(Color("7fb4d9"), p)
			low = Color("f2b7a0").lerp(Color("b7dbe6"), p)
			sea = Color("4c5f86").lerp(Color("3f7f9c"), p)
			body = Vector2(8.0 + 2.0 * p, lerpf(20.0, 8.5, p))
		"day":
			body = Vector2(lerpf(10.0, 16.0, p), 8.5 - 2.0 * sin(PI * p))
		"sunset":
			top = Color("7fb4d9").lerp(Color("8a4f6b"), p)
			low = Color("f7d08a").lerp(Color("e8703a"), p)
			sea = Color("3f7f9c").lerp(Color("5a4668"), p)
			glint = Color("f2a35c")
			disc = Color("fde29a").lerp(Color("ff9a3c"), minf(p * 2.0, 1.0))
			ring = Color("e8bd5e").lerp(Color("d9582a"), minf(p * 2.0, 1.0))
			body = Vector2(16.0 + 2.0 * p, lerpf(8.5, 20.0, p))
		"night":
			top = Color("141c38")
			low = Color("273761")
			sea = Color("10182e")
			glint = Color("8fa3cf")
			disc = Color("e9eefc")
			ring = Color("aebbe0")
			body = Vector2(lerpf(9.0, 17.0, p), 9.5 - 2.5 * sin(PI * p))
	const HORIZON := 17
	const STARS := [Vector2i(6, 9), Vector2i(10, 5), Vector2i(19, 7), Vector2i(17, 13), Vector2i(8, 14), Vector2i(14, 11), Vector2i(21, 12)]
	for y in 26:
		for x in 26:
			var c := Vector2(x + 0.5, y + 0.5)
			if c.distance_to(Vector2(13, 13)) > 10.6:
				continue
			var col := top.lerp(low, clampf((y - 3.0) / float(HORIZON - 4), 0.0, 1.0))
			if name == "night" and Vector2i(x, y) in STARS:
				col = Color("cdd8f5")
			if y < HORIZON:
				var d := c.distance_to(body)
				if d < 2.2:
					col = disc
				elif d < 3.6:
					col = ring
				if name == "night" and d < 3.6 and c.distance_to(body + Vector2(2.2, -1.2)) < 3.0:
					col = top.lerp(low, clampf((y - 3.0) / float(HORIZON - 4), 0.0, 1.0))   # the bite that makes it a moon
			else:
				col = sea
				if y == HORIZON + 1 and absf(c.x - body.x) < 3.0 and x % 2 == 0 or y == HORIZON + 3 and absf(c.x - body.x) < 2.0 and x % 2 == 1:
					col = glint
			img.fill_rect(Rect2i(x * 2, y * 2, 2, 2), col)
	return img
