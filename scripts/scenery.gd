extends RefCounted
## The scenery between the trees: ground patches, a carpet of low plants, groups, shore and wreck scenes, and the
## small things that move. Like island_decor.gd nothing is stored: each square is worked out from the seed, so every
## PC gets the same plants. A square's scenery is one mesh (one draw call), made with the square in the background.
## Plants that sway are moved by changing the top two corners of their own quad.

const G = preload("res://scripts/islands/groups.gd")
const T = preload("res://scripts/tune.gd")

const DIRS := ["plants", "wood", "rocks", "debris", "shore", "ground", "movers"]
const U := 2.0
const SHEET := Vector2i(1024, 512)
# The big forest plants, one drawn pick per "old_plant" / "pine_plant" in an area's low list (islands/zones.gd).
const FOREST_PLANTS := {
	"old_plant": ["stump_large", "stump_small", "fern_large", "fern_small", "ear_large", "ear_small"],
	"pine_plant": ["snapped_large", "snapped_small", "seedling_large", "seedling_small", "palm_large", "palm_small"],
}
const FLYER_GRID := 170.0

static var atlas: ImageTexture
static var pixels: Image        # the same sheet, for reading a ground colour back
static var regions := {}            # piece name -> Rect2 in the atlas, in art pixels

var decor                           # island_decor.gd
var map
var _edges := {}                    # Vector2i -> [[piece, pos]] laid along the sand and water lines
var _scenes := {}                   # Vector2i -> [[piece, pos]] placed by hand
var _areas: Array = []              # [[centre, radius, mix name]] world units

# moving things, all local to this PC
var _sway := {}                     # [square, first vertex] -> time it started
var _pushed := {}                   # [square, first vertex] -> how far its mesh has it leaning now
var _homes := {}                    # flyer squares
var _flying_in := Rect2i()          # the flyer squares on screen...
var _flying: Array = []             # ...and what lives there: [kind, home, time offset]
var _meshes := {}                   # square -> its mesh, made on first drawing (never in the square's own data)
var _moved := {}                    # player name -> last position seen
var prints: Array = []              # [pos, time]
var _print_at := {}                 # player name -> [last print position, side]


func _init(d) -> void:
	decor = d
	map = d.map
	build_atlas()
	var s: float = map.scale
	for a in map.D.get("scenery_areas", []):
		_areas.append([Vector2(a[0], a[1]) * s, a[2] * s, a[3]])
	if decor.zones == null or not decor.zones.sector:   # the sector has soft borders in the ground itself
		_plan_edges(map.D.GRASS + map.D.MEADOW)
	_plan_shore(map.D.LAND)
	for e in map.D.get("scenery_scenes", []):
		_put_in(_scenes, e[0], e[1])
	_plan_scrap_trail()
	for p in map.D.get("flat_rocks", []):
		_put_in(_scenes, "flat_rock", p + Vector2(0, 12))


## Every piece is its own PNG; they are packed into one picture here so a square draws in one go.
static func build_atlas() -> void:
	if atlas != null:
		return
	var images := []
	for dir in DIRS:
		var path: String = "res://art/%s/" % dir
		for f in ResourceLoader.list_directory(path):
			if not f.ends_with(".png") or f == "stepping_stone.png":
				continue
			var img: Image = load(path + f).get_image()
			img.convert(Image.FORMAT_RGBA8)
			images.append([f.get_basename(), img])
	images.sort_custom(func(a, b): return a[1].get_height() > b[1].get_height() or (a[1].get_height() == b[1].get_height() and a[0] < b[0]))
	var sheet := Image.create(SHEET.x, SHEET.y, false, Image.FORMAT_RGBA8)
	var at := Vector2i(1, 1)
	var row := 0
	for e in images:
		var img: Image = e[1]
		if at.x + img.get_width() + 1 > SHEET.x:
			at = Vector2i(1, at.y + row + 1)
			row = 0
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), at)
		regions[e[0]] = Rect2(at, img.get_size())
		at.x += img.get_width() + 1
		row = maxi(row, img.get_height())
	atlas = ImageTexture.create_from_image(sheet)
	pixels = sheet


