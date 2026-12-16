extends RefCounted
## Drawing helpers. Every function takes the CanvasItem to draw on, so the world
## and the HUD can share them. The island itself (ground, trees, palms) is pixel art
## in art/, painted by tools/gen_island_art.py; one art pixel = 2 world units.

const T = preload("res://scripts/tune.gd")
const Forest = preload("res://scripts/forest.gd")
const GROUND = preload("res://art/ground.png")
const TRUNKS = preload("res://art/trunks.png")
const CANOPY = preload("res://art/canopy.png")
const PALM = preload("res://art/palm.png")
const SEA := Color8(42, 74, 86)
const MAP_SIZE := Vector2(1600, 1600)

static var _canopy_img: Image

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
	ci.draw_rect(Rect2(-4000, -4000, 8000, 8000), SEA)
	ci.draw_texture_rect(GROUND, Rect2(Forest.ORIGIN, MAP_SIZE), false)
	# slow glints drifting on the water
	for d in decor:
		if d[0] == "wave":
			var p: Vector2 = d[1] + Vector2(sin(t * 0.5 + d[2]) * 6.0, 0)
			var a := 0.10 + 0.10 * sin(t * 1.3 + d[2])
			if a > 0.08:
				ci.draw_rect(Rect2(p.snapped(Vector2(2, 2)), Vector2(8, 2)), Color(0.75, 0.82, 0.76, a))


## The leaf roof, drawn on its own node above everyone (see world.gd).
static func canopy(ci: CanvasItem) -> void:
	ci.draw_texture_rect(CANOPY, Rect2(Forest.ORIGIN, MAP_SIZE), false)


## True when this world position is under the tree leaves.
static func under_canopy(pos: Vector2) -> bool:
	if _canopy_img == null:
		_canopy_img = CANOPY.get_image()
		if _canopy_img == null:
			return false
		if _canopy_img.is_compressed():
			_canopy_img.decompress()
	var px := Vector2i(((pos - Forest.ORIGIN) / Forest.UNIT).floor())
	if px.x < 0 or px.y < 0 or px.x >= _canopy_img.get_width() or px.y >= _canopy_img.get_height():
		return false
	return _canopy_img.get_pixelv(px).a > 0.5


static func trunk_rect(i: int) -> Rect2:
	var r: Rect2 = Forest.TREES[i][1]
	return Rect2(Forest.ORIGIN + r.position * Forest.UNIT, r.size * Forest.UNIT)


## see_through: you're standing behind this trunk, so draw it faint.
static func tree_trunk(ci: CanvasItem, i: int, see_through := false) -> void:
	var r: Rect2 = Forest.TREES[i][1]
	ci.draw_texture_rect_region(TRUNKS, trunk_rect(i), r, Color(1, 1, 1, 0.4 if see_through else 1.0))


static func make_decor() -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var out := []
	for i in 160:
		var a := rng.randf() * TAU
		out.append(["wave", Vector2.from_angle(a) * rng.randf_range(T.ISLAND_RADIUS + 70, 1400), rng.randf() * 10.0])
	return out


# --- Props --------------------------------------------------------------------

static func palm(ci: CanvasItem, p: Vector2, coconuts: int, t: float) -> void:
	var size := Vector2(PALM.get_width(), PALM.get_height()) * Forest.UNIT
	ci.draw_texture_rect(PALM, Rect2(p - Forest.PALM_ANCHOR * Forest.UNIT, size), false)
	var top := p + Vector2(12, -56)
	for i in coconuts:
		var c := top + Vector2(-6 + i * 5, 2 + (i % 2) * 3)
		ci.draw_rect(Rect2(c.snapped(Vector2(2, 2)), Vector2(4, 4)), Color8(72, 54, 36))
		ci.draw_rect(Rect2(c.snapped(Vector2(2, 2)), Vector2(2, 2)), Color8(104, 80, 54))


