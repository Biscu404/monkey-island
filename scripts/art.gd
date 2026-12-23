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

# One image file per thing, so new art only means replacing the file (docs/art-list.md). 1 art pixel = 2 world units.
const ITEM_ART := {
	"branch": preload("res://art/materials/branch.png"), "stone": preload("res://art/materials/stone.png"),
	"palm_leaf": preload("res://art/materials/palm_leaf.png"), "vine": preload("res://art/materials/vine.png"),
	"moss": preload("res://art/materials/moss.png"), "dry_grass": preload("res://art/materials/dry_grass.png"),
	"berries": preload("res://art/items/berries.png"),
	"cooked_fish": preload("res://art/items/cooked_fish.png"), "cooked_big_fish": preload("res://art/items/cooked_big_fish.png"),
	"flint": preload("res://art/materials/flint.png"), "log": preload("res://art/materials/log.png"),
	"resin": preload("res://art/materials/resin.png"), "fibre": preload("res://art/materials/fibre.png"),
	"rope": preload("res://art/materials/rope.png"), "plank": preload("res://art/materials/plank.png"),
	"stone_axe": preload("res://art/items/stone_axe.png"), "flint_axe": preload("res://art/items/flint_axe.png"),
	"fishing_rod": preload("res://art/items/fishing_rod.png"),
	"half_coconut": preload("res://art/items/half_coconut.png"), "shell": preload("res://art/items/shell.png"),
	"shell_water": preload("res://art/items/shell_water.png"), "husk": preload("res://art/materials/husk.png"),
	"tinder": preload("res://art/materials/tinder.png"), "fire_bow": preload("res://art/items/fire_bow.png"),
	"steel": preload("res://art/materials/steel.png"), "clay": preload("res://art/materials/clay.png"),
	"torch": preload("res://art/items/torch.png"), "torch_lit": preload("res://art/items/torch_lit.png"),
	"empty_can": preload("res://art/items/empty_can.png"), "cutlass": preload("res://art/items/cutlass.png"),
}
# laid squares (bridge.gd) and the pieces of a rattle alarm (traps.gd)
const DECK_ART := {
	"plank_floor": preload("res://art/builds/plank_floor.png"), "plank_bridge": preload("res://art/builds/plank_bridge.png"),
	"bridge_support": preload("res://art/builds/bridge_support.png"),
}
const ALARM_ART := {
	"alarm_post": preload("res://art/builds/alarm_post.png"), "alarm_shell": preload("res://art/builds/alarm_shell.png"),
	"alarm_can": preload("res://art/builds/alarm_can.png"), "alarm_moss": preload("res://art/builds/alarm_moss.png"),
}
const TIED_ART := preload("res://art/survivor/tied_rope.png")
const ROPE := Color8(176, 146, 92)
# flames, smoke and what is smeared on a wall
const FLAME := preload("res://art/builds/flame.png")
const SMOKE := preload("res://art/builds/smoke.png")
const COATING := {"clay": preload("res://art/builds/wall_clay.png"), "resin": preload("res://art/builds/wall_resin.png")}
const PLACE_ART := {
	"berry_bush": preload("res://art/spots/berry_bush.png"), "berry_bush_empty": preload("res://art/spots/berry_bush_empty.png"),
	"water_pool": preload("res://art/spots/water_pool.png"), "water_pool_empty": preload("res://art/spots/water_pool_empty.png"),
	"fish_empty": preload("res://art/spots/fish_empty.png"),
}
const BUILD_ART := {
	"campfire": preload("res://art/builds/campfire_lit.png"), "campfire_out": preload("res://art/builds/campfire_out.png"),
	"leaf_stash": preload("res://art/builds/leaf_stash.png"), "leaf_wall": preload("res://art/builds/leaf_wall.png"),
	"crafting_table": preload("res://art/builds/crafting_table.png"), "log_wall": preload("res://art/builds/log_wall.png"),
	"chest": preload("res://art/builds/chest.png"),
	# item recipes: the blueprint ghost is the item itself
	"fibre": preload("res://art/materials/fibre.png"), "rope": preload("res://art/materials/rope.png"),
	"plank": preload("res://art/materials/plank.png"), "stone_axe": preload("res://art/items/stone_axe.png"),
	"flint_axe": preload("res://art/items/flint_axe.png"), "fishing_rod": preload("res://art/items/fishing_rod.png"),
	"torch": preload("res://art/items/torch.png"),
	"plank_tile": preload("res://art/builds/plank_floor.png"), "bridge_support": preload("res://art/builds/bridge_support.png"),
	"shell_alarm": preload("res://art/builds/shell_alarm.png"), "can_alarm": preload("res://art/builds/can_alarm.png"),
}
# An unfinished build: a faint outline, plus one picture per material that has been put in. [material, which one],
# listed back to front. Files: art/builds/<kind>_part_<material>_<n>.png and <kind>_outline.png.
const BUILD_PARTS := {
	"campfire": [["stone", 1], ["stone", 2], ["branch", 1], ["branch", 2], ["dry_grass", 1]],
	"leaf_stash": [["palm_leaf", 1], ["palm_leaf", 2]],
	"leaf_wall": [["palm_leaf", 1], ["branch", 1], ["branch", 2], ["vine", 1], ["moss", 1]],
	"crafting_table": [["log", 1], ["log", 2], ["fibre", 1]],
	"log_wall": [["log", 1], ["log", 2], ["log", 3], ["rope", 1]],
	"chest": [["plank", 1], ["plank", 2], ["plank", 3], ["plank", 4], ["rope", 1], ["resin", 1]],
	"fibre": [["vine", 1], ["palm_leaf", 1]],
	"rope": [["fibre", 1], ["fibre", 2], ["fibre", 3]],
	"plank": [["log", 1]],
	"stone_axe": [["branch", 1], ["stone", 1], ["fibre", 1]],
	"flint_axe": [["branch", 1], ["flint", 1], ["fibre", 1]],
	"fishing_rod": [["branch", 1], ["fibre", 1]],
	"torch": [["branch", 1], ["resin", 1], ["dry_grass", 1], ["fibre", 1]],
	"plank_tile": [["plank", 1], ["plank", 2], ["rope", 1]],
	"bridge_support": [["stone", 1], ["stone", 2], ["stone", 3], ["stone", 4], ["log", 1], ["log", 2], ["log", 3], ["log", 4], ["rope", 1], ["rope", 2]],
	"shell_alarm": [["rope", 1], ["shell", 1], ["shell", 2]],
	"can_alarm": [["rope", 1], ["empty_can", 1], ["empty_can", 2]],
}
# how far below its spot the image ends
const BUILD_FOOT := {"campfire": 10.0, "campfire_out": 10.0, "leaf_stash": 6.0, "leaf_wall": 17.0,
	"crafting_table": 10.0, "log_wall": 17.0, "chest": 8.0,
	"fibre": 16.0, "rope": 16.0, "plank": 16.0, "stone_axe": 16.0, "flint_axe": 16.0, "fishing_rod": 16.0, "torch": 16.0,
	"plank_tile": 16.0, "bridge_support": 16.0, "shell_alarm": 8.0, "can_alarm": 8.0}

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
	var w := 1200.0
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


