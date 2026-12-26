extends SceneTree
## How long one map square takes to build. Not part of the checks.
##   godot --headless -s tests/bench_cells.gd

const IslandMap = preload("res://scripts/island_map.gd")
const Decor = preload("res://scripts/island_decor.gd")


func _initialize() -> void:
	var map = IslandMap.new("sector1")
	var decor = map.decor
	var times: Array[float] = []
	var c0 := Vector2i((map.bounds.position / Decor.CELL).floor())
	var c1 := Vector2i((map.bounds.end / Decor.CELL).floor())
	for y in range(c0.y, c1.y + 1, 4):
		for x in range(c0.x, c1.x + 1, 4):
			var t := Time.get_ticks_usec()
			decor._build(Vector2i(x, y))
			times.append((Time.get_ticks_usec() - t) / 1000.0)
	times.sort()
	var sum := 0.0
	for v in times:
		sum += v
	print("CELLS %d: avg %.2f ms, p95 %.2f, worst %.2f" % [times.size(), sum / times.size(), times[int(times.size() * 0.95)], times[-1]])
	quit()
