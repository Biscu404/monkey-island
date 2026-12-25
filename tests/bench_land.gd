extends SceneTree
## What it costs to work out one square of land and one piece of ground picture, over a whole island.
## Not part of the checks. No window needed:
##   godot --headless -s tests/bench_land.gd -- --island=sector1

const IslandMap = preload("res://scripts/island_map.gd")


func _initialize() -> void:
	var island := "sector1"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--island="):
			island = a.get_slice("=", 1)
	var t := Time.get_ticks_usec()
	var map = IslandMap.get_map(island)
	print("LAND %s: map made in %.0f ms" % [island, (Time.get_ticks_usec() - t) / 1000.0])
	var area: Rect2 = map.bounds
	if not map.sector.is_empty():
		area = Rect2(map.sector[0], Vector2.ZERO)
		for p in map.sector:
			area = area.expand(p)
	var squares: Array = []
	var pieces: Array = []
	_over(area, map.decor.CELL, func(k): squares.append(_ms(func(): map.decor.cell(k))))
	t = Time.get_ticks_usec()
	map._build_layers()
	print("LAND %s: ground layers %.1f ms (once)" % [island, (Time.get_ticks_usec() - t) / 1000.0])
	_over(area, map.CHUNK, func(k): pieces.append(_ms(func(): map._chunk_mesh(k))))
	_report(island + " squares of land", squares)
	_report(island + " pieces of ground picture", pieces)
	quit()


func _over(area: Rect2, size: float, f: Callable) -> void:
	for y in range(floori(area.position.y / size), ceili(area.end.y / size)):
		for x in range(floori(area.position.x / size), ceili(area.end.x / size)):
			f.call(Vector2i(x, y))


func _ms(f: Callable) -> float:
	var t := Time.get_ticks_usec()
	f.call()
	return (Time.get_ticks_usec() - t) / 1000.0


func _report(what: String, ms: Array) -> void:
	ms.sort()
	var sum := 0.0
	for v in ms:
		sum += v
	print("LAND %s: %d, avg %.1f ms, median %.1f, p95 %.1f, worst %.1f, together %.0f ms" % [
		what, ms.size(), sum / ms.size(), ms[ms.size() / 2], ms[int(ms.size() * 0.95)], ms[-1], sum])