static func spring(ci: CanvasItem, p: Vector2, charges: int, full: int, t: float) -> void:
	ellipse(ci, p, 50, 30, Color8(78, 84, 70))
	ellipse(ci, p, 46, 27, Color8(46, 80, 88))
	var fill := clampf(charges / float(maxi(1, full)), 0.0, 1.0)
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


## The fishing jetty: weathered planks from the beach out over the water, with
## rings on the water where the fish are.
static func jetty(ci: CanvasItem, spot: Vector2, water: Vector2, t: float) -> void:
	var d := (water - spot).normalized()
	var n := Vector2(-d.y, d.x)
	var a := spot - d * 22.0
	var b := spot + d * 64.0
	var hw := 14.0
	# posts under the far end
	for k in [0.55, 1.0]:
		var c := a.lerp(b, k)
		for side in [-1.0, 1.0]:
			ellipse(ci, c + n * hw * side + Vector2(0, 5), 4, 2, Color(0, 0, 0, 0.25))
			ci.draw_rect(Rect2(c + n * hw * side + Vector2(-2.5, -2), Vector2(5, 9)), Color8(58, 46, 36))
	ci.draw_colored_polygon(PackedVector2Array([a + n * hw + Vector2(0, 4), b + n * hw + Vector2(0, 4), b - n * hw + Vector2(0, 4), a - n * hw + Vector2(0, 4)]), Color(0, 0, 0, 0.22))
	ci.draw_colored_polygon(PackedVector2Array([a + n * hw, b + n * hw, b - n * hw, a - n * hw]), Color8(112, 92, 68))
	var planks := 11
	for i in planks + 1:
		var c := a.lerp(b, float(i) / planks)
		ci.draw_line(c + n * hw, c - n * hw, Color8(80, 64, 48), 1.5)
	ci.draw_line(a + n * hw, b + n * hw, Color8(140, 118, 88), 1.0)
	# rings where the fish are
	for i in 3:
		var k := fmod(t * 0.4 + i / 3.0, 1.0)
		var r := 6.0 + k * 26.0
		ci.draw_arc(water + Vector2(10, 6), r, 0, TAU, 28, Color(0.8, 0.86, 0.8, 0.28 * (1.0 - k)), 1.0)
	text(ci, b + Vector2(0, 26), "Fishing spot", 9, Color("e9eadf"))


