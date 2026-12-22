extends Node2D
## Art kit showcase: a small island built only from the kit pieces (art/kit/, scripts/kit_data.gd).
## Reached from the main menu ("View art kit"). Walk with WASD, wheel zooms, R toggles rain, L labels, Esc goes back.
## Everything is drawn in art pixels (one art pixel = 2 world units), so the root is scaled 2x.
##
## Ground and water come from one TileMapLayer: each cell's tile is picked from its four corner terrains, and water
## tiles are animated tiles (8 slow frames, no shader, no per-frame script).
## Rivers, lakes, forests and the mountain are terrain too. Props are plain Sprite2Ds cut from one sheet;
## the few animated ones share one clock below. The server never loads any of this.

signal leave(reason: String)

const Kit := preload("res://scripts/kit_data.gd")

const W := 96
const H := 72
const TS := 16.0                     # art pixels per tile
# terrain ids: the same order as the TileSet (Kit.TERRAIN_NAMES)
const DEEP := 0
const SHALLOWS := 1
const WETSAND := 2
const SAND := 3
const WIDEBEACH := 4
const GRASS := 5
const GRASSD := 6
const FOREST := 7
const ROCK := 8
const ROCKHIGH := 9
const LAKE := 10
const SWAMP := 11
const RIVER := 12

var cn := PackedInt32Array()          # terrain id per grid corner, (W+1) x (H+1): the map is made here
var tm := PackedInt32Array()          # terrain id per cell (derived from its corners)
var world: Node2D                     # everything drawn in art pixels, scaled 2x (the camera stays outside it)
var ground: TileMapLayer
var flat: Node2D                      # decals under everything (pools, bridge, ford, puffs)
var things: Node2D                    # y-sorted props and the player
var cam: Camera2D
var player: Node2D
var rain_layer: CanvasLayer
var rain_rect: TextureRect
var rain_tex: Array[AtlasTexture] = []
var hud: Label
var tex: Texture2D
var anims: Array = []                 # [sprite, first frame rect, frame count, fps]
var swayers: Array = []               # palms: [sprite, first frame rect, phase, current frame]
var puffs: Array = []                 # live one-shot puffs [sprite, start time]
var labels: Array[Label] = []
var occupied: Array = []              # [Vector2 centre, radius] to keep scattered props apart
var walk_ok := {}                     # cells that can be crossed even though water is there (ford, bridge)
var allowed := {}                     # pairs of terrains that have a blend tile: key = lower * 16 + higher
var rng := RandomNumberGenerator.new()
var t := 0.0
var step_t := 0.0
var rain_on := false
var spawn := Vector2.ZERO
var start_cell := Vector2.ZERO       # set before add_child: where to start (cell), zero = at the wreck
var start_zoom := 1.0
var start_labels := false


func _ready() -> void:
	rng.seed = 11
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world = Node2D.new()
	world.scale = Vector2(2, 2)
	add_child(world)
	tex = load("res://art/kit/props.png")
	_build_map()
	_build_layers()
	_place_all()
	_build_player()
	_build_hud()
	cam = Camera2D.new()
	cam.zoom = Vector2(start_zoom, start_zoom)
	if start_cell != Vector2.ZERO:
		spawn = _cell_pos(start_cell)
		player.position = spawn
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 8.0
	cam.position = spawn * 2.0
	add_child(cam)
	cam.make_current()
	if start_labels:
		for l in labels:
			l.visible = true


# ---------------------------------------------------------------------
#  Map
# ---------------------------------------------------------------------

## Terrain of a cell: the highest-priority terrain among its four corners (used for walking and for placing props).
const PRIORITY := [ROCKHIGH, ROCK, RIVER, LAKE, SWAMP, FOREST, GRASSD, GRASS, WIDEBEACH, SAND, WETSAND, SHALLOWS, DEEP]
## When a block of corners has no blend tile, the "fancier" terrain steps down: forest to dark grass to grass, and so on.
const DEMOTE := {ROCKHIGH: ROCK, FOREST: GRASSD, SWAMP: GRASSD, ROCK: GRASS, LAKE: SAND, GRASSD: GRASS, WIDEBEACH: SAND, RIVER: GRASS}
const DEMOTE_ORDER := [ROCKHIGH, FOREST, SWAMP, ROCK, LAKE, GRASSD, WIDEBEACH, RIVER]


