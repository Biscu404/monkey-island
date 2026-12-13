extends RefCounted
## Cute shapes drawn in code. Every function takes the CanvasItem to draw on,
## so the world and the HUD can share them. No art files needed yet.

const T = preload("res://scripts/tune.gd")

const SHADOW := Color(0, 0, 0, 0.16)
const INK := Color("3b2f2f")


static func ellipse(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_colored_polygon(pts, col)


static func text(ci: CanvasItem, pos: Vector2, s: String, size: int, col := Color.WHITE, outline := Color(0, 0, 0, 0.55)) -> void:
	var f := ThemeDB.fallback_font
	var w := 600.0
	var at := pos - Vector2(w / 2.0, 0)
	if outline.a > 0:
		ci.draw_string_outline(f, at, s, HORIZONTAL_ALIGNMENT_CENTER, w, size, 4, outline)
	ci.draw_string(f, at, s, HORIZONTAL_ALIGNMENT_CENTER, w, size, col)


static func text_width(s: String, size: int) -> float:
	return ThemeDB.fallback_font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


static func round_rect(ci: CanvasItem, r: Rect2, col: Color, radius := 6, border := Color(0, 0, 0, 0), bw := 0) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(radius)
	if bw > 0:
		sb.border_color = border
		sb.set_border_width_all(bw)
	sb.draw(ci.get_canvas_item(), r)


# --- Island --------------------------------------------------------------------

static func island_r(a: float) -> float:
	return T.ISLAND_RADIUS + 18.0 * sin(3.0 * a) + 12.0 * sin(5.0 * a + 1.0) + 8.0 * sin(7.0 * a + 2.0)


static func _ring(scale: float, add: float, wob: float, phase: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 96:
		var a := TAU * i / 96.0
		pts.append(Vector2.from_angle(a) * (island_r(a) * scale + add + wob * sin(4.0 * a + phase)))
	return pts


static func island(ci: CanvasItem, t: float, decor: Array) -> void:
	ci.draw_rect(Rect2(-4000, -4000, 8000, 8000), Color("4cbfe6"))
	# sparkly sea dots
	for d in decor:
		if d[0] == "wave":
			var p: Vector2 = d[1] + Vector2(sin(t * 0.7 + d[2]) * 8.0, 0)
			ci.draw_line(p, p + Vector2(10, 0), Color(1, 1, 1, 0.35 + 0.2 * sin(t * 2.0 + d[2])), 2.0)
	# shallow water and foam, gently breathing
	ci.draw_colored_polygon(_ring(1.0, 80.0 + sin(t * 0.9) * 5.0, 6.0, t * 0.3), Color("73d3f0"))
	ci.draw_colored_polygon(_ring(1.0, 46.0 + sin(t * 1.1) * 4.0, 5.0, t * 0.4), Color("a3e5f6"))
	ci.draw_colored_polygon(_ring(1.0, 16.0 + sin(t * 1.6) * 4.0, 3.0, t * 0.6), Color("eefcff"))
	# sand, wet edge, grass
	ci.draw_colored_polygon(_ring(1.0, 0.0, 0.0, 0.0), Color("f2d38f"))
	ci.draw_colored_polygon(_ring(0.97, 0.0, 0.0, 0.0), Color("f8e2a8"))
	ci.draw_colored_polygon(_ring(0.70, 0.0, 14.0, 0.5), Color("7fca5e"))
	ci.draw_colored_polygon(_ring(0.62, 0.0, 16.0, 2.0), Color("8fd86b"))
	for d in decor:
		match d[0]:
			"flower":
				var p: Vector2 = d[1]
				for k in 5:
					ci.draw_circle(p + Vector2.from_angle(TAU * k / 5.0) * 3.0, 2.4, d[3])
				ci.draw_circle(p, 1.8, Color("fff3b0"))
			"tuft":
				var p: Vector2 = d[1]
				for k in 3:
					ci.draw_line(p, p + Vector2(-4 + k * 4, -7 + absf(k - 1) * 2), Color("5fae47"), 2.0)
			"shell":
				ellipse(ci, d[1], 4, 3, Color("ffd6e0"))
				ci.draw_line(d[1] + Vector2(0, -2), d[1] + Vector2(0, 2), Color("e8a8b8"), 1.0)
			"rock":
				ellipse(ci, d[1] + Vector2(0, 3), 9, 4, SHADOW)
				ellipse(ci, d[1], 9, 6, Color("b9b4ac"))
				ellipse(ci, d[1] + Vector2(-2, -2), 4, 2, Color("d8d4cd"))


static func make_decor() -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var out := []
	for i in 140:
		var a := rng.randf() * TAU
		out.append(["wave", Vector2.from_angle(a) * rng.randf_range(T.ISLAND_RADIUS + 120, 1500), rng.randf() * 10.0])
	var flower_cols := [Color("ff8fb1"), Color("ffffff"), Color("ffd166"), Color("c9a7ff")]
	for i in 60:
		var a := rng.randf() * TAU
		var p := Vector2.from_angle(a) * island_r(a) * rng.randf() * 0.6
		if _near_prop(p):
			continue
		out.append(["flower" if i % 3 == 0 else "tuft", p, 0, flower_cols[i % flower_cols.size()]])
	for i in 18:
		var a := rng.randf() * TAU
		var p := Vector2.from_angle(a) * island_r(a) * rng.randf_range(0.76, 0.92)
		if _near_prop(p):
			continue
		out.append(["shell" if i % 2 == 0 else "rock", p])
	return out


static func _near_prop(p: Vector2) -> bool:
	if p.distance_to(T.WRECK_POS) < 110 or p.distance_to(T.SPRING_POS) < 60:
		return true
	for q in T.PALMS:
		if p.distance_to(q) < 30:
			return true
	return false


# --- Props --------------------------------------------------------------------

static func palm(ci: CanvasItem, p: Vector2, coconuts: int, t: float) -> void:
	ellipse(ci, p + Vector2(8, 2), 30, 9, SHADOW)
	var top := p + Vector2(12, -66)
	for i in 8:
		var k := i / 8.0
		var c := p.lerp(top, k) + Vector2(-sin(k * PI) * 8.0, 0)
		ci.draw_circle(c, 7.5 - k * 2.5, Color("a5703f") if i % 2 == 0 else Color("8f5d31"))
	var sway := sin(t * 1.4 + p.x * 0.01) * 0.07
	var leaf_cols := [Color("3fae5a"), Color("52c46b")]
	for i in 7:
		var a := PI + i * (PI / 6.0) + sway
		var dir := Vector2.from_angle(a)
		var tip := top + dir * 40.0 + Vector2(0, absf(cos(a)) * 16.0)
		var mid := top.lerp(tip, 0.5) + Vector2(0, -4)
		var perp := (tip - top).orthogonal().normalized() * 8.0
		ci.draw_colored_polygon(PackedVector2Array([top, mid + perp, tip, mid - perp]), leaf_cols[i % 2])
	for i in coconuts:
		var c := top + Vector2(-7 + i * 7, 7 + (i % 2) * 3)
		ci.draw_circle(c, 5.5, Color("6e4320"))
		ci.draw_circle(c + Vector2(-1.5, -1.5), 1.6, Color("9a6a3e"))


static func wreck(ci: CanvasItem, p: Vector2, remaining: int, t: float) -> void:
	ellipse(ci, p + Vector2(0, 26), 95, 18, SHADOW)
	var body := Color("e4ebf2")
	var edge := Color("9fb0c0")
	# loose wing in the sand
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-20, 14), p + Vector2(40, 14), p + Vector2(70, 44), p + Vector2(-10, 44)]), Color("c9d3dc"))
	# tail fin lying apart
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-118, 20), p + Vector2(-92, -18), p + Vector2(-78, -16), p + Vector2(-84, 22)]), Color("d24f45"))
	# fuselage
	ci.draw_circle(p + Vector2(48, -4), 22, edge)
	ci.draw_rect(Rect2(p + Vector2(-62, -26), Vector2(112, 44)), edge)
	ci.draw_circle(p + Vector2(48, -4), 20, body)
	ci.draw_rect(Rect2(p + Vector2(-60, -24), Vector2(110, 40)), body)
	ci.draw_rect(Rect2(p + Vector2(-60, -2), Vector2(120, 6)), Color("e2584d"))
	for i in 5:
		ci.draw_circle(p + Vector2(-44 + i * 18, -12), 5, Color("5bb8ea"))
		ci.draw_circle(p + Vector2(-45 + i * 18, -13.5), 1.8, Color(1, 1, 1, 0.8))
	# torn back end
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-62, -26), p + Vector2(-70, -14), p + Vector2(-65, -6), p + Vector2(-72, 4), p + Vector2(-62, 18)]), Color("6d7a87"))
	# crates spilled out = loot left
	for i in mini(remaining, 5):
		var c := p + Vector2(-50 + i * 20, 30 + (i % 2) * 6)
		ci.draw_rect(Rect2(c - Vector2(7, 7), Vector2(14, 12)), Color("c08a4b"))
		ci.draw_rect(Rect2(c - Vector2(7, 7), Vector2(14, 3)), Color("9c6b34"))
	# smoke while there's still stuff to find
	if remaining > 0:
		for i in 3:
			var k := fmod(t * 0.35 + i / 3.0, 1.0)
			ci.draw_circle(p + Vector2(-66 + sin(k * 6.0 + i) * 6.0, -30 - k * 60.0), 6 + k * 10, Color(0.6, 0.6, 0.65, 0.35 * (1.0 - k)))


