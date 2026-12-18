extends Node2D
## Art kit showcase: a small island built only from the kit pieces (art/kit/, scripts/kit_data.gd).
## Reached from the main menu ("View art kit"). Walk with WASD, wheel zooms, R toggles rain, L labels, Esc goes back.
## Everything is drawn in art pixels (one art pixel = 2 world units), so the root is scaled 2x.
##
## Ground and water come from one TileMapLayer painted by terrain (set_cells_terrain_connect): the
## engine picks the right corner-blend tile, and water tiles are animated tiles (no shader, no per-frame script).
## Rivers sit on a second TileMapLayer above the ground. Props are plain Sprite2Ds cut from one sheet;
## the few animated ones share one clock below. The server never loads any of this.

signal leave(reason: String)

const Kit := preload("res://scripts/kit_data.gd")

const W := 64
const H := 44
const TS := 16.0                     # art pixels per tile
const DEEP := 0
const SHALLOWS := 1
const WETSAND := 2
const SAND := 3
const WIDEBEACH := 4
const GRASS := 5
const FOREST := 6
const ROCK := 7
const LAKE := 8

var cn := PackedInt32Array()          # terrain id per grid corner, (W+1) x (H+1): the map is made here
var tm := PackedInt32Array()          # terrain id per cell (derived from its corners)
var world: Node2D                     # everything drawn in art pixels, scaled 2x (the camera stays outside it)
var ground: TileMapLayer
var rivers: TileMapLayer
var flat: Node2D                      # decals under everything (pools, bridge, puffs)
var things: Node2D                    # y-sorted props and the player
var cam: Camera2D
var player: Node2D
var rain_layer: CanvasLayer
var rain_rect: TextureRect
var rain_tex: Array[AtlasTexture] = []
var hud: Label
var tex: Texture2D
var anims: Array = []                 # [sprite, first frame rect, frame count, fps]
var puffs: Array = []                 # live one-shot puffs [sprite, start time, frames, fps]
var labels: Array[Label] = []
var occupied: Array = []              # [Vector2 centre, radius] to keep scattered props apart
var river_cells := {}                 # Vector2i -> tile name
var walk_ok := {}                     # cells that can be crossed even though a river is there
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
const PRIORITY := [ROCK, FOREST, LAKE, GRASS, WIDEBEACH, SAND, WETSAND, SHALLOWS, DEEP]