func _at(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= W or y >= H:
		return DEEP
	return tm[y * W + x]


func _pt(x: int, y: int) -> int:
	if x < 0 or y < 0 or x > W or y > H:
		return DEEP
	return cn[y * (W + 1) + x]


func _setc(x: int, y: int, v: int) -> void:
	if x >= 0 and y >= 0 and x <= W and y <= H:
		cn[y * (W + 1) + x] = v


## True if the point and all 8 points around it are one of `allowed_t`.
func _all_nb(src: PackedInt32Array, x: int, y: int, allowed_t: Array) -> bool:
	for oy in range(-1, 2):
		for ox in range(-1, 2):
			var px := x + ox
			var py := y + oy
			var v := DEEP if (px < 0 or py < 0 or px > W or py > H) else src[py * (W + 1) + px]
			if not v in allowed_t:
				return false
	return true


## Like _all_nb, but looks `r` points out: used so big features keep a buffer of plain land around them.
func _all_r(src: PackedInt32Array, x: int, y: int, allowed_t: Array, r: int) -> bool:
	for oy in range(-r, r + 1):
		for ox in range(-r, r + 1):
			var px := x + ox
			var py := y + oy
			var v := DEEP if (px < 0 or py < 0 or px > W or py > H) else src[py * (W + 1) + px]
			if not v in allowed_t:
				return false
	return true


func _any_nb(x: int, y: int, terr: int) -> bool:
	for oy in range(-1, 2):
		for ox in range(-1, 2):
			if _pt(x + ox, y + oy) == terr:
				return true
	return false


func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var tt := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
	return p.distance_to(a + ab * tt)


func _poly_dist(p: Vector2, pts: Array) -> float:
	var best := 1e9
	for i in pts.size() - 1:
		best = minf(best, _seg_dist(p, pts[i], pts[i + 1]))
	return best


## Rivers, lakes, the mountain with its pass and the forests are all just zones of corner terrain. A generic repair
## step (below) then makes every 2x2 block of corners one the TileSet has a tile for, so the zones can be drawn freely.
func _build_map() -> void:
	var cw := W + 1
	var ch := H + 1
	for tile in Kit.TERRAIN_TILES:                       # which terrain pairs can touch: read from the tiles themselves
		var kinds := {}
		for k in range(3, 7):
			kinds[tile[k]] = true
		if kinds.size() == 2:
			var ks: Array = kinds.keys()
			allowed[mini(ks[0], ks[1]) * 16 + maxi(ks[0], ks[1])] = true
	var noise := FastNoiseLite.new()
	noise.seed = 7
	noise.frequency = 0.09
	var rank := PackedInt32Array()
	rank.resize(cw * ch)
	for y in ch:
		for x in cw:
			var dx := (x - 48.0) / 45.0
			var dy := (y - 38.0) / 31.0
			var r := sqrt(dx * dx + dy * dy) + noise.get_noise_2d(x, y) * 0.07
			var rk := 4
			if r > 0.97:
				rk = 0
			elif r > 0.9:
				rk = 1
			elif r > 0.86:
				rk = 2
			elif r > (0.58 if (x < 40 and y > 44) else 0.8):      # the south-west beach is much wider
				rk = 3
			rank[y * cw + x] = rk
	for pass_i in 30:                                         # no jumps of more than one step
		var changed := false
		for y in ch:
			for x in cw:
				for oy in range(-1, 2):
					for ox in range(-1, 2):
						var nx := x + ox
						var ny := y + oy
						if nx >= 0 and ny >= 0 and nx < cw and ny < ch and rank[y * cw + x] > rank[ny * cw + nx] + 1:
							rank[y * cw + x] -= 1
							changed = true
		if not changed:
			break
	cn.resize(cw * ch)
	var base := PackedInt32Array()
	base.resize(cw * ch)
	for i in base.size():
		base[i] = [DEEP, SHALLOWS, WETSAND, SAND, GRASS][rank[i]]
	for y in ch:
		for x in cw:
			var i := y * cw + x
			cn[i] = base[i]
			if base[i] == SAND and x < 40 and y > 44 and _all_nb(base, x, y, [SAND]):
				cn[i] = WIDEBEACH
	# --- mountain band across the north, with a rock peninsula for the waterfall
	var snap := cn.duplicate()
	for y in ch:
		for x in cw:
			var mv := 1.0 - pow((x - 47.0) / 37.0, 2.0) - pow((y - 18.0) / 9.0, 2.0) + noise.get_noise_2d(x * 1.7, y * 1.7) * 0.22
			var mv2 := 1.0 - pow((x - 34.0) / 9.0, 2.0) - pow((y - 20.0) / 9.0, 2.0) + noise.get_noise_2d(x * 1.7, y * 1.7) * 0.15
			var mv3 := 1.0 - pow((x - 18.0) / 6.5, 2.0) - pow((y - 21.0) / 6.0, 2.0)
			var m := maxf(mv, maxf(mv2, mv3))
			if m > 0.0 and _all_r(snap, x, y, [GRASS, SAND], 2):
				cn[y * cw + x] = ROCKHIGH if m > 0.3 else ROCK
	# --- the mountain pass: a funnel of sand through the ridge, narrow in the middle (diagonal walls)
	for y in range(8, 30):
		var hw := 1.8 + absf(float(y) - 18.0) * 0.62
		var cx := 62.0 + sin(float(y) * 0.5) * 1.4
		for x in range(int(cx - hw - 1), int(cx + hw + 2)):
			if absf(x - cx) < hw and (_pt(x, y) == ROCK or _pt(x, y) == ROCKHIGH):
				_setc(x, y, SAND)
	# --- rivers: wide bands that follow a path, one from the waterfall to the big lake, one out to the sea
	var river_a := [Vector2(34, 27), Vector2(34, 34), Vector2(42, 38), Vector2(56, 40)]
	var river_b := [Vector2(66, 43), Vector2(67, 52), Vector2(66, 60), Vector2(68, 66), Vector2(70, 72)]
	for y in ch:
		for x in cw:
			var p := Vector2(x, y)
			var wob := noise.get_noise_2d(x * 1.5 + 40, y * 1.5) * 0.7
			var da := _poly_dist(p, river_a)
			var db := _poly_dist(p, river_b)
			var cur := cn[y * cw + x]
			if cur == DEEP or cur == ROCK or cur == ROCKHIGH:
				continue
			if da < 3.2 + wob or db < 3.4 + wob:
				cn[y * cw + x] = RIVER
	# --- lakes and ponds: a big lake the rivers run through, a pond with an islet, a swamp, a small round pond
	var waters := [[66.0, 38.0, 12.0, 6.8, LAKE], [44.0, 50.0, 7.5, 4.8, LAKE], [17.0, 33.0, 8.0, 4.6, SWAMP], [30.0, 41.0, 3.8, 3.2, LAKE]]
	var snap2 := cn.duplicate()
	for wdef in waters:
		for y in ch:
			for x in cw:
				var lx: float = (x - float(wdef[0])) / float(wdef[2])
				var ly: float = (y - float(wdef[1])) / float(wdef[3])
				if lx * lx + ly * ly + noise.get_noise_2d(x * 2.1 + 90, y * 2.1) * 0.45 < 1.0:
					var cur2 := snap2[y * cw + x]
					if (cur2 == GRASS or cur2 == SAND or cur2 == RIVER) and _all_r(snap2, x, y, [GRASS, SAND, RIVER], 2):
						cn[y * cw + x] = int(wdef[4])
	for y in ch:
		for x in cw:
			if cn[y * cw + x] == GRASS and (_any_nb(x, y, LAKE)):
				cn[y * cw + x] = SAND                        # a sandy rim round every lake
			elif cn[y * cw + x] == DEEP and _any_nb(x, y, RIVER):
				cn[y * cw + x] = SHALLOWS                    # rivers reach the sea through shallows
			elif cn[y * cw + x] == WIDEBEACH and _any_nb(x, y, RIVER):
				cn[y * cw + x] = SAND
	# --- inland zones: dense forests, with dark grass patches growing out of them and across the meadows
	var snap3 := cn.duplicate()
	var forests := [[20.0, 40.0, 13.0, 8.5], [78.0, 26.0, 9.0, 7.0], [58.0, 50.0, 9.0, 6.0], [10.0, 26.0, 6.0, 6.0], [34.0, 52.0, 8.0, 5.0]]
	for y in ch:
		for x in cw:
			if snap3[y * cw + x] != GRASS or not _all_nb(snap3, x, y, [GRASS]):
				continue
			var best := 9.0
			for fz in forests:
				var fx: float = (x - float(fz[0])) / float(fz[2])
				var fy: float = (y - float(fz[1])) / float(fz[3])
				best = minf(best, sqrt(fx * fx + fy * fy) + noise.get_noise_2d(x * 1.6 + 5, y * 1.6) * 0.18)
			if best < 0.62:
				cn[y * cw + x] = FOREST
			elif best < 1.0:
				cn[y * cw + x] = GRASSD
			elif noise.get_noise_2d(x * 3.4 + 200, y * 3.4) > 0.22:
				cn[y * cw + x] = GRASSD                      # dark patches in the open grass, so the two meet softly
	# --- swamp pond and its banks need dark grass around them
	for y in ch:
		for x in cw:
			if cn[y * cw + x] == GRASS and _any_nb(x, y, SWAMP):
				cn[y * cw + x] = GRASSD
	_repair()
	tm.resize(W * H)
	for y in H:
		for x in W:
			var best_i := 99
			for c in [_pt(x, y), _pt(x + 1, y), _pt(x, y + 1), _pt(x + 1, y + 1)]:
				best_i = mini(best_i, PRIORITY.find(c))
			tm[y * W + x] = PRIORITY[best_i]


func _block_ok(x: int, y: int) -> bool:
	var a := _pt(x, y)
	var b := _pt(x + 1, y)
	var c := _pt(x + 1, y + 1)
	var d := _pt(x, y + 1)
	var kinds := {a: true, b: true, c: true, d: true}
	if kinds.size() == 1:
		return true
	if kinds.size() > 2:
		return false
	var ks: Array = kinds.keys()
	return allowed.has(mini(ks[0], ks[1]) * 16 + maxi(ks[0], ks[1]))


## Make every 2x2 block of corners one that has a tile: step the fanciest terrain in a bad block down a level
## (forest to dark grass to grass...), or, failing that, copy the most common terrain over the odd one out.
func _repair() -> void:
	var fixes := 0
	for pass_i in 80:
		var changed := false
		for y in H:
			for x in W:
				if _block_ok(x, y):
					continue
				var pts := [Vector2i(x, y), Vector2i(x + 1, y), Vector2i(x + 1, y + 1), Vector2i(x, y + 1)]
				var done := false
				for dt in DEMOTE_ORDER:
					var hit := false
					for p in pts:
						if _pt(p.x, p.y) == dt:
							_setc(p.x, p.y, DEMOTE[dt])
							hit = true
					if hit:
						done = true
						break
				if not done:
					var counts := {}
					for p in pts:
						counts[_pt(p.x, p.y)] = int(counts.get(_pt(p.x, p.y), 0)) + 1
					var top := -1
					var topn := 0
					for k in counts:
						if counts[k] > topn:
							topn = counts[k]
							top = k
					for p in pts:
						_setc(p.x, p.y, top)
				changed = true
				fixes += 1
		if not changed:
			break
	print("[kit] corner repair: %d block fixes" % fixes)


func _build_layers() -> void:
	var ts: TileSet = load("res://art/kit/kit_tileset.tres")
	ground = TileMapLayer.new()
	ground.tile_set = ts
	ground.rendering_quadrant_size = 16
	world.add_child(ground)
	_paint_ground()


## Ground painting: for each cell, the tile is looked up by its four corner terrains in the TileSet's own terrain
## data (peering bits), picking among same-corner variants by their probability. This is the same match-corners rule
## the editor's terrain brush follows; deciding the corners first (see _build_map) avoids the conflicts Godot's
## per-cell set_cells_terrain_connect had where two painted cells claim one corner.
func _corner_key(tl: int, tr: int, br: int, bl: int) -> int:
	return tl | (tr << 4) | (br << 8) | (bl << 12)


func _paint_ground() -> void:
	var src := ground.tile_set.get_source(0) as TileSetAtlasSource
	var by_key := {}                    # corner key -> [[atlas coords, probability], ...]
	for i in src.get_tiles_count():
		var c := src.get_tile_id(i)
		var td := src.get_tile_data(c, 0)
		var key := _corner_key(td.get_terrain_peering_bit(TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER),
				td.get_terrain_peering_bit(TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER),
				td.get_terrain_peering_bit(TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER),
				td.get_terrain_peering_bit(TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER))
		if not by_key.has(key):
			by_key[key] = []
		by_key[key].append([c, td.probability])
	var cr := RandomNumberGenerator.new()
	cr.seed = 5
	var missing := 0
	for y in H:
		for x in W:
			var key := _corner_key(_pt(x, y), _pt(x + 1, y), _pt(x + 1, y + 1), _pt(x, y + 1))
			if not by_key.has(key):
				missing += 1
				print("[kit] no blend tile at ", x, ",", y, " corners ", [_pt(x, y), _pt(x + 1, y), _pt(x + 1, y + 1), _pt(x, y + 1)])
				continue
			var opts: Array = by_key[key]
			var pick: Array = opts[0]
			if opts.size() > 1:              # same-corner variants: random by probability, so water never visibly repeats
				var tot := 0.0
				for o in opts:
					tot += o[1]
				var roll := cr.randf() * tot
				for o in opts:
					roll -= o[1]
					pick = o
					if roll <= 0.0:
						break
			ground.set_cell(Vector2i(x, y), 0, pick[0])
	print("[kit] painted %d cells from the TileSet's corner terrains: %d left empty" % [W * H, missing])


func _cell_pos(c: Vector2) -> Vector2:
	return Vector2(c.x * TS + TS / 2, c.y * TS + TS / 2)


func _find(terr: int, target: Vector2) -> Vector2:
	var best := Vector2.ZERO
	var bd := 1e9
	for y in H:
		for x in W:
			if _at(x, y) == terr:
				var d := Vector2(x, y).distance_to(target)
				if d < bd:
					bd = d
					best = Vector2(x, y)
	return _cell_pos(best)


# ---------------------------------------------------------------------
#  Props
# ---------------------------------------------------------------------

func _prop(pname: String, base: Vector2, parent: Node2D = null, z := 0, claim := 0.0, register := true) -> Sprite2D:
	var d: Dictionary = Kit.PROPS[pname]
	var r: Rect2i = d["rect"]
	var s := Sprite2D.new()
	s.texture = tex
	s.region_enabled = true
	s.region_rect = Rect2(r.position, r.size)
	s.centered = false
	s.offset = -Vector2(d["anchor"])
	s.position = base.round()
	s.z_index = z
	s.name = pname
	s.set_meta("kit", pname)       # the node name gets renamed when many share it
	(parent if parent else things).add_child(s)
	if not register:
		return s
	if d["sway"]:
		swayers.append([s, Rect2(r.position, r.size), rng.randf() * TAU, 2])
		s.region_rect = Rect2(r.position.x + 2 * r.size.x, r.position.y, r.size.x, r.size.y)
	elif d["frames"] > 1 and d["fps"] > 0.0:
		anims.append([s, Rect2(r.position, r.size), d["frames"], d["fps"]])
		s.set_meta("phase", rng.randf())
	var lb := Label.new()
	lb.text = pname
	lb.scale = Vector2(0.3, 0.3)
	lb.position = Vector2(-14, 2)
	lb.add_theme_font_size_override("font_size", 16)
	lb.add_theme_color_override("font_color", Color("fff6d0"))
	lb.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	lb.add_theme_constant_override("outline_size", 6)
	lb.visible = false
	s.add_child(lb)
	labels.append(lb)
	if claim > 0.0:
		occupied.append([base, claim])
	return s


func _free_spot(p: Vector2, rad: float) -> bool:
	for o in occupied:
		if p.distance_to(o[0]) < rad + o[1]:
			return false
	return true


## Drop `count` copies of the given props on random cells of the given terrains, never on top of each other.
func _scatter(names: Array, terrs: Array, count: int, area: Rect2, rad: float, flat_layer := false) -> int:
	var tries := 0
	var placed := 0
	while placed < count and tries < 6000:
		tries += 1
		var c := Vector2(rng.randi_range(int(area.position.x), int(area.end.x) - 1), rng.randi_range(int(area.position.y), int(area.end.y) - 1))
		if not _at(int(c.x), int(c.y)) in terrs:
			continue
		var p := _cell_pos(c) + Vector2(rng.randf_range(-7, 7), rng.randf_range(-6, 7))
		if not _free_spot(p, rad):
			continue
		_prop(names[rng.randi() % names.size()], p, flat if flat_layer else null, 0, rad)
		placed += 1
	return placed


## Average x of the river cells in one row: where a bridge or a ford has to go.
func _river_mid(y: int) -> Vector2:
	var sx := 0.0
	var n := 0
	var minx := 999
	var maxx := -1
	for x in W:
		if _at(x, y) == RIVER:
			sx += x
			n += 1
			minx = mini(minx, x)
			maxx = maxi(maxx, x)
	return Vector2(sx / maxf(n, 1), maxx - minx + 1)


func _allow_row(y0: int, y1: int, mid: float, span: float) -> void:
	for y in range(y0, y1 + 1):
		for x in range(int(mid - span / 2.0) - 1, int(mid + span / 2.0) + 2):
			walk_ok[Vector2i(x, y)] = true


func _place_all() -> void:
	flat = Node2D.new()
	flat.name = "Flat"
	world.add_child(flat)
	things = Node2D.new()
	things.name = "Things"
	things.y_sort_enabled = true
	world.add_child(things)

	# the big waterfall pours into the head of the river; a smaller one feeds the swamp pond
	_prop("waterfall_8", Vector2(34 * TS, 27 * TS), null, 0, 70.0)
	_prop("waterfall_5", Vector2(17 * TS, 28 * TS), null, 0, 60.0)
	# wide ford across the first river, a log bridge across the second
	var fm := _river_mid(31)
	_prop("ford_wide", Vector2(fm.x * TS + 8, 31 * TS + 8), flat, 0, 0.0)
	_allow_row(30, 32, fm.x, fm.y)
	var bm := _river_mid(54)
	_prop("bridge_log_wide", Vector2(bm.x * TS + 8, 54 * TS + 10), null, 0, 0.0)
	_allow_row(53, 54, bm.x, bm.y)
	occupied.append([Vector2(fm.x * TS, 31 * TS), 56.0])
	occupied.append([Vector2(bm.x * TS, 54 * TS), 56.0])
	# the lone tree in the middle of a pond
	_prop("islet_tree", Vector2(44 * TS, 51 * TS), null, 0, 70.0)

	# the mountain pass: spires and a cairn along the path, rocky clusters on the ridge
	for y in [12, 15, 18, 21, 24]:
		var cxp := 62.0 + sin(float(y) * 0.5) * 1.4
		var hw := 1.8 + absf(float(y) - 18.0) * 0.62
		_prop("rock_spire_" + "abc"[(y / 3) % 3], Vector2((cxp - hw - 0.4) * TS, y * TS), null, 0, 22.0)
		_prop("rock_spire_" + "abc"[(y / 2 + 1) % 3], Vector2((cxp + hw + 0.4) * TS, y * TS + 6), null, 0, 22.0)
	_prop("cairn", Vector2(62 * TS + 6, 18 * TS), null, 0, 12.0)
	_scatter(["rock_cluster_l_a", "rock_cluster_l_b", "rock_cluster_m_a", "rock_cluster_m_b", "rock_spire_a", "rock_spire_b", "rock_spire_c"], [ROCKHIGH, ROCK], 40, Rect2(10, 9, 74, 22), 44.0)

	# the wreck on the wide beach, with a camp
	var wb := _find(WIDEBEACH, Vector2(16, 55))
	spawn = wb + Vector2(18, 26)
	_prop("plane_fuselage", wb + Vector2(18, 0), null, 0, 36.0)
	_prop("plane_cockpit", wb + Vector2(-44, 8), null, 0, 22.0)
	_prop("plane_tail", wb + Vector2(86, 12), null, 0, 22.0)
	_prop("plane_engine", wb + Vector2(52, 34), null, 0, 18.0)
	_prop("plane_wing", wb + Vector2(-78, 48), null, 0, 30.0)
	_prop("plane_wing_r", wb + Vector2(70, -30), null, 0, 30.0)
	for off in [Vector2(2, 20), Vector2(20, 26), Vector2(-14, 24), Vector2(34, 18)]:
		_prop("luggage_bag", wb + off, null, 0, 8.0)
	var fire := wb + Vector2(-8, 64)
	_prop("campfire", fire, null, 0, 16.0)
	var smoke := _prop("smoke", fire + Vector2(0, -4), null, 3, 0.0)
	smoke.modulate = Color(1, 1, 1, 0.9)
	_prop("depleted_patch", wb + Vector2(100, 40), flat, 0, 12.0)
	_prop("depleted_rubble", wb + Vector2(-70, 60), null, 0, 12.0)

	# the sea edge: fishing spots, splashes, footsteps, crab rocks
	for tgt in [Vector2(10, 52), Vector2(24, 60), Vector2(80, 54), Vector2(86, 40)]:
		_prop("fishing_spot", _find(SHALLOWS, tgt), flat, 0, 16.0)
	var wet := _find(WETSAND, Vector2(12, 46))
	_prop("puff_splash", wet + Vector2(-4, 4), flat, 0, 10.0)
	_prop("puff_splash", wet + Vector2(10, 14), flat, 0, 10.0)
	for i in 5:
		_prop("puff_footstep", wet + Vector2(24 + i * 10, -10 + i * 6), flat, 0, 6.0)
	for tgt in [Vector2(8, 40), Vector2(86, 22), Vector2(34, 58)]:
		_prop("crab_rock", _find(SAND, tgt) + Vector2(0, 6), null, 0, 16.0)

	# springs and pools; reeds round the ponds
	var sf := _find(FOREST, Vector2(20, 40))
	_prop("spring", sf, flat, 0, 20.0)
	_prop("spring_dry", sf + Vector2(60, 24), flat, 0, 20.0)
	_prop("rain_pool", _find(GRASS, Vector2(40, 24)), flat, 0, 18.0)
	_prop("depleted_stump", _find(GRASS, Vector2(50, 24)), null, 0, 12.0)
	for ci in 5:
		var rc := _find_edge(SWAMP if ci < 2 else LAKE, ci)
		_prop("reeds_" + "abc"[ci % 3], rc, null, 0, 12.0)

	# plants: a dense forest block, a dense palm grove, then everything in between
	_scatter(["tree_l_4", "tree_l_5", "tree_l_6"], [FOREST], 46, Rect2(4, 28, 36, 26), 30.0)
	_scatter(["tree_m_0", "tree_m_1", "tree_m_2", "tree_m_3"], [FOREST, GRASSD], 150, Rect2(4, 18, 90, 44), 20.0)
	_scatter(["banana_plant"], [FOREST, GRASSD], 6, Rect2(4, 18, 90, 44), 24.0)
	_scatter(["palm_l_a", "palm_l_b", "palm_m_a", "palm_m_b", "palm_m_a", "palm_s_a", "palm_s_b"], [SAND, WIDEBEACH], 46, Rect2(0, 0, W, H), 26.0)
	_scatter(["palm_m_a", "palm_m_b", "palm_s_a", "palm_l_b"], [GRASS], 14, Rect2(6, 18, 84, 44), 28.0)
	_scatter(["bush", "fern_a", "fern_b", "fern_c", "bush"], [GRASS, GRASSD, FOREST], 60, Rect2(4, 18, 90, 44), 16.0)
	var berries: Array = []
	for nm in ["red", "blue", "purple", "gold"]:
		for lv in ["full", "half", "empty", "full"]:
			berries.append("berry_bush_%s_%s" % [nm, lv])
	_scatter(berries.slice(0, 4), [GRASS, GRASSD], 8, Rect2(36, 20, 16, 8), 22.0)
	_scatter(berries.slice(4, 8), [GRASS, GRASSD], 8, Rect2(70, 24, 16, 12), 22.0)
	_scatter(berries.slice(8, 16), [GRASS, GRASSD], 12, Rect2(44, 54, 26, 8), 22.0)
	_scatter(["fruit_coconut", "fruit_banana", "fruit_mango", "fruit_berries", "fruit_papaya", "fruit_coconut_open"], [GRASS, SAND, GRASSD], 22, Rect2(4, 18, 90, 44), 10.0, true)
	_scatter(["flowers_pink", "flowers_yellow", "flowers_blue", "tuft_a", "tuft_b"], [GRASS, GRASSD], 50, Rect2(4, 18, 90, 44), 12.0, true)
	var rock_names: Array = []
	for i in 14:
		rock_names.append("rock_%02d" % (i + 1))
	_scatter(rock_names, [GRASS, GRASSD, SAND, FOREST, WIDEBEACH], 80, Rect2(4, 4, 90, 58), 16.0)
	_scatter(["rock_cluster_s_a", "rock_cluster_s_b", "rock_cluster_m_a", "rock_cluster_m_b"], [GRASS, SAND, GRASSD], 12, Rect2(4, 18, 90, 44), 34.0)
	_prop("depleted_patch", _find(GRASS, Vector2(56, 28)), flat, 0, 12.0)


## A spot on the shore of `terr`: the cell next to it that is dry land. `k` picks a different one each call.
func _find_edge(terr: int, k: int) -> Vector2:
	var cands: Array = []
	for y in range(1, H - 1):
		for x in range(1, W - 1):
			if _at(x, y) in [GRASS, GRASSD, SAND] and (_at(x + 1, y) == terr or _at(x - 1, y) == terr or _at(x, y + 1) == terr):
				cands.append(Vector2(x, y))
	if cands.is_empty():
		return _cell_pos(Vector2(48, 32))
	var rg := RandomNumberGenerator.new()
	rg.seed = 100 + k
	return _cell_pos(cands[rg.randi() % cands.size()])


func _build_player() -> void:
	player = Node2D.new()
	player.name = "Player"
	player.position = spawn
	var pg := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 20:
		pts.append(Vector2(cos(i * TAU / 20) * 4.5, sin(i * TAU / 20) * 4.2 - 5))
	pg.polygon = pts
	pg.color = Color("d9707a")
	var sh := Polygon2D.new()
	var sp := PackedVector2Array()
	for i in 16:
		sp.append(Vector2(cos(i * TAU / 16) * 4.5, sin(i * TAU / 16) * 1.8))
	sh.polygon = sp
	sh.color = Color(0.08, 0.13, 0.16, 0.35)
	player.add_child(sh)
	player.add_child(pg)
	things.add_child(player)


func _build_hud() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 10
	add_child(cl)
	hud = Label.new()
	hud.position = Vector2(14, 12)
	hud.add_theme_font_size_override("font_size", 15)
	hud.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	hud.add_theme_constant_override("outline_size", 5)
	hud.text = "Art kit  -  WASD walk   mouse wheel zoom   R rain   L piece names   Esc back"
	cl.add_child(hud)
	var back := Button.new()
	back.text = "Back to menu"
	back.position = Vector2(14, 44)
	back.pressed.connect(func(): leave.emit("") )
	cl.add_child(back)
	rain_layer = CanvasLayer.new()
	rain_layer.layer = 5
	rain_layer.visible = rain_on
	add_child(rain_layer)
	var d: Dictionary = Kit.PROPS["rain"]
	var r: Rect2i = d["rect"]
	for f in d["frames"]:
		var a := AtlasTexture.new()
		a.atlas = tex
		a.region = Rect2(r.position.x + f * r.size.x, r.position.y, r.size.x, r.size.y)
		rain_tex.append(a)
	rain_rect = TextureRect.new()
	rain_rect.texture = rain_tex[0]
	rain_rect.stretch_mode = TextureRect.STRETCH_TILE
	rain_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rain_rect.scale = Vector2(2, 2)
	rain_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rain_layer.add_child(rain_rect)
	# a little dimming while it rains
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.16, 0.2, 0.18)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rain_layer.add_child(dim)