static func spring(ci: CanvasItem, p: Vector2, charges: int, t: float) -> void:
	ellipse(ci, p, 50, 30, Color("7c8a7a"))
	ellipse(ci, p, 46, 27, Color("3fa7d9"))
	var fill := clampf(charges / float(T.SPRING_MAX), 0.0, 1.0)
	ellipse(ci, p + Vector2(0, 2), 40 * (0.35 + 0.65 * fill), 22 * (0.35 + 0.65 * fill), Color("7fd8f7"))
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		var r := p + Vector2(cos(a) * 50, sin(a) * 30)
		ellipse(ci, r, 9, 6, Color("b9b4ac"))
		ellipse(ci, r + Vector2(-2, -2), 4, 2, Color("d8d4cd"))
	for i in charges:
		var a := TAU * i / maxf(1, charges) + t * 0.5
		var s := p + Vector2(cos(a) * 22, sin(a) * 11)
		var tw := 2.0 + 1.5 * sin(t * 4.0 + i)
		ci.draw_line(s - Vector2(tw, 0), s + Vector2(tw, 0), Color.WHITE, 1.5)
		ci.draw_line(s - Vector2(0, tw), s + Vector2(0, tw), Color.WHITE, 1.5)


static func stash(ci: CanvasItem, p: Vector2, owner_name: String, count: int) -> void:
	ellipse(ci, p + Vector2(0, 4), 22, 7, SHADOW)
	ci.draw_rect(Rect2(p + Vector2(-18, -22), Vector2(36, 24)), Color("8a5a2b"))
	ci.draw_rect(Rect2(p + Vector2(-16, -20), Vector2(32, 20)), Color("b5793d"))
	ci.draw_rect(Rect2(p + Vector2(-18, -28), Vector2(36, 9)), Color("9c6531"))
	ci.draw_rect(Rect2(p + Vector2(-18, -12), Vector2(36, 3)), Color("8a5a2b"))
	ci.draw_rect(Rect2(p + Vector2(-3, -16), Vector2(6, 7)), Color("ffd166"))
	text(ci, p + Vector2(0, -34), "%s's stash (%d/%d)" % [owner_name, count, T.STASH_SLOTS], 9, Color("fff7e6"))