## `under` with this square's flat ground pieces (the patches) laid over it at `p`.
func colour_at(d: Dictionary, p: Vector2, under: Color) -> Color:
	for e in d.get("flats", []):    # [piece, foot]
		var r: Rect2 = regions[e[0]]
		var foot: Vector2 = e[1].round()
		var at := ((p - foot + Vector2(floorf(r.size.x * 0.5), r.size.y) * U) / U).floor()
		if not Rect2(Vector2.ZERO, r.size).has_point(at):
			continue
		if _rand(int(foot.x), int(foot.y), 350) < 0.5:    # mirrored, as in _arrays
			at.x = r.size.x - 1 - at.x
		var c := pixels.get_pixelv(Vector2i(r.position + at))
		under = under.lerp(Color(c.r, c.g, c.b), c.a)
	return under


func _put_in(into: Dictionary, piece: String, p: Vector2) -> void:
	var k: Vector2i = decor._cell_of(p)
	if not into.has(k):
		into[k] = []
	into[k].append([piece, p.round()])


## Ragged grass pieces along every line between grass and sand.
func _plan_edges(polys: Array) -> void:
	var n := 0
	for flat in polys:
		var poly: PackedVector2Array = map._poly(flat)
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var dir := (b - a).normalized()
			var side := dir.orthogonal()
			for k in int(a.distance_to(b) / T.SCENERY_EDGE_EVERY):
				var p: Vector2 = a + dir * (k * T.SCENERY_EDGE_EVERY)
				n += 1
				var one: String = decor.ground_at(p + side * 18.0)
				var other: String = decor.ground_at(p - side * 18.0)
				if (one == "sand") != (other == "sand") and one != "" and other != "":
					_put_in(_edges, "grass_edge_%d" % (1 + int(decor._rand(n, 1, 300) * 4.0)), p + Vector2(0, 8))


## Seaweed, shells and pebbles a little inland of the water.
func _plan_shore(polys: Array) -> void:
	var list := ["seaweed_1", "seaweed_2", "shells", "pebbles", "pebbles"]
	var n := 0
	for flat in polys:
		var poly: PackedVector2Array = map._poly(flat)
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var dir := (b - a).normalized()
			for k in int(a.distance_to(b) / T.SCENERY_SHORE_EVERY):
				n += 1
				if decor._rand(n, 2, 301) > 0.7:
					continue
				for side in [dir.orthogonal(), -dir.orthogonal()]:
					var p: Vector2 = a + dir * (k * T.SCENERY_SHORE_EVERY) + side * (14.0 + 30.0 * decor._rand(n, 3, 301))
					if map.natural_ground(p):
						_put_in(_edges, list[int(decor._rand(n, 4, 301) * list.size())], p)
						break


## Scraps from the cockpit past the fuselage to the engine.
func _plan_scrap_trail() -> void:
	var line: Array = []
	for name in map.D.get("scrap_trail", []):
		for th in map.things:
			if th.get("name", "") == name:
				line.append(th.pos)
	var n := 0
	for i in range(line.size() - 1):
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		var dir := (b - a).normalized()
		var d := T.SCENERY_SCRAPS_EVERY * 0.6
		while d < a.distance_to(b):
			n += 1
			var p: Vector2 = a + dir * d + dir.orthogonal() * (decor._rand(n, 5, 302) - 0.5) * 180.0
			if map.natural_ground(p):
				_put_in(_scenes, "burn_mark" if n % 3 == 0 else "scraps", p)
				_put_in(_scenes, "scraps", p + Vector2(46, 22))
			d += T.SCENERY_SCRAPS_EVERY


func _mix_at(p: Vector2) -> Dictionary:
	for a in _areas:
		if p.distance_squared_to(a[0]) < a[1] * a[1]:
			return G.MIXES[a[2]]
	return G.MIXES.general


func _rand(x: int, y: int, salt: int) -> float:
	return decor._rand(x, y, salt)


func _free(p: Vector2, room: float, keep: Array) -> bool:
	for at in keep:
		if p.distance_squared_to(at) < room * room:
			return false
	return not decor.near_crossing(p, 40.0)