static func wreck(ci: CanvasItem, p: Vector2, remaining: int, t: float) -> void:
	ellipse(ci, p + Vector2(0, 26), 95, 18, SHADOW)
	var body := Color8(170, 172, 166)
	var edge := Color8(112, 116, 116)
	# loose wing in the sand
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-20, 14), p + Vector2(40, 14), p + Vector2(70, 44), p + Vector2(-10, 44)]), Color8(140, 144, 140))
	# tail fin lying apart
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-118, 20), p + Vector2(-92, -18), p + Vector2(-78, -16), p + Vector2(-84, 22)]), Color8(128, 70, 58))
	# fuselage
	ci.draw_circle(p + Vector2(48, -4), 22, edge)
	ci.draw_rect(Rect2(p + Vector2(-62, -26), Vector2(112, 44)), edge)
	ci.draw_circle(p + Vector2(48, -4), 20, body)
	ci.draw_rect(Rect2(p + Vector2(-60, -24), Vector2(110, 40)), body)
	ci.draw_rect(Rect2(p + Vector2(-60, -2), Vector2(120, 6)), Color8(128, 70, 58))
	for i in 5:
		ci.draw_circle(p + Vector2(-44 + i * 18, -12), 5, Color8(60, 82, 92))
		ci.draw_circle(p + Vector2(-45 + i * 18, -13.5), 1.8, Color(0.8, 0.85, 0.8, 0.5))
	# torn back end
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-62, -26), p + Vector2(-70, -14), p + Vector2(-65, -6), p + Vector2(-72, 4), p + Vector2(-62, 18)]), Color8(70, 72, 72))
	# crates spilled out = loot left
	for i in mini(remaining, 5):
		var c := p + Vector2(-50 + i * 20, 30 + (i % 2) * 6)
		ci.draw_rect(Rect2(c - Vector2(7, 7), Vector2(14, 12)), Color8(122, 94, 64))
		ci.draw_rect(Rect2(c - Vector2(7, 7), Vector2(14, 3)), Color8(90, 68, 46))
	# smoke while there's still stuff to find
	if remaining > 0:
		for i in 3:
			var k := fmod(t * 0.35 + i / 3.0, 1.0)
			ci.draw_circle(p + Vector2(-66 + sin(k * 6.0 + i) * 6.0, -30 - k * 60.0), 6 + k * 10, Color(0.6, 0.6, 0.65, 0.35 * (1.0 - k)))


static func spring(ci: CanvasItem, p: Vector2, charges: int, t: float) -> void:
	ellipse(ci, p, 50, 30, Color8(78, 84, 70))
	ellipse(ci, p, 46, 27, Color8(46, 80, 88))
	var fill := clampf(charges / float(T.SPRING_MAX), 0.0, 1.0)
	ellipse(ci, p + Vector2(0, 2), 40 * (0.35 + 0.65 * fill), 22 * (0.35 + 0.65 * fill), Color8(78, 120, 120))
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		var r := p + Vector2(cos(a) * 50, sin(a) * 30)
		ellipse(ci, r, 9, 6, Color8(100, 98, 90))
		ellipse(ci, r + Vector2(-2, -2), 4, 2, Color8(140, 136, 122))
	for i in charges:
		var a := TAU * i / maxf(1, charges) + t * 0.5
		var s := p + Vector2(cos(a) * 22, sin(a) * 11)
		var tw := 2.0 + 1.5 * sin(t * 4.0 + i)
		ci.draw_line(s - Vector2(tw, 0), s + Vector2(tw, 0), Color(0.85, 0.9, 0.85, 0.7), 1.5)
		ci.draw_line(s - Vector2(0, tw), s + Vector2(0, tw), Color(0.85, 0.9, 0.85, 0.7), 1.5)


static func stash(ci: CanvasItem, p: Vector2, owner_name: String, count: int) -> void:
	ellipse(ci, p + Vector2(0, 4), 22, 7, SHADOW)
	ci.draw_rect(Rect2(p + Vector2(-18, -22), Vector2(36, 24)), Color8(70, 54, 38))
	ci.draw_rect(Rect2(p + Vector2(-16, -20), Vector2(32, 20)), Color8(110, 86, 58))
	ci.draw_rect(Rect2(p + Vector2(-18, -28), Vector2(36, 9)), Color8(90, 70, 48))
	ci.draw_rect(Rect2(p + Vector2(-18, -12), Vector2(36, 3)), Color8(70, 54, 38))
	ci.draw_rect(Rect2(p + Vector2(-3, -16), Vector2(6, 7)), Color8(150, 130, 80))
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
			ci.draw_rect(Rect2(p + Vector2(-6, -4) * s, Vector2(12, 8) * s), Color8(150, 82, 70))
			ci.draw_circle(p + Vector2(0, 0) * s, 2.2 * s, Color("ffd166"))
			ci.draw_rect(Rect2(p + Vector2(-6, -8) * s, Vector2(12, 2) * s), Color("8a949e"))
		"bottle":
			round_rect(ci, Rect2(p + Vector2(-5, -7) * s, Vector2(10, 16) * s), Color(0.55, 0.85, 1.0, 0.95), int(3 * s))
			ci.draw_rect(Rect2(p + Vector2(-2.5, -11) * s, Vector2(5, 4) * s), Color8(74, 110, 138))
			ci.draw_rect(Rect2(p + Vector2(-5, -1) * s, Vector2(10, 4) * s), Color("ffffff"))


