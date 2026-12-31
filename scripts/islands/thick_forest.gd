extends RefCounted
## "Thick everywhere": in the Old Forest and The Pines of sector 1 all land is forest, not just the old outlines,
## except burnt ground, drawn sand, mountains and the room round a start. zones.gd and island_decor.gd ask here.
## Worked out once at the start on a coarse grid and only read after that (map squares are built on threads).

const Areas := preload("res://scripts/islands/areas.gd")

const AREAS := ["Old Forest", "The Pines"]
const CELL := 80.0                 # world units across one grid cell
const HEART_DEPTH := 200.0         # further inside the joined forest than this, trunks stand closer
const CLEARINGS_TURNED := 0.35     # this share of the clearings has grown over
const YOUNG_MEDIUM := 0.9          # medium trees in a young patch (the island's usual young patch has 0.4)

var _from := Vector2.ZERO
var _w := 0
var _h := 0
var _thick := PackedByteArray()    # 1: thickened forest
var _depth := PackedFloat32Array() # how far inside the joined forest (thickened, patches and groves), world units


func _init(zones, map) -> void:
	var box := _box(map.scale)
	_from = box.position
	_w = ceili(box.size.x / CELL)
	_h = ceili(box.size.y / CELL)
	_thick.resize(_w * _h)
	_depth.resize(_w * _h)
	var ridges: Array = map.D.RIDGES.map(func(f): return map._entry(map._poly(f)))
	var meadows: Array = (map.D.GRASS + map.D.MEADOW).map(func(f): return map._entry(map._poly(f)))
	var land: Array = map.land
	for y in _h:
		for x in _w:
			var p := _from + Vector2(x + 0.5, y + 0.5) * CELL
			var old: bool = zones.forest_at(p) > 0 or zones.in_grove(p)
			var here: bool = zones.area(p) in AREAS
			if not (old or here) or not _on(map, land, p) or _on(map, ridges, p):
				continue
			var thick: bool = here and map.inside(p) and not zones.burnt(p) and not zones.spawns_near(p) \
					and (old or _on(map, meadows, p) or not zones.shown_sand(p))
			_thick[y * _w + x] = int(thick)
			if thick or old:
				_depth[y * _w + x] = INF
	_measure()


func _on(map, polys: Array, p: Vector2) -> bool:
	for e in polys:
		if map._in(e, p):
			return true
	return false


func has(p: Vector2) -> bool:
	var i := _at(p)
	return i >= 0 and _thick[i] == 1


## For a place `has` says yes to.
func depth(p: Vector2) -> float:
	return _depth[_at(p)]


func _at(p: Vector2) -> int:
	var x := floori((p.x - _from.x) / CELL)
	var y := floori((p.y - _from.y) / CELL)
	return y * _w + x if x >= 0 and y >= 0 and x < _w and y < _h else -1


## The box round the two areas, a margin wider so that forest running past it is not taken for an edge.
func _box(scale: float) -> Rect2:
	var box := Rect2()
	var first := true
	for y in Areas.ROWS.size():
		for x in Areas.ROWS[y].length():
			var i: int = Areas.ROWS[y].unicode_at(x) - 97
			if i >= 0 and Areas.NAMES[i] in AREAS:
				var cell := Rect2((Areas.ORIGIN + Vector2(x, y) * Areas.PIXEL) * scale, Vector2.ONE * Areas.PIXEL * scale)
				box = cell if first else box.merge(cell)
				first = false
	return box.grow(600.0)


## Distance to the nearest cell that is no forest, in two sweeps.
func _measure() -> void:
	var diagonal := CELL * sqrt(2.0)
	for back in [false, true]:
		var d := -1 if back else 1
		for n in _w * _h:
			var i := _w * _h - 1 - n if back else n
			if _depth[i] == 0.0:
				continue
			var x := i % _w
			var y := i / _w
			var best := _depth[i]
			var px := x - d
			var py := y - d
			if px >= 0 and px < _w:
				best = minf(best, _depth[i - d] + CELL)
			if py >= 0 and py < _h:
				best = minf(best, _depth[i - d * _w] + CELL)
				if px >= 0 and px < _w:
					best = minf(best, _depth[i - d * _w - d] + diagonal)
				if x + d >= 0 and x + d < _w:
					best = minf(best, _depth[i - d * _w + d] + diagonal)
			_depth[i] = best
