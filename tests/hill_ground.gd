extends SceneTree
## Pictures of the real ground with the hills on it (drawn the way the game should), one picture pixel = one art pixel, for looking at hill art.
## Layers: ground (terrain), low (patches, shade, small plants), and every tree on its own. Not part of the checks.
##   godot --screen 0 -s tests/hill_ground.gd -- --out=C:/folder

const IslandMap = preload("res://scripts/island_map.gd")
const T = preload("res://scripts/tune.gd")
const Hills = preload("res://scripts/hills_data.gd")
## name, middle in plan units, size in art pixels
const PLACES := [
	["table", Vector2(10560, 12100), Vector2i(3000, 1800)],
	["soft", Vector2(7200, 11250), Vector2i(1500, 1100)],
	["rocky", Vector2(5750, 11850), Vector2i(1400, 1100)],
]
var map


class Stub:
	func draw_ground(_ci, _view) -> void:
		pass


func _initialize() -> void:
	_go()


func _shot(size: Vector2i, at: Vector2, clear: bool, how: Callable) -> Image:
	var vp := SubViewport.new()
	vp.size = size
	vp.transparent_bg = clear
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var n := Node2D.new()
	n.scale = Vector2(0.5, 0.5)
	n.position = -at * 0.5
	n.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	n.draw.connect(func(): how.call(n))
	vp.add_child(n)
	if not clear:
		_hills(n)
	root.add_child(vp)
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	return img


## The hills over the ground: their pictures, then their light, added on top in the ground's own colour.
func _hills(n: Node2D) -> void:
	for name in Hills.HILLS:
		var h: Dictionary = Hills.HILLS[name]
		var mid: Vector2 = (h.at * T.MAP_SCALE / 2.0).round() * 2.0
		for p in h.pictures + [h.light]:
			var s := Sprite2D.new()
			s.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://art/hills/" + p[0])))
			s.centered = false
			s.scale = Vector2(2, 2)
			s.position = mid + Vector2(p[1], p[2])
			if p == h.light:
				var c: Color = map.ground_colour(mid)
				s.material = CanvasItemMaterial.new()
				s.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
				s.modulate = Color(c.r * Hills.LIGHT_GAIN, c.g * Hills.LIGHT_GAIN, c.b * Hills.LIGHT_GAIN)
			n.add_child(s)


func _go() -> void:
	var out := "user://"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	map = IslandMap.get_map("sector1")
	for name in Hills.HILLS:                                   # scenery keeps off the rock and the slopes, as in the game
		var h: Dictionary = Hills.HILLS[name]
		for poly in h.blocked + h.slopes:
			var moved := PackedVector2Array()
			for p in poly:
				moved.append(p + h.at * T.MAP_SCALE)
			map.blocks.append(map._entry(moved))
	var info := {}
	for place in PLACES:
		var size: Vector2i = place[2]
		var at: Vector2 = ((place[1] * T.MAP_SCALE - Vector2(size)) / 4.0).round() * 4.0   # top left, on the grain
		var view := Rect2(at, Vector2(size) * 2.0)
		var decor = map.decor
		for y in range(int(floor(view.position.y / 1024.0)) - 1, int(view.end.y / 1024.0) + 2):
			for x in range(int(floor(view.position.x / 1024.0)) - 1, int(view.end.x / 1024.0) + 2):
				decor.cell(Vector2i(x, y))
		map.decor = Stub.new()
		(await _shot(size, at, false, func(n): map.draw(n, view, 0.0))).save_png("%s/%s_ground.png" % [out, place[0]])
		map.decor = decor
		(await _shot(size, at, true, func(n): decor.draw_ground(n, view))).save_png("%s/%s_low.png" % [out, place[0]])
		var things: Array = []
		decor.gather(view, things)
		var list: Array = []
		for th in things:
			var t: Array = th[2]
			var foot: Vector2 = t[0]
			var box := Vector2i(280, 320)
			var corner := foot - Vector2(280, 580)
			corner = (corner / 2.0).round() * 2.0
			var img: Image = await _shot(box, corner, true, func(n):
				if th[1] == "trunk":
					decor.draw_trunk(n, t, Vector2.INF)
				elif th[1] == "young":
					decor.draw_young(n, t, Vector2.INF)
				else:
					decor.draw_wild_palm(n, t, 0.0))
			var used := img.get_used_rect()
			if used.size.x == 0:
				continue
			img = img.get_region(used)
			var name := "%s_tree_%d.png" % [place[0], list.size()]
			img.save_png("%s/%s" % [out, name])
			var tl := (corner - at) / 2.0 + Vector2(used.position)
			list.append([name, tl.x, tl.y, (foot.x - at.x) / 2.0, (foot.y - at.y) / 2.0, th[1]])
		# the leaf roof of the big trees
		(await _shot(size, at, true, func(n): decor.draw_canopy(n, view.grow(500.0)))).save_png("%s/%s_roof.png" % [out, place[0]])
		var spawns: Array = []
		for s in map.spawns:
			spawns.append([(s.x - at.x) / 2.0, (s.y - at.y) / 2.0])
		info[place[0]] = {"at": [at.x, at.y], "size": [size.x, size.y], "trees": list, "spawns": spawns}
		print(place[0], " trees ", list.size())
	var f := FileAccess.open("%s/info.json" % out, FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	quit()