# --- Survivors -------------------------------------------------------------------

# 12 x 17 art pixels, one art pixel = 2 world units. Letters map to colors below;
# T/t (shirt) take the player's color, muted.
const BODY := [
	"....OOOO....",
	"...OHHHHO...",
	"..OHHHHHHO..",
	"..OHSSSSHO..",
	"..OSeSSeSO..",
	"..OSSSSSsO..",
	"...OBbBBO...",
	"..OTTTTTtOO.",
	".OSTTTtTTtSO",
	".OSTTTTTTtsO",
	".OsOTTTTtOsO",
	"..O.PPPPpO..",
]
const LEGS := [
	["...OPPpPPO..", "...OPPOPpO..", "...OPPOPpO..", "...OFFOFFO..", "....OO.OO..."],
	["...OPPpPPO..", "...OPPOPpO..", "..OPPO.OPpO.", "..OFFO.OFFO.", "...OO...OO.."],
	["...OPPpPPO..", "...OPPOPpO..", "...OPPOPpO..", "...OFFOFFO..", "....OO.OO..."],
	["...OPPpPPO..", "..OPPO.OPpO.", "..OPPO.OPpO.", "..OFFO..OFO.", "..OO.....O.."],
]
const SKIN := {"O": Color8(28, 24, 22), "H": Color8(52, 40, 32), "S": Color8(170, 128, 98), "s": Color8(140, 102, 78),
	"e": Color8(36, 30, 28), "B": Color8(70, 54, 42), "b": Color8(90, 70, 54), "P": Color8(82, 86, 92), "p": Color8(62, 66, 72),
	"F": Color8(44, 36, 30)}


static func _sprite_rows(rows: Array, ci: CanvasItem, top_left: Vector2, pal: Dictionary, flip: bool, tint: Color) -> void:
	var u := 2.0
	for j in rows.size():
		var row: String = rows[j]
		for i in row.length():
			var ch := row[i]
			if ch == ".":
				continue
			var col: Color = pal[ch]
			if tint.a > 0:
				col = col.lerp(Color(tint.r, tint.g, tint.b), tint.a)
			var x := (row.length() - 1 - i) if flip else i
			ci.draw_rect(Rect2(top_left + Vector2(x * u, j * u), Vector2(u, u)), col)


static func survivor(ci: CanvasItem, p: Vector2, col: Color, face: float, asleep: bool, hurt: float, phase: float, moving: bool, swing: float, t: float) -> void:
	var shirt := Color.from_hsv(col.h, col.s * 0.45, col.v * 0.62)
	var pal := SKIN.duplicate()
	pal["T"] = shirt
	pal["t"] = shirt.darkened(0.22)
	var tint := Color(0.8, 0.15, 0.1, clampf(hurt * 2.5, 0.0, 0.6))
	p = p.snapped(Vector2(2, 2))
	ellipse(ci, p + Vector2(0, 1), 12, 4, Color(0, 0, 0, 0.22))
	if asleep:
		# lying on the ground, rotated onto its side
		var c := p + Vector2(0, -6)
		ci.draw_set_transform(c, -PI / 2.0)
		_sprite_rows(BODY + LEGS[0], ci, Vector2(-12, -17 * 2 + 12), pal, false, tint)
		ci.draw_set_transform(Vector2.ZERO)
		var z := fmod(t * 0.6, 1.0)
		text(ci, c + Vector2(16 + z * 8, -12 - z * 14), "z", 10, Color(1, 1, 1, 0.8 - z * 0.8))
		return
	var frame := 0
	if moving:
		frame = int(fmod(phase / 4.0, 4.0))
	var bob := -2.0 if moving and frame % 2 == 1 else 0.0
	var tl := p + Vector2(-12, -34 + bob)
	_sprite_rows(BODY, ci, tl, pal, face < 0, tint)
	_sprite_rows(LEGS[frame], ci, tl + Vector2(0, BODY.size() * 2), pal, face < 0, tint)
	if swing > 0:
		var c := p + Vector2(0, -18)
		var k := 1.0 - swing / 0.25
		var a0 := -1.2 + k * 1.6
		ci.draw_arc(c + Vector2(face * 6, 2), 24, a0 if face > 0 else PI - a0 - 1.0, (a0 if face > 0 else PI - a0 - 1.0) + 1.0, 10, Color(0.9, 0.88, 0.8, 0.7 * (1.0 - k)), 3.0)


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