## A rod and line from a fishing survivor to the float. `k` is how far the cast is (0..1):
## near the end the float bobs under as something bites (or doesn't).
static func fishing_line(ci: CanvasItem, p: Vector2, water: Vector2, k: float, t: float) -> void:
	var d := (water - p).normalized()
	var hand := p + Vector2(d.x * 7.0, -18)
	var tip := hand + d * 26.0 + Vector2(0, -16)
	ci.draw_line(hand, tip, Color8(92, 70, 46), 2.0)
	var bob := sin(t * 3.0) * 1.2
	if k > 0.85:
		bob = 3.0 + sin(t * 18.0) * 2.0
	var float_at := water + Vector2(0, bob)
	var mid := (tip + float_at) / 2.0 + Vector2(0, 10)
	ci.draw_polyline(PackedVector2Array([tip, tip.lerp(mid, 0.5) + Vector2(0, 3), mid, mid.lerp(float_at, 0.5) + Vector2(0, 2), float_at]), Color(0.9, 0.9, 0.85, 0.7), 1.0)
	ci.draw_circle(float_at, 2.5, Color8(196, 86, 64))
	ci.draw_circle(float_at + Vector2(0, -1), 1.2, Color8(230, 226, 210))
	ci.draw_arc(float_at + Vector2(0, 2), 5 + sin(t * 2.0), 0, TAU, 16, Color(0.8, 0.86, 0.8, 0.35), 1.0)


## A build standing on `p`. `tint` fades an outline that is still being filled.
static func build(ci: CanvasItem, p: Vector2, art: String, tint := Color.WHITE) -> void:
	ci.draw_texture_rect(BUILD_ART[art], build_rect(p, art), false, tint)


## The space that picture takes up.
static func build_rect(p: Vector2, art: String) -> Rect2:
	var size: Vector2 = BUILD_ART[art].get_size() * 2.0
	return Rect2((p + Vector2(-size.x / 2.0, BUILD_FOOT[art] - size.y)).round(), size)


## A food or water place, centred on its spot.
static func place(ci: CanvasItem, p: Vector2, art: String) -> void:
	var tex: Texture2D = PLACE_ART[art]
	var size := tex.get_size() * 2.0
	ci.draw_texture_rect(tex, Rect2((p - size / 2.0).round(), size), false)


## A material lying (or growing) at its spot.
static func spot(ci: CanvasItem, p: Vector2, kind: String) -> void:
	var tex: Texture2D = ITEM_ART[kind]
	var size := tex.get_size() * 2.0
	if kind == "branch":
		size = Vector2.ONE * T.BRANCH_GROUND_SIZE
	ci.draw_texture_rect(tex, Rect2((p - size / 2.0).round(), size), false)


static func stash(ci: CanvasItem, p: Vector2, kind := "leaf_stash") -> void:
	ellipse(ci, p + Vector2(0, 4), 22, 7, SHADOW)
	build(ci, p, kind)


## One piece of a rattle alarm, centred on `p` with its foot a little below.
static func alarm_part(ci: CanvasItem, p: Vector2, art: String) -> void:
	var tex: Texture2D = ALARM_ART[art]
	var size := tex.get_size() * 2.0
	ci.draw_texture_rect(tex, Rect2((p + Vector2(-size.x / 2.0, 4.0 - size.y)).round(), size), false)


## The ropes round a tied-up survivor lying at `p`.
static func tied_rope(ci: CanvasItem, p: Vector2) -> void:
	var size := TIED_ART.get_size() * 2.0
	ci.draw_texture_rect(TIED_ART, Rect2((p + Vector2(0, -6) - size / 2.0).round(), size), false)


## Clay or resin smeared on the wall standing on the origin.
static func coating(ci: CanvasItem, kind: String, what: String) -> void:
	var r := build_rect(Vector2.ZERO, kind)
	var tex: Texture2D = COATING[what]
	var size := tex.get_size() * 2.0
	ci.draw_texture_rect(tex, Rect2((r.get_center() - size / 2.0).round(), size), false)