static func item(ci: CanvasItem, p: Vector2, kind: String, s := 1.0) -> void:
	match kind:
		"coconut":
			ci.draw_circle(p, 7 * s, Color("6e4320"))
			ci.draw_circle(p + Vector2(-2, -2) * s, 2.5 * s, Color("9a6a3e"))
			for k in 3:
				ci.draw_circle(p + Vector2.from_angle(-PI / 2 + k * TAU / 3) * 2.6 * s + Vector2(1.5, 1.5) * s, 1.1 * s, Color("3a2210"))
		"can":
			ci.draw_rect(Rect2(p + Vector2(-6, -8) * s, Vector2(12, 16) * s), Color("aeb7c0"))
			ci.draw_rect(Rect2(p + Vector2(-6, -4) * s, Vector2(12, 8) * s), Color("e2584d"))
			ci.draw_circle(p + Vector2(0, 0) * s, 2.2 * s, Color("ffd166"))
			ci.draw_rect(Rect2(p + Vector2(-6, -8) * s, Vector2(12, 2) * s), Color("8a949e"))
		"bottle":
			round_rect(ci, Rect2(p + Vector2(-5, -7) * s, Vector2(10, 16) * s), Color(0.55, 0.85, 1.0, 0.95), int(3 * s))
			ci.draw_rect(Rect2(p + Vector2(-2.5, -11) * s, Vector2(5, 4) * s), Color("3d7bd9"))
			ci.draw_rect(Rect2(p + Vector2(-5, -1) * s, Vector2(10, 4) * s), Color("ffffff"))


# --- Survivors -------------------------------------------------------------------

