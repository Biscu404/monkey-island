extends RefCounted
## The bots' walk grid (32-unit cells) and A* over it. A cell is solid when map.walkable says its middle is.
## Built once, the first time there is a bot; the cells round a change are looked at again when a wall or a bridge
## is built or broken, or a small tree is cut or grows back.

const T = preload("res://scripts/tune.gd")

const AROUND := [Vector2(12, 0), Vector2(-12, 0), Vector2(0, 12), Vector2(0, -12), Vector2(11, 11), Vector2(-11, 11), Vector2(11, -11), Vector2(-11, -11)]

var map
var grid := AStarGrid2D.new()
var lo := Vector2i.ZERO         # the grid's first cell
var size := Vector2i.ZERO
var _label := PackedInt32Array()   # which connected piece each cell is in, -1 solid
var _labels_old := true
var builds := 0                 # how many times labels were worked out (for tests)
var lazy := false               # a wide island: only land and water are known at first, trunks when walked
var _known := PackedByteArray() # lazy: cells that have had the full look


func _init(map_) -> void:
	map = map_
	lo = Vector2i((map.bounds.position / T.BOT_CELL).floor())
	var hi := Vector2i((map.bounds.end / T.BOT_CELL).ceil())
	if not map.sector.is_empty():   # nothing outside the line can be walked: no grid for it
		var box := Rect2(map.sector[0], Vector2.ZERO)
		for v in map.sector:
			box = box.expand(v)
		box = box.intersection(map.bounds)
		lo = Vector2i((box.position / T.BOT_CELL).floor())
		hi = Vector2i((box.end / T.BOT_CELL).ceil())
	size = hi - lo
	lazy = size.x * size.y > T.BOT_LAZY_CELLS
	grid.region = Rect2i(lo, size)
	grid.cell_size = Vector2(T.BOT_CELL, T.BOT_CELL)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	if lazy:   # land and water only, looked at once for each block of four cells
		_known.resize(size.x * size.y)
		for y in range(0, size.y, 2):
			for x in range(0, size.x, 2):
				if not map.open_ground(Vector2(lo + Vector2i(x + 1, y + 1)) * T.BOT_CELL):
					grid.fill_solid_region(Rect2i(lo + Vector2i(x, y), Vector2i(2, 2)).intersection(grid.region))
		_relabel()   # a second or two now, rather than a freeze the first time a bot asks for a route
		return
	for y in size.y:
		for x in size.x:
			_check(lo + Vector2i(x, y))


func cell_of(p: Vector2) -> Vector2i:
	return Vector2i((p / T.BOT_CELL).floor()).clamp(lo, lo + size - Vector2i.ONE)


func centre(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.5)) * T.BOT_CELL


## Solid when the middle cannot be stood on, or a trunk or wall comes near any part of the cell: a walk goes from
## middle to middle, and a trunk between two open middles would snag it. Trunks and walls are cheap to ask about.
func _check(c: Vector2i) -> void:
	var at := centre(c)
	var solid: bool = not map.walkable(at)
	if not solid:
		for off in AROUND:
			if map.decor.blocked(at + off) or map.walled(at + off):
				solid = true
				break
	grid.set_point_solid(c, solid)


## Lazy grid: the full look at a cell, once. True when that closed a cell that was open.
func _verify(c: Vector2i) -> bool:
	var k: int = (c.y - lo.y) * size.x + (c.x - lo.x)
	if _known[k] == 1:
		return false
	_known[k] = 1
	var was := grid.is_point_solid(c)
	_check(c)
	return grid.is_point_solid(c) and not was


## Look again at every cell within `radius` of `pos` (a wall, a bridge or a tree changed there).
func changed(pos: Vector2, radius := 72.0) -> void:
	var a := cell_of(pos - Vector2(radius, radius))
	var b := cell_of(pos + Vector2(radius, radius))
	var opened := false
	for y in range(a.y, b.y + 1):
		for x in range(a.x, b.x + 1):
			var c := Vector2i(x, y)
			if not grid.region.has_point(c):
				continue
			var was := grid.is_point_solid(c)
			_check(c)
			opened = opened or (was and not grid.is_point_solid(c))
	if opened or not lazy:   # relabelling a wide island takes a second: only when something opened
		_labels_old = true


func _relabel() -> void:
	_labels_old = false
	builds += 1
	_label.resize(size.x * size.y)
	_label.fill(-1)
	var next := 0
	for i in _label.size():
		var c := lo + Vector2i(i % size.x, i / size.x)
		if _label[i] >= 0 or grid.is_point_solid(c):
			continue
		_label[i] = next
		var open: Array[Vector2i] = [c]
		while not open.is_empty():
			var at: Vector2i = open.pop_back()
			for d in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
				var n: Vector2i = at + d
				if not grid.region.has_point(n) or grid.is_point_solid(n):
					continue
				var k: int = (n.y - lo.y) * size.x + (n.x - lo.x)
				if _label[k] < 0:
					_label[k] = next
					open.append(n)
		next += 1


func piece(c: Vector2i) -> int:
	if _labels_old:
		_relabel()
	return _label[(c.y - lo.y) * size.x + (c.x - lo.x)]


## The nearest open cell to `p`, within a few cells, or Vector2i.MAX.
func open_cell(p: Vector2, reach := 6) -> Vector2i:
	var c := cell_of(p)
	if lazy:
		_verify(c)
	if not grid.is_point_solid(c):
		return c
	var best := Vector2i.MAX
	var bd := INF
	for r in range(1, reach + 1):
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				if maxi(absi(x), absi(y)) != r:
					continue
				var n := c + Vector2i(x, y)
				if lazy and grid.region.has_point(n):
					_verify(n)
				if grid.region.has_point(n) and not grid.is_point_solid(n):
					var d := centre(n).distance_squared_to(p)
					if d < bd:
						bd = d
						best = n
		if best != Vector2i.MAX:
			return best
	return best


## Points to walk through from `from` to `to`, the last one `to` itself (or the nearest open cell to it).
## Empty when there is no way: nothing is searched when the two are on different pieces of ground.
func path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var a := open_cell(from)
	var b := open_cell(to)
	if a == Vector2i.MAX or b == Vector2i.MAX or piece(a) != piece(b):
		return PackedVector2Array()
	var ids := grid.get_id_path(a, b)
	if lazy:   # look properly at what it goes through, and go round anything found
		for attempt in 40:
			var closed := false
			for c in ids:
				closed = _verify(c) or closed
			if not closed:
				break
			ids = grid.get_id_path(a, b)
		if ids.is_empty():
			return PackedVector2Array()
	var out := PackedVector2Array()
	for i in range(1, ids.size()):
		out.append(centre(ids[i]))
	if map.walkable(to):
		if out.is_empty():
			out.append(to)
		else:
			out[out.size() - 1] = to
	elif out.is_empty():
		out.append(centre(b))
	return out


## Is there any way from one to the other?
func reachable(from: Vector2, to: Vector2) -> bool:
	var a := open_cell(from)
	var b := open_cell(to)
	return a != Vector2i.MAX and b != Vector2i.MAX and piece(a) == piece(b)