## Is the square of this island made of nothing but looks here?
func _dry(p: Vector2) -> bool:
	return map.natural_ground(p) and not decor._is_bare(p)


## Fills d.scenery for the square `rect`: {pos, uv, idx, sway: {first vertex: foot}, flat: [[piece, foot, flip]]}.
## Reads only things that never change, so it is safe on any thread.
func fill(d: Dictionary, rect: Rect2) -> void:
	var list: Array = []   # [layer, y, piece, foot, sways]
	var keep: Array = []   # places large and medium pieces stay away from
	for m in d.mats:
		keep.append(m[0])
	for at in decor._use_at:
		if rect.grow(200.0).has_point(at):
			keep.append(at)
	if decor.zones == null or not decor.zones.sector:
		_patches(list, rect)
	var tall: Array = decor.grass.patches_in(rect)
	for g in tall:   # darker ground under tall grass
		if rect.has_point(g.pos):
			list.append([1, g.pos.y, "dark_grass_1", g.pos + Vector2(-20, 40), false])
			list.append([1, g.pos.y + 1.0, "dark_grass_2", g.pos + Vector2(24, 56), false])
	for e in _edges.get(decor._cell_of(rect.position + Vector2.ONE), []):
		list.append([1, e[1].y, e[0], e[1], false])
	_carpet(list, rect, tall, keep, d.mats)
	_groups(list, rect, keep)
	list = list.filter(func(e):
		if e[0] != 3 or regions[e[2]].size.x < 16.0:
			return true
		var mine: Dictionary = decor.piece_shape("plant", e[3], regions[e[2]].size)
		return not decor.crosses_trunk(mine) and not d.get("snapped", []).any(func(t): return decor.conflict(mine, decor.trunk_shape(t))))
	d["big_pieces"] = list.filter(func(e): return e[0] == 3 and regions[e[2]].size.x >= 16.0).map(func(e): return [e[2], e[3]])
	for e in _scenes.get(decor._cell_of(rect.position + Vector2.ONE), []):
		list.append([1 if e[0] == "burn_mark" else 3, e[1].y, e[0], e[1], false])
	if map.shore != null:
		list = _off_the_water(list)
	list.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	d["big_rocks"] = list.filter(func(e): return e[2].begins_with("rock_group")).map(func(e): return [e[2], e[3]])
	d["flats"] = list.filter(func(e): return e[0] <= 1).map(func(e): return [e[2], e[3]])
	d["scenery"] = _arrays(list)
	d.scenery["square"] = decor._cell_of(rect.position + Vector2.ONE)


## Flat ground patches never lie on the sea. Shells, pebbles and most seaweed lie above where the waves reach.
func _off_the_water(list: Array) -> Array:
	var out: Array = []
	for e in list:
		var piece: String = e[2]
		var p: Vector2 = e[3]
		var litter := piece.begins_with("shells") or piece.begins_with("pebbles") or piece.begins_with("seaweed")
		if litter and not (piece.begins_with("seaweed") and hash(Vector2i(p)) % 3 == 0):
			var d: float = map.shore.look(p)
			if d > -T.WAVE_REACH - 14.0:
				var g := Vector2(map.shore.look(p + Vector2(32, 0)) - map.shore.look(p - Vector2(32, 0)), map.shore.look(p + Vector2(0, 32)) - map.shore.look(p - Vector2(0, 32)))
				var to: Vector2 = p - g.normalized() * (d + T.WAVE_REACH + 14.0)
				if d > 120.0 or not map.natural_ground(to):
					continue
				e[1] += to.y - p.y
				e[3] = to
		elif not litter and e[0] <= 1 and map.shore.coast(p - Vector2(0, regions[piece].size.y)) > -regions[piece].size.x - 8.0:
			continue
		out.append(e)
	return out