# ---------------------------------------------------------------------
#  Per frame
# ---------------------------------------------------------------------

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE:
				leave.emit("")
			KEY_R:
				rain_on = not rain_on
				rain_layer.visible = rain_on
			KEY_L:
				for l in labels:
					l.visible = not l.visible
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam.zoom = (cam.zoom * 1.12).clamp(Vector2(0.45, 0.45), Vector2(3, 3))
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam.zoom = (cam.zoom / 1.12).clamp(Vector2(0.45, 0.45), Vector2(3, 3))


func _walkable(p: Vector2) -> bool:
	var c := Vector2i(int(floor(p.x / TS)), int(floor(p.y / TS)))
	if c.x < 1 or c.y < 1 or c.x >= W - 1 or c.y >= H - 1:
		return false
	if walk_ok.has(c):
		return true
	var v := _at(c.x, c.y)
	return not v in [DEEP, LAKE, SWAMP, RIVER, ROCK, ROCKHIGH] and not (v == SHALLOWS and _count_deep(c) > 0)


func _count_deep(c: Vector2i) -> int:
	var n := 0
	for oy in range(-1, 2):
		for ox in range(-1, 2):
			if _at(c.x + ox, c.y + oy) == DEEP:
				n += 1
	return n


func _process(delta: float) -> void:
	t += delta
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var k := Vector2(float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W)))
	dir = (dir + k).limit_length(1.0)
	if dir != Vector2.ZERO:
		var sp := 70.0 * delta
		var np := player.position + Vector2(dir.x * sp, 0)
		if _walkable(np):
			player.position = np
		np = player.position + Vector2(0, dir.y * sp)
		if _walkable(np):
			player.position = np
		step_t -= delta
		if step_t <= 0.0:
			step_t = 0.28
			var v := _at(int(player.position.x / TS), int(player.position.y / TS))
			var wet := v == SHALLOWS or v == WETSAND
			puffs.append([_prop("puff_splash" if wet else "puff_footstep", player.position + Vector2(0, 1), flat, 0, 0.0, false), t])
	cam.position = player.position * 2.0
	# palms: a gust now and then, otherwise at rest (frame 2); each palm leans a little differently
	var gust := clampf(sin(t * 0.21 + 0.7) * sin(t * 0.083 + 2.0) * 2.2 - 0.35, 0.0, 1.0)
	for sw in swayers:
		var lean := gust * sin(t * 2.4 + float(sw[2]))
		var nf: int = clampi(2 + roundi(lean * 2.4), 0, 4)
		if nf != int(sw[3]):
			sw[3] = nf
			var sr: Rect2 = sw[1]
			(sw[0] as Sprite2D).region_rect = Rect2(sr.position.x + nf * sr.size.x, sr.position.y, sr.size.x, sr.size.y)
	# animated props share one clock
	for a in anims:
		var s: Sprite2D = a[0]
		var f: int = int((t + float(s.get_meta("phase")) * 2.0) * float(a[3])) % int(a[2])
		var r: Rect2 = a[1]
		s.region_rect = Rect2(r.position.x + f * r.size.x, r.position.y, r.size.x, r.size.y)
	for i in range(puffs.size() - 1, -1, -1):          # live footstep / splash puffs: play once, then go
		var pf: Array = puffs[i]
		var f := int((t - pf[1]) * 10.0)
		if f >= Kit.FRAMES:
			pf[0].queue_free()
			puffs.remove_at(i)
		else:
			var rc: Rect2i = Kit.PROPS[pf[0].get_meta("kit")]["rect"]
			pf[0].region_rect = Rect2(rc.position.x + f * rc.size.x, rc.position.y, rc.size.x, rc.size.y)
	if rain_on:
		var f := int(t * 12.0) % rain_tex.size()
		rain_rect.texture = rain_tex[f]
		rain_rect.size = get_viewport_rect().size / 2.0 + Vector2(64, 64)