static func survivor(ci: CanvasItem, p: Vector2, col: Color, face: float, asleep: bool, hurt: float, phase: float, moving: bool, swing: float, t: float) -> void:
	ellipse(ci, p + Vector2(0, 1), 13, 5, SHADOW)
	var bob := -absf(sin(phase)) * 3.0 if moving else sin(t * 2.0) * 0.6
	if asleep:
		# lying down: squashed blob, eyes closed
		var c := p + Vector2(0, -8)
		ellipse(ci, c, 17, 10, col.darkened(0.35))
		ellipse(ci, c, 16, 9, col)
		ci.draw_line(c + Vector2(-8, -2), c + Vector2(-3, -2), INK, 1.5)
		ci.draw_line(c + Vector2(3, -2), c + Vector2(8, -2), INK, 1.5)
		var z := fmod(t * 0.6, 1.0)
		text(ci, c + Vector2(12 + z * 8, -14 - z * 14), "z", 10, Color(1, 1, 1, 1.0 - z))
		return
	var c := p + Vector2(0, -15 + bob)
	# feet
	var step := sin(phase) * 3.0 if moving else 0.0
	ellipse(ci, p + Vector2(-5 + step, -1), 4, 2.5, col.darkened(0.45))
	ellipse(ci, p + Vector2(5 - step, -1), 4, 2.5, col.darkened(0.45))
	# body
	ci.draw_circle(c, 14.5, col.darkened(0.35))
	ci.draw_circle(c, 13, col)
	ellipse(ci, c + Vector2(0, 5), 8, 6, col.lightened(0.35))
	# little leaf sprout on top
	ellipse(ci, c + Vector2(3, -15), 5, 2.5, Color("52c46b"))
	ci.draw_line(c + Vector2(0, -12), c + Vector2(2, -15), Color("3c8f4a"), 1.5)
	# face
	var e := c + Vector2(face * 3.5, -3)
	ci.draw_circle(e + Vector2(-4.5, 0), 2.4, INK)
	ci.draw_circle(e + Vector2(4.5, 0), 2.4, INK)
	ci.draw_circle(e + Vector2(-5.2, -0.8), 0.9, Color.WHITE)
	ci.draw_circle(e + Vector2(3.8, -0.8), 0.9, Color.WHITE)
	ellipse(ci, e + Vector2(-8, 4), 2.8, 1.6, Color(1, 0.45, 0.55, 0.45))
	ellipse(ci, e + Vector2(8, 4), 2.8, 1.6, Color(1, 0.45, 0.55, 0.45))
	ci.draw_arc(e + Vector2(0, 2.5), 2.0, 0.2, PI - 0.2, 8, INK, 1.2)
	if hurt > 0:
		ci.draw_circle(c, 13, Color(1, 0.25, 0.25, clampf(hurt * 2.5, 0, 0.7)))
	if swing > 0:
		var k := 1.0 - swing / 0.25
		var a0 := -1.2 + k * 1.6
		ci.draw_arc(c + Vector2(face * 6, 2), 24, a0 if face > 0 else PI - a0 - 1.0, (a0 if face > 0 else PI - a0 - 1.0) + 1.0, 10, Color(1, 1, 1, 0.8 * (1.0 - k)), 3.0)


static func bubble(ci: CanvasItem, anchor: Vector2, s: String) -> void:
	var size := 11
	var w := text_width(s, size) + 14
	var r := Rect2(anchor + Vector2(-w / 2.0, -26), Vector2(w, 22))
	ci.draw_colored_polygon(PackedVector2Array([anchor + Vector2(-5, -5), anchor + Vector2(5, -5), anchor + Vector2(0, 2)]), Color.WHITE)
	round_rect(ci, r, Color.WHITE, 8, Color("d9d2c5"), 1)
	text(ci, anchor + Vector2(0, -11), s, size, INK, Color(0, 0, 0, 0))


static func icon_food(ci: CanvasItem, p: Vector2) -> void:
	item(ci, p, "coconut", 1.0)


static func icon_water(ci: CanvasItem, p: Vector2) -> void:
	ci.draw_circle(p + Vector2(0, 2), 5.5, Color("4fb3ff"))
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, 1), p + Vector2(0, -8), p + Vector2(5, 1)]), Color("4fb3ff"))


static func icon_heart(ci: CanvasItem, p: Vector2) -> void:
	ci.draw_circle(p + Vector2(-3, -2), 3.8, Color("ff5d73"))
	ci.draw_circle(p + Vector2(3, -2), 3.8, Color("ff5d73"))
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-6.6, -1), p + Vector2(6.6, -1), p + Vector2(0, 7)]), Color("ff5d73"))