func _patches(list: Array, rect: Rect2) -> void:
	var grid := T.SCENERY_PATCH_GRID
	for y in range(floori(rect.position.y / grid), ceili(rect.end.y / grid)):
		for x in range(floori(rect.position.x / grid), ceili(rect.end.x / grid)):
			var p := (Vector2(x, y) + Vector2(_rand(x, y, 310), _rand(x, y, 311))) * grid
			if not rect.has_point(p) or _rand(x, y, 312) > T.SCENERY_PATCH_CHANCE:
				continue
			var g: String = decor.ground_at(p)
			if g != "grass" and g != "sand":
				continue
			var roll := _rand(x, y, 313)
			var piece := "sand_ripples"
			if g == "grass":
				var mix := _mix_at(p)
				var kind := "dry_grass_patch" if roll < mix.dry else ("bare_earth" if roll < mix.dry + mix.bare else "dark_grass")
				piece = "%s_%d" % [kind, 1 + int(_rand(x, y, 314) * 2.0)]
			var half: Vector2 = regions[piece].size   # one art pixel is two units, so this is half the width
			var fits: bool = _dry(p)
			for off in [Vector2(half.x * 0.8, 0), Vector2(-half.x * 0.8, 0), Vector2(0, half.y * 0.8), Vector2(0, -half.y * 0.8)]:
				fits = fits and decor.ground_at(p + off) == g
			if fits:
				list.append([0, p.y, piece, p + Vector2(0, half.y), false])


func _carpet(list: Array, rect: Rect2, tall: Array, keep: Array, mats: Array) -> void:
	var grid := T.SCENERY_CARPET_GRID
	for y in range(floori(rect.position.y / grid), ceili(rect.end.y / grid)):
		for x in range(floori(rect.position.x / grid), ceili(rect.end.x / grid)):
			var p := (Vector2(x, y) + Vector2(_rand(x, y, 320), _rand(x, y, 321))) * grid
			if not rect.has_point(p):
				continue
			var g: String = decor.ground_at(p)
			if g == "" or g == "ridge" or decor.is_burnt(p):
				continue
			var thick: float = decor._noise.group.get_noise_2dv(p * 1.6)
			var roll := _rand(x, y, 322)
			var cover := T.SCENERY_SAND_CHANCE
			if decor.zones != null and decor.zones.sector:
				cover = decor.zones.table(p).get("cover", cover)   # Crab Rocks' beach is littered
			if g == "sand" and roll > cover:
				continue
			if g != "sand" and roll < 0.08 - thick * 0.25:
				continue
			var mix := _mix_at(p)
			var low: Array = G.FOREST_LOW if g == "forest" else (G.SAND_LOW if g == "sand" else mix.low)
			if decor.zones != null and decor.zones.sector:
				if thick < -0.18:
					continue   # plants grow in clumps, with bare gaps between
				var own: Array = decor.zones.part(p).get("low", decor.zones.table(p).low)
				if not own.is_empty():
					low = own
			var count := 1
			if g != "sand":
				count += int(_rand(x, y, 323) < 0.25 + thick) + int(_rand(x, y, 324) < thick - 0.2)
			for i in count:
				var q := p if i == 0 else p + Vector2(_rand(x + i, y, 325) - 0.5, _rand(x, y + i, 326) - 0.5) * grid * 1.1
				if tall.any(func(tg): return decor.grass.inside(tg, q, 8.0)) or not _dry(q) or decor.near_crossing(q, 30.0) or decor.trail_distance(q) < 30.0:
					continue
				var piece: String = low[int(_rand(x + i * 7, y, 327) * low.size())]
				if FOREST_PLANTS.has(piece):   # a tall one: over the small plants, clear of what you use
					var of: Array = FOREST_PLANTS[piece]
					piece = of[int(_rand(x + i * 7, y, 328) * of.size())]
					if piece.begins_with("snapped"):   # those can be cut, so they are trees (island_decor.gd)
						continue
					# a fan palm would hide a loose branch lying by it: it keeps further off
					var hides := piece.begins_with("palm") and mats.any(func(m): return m[1] == "branch" and q.distance_to(m[0]) < 130.0)
					if not hides and _free(q, T.SCENERY_CLEAR, keep):
						list.append([3, q.y, piece, q, not (piece.begins_with("stump") or piece.begins_with("snapped"))])
					continue
				var flat := piece in ["pebbles", "shells", "sand_ripples"] or piece.begins_with("leaf_litter")
				list.append([2, q.y, piece, q, not flat])