func _at(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= W or y >= H:
		return DEEP
	return tm[y * W + x]


func _pt(x: int, y: int) -> int:
	if x < 0 or y < 0 or x > W or y > H:
		return DEEP
	return cn[y * (W + 1) + x]


## True if the point and all 8 points around it are one of `allowed` (in the array `src`).
func _all_nb(src: PackedInt32Array, x: int, y: int, allowed: Array) -> bool:
	for oy in range(-1, 2):
		for ox in range(-1, 2):
			var px := x + ox
			var py := y + oy
			var v := DEEP if (px < 0 or py < 0 or px > W or py > H) else src[py * (W + 1) + px]
			if not v in allowed:
				return false
	return true


## The map is made on the grid CORNERS, because the tiles blend on their corners. Terrains are stacked in a chain
## (deep sea, shallows, wet sand, sand, grass) and neighbouring corners may differ by at most one step, so any
## 2x2 block of corners holds at most two terrains that have a blend tile. Forest, rock and the lake are only
## put where all their neighbours are grass / sand, so they never meet a third terrain either.
func _build_map() -> void:
	var cw := W + 1
	var noise := FastNoiseLite.new()
	noise.seed = 7
	noise.frequency = 0.09
	var rank := PackedInt32Array()
	rank.resize(cw * (H + 1))
	for y in H + 1:
		for x in cw:
			var dx := (x - 32.0) / 30.0
			var dy := (y - 22.0) / 20.0
			var r := sqrt(dx * dx + dy * dy) + noise.get_noise_2d(x, y) * 0.07
			var rk := 4
			if r > 0.97:
				rk = 0
			elif r > 0.88:
				rk = 1
			elif r > 0.84:
				rk = 2
			elif r > (0.56 if (x < 31 and y > 19) else 0.76):      # the south-west beach is much wider
				rk = 3
			rank[y * cw + x] = rk
	for pass_i in 30:                                         # no jumps of more than one step
		var changed := false
		for y in H + 1:
			for x in cw:
				for oy in range(-1, 2):
					for ox in range(-1, 2):
						var nx := x + ox
						var ny := y + oy
						if nx >= 0 and ny >= 0 and nx < cw and ny <= H and rank[y * cw + x] > rank[ny * cw + nx] + 1:
							rank[y * cw + x] -= 1
							changed = true
		if not changed:
			break
	var base := PackedInt32Array()
	base.resize(cw * (H + 1))
	for i in base.size():
		base[i] = [DEEP, SHALLOWS, WETSAND, SAND, GRASS][rank[i]]
	cn = base.duplicate()
	for y in H + 1:
		for x in cw:
			var i := y * cw + x
			if base[i] == SAND and x < 31 and y > 19 and _all_nb(base, x, y, [SAND]):
				cn[i] = WIDEBEACH
			var fx := (x - 17.0) / 5.5
			var fy := (y - 15.0) / 4.5
			if fx * fx + fy * fy < 1.0 and _all_nb(base, x, y, [GRASS]):
				cn[i] = FOREST
			if x >= 24 and x <= 40 and y >= 8 and y <= 11 and _all_nb(base, x, y, [GRASS]):
				cn[i] = ROCK                                  # rock under the cliff
			if x >= 26 and x <= 38 and y >= 15 and y <= 18 and _all_nb(base, x, y, [GRASS]):
				cn[i] = FOREST                                # forest floor below it
	var lake := PackedInt32Array()
	lake.resize(cw * (H + 1))
	for y in H + 1:
		for x in cw:
			var lx := (x - 42.0) / 7.5
			var ly := (y - 29.0) / 4.6
			if lx * lx + ly * ly + noise.get_noise_2d(x * 2.3 + 90, y * 2.3) * 0.5 < 1.0:
				lake[y * cw + x] = 1
	for y in H + 1:
		for x in cw:
			if lake[y * cw + x] == 1:
				cn[y * cw + x] = LAKE
				continue
			for oy in range(-1, 2):
				for ox in range(-1, 2):
					var nx := x + ox
					var ny := y + oy
					if nx >= 0 and ny >= 0 and nx < cw and ny <= H and lake[ny * cw + nx] == 1:
						cn[y * cw + x] = SAND                 # a sandy rim all round the lake
	tm.resize(W * H)
	for y in H:
		for x in W:
			var best := 99
			for c in [_pt(x, y), _pt(x + 1, y), _pt(x, y + 1), _pt(x + 1, y + 1)]:
				best = mini(best, PRIORITY.find(c))
			tm[y * W + x] = PRIORITY[best]


func _build_layers() -> void:
	var ts: TileSet = load("res://art/kit/kit_tileset.tres")
	ground = TileMapLayer.new()
	ground.tile_set = ts
	ground.rendering_quadrant_size = 16
	world.add_child(ground)
	_paint_ground()

	rivers = TileMapLayer.new()
	rivers.tile_set = ts
	world.add_child(rivers)
	var path: Array = []
	for y in range(14, 18):
		path.append([Vector2i(32, y), "river_S"])
	path.append([Vector2i(32, 18), "river_bend_NE"])
	for x in range(33, 45):
		path.append([Vector2i(x, 18), "river_ford_h" if x == 39 else "river_E"])
	path.append([Vector2i(45, 18), "river_bend_WS"])
	for y in range(19, 27):
		path.append([Vector2i(45, y), "river_S"])
	for p in path:
		var c: Array = Kit.RIVER_TILES[p[1]]
		rivers.set_cell(p[0], 1, Vector2i(c[0], c[1]))
		river_cells[p[0]] = p[1]
		if p[1] == "river_ford_h":
			walk_ok[p[0]] = true
	for x in range(31, 34):
		walk_ok[Vector2i(x, 16)] = true       # the log bridge


## Ground painting: for each cell, the tile is looked up by its four corner terrains in the TileSet's own terrain
## data (peering bits), picking among same-corner variants by their probability. This is the same match-corners rule
## the editor's terrain brush follows; deciding the corners first (see _build_map) avoids the conflicts Godot's
## per-cell set_cells_terrain_connect had where two painted cells claim one corner (it left stray sand corners
## where rock met grass).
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
	if d["frames"] > 1:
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
func _scatter(names: Array, terrs: Array, count: int, area: Rect2, rad: float, flat_layer := false) -> void:
	var tries := 0
	var placed := 0
	while placed < count and tries < 4000:
		tries += 1
		var c := Vector2(rng.randi_range(int(area.position.x), int(area.end.x) - 1), rng.randi_range(int(area.position.y), int(area.end.y) - 1))
		if not _at(int(c.x), int(c.y)) in terrs or river_cells.has(Vector2i(c)):
			continue
		var p := _cell_pos(c) + Vector2(rng.randf_range(-5, 5), rng.randf_range(-3, 5))
		if not _free_spot(p, rad):
			continue
		_prop(names[rng.randi() % names.size()], p, flat if flat_layer else null, 0, rad)
		placed += 1


func _place_all() -> void:
	flat = Node2D.new()
	flat.name = "Flat"
	world.add_child(flat)
	things = Node2D.new()
	things.name = "Things"
	things.y_sort_enabled = true
	world.add_child(things)

	# cliff with a waterfall; the river starts at its pool
	for x in range(24, 41):
		var lipn := "cliff_corner_l" if x == 24 else ("cliff_corner_r" if x == 40 else "cliff_lip")
		_prop(lipn, Vector2(x * TS, 13 * TS), null, 0, 0.0)
		if 24 < x and x < 40:
			_prop("cliff_face", Vector2(x * TS, 14 * TS), null, 0, 0.0)
	var wf := _prop("waterfall", Vector2(32 * TS + 8, 14 * TS - 2 + 14), null, 2, 0.0)
	wf.position = Vector2(32 * TS + 8, 14 * TS + 6)
	for x in [30, 34]:
		_prop("ridge_h", Vector2(x * TS, 11 * TS + 8), null, 0, 10.0)
	occupied.append([Vector2(32 * TS + 8, 14 * TS), 40.0])
	occupied.append([Vector2(32 * TS + 8, 17 * TS), 30.0])
	_prop("log_bridge_h", Vector2(32 * TS + 8, 16 * TS + 12), flat, 0, 0.0)
	occupied.append([Vector2(39 * TS + 8, 18 * TS + 8), 20.0])

	# the wreck on the wide beach, with a camp
	var wb := _find(WIDEBEACH, Vector2(18, 31))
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
	for tgt in [Vector2(9, 36), Vector2(16, 40), Vector2(52, 36)]:
		var sp := _find(SHALLOWS, tgt)
		_prop("fishing_spot", sp, flat, 0, 16.0)
	var wet := _find(WETSAND, Vector2(8, 30))
	_prop("puff_splash", wet + Vector2(-4, 4), flat, 0, 10.0)
	_prop("puff_splash", wet + Vector2(10, 14), flat, 0, 10.0)
	for i in 5:
		_prop("puff_footstep", wet + Vector2(24 + i * 10, -10 + i * 6), flat, 0, 6.0)
	for tgt in [Vector2(6, 26), Vector2(50, 12), Vector2(24, 40)]:
		var cs := _find(SAND, tgt) + Vector2(0, 6)
		_prop("crab_rock", cs, null, 0, 16.0)

	# the green parts: spring in the forest, a rain pool, bushes, berries, palms, rocks
	var sf := _find(FOREST, Vector2(16, 15))
	_prop("spring", sf, flat, 0, 20.0)
	_prop("spring_dry", sf + Vector2(60, 24), flat, 0, 20.0)
	_prop("rain_pool", _find(GRASS, Vector2(24, 26)), flat, 0, 18.0)
	_prop("depleted_stump", _find(GRASS, Vector2(22, 21)), null, 0, 12.0)
	_scatter(["palm_l", "palm_m", "palm_m", "palm_s"], [SAND, WIDEBEACH], 16, Rect2(0, 0, W, H), 26.0)
	_scatter(["palm_m", "palm_s"], [GRASS], 6, Rect2(8, 20, 30, 18), 26.0)
	_scatter(["bush"], [GRASS, FOREST], 14, Rect2(6, 6, 40, 28), 22.0)
	_scatter(["berry_bush_full", "berry_bush_half", "berry_bush_empty", "berry_bush_full"], [GRASS], 9, Rect2(33, 19, 14, 10), 22.0)
	_scatter(["cover_rock_s", "cover_rock_m", "cover_rock_l", "cover_rock_m"], [GRASS, SAND, FOREST], 16, Rect2(4, 4, 56, 36), 26.0)
	_scatter(["ridge_h", "ridge_v"], [GRASS], 5, Rect2(40, 8, 18, 12), 22.0)
	_prop("depleted_patch", _find(GRASS, Vector2(36, 22)), flat, 0, 12.0)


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
	if river_cells.has(c) and not walk_ok.has(c):
		return false
	var v := _at(c.x, c.y)
	return v != DEEP and v != LAKE and not (v == SHALLOWS and _count_deep(c) > 0)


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
		var f := int(t * 8.0) % 4
		rain_rect.texture = rain_tex[f]
		rain_rect.size = get_viewport_rect().size / 2.0 + Vector2(64, 64)
