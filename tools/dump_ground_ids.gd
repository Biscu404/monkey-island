extends SceneTree
## Writes the raw ground picture (which ground, how light) that gen_ground_ids.py finishes.
##   godot --headless -s tools/dump_ground_ids.gd -- raw.png
const World = preload("res://scripts/world.gd")
const Areas = preload("res://scripts/islands/areas.gd")
func _initialize() -> void:
	_go()
func _go() -> void:
	var w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "sector1"
	w.save_path = "user://shots.save"
	root.add_child(w)
	w.set_physics_process(false)
	await process_frame
	var map = w.map
	raw(map).save_png(OS.get_cmdline_user_args()[0])
	print("ok")
	quit()


## Which ground and how much light on every plan pixel, red 255 = water. tests/ground_checks.gd builds it too.
static func raw(map) -> Image:
	var W: int = Areas.ROWS[0].length()
	var H: int = Areas.ROWS.size()
	var gm := Image.create(W, H, false, Image.FORMAT_RGB8)
	for y in H:
		for x in W:
			var p: Vector2 = (Areas.ORIGIN + Vector2(x + 0.5, y + 0.5) * 40.0) * map.scale
			var g: String = map.decor.ground_at(p)
			var light: float = map.zones.part(p).get("light", 1.0) * (0.8 if g == "forest" else 1.0)
			var id: int = map.zones._near[y * W + x] + 1
			if g == "": id = 255
			elif g == "sand":
				id = 0
				light = 1.0
			elif map.zones.burnt(p):
				id = 12
				light = 0.8 if g == "forest" else 1.0
			gm.set_pixel(x, y, Color8(id, roundi(light * 200.0), 0))
	return gm