func _groups(list: Array, rect: Rect2, keep: Array) -> void:
	var grid := T.SCENERY_GROUP_GRID
	for y in range(floori(rect.position.y / grid), ceili(rect.end.y / grid)):
		for x in range(floori(rect.position.x / grid), ceili(rect.end.x / grid)):
			var p := (Vector2(x, y) + Vector2(0.2, 0.2) + Vector2(_rand(x, y, 330), _rand(x, y, 331)) * 0.6) * grid
			if not rect.has_point(p) or _rand(x, y, 332) > T.SCENERY_GROUP_CHANCE:
				continue
			var g: String = decor.ground_at(p)
			if g == "" or g == "ridge" or not _dry(p) or decor.trail_distance(p) < 90.0 or decor.is_burnt(p):
				continue
			var names: Array = ["grove", "logs"] if g == "forest" else (["shore", "beach_green"] if g == "sand" else _mix_at(p).grass)
			if decor.zones != null and decor.zones.sector:
				names = decor.zones.part(p).get("groups", decor.zones.table(p).groups)
			var name: String = names[int(_rand(x, y, 333) * names.size())]
			if decor.zones != null and decor.zones.sector and _rand(x, y, 334) < 0.35:   # ground under it, only here
				list.append([1, p.y, "bare_earth_1" if name in ["rocks", "dry"] else "dark_grass_1", p + Vector2(0, 30), false])
			_group(list, name, p, x * 31 + y, keep)


## One group around `p`. Large and medium pieces keep clear of anything you can use.
func _group(list: Array, name: String, p: Vector2, n: int, keep: Array) -> void:
	var r: Dictionary = G.GROUPS[name]
	var big := [[r.large, p]]
	var mids: Array = r.mids
	var turn := _rand(n, 0, 340) * TAU
	for i in mids.size():
		if i > 1 and _rand(n, i, 341) < 0.5:
			continue
		var a := turn + i * TAU / mids.size() + (_rand(n, i, 342) - 0.5)
		big.append([mids[i], p + Vector2(cos(a) * 74.0, sin(a) * 36.0)])
	for e in big:
		if _dry(e[1]) and _free(e[1], T.SCENERY_CLEAR, keep):
			list.append([3, e[1].y, e[0], e[1], e[0].begins_with("fern") or e[0].begins_with("big_leaf") or e[0].begins_with("tall")])
	var smalls: Array = r.smalls
	for i in smalls.size():
		var a := turn + i * 2.4
		var far := 55.0 + _rand(n, i, 343) * 60.0
		var q := p + Vector2(cos(a) * far * 1.2, sin(a) * far * 0.6 + 8.0)
		if _dry(q) and not decor.near_crossing(q, 40.0):
			list.append([2, q.y, smalls[i], q, not smalls[i] in ["pebbles", "shells"]])


static func _is_forest_plant(piece: String) -> bool:
	return FOREST_PLANTS.values().any(func(of): return piece in of)


## The quads of a square, as the arrays of one mesh.
func _arrays(list: Array) -> Dictionary:
	var pos := PackedVector2Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	var sway := []   # [first vertex, foot]
	var size := Vector2(SHEET)
	for e in list:
		var r: Rect2 = regions[e[2]]
		var foot: Vector2 = e[3].round()
		var tl := foot - Vector2(floorf(r.size.x * 0.5), r.size.y) * U
		if _is_forest_plant(e[2]):   # drawn with its ground line 3 pixels above the bottom
			tl.y += 3.0 * U
		var wh := r.size * U
		var base := pos.size()
		var u0 := r.position / size
		var u1 := r.end / size
		if _rand(int(foot.x), int(foot.y), 350) < 0.5:   # mirrored
			var x := u0.x
			u0.x = u1.x
			u1.x = x
		pos.append_array([tl, tl + Vector2(wh.x, 0), tl + wh, tl + Vector2(0, wh.y)])
		uv.append_array([u0, Vector2(u1.x, u0.y), u1, Vector2(u0.x, u1.y)])
		idx.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
		if e[4]:
			sway.append([base, foot])
	sway.sort_custom(func(a, b): return a[1].x < b[1].x)
	var sway_x := PackedFloat32Array()
	for e in sway:
		sway_x.append(e[1].x)
	return {"pos": pos, "uv": uv, "idx": idx, "sway": sway, "sway_x": sway_x, "pieces": list.size()}


