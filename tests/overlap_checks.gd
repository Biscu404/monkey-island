extends RefCounted
## Fallen logs, trunks, boulders and the big scenery pieces never lie across one another. Run by selftest.gd.

const Map = preload("res://scripts/island_map.gd")
const Trees = preload("res://scripts/tree_art.gd")
const Scenery = preload("res://scripts/scenery.gd")

var t


func run(tree) -> void:
	t = tree
	for id in ["small", "sector1", "big"]:
		var map = Map.get_map(id)
		var found := overlaps(map, _squares(map, id == "small"))
		t.check(found.is_empty(), "overlap: nothing lies across anything on %s %s" % [id, str(found)])


## The squares looked at: all of a small island, else 3x3 blocks round the first spawn logs and on an even spread
## (building every square of a big island takes many minutes).
static func _squares(map, all: bool) -> Array:
	var decor = map.decor
	var c0: Vector2i = decor._cell_of(map.bounds.position)
	var c1: Vector2i = decor._cell_of(map.bounds.end)
	var out := {}
	if all:
		for y in range(c0.y, c1.y + 1):
			for x in range(c0.x, c1.x + 1):
				out[Vector2i(x, y)] = true
		return out.keys()
	var middles: Array = decor.spawn_logs().slice(0, 4).map(func(e): return decor._cell_of(e[0]))
	for i in range(1, 4):
		for j in range(1, 4):
			middles.append(decor._cell_of(map.bounds.position + map.bounds.size * Vector2(i, j) / 4.0))
	for m in middles:
		for y in range(-1, 2):
			for x in range(-1, 2):
				out[m + Vector2i(x, y)] = true
	return out.keys()


## {"kind/kind": how many pairs, and one place} in these squares.
static func overlaps(map, squares: Array) -> Dictionary:
	var decor = map.decor
	var out := {}
	var shapes: Array = []
	for k in squares:
		shapes.append_array(decor.shapes_in(decor.cell(k)))
	var buckets := {}
	for s in shapes:
		var a := Vector2i((s.box.position / 256.0).floor())
		var b := Vector2i((s.box.end / 256.0).floor())
		for by in range(a.y, b.y + 1):
			for bx in range(a.x, b.x + 1):
				for o in buckets.get_or_add(Vector2i(bx, by), []):
					var first := Vector2i((s.box.intersection(o.box).position / 256.0).floor())
					if first == Vector2i(bx, by) and decor.conflict(s, o):
						var k: String = "%s/%s" % ([s.kind, o.kind] if s.kind < o.kind else [o.kind, s.kind])
						var e: Array = out.get_or_add(k, [0, s.a.round()])
						e[0] += 1
				buckets[Vector2i(bx, by)].append(s)
	return out