static func flames(ci: CanvasItem, t: float) -> void:
	for i in 3:
		var size := FLAME.get_size() * (1.7 + 0.35 * sin(t * 11.0 + i * 2.1))
		ci.draw_texture_rect(FLAME, Rect2(Vector2(-18.0 + i * 16.0, -6.0 - (i % 2) * 8.0) - Vector2(size.x / 2.0, size.y), size), false)


## A column of smoke rising from `p`.
static func smoke(ci: CanvasItem, p: Vector2, t: float) -> void:
	for i in 4:
		var k := fmod(t * 0.3 + i / 4.0, 1.0)
		var size := SMOKE.get_size() * (1.6 + 2.2 * k)
		ci.draw_texture_rect(SMOKE, Rect2(p + Vector2(sin(k * 6.0 + i) * 9.0, -k * 110.0) - size / 2.0, size), false, Color(1, 1, 1, 0.75 * (1.0 - k)))


static var _layers := {}   # file -> texture, for unfinished builds


## A part or the outline of an unfinished build, placed exactly like the finished picture of that kind.
static func build_layer(ci: CanvasItem, p: Vector2, kind: String, file: String, tint := Color.WHITE) -> void:
	if not _layers.has(file):   # kept here: a texture nothing holds is freed before it is drawn (white square)
		_layers[file] = load("res://art/builds/%s.png" % file)
	var tex: Texture2D = _layers[file]
	var size := tex.get_size() * 2.0
	ci.draw_texture_rect(tex, Rect2((p + Vector2(-size.x / 2.0, BUILD_FOOT[kind] - size.y)).round(), size), false, tint)


static func item(ci: CanvasItem, p: Vector2, kind: String, s := 1.0) -> void:
	if ITEM_ART.has(kind):
		var tex: Texture2D = ITEM_ART[kind]
		var size := tex.get_size() * 1.15 * s
		ci.draw_texture_rect(tex, Rect2(p - size / 2.0, size), false)
		return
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
		"fish", "big_fish":
			var z := s * (1.45 if kind == "big_fish" else 1.0)
			var body := Color8(122, 140, 142) if kind == "fish" else Color8(108, 122, 104)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(5, 0) * z, p + Vector2(9, -4) * z, p + Vector2(9, 4) * z]), body.darkened(0.25))
			ellipse(ci, p + Vector2(-1, 0) * z, 7 * z, 3.6 * z, body)
			ellipse(ci, p + Vector2(-1, 1.2) * z, 6 * z, 1.6 * z, body.lightened(0.3))
			ci.draw_circle(p + Vector2(-5, -0.8) * z, 0.9 * z, Color8(30, 30, 30))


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


static func survivor(ci: CanvasItem, p: Vector2, col: Color, face: float, asleep: bool, hurt: float, phase: float, moving: bool, swing: float, t: float, dead := false, downed := false) -> void:
	var shirt := Color.from_hsv(col.h, col.s * 0.45, col.v * 0.62)
	var pal := SKIN.duplicate()
	pal["T"] = shirt
	pal["t"] = shirt.darkened(0.22)
	var tint := Color(0.8, 0.15, 0.1, clampf(hurt * 2.4, 0.0, 0.8))
	if dead:
		tint = Color(0.35, 0.37, 0.42, 0.6)
	p = p.snapped(Vector2(2, 2))
	ellipse(ci, p + Vector2(0, 1), 12, 4, Color(0, 0, 0, 0.22))
	if asleep:
		# lying on the ground, rotated onto its side
		var c := p + Vector2(0, -6)
		ci.draw_set_transform(c, -PI / 2.0)
		_sprite_rows(BODY + LEGS[0], ci, Vector2(-12, -17 * 2 + 12), pal, false, tint)
		ci.draw_set_transform(Vector2.ZERO)
		if dead:
			var g := p + Vector2(22, -4)
			ci.draw_line(g, g + Vector2(0, -16), Color("6b5a43"), 3.0)
			ci.draw_line(g + Vector2(-5, -11), g + Vector2(5, -11), Color("6b5a43"), 3.0)
			return
		if downed:   # knocked out in a fight: a red cross, not a sleeping "z"
			var g := p + Vector2(0, -26)
			ci.draw_line(g + Vector2(-6, 0), g + Vector2(6, 0), Color("ff3b30"), 3.0)
			ci.draw_line(g + Vector2(0, -6), g + Vector2(0, 6), Color("ff3b30"), 3.0)
			return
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
