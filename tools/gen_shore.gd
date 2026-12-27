extends SceneTree
## Makes the shore picture of each island (scripts/shore.gd reads it): art/sea/shore_<island>.res, one texel per
## T.SHORE_CELL units. r: units from the coast (+ sea, - land), g: width of the sand there, b: r smoothed, for the look.
##   godot --headless -s tools/gen_shore.gd     run again after the coast, the grass or T.SHORE_BAYS change

const IslandMap = preload("res://scripts/island_map.gd")
const Shore = preload("res://scripts/shore.gd")
const T = preload("res://scripts/tune.gd")

var w := 0
var h := 0
var from := Vector2.ZERO


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://art/sea")
	for which in ["sector1", "small"]:
		_make(which)
	quit()


func _make(which: String) -> void:
	var map = IslandMap.new(which)
	var area: Rect2 = map.bounds.grow(T.SHORE_MARGIN)
	var cell: float = T.SHORE_CELL
	from = area.position
	w = ceili(area.size.x / cell)
	h = ceili(area.size.y / cell)
	var land: Array = []
	for p in map.D.LAND + map.D.ISLETS:
		land.append(map._poly(p))
	var green: Array = []
	for p in map.D.GRASS + map.D.MEADOW + map.D.FORESTS:
		green.append(map._poly(p))
	var on_land := _inside(land)
	var coast := _distance(_outline(land))
	var on_green := _inside(green)
	var width := _distance(_outline(green))
	var sd := PackedFloat32Array()
	sd.resize(w * h)
	for i in w * h:
		sd[i] = -coast[i] if on_land[i] else coast[i]
		if on_green[i]:
			width[i] = 0.0
	var smooth := sd.duplicate()
	for n in 3:
		smooth = _blur(_blur(smooth, 1, w), w, 1)
	for bay in T.SHORE_BAYS:   # sheltered bays: the same colours and depths reach further out
		var at: Vector2 = bay[0] * map.scale
		var r: float = bay[1] * map.scale
		for y in range(maxi(0, int((at.y - r - from.y) / cell)), mini(h, int((at.y + r - from.y) / cell) + 1)):
			for x in range(maxi(0, int((at.x - r - from.x) / cell)), mini(w, int((at.x + r - from.x) / cell) + 1)):
				var far := at.distance_to(from + (Vector2(x, y) + Vector2(0.5, 0.5)) * cell)
				var times := lerpf(bay[2], 1.0, smoothstep(r * 0.6, r, far))
				var i := y * w + x
				if sd[i] > 0.0:
					sd[i] /= times
				if smooth[i] > 0.0:
					smooth[i] /= times
	var data := PackedFloat32Array()
	data.resize(w * h * 3)
	for i in w * h:
		# nothing needs the far inland or the far sea, and round numbers pack small
		data[i * 3] = _round_far(sd[i])
		data[i * 3 + 1] = snappedf(minf(width[i], 120.0), 4.0)
		data[i * 3 + 2] = _round_far(smooth[i])
	var img := Image.create_from_data(w, h, false, Image.FORMAT_RGBF, data.to_byte_array())
	img.convert(Image.FORMAT_RGBH)
	img.set_meta("from", from)
	img.set_meta("cell", cell)
	var err := ResourceSaver.save(img, Shore.PATH % which, ResourceSaver.FLAG_COMPRESS)
	print(which, " ", w, "x", h, " ", error_string(err))


func _round_far(d: float) -> float:
	d = clampf(d, -256.0, T.SHORE_FAR)
	return snappedf(d, 1.0 if d < 420.0 else 16.0)


## The polygons' outline without the edges inside where two of them overlap.
func _outline(polys: Array) -> Array:
	var out: Array = []
	for poly in polys:
		var parts: Array = [poly]
		var i := 0
		while i < out.size():
			var both: Array = Geometry2D.merge_polygons(out[i], parts[0])
			var solid := both.filter(func(p): return not Geometry2D.is_polygon_clockwise(p))
			if solid.size() == 1:
				parts = [solid[0]]
				out.remove_at(i)
				i = 0
			else:
				i += 1
		out.append(parts[0])
	return out


## 1 for every texel whose middle is inside one of the polygons (filled line by line).
func _inside(polys: Array) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(w * h)
	var cell: float = T.SHORE_CELL
	for poly in polys:
		for y in h:
			var py := from.y + (y + 0.5) * cell
			var xs: Array = []
			for i in poly.size():
				var a: Vector2 = poly[i]
				var b: Vector2 = poly[(i + 1) % poly.size()]
				if (a.y > py) != (b.y > py):
					xs.append(a.x + (py - a.y) / (b.y - a.y) * (b.x - a.x))
			xs.sort()
			for k in range(0, xs.size() - 1, 2):
				for x in range(maxi(0, ceili((xs[k] - from.x) / cell - 0.5)), mini(w, floori((xs[k + 1] - from.x) / cell - 0.5) + 1)):
					out[y * w + x] = 1
	return out


## Distance from every texel's middle to the nearest outline: each texel by a segment remembers it, then the
## neighbours pass it on (two sweeps there and back).
func _distance(polys: Array) -> PackedFloat32Array:
	var cell: float = T.SHORE_CELL
	var a := PackedVector2Array()
	var b := PackedVector2Array()
	for poly in polys:
		for i in poly.size():
			a.append(poly[i])
			b.append(poly[(i + 1) % poly.size()])
	var best := PackedFloat32Array()
	best.resize(w * h)
	best.fill(1e9)
	var seg := PackedInt32Array()
	seg.resize(w * h)
	seg.fill(-1)
	for s in a.size():
		var steps := maxi(1, ceili(a[s].distance_to(b[s]) / cell))
		for k in steps + 1:
			var c := Vector2i(((a[s].lerp(b[s], float(k) / steps) - from) / cell).floor())
			for y in range(maxi(0, c.y - 1), mini(h, c.y + 2)):
				for x in range(maxi(0, c.x - 1), mini(w, c.x + 2)):
					var i := y * w + x
					var p := from + (Vector2(x, y) + Vector2(0.5, 0.5)) * cell
					var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p, a[s], b[s]))
					if d < best[i]:
						best[i] = d
						seg[i] = s
	var near := [Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1)]
	for pass_n in 4:
		var back := pass_n % 2 == 1
		for n in w * h:
			var i := w * h - 1 - n if back else n
			var x := i % w
			var y := i / w
			for o in near:
				var q: Vector2i = Vector2i(x, y) + (-o if back else o)
				if q.x < 0 or q.y < 0 or q.x >= w or q.y >= h:
					continue
				var s := seg[q.y * w + q.x]
				if s < 0 or s == seg[i]:
					continue
				var p := from + (Vector2(x, y) + Vector2(0.5, 0.5)) * cell
				var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p, a[s], b[s]))
				if d < best[i]:
					best[i] = d
					seg[i] = s
	return best


func _blur(v: PackedFloat32Array, step: int, stride: int) -> PackedFloat32Array:
	var out := v.duplicate()
	for i in range(step, w * h - step):
		out[i] = (v[i - step] + v[i] * 2.0 + v[i + step]) * 0.25
	return out