func _mesh_of(s: Dictionary) -> ArrayMesh:
	if not _meshes.has(s.square) and not s.pos.is_empty():
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = s.pos
		arrays[Mesh.ARRAY_TEX_UV] = s.uv
		arrays[Mesh.ARRAY_INDEX] = s.idx
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE)
		_meshes[s.square] = mesh
	return _meshes.get(s.square)


func draw(ci: CanvasItem, cells: Array) -> void:
	for d in cells:
		if d.has("scenery"):
			var m := _mesh_of(d.scenery)
			if m != null:
				ci.draw_mesh(m, atlas)


# --- what moves: all local, nothing is sent -------------------------------

## Call every frame with everyone this PC can see: {name: position}.
func moved(people: Dictionary, clock: float) -> void:
	for nm in people:
		var p: Vector2 = people[nm]
		var was: Vector2 = _moved.get(nm, p)
		_moved[nm] = p
		if p.distance_squared_to(was) < 0.04 or p.distance_squared_to(was) > 10000.0:
			continue
		_brush(p, clock)
		if decor.ground_at(p) == "sand":
			var last: Array = _print_at.get(nm, [p, 1.0])
			if not _print_at.has(nm) or p.distance_to(last[0]) >= T.PRINT_EVERY:
				var side: float = -last[1]
				var at: Vector2 = p + (p - was).normalized().orthogonal() * 4.0 * side + Vector2(0, 8)
				var until: float = map.shore.next_wave(at, clock) if map.shore != null and map.shore.washed(at) else INF
				prints.append([at, clock, until])
				_print_at[nm] = [p, side]
	while not prints.is_empty() and (clock - prints[0][1] > T.PRINT_FADE or prints.size() > T.PRINT_MOST):
		prints.pop_front()
	_sway_tick(clock)


func _brush(p: Vector2, clock: float) -> void:
	var k: Vector2i = decor._cell_of(p)
	var d: Dictionary = decor.cells.get(k, {})
	if not d.has("scenery"):
		return
	var xs: PackedFloat32Array = d.scenery.sway_x   # sorted, like the plants: skip to the ones level with p
	for n in range(xs.bsearch(p.x - T.SWAY_REACH), xs.size()):
		if xs[n] > p.x + T.SWAY_REACH:
			break
		var e: Array = d.scenery.sway[n]
		if p.distance_squared_to(e[1]) < T.SWAY_REACH * T.SWAY_REACH and not _sway.has([k, e[0]]):
			_sway[[k, e[0]]] = clock


func _sway_tick(clock: float) -> void:
	for key in _sway.keys():
		var s: Dictionary = decor.cells[key[0]].scenery
		if not _meshes.has(key[0]):
			_sway.erase(key)
			continue
		var age: float = clock - _sway[key]
		var push := 0.0
		if age < T.SWAY_TIME:
			push = roundf(sin(age * 22.0) * (1.0 - age / T.SWAY_TIME) * 3.0)
		else:
			_sway.erase(key)
		if push == _pushed.get(key, 0.0):   # whole units: most frames a plant is still where it was
			continue
		_pushed[key] = push
		var i: int = key[1]
		var top := PackedVector2Array([s.pos[i] + Vector2(push, 0), s.pos[i + 1] + Vector2(push, 0)])
		_meshes[key[0]].surface_update_vertex_region(0, i * 8, top.to_byte_array())


func draw_prints(ci: CanvasItem, view: Rect2, clock: float) -> void:
	for e in prints:
		if view.has_point(e[0]) and clock < e[2]:
			var a: float = 0.34 * (1.0 - (clock - e[1]) / T.PRINT_FADE)
			ci.draw_rect(Rect2(e[0] - Vector2(3, 2), Vector2(5, 4)), Color(0.25, 0.18, 0.08, a))


const CLOUD := preload("res://art/fx/cloud_shadow.png")


## Slow faint cloud shadows, drawn over the ground (leaves above cover them).
func draw_clouds(ci: CanvasItem, view: Rect2, clock: float) -> void:
	var grid := T.CLOUD_GRID
	var drift := Vector2(clock * T.CLOUD_SPEED, clock * T.CLOUD_SPEED * 0.3)
	var from := ((view.position - drift) / grid).floor()
	var to := ((view.end - drift) / grid).floor()
	var shade: Rect2 = regions["dark_grass_1"]
	for y in range(int(from.y) - 1, int(to.y) + 1):
		for x in range(int(from.x) - 1, int(to.x) + 1):
			if _rand(x, y, 360) < 0.5:
				var at := Vector2(x + _rand(x, y, 361), y + _rand(x, y, 362)) * grid + drift
				var size := shade.size * (8.0 if _rand(x, y, 363) < 0.5 else 6.0)
				ci.draw_texture_rect(CLOUD, Rect2(at, size), false, Color(0, 0, 0, T.CLOUD_DARK))


## What lives over grid square (x, y): [kind, home]. Worked out once: asking the ground every frame is slow.
func _flyer(x: int, y: int) -> Array:
	var key := Vector2i(x, y)
	if _homes.has(key):
		return _homes[key]
	var roll := _rand(x, y, 370)
	var home := (Vector2(x, y) + Vector2(_rand(x, y, 371), _rand(x, y, 372))) * FLYER_GRID
	var g: String = decor.ground_at(home)
	var kind := ""
	if decor.zones != null and decor.zones.sector:
		var area: String = decor.zones.area(home)
		if area == "Broken Wood":
			g = ""
		elif g == "grass" and area in ["Berry Meadow", "Lakeside"] and roll < 0.25:
			kind = "butterfly" if area == "Berry Meadow" else "dragonfly"
	if g == "forest" and roll < 0.5:
		kind = "leaf"
	elif kind == "" and g == "grass" and roll < (0.2 if _mix_at(home) == G.MIXES.berry_meadow else 0.06):
		kind = "butterfly"
	elif kind == "" and g == "grass" and roll < 0.35 and _mix_at(home) == G.MIXES.lake_shore:
		kind = "dragonfly"
	_homes[key] = [kind, home]
	return _homes[key]


## Falling leaves under trees, butterflies over meadows, dragonflies by the lake. Above everyone.
func draw_flyers(ci: CanvasItem, view: Rect2, clock: float) -> void:
	var from := (view.position / FLYER_GRID).floor()
	var squares := Rect2i(from, (view.end / FLYER_GRID).ceil() - from)
	if squares != _flying_in:   # most squares have nothing: list the ones that do, once for where the screen is
		_flying_in = squares
		_flying = []
		for y in range(squares.position.y, squares.end.y):
			for x in range(squares.position.x, squares.end.x):
				var found := _flyer(x, y)
				if found[0] != "" and _flying.size() < T.FLYERS_MOST:
					_flying.append([found[0], found[1], _rand(x, y, 373) * 40.0])
	for e in _flying:
		var t: float = clock + e[2]
		var piece: String = e[0] + "_%d" % (1 + (int(t * (2.0 if e[0] == "leaf" else 6.0)) & 1))
		var at: Vector2 = e[1]
		if e[0] == "leaf":
			at += Vector2(sin(t * 1.7) * 14.0, -90.0 + fmod(t * 0.22, 1.0) * 100.0)
		elif e[0] == "butterfly":
			at += Vector2(sin(t * 0.7) * 50.0 + sin(t * 1.9) * 14.0, cos(t * 0.53) * 30.0 - 24.0)
		else:
			at += Vector2(sin(t * 1.1) * 60.0, sin(t * 2.3) * 12.0 - 20.0)
		var r: Rect2 = regions[piece]
		ci.draw_texture_rect_region(atlas, Rect2((at - r.size).round(), r.size * U), r)
