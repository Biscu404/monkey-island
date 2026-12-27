extends SceneTree
## Is zones.ground(p), which tree feet blend into, the colour ground.gdshader draws? 200 places, half at borders,
## with the small tufts and chips switched off (a foot covers them). Needs a window, so not part of the checks.
##   godot --screen 0 -s tests/ground_look.gd

const IslandMap = preload("res://scripts/island_map.gd")
const PLACES := 200

var spots: Array[Vector2] = []
var map


class Dots extends Node2D:
	var spots: Array[Vector2] = []

	func _draw() -> void:
		var mark := Color(1, 1, 1, 254.0 / 255.0)
		for i in spots.size():
			var p := spots[i]
			draw_set_transform(Vector2(i, 0) - p)   # the shader still sees the world place
			draw_rect(Rect2(p, Vector2.ONE), mark)


func _initialize() -> void:
	_go()


func _go() -> void:
	map = IslandMap.new("sector1")
	var z = map.zones
	var around: Image = (load("res://art/map/ground_around.png") as Texture2D).get_image()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var borders := 0
	var insides := 0
	while spots.size() < PLACES:
		var at := Vector2i(rng.randi_range(0, around.get_width() - 1), rng.randi_range(0, around.get_height() - 1))
		var p: Vector2 = ((z.Areas.ORIGIN + (Vector2(at) + Vector2(rng.randf(), rng.randf())) * z.TEX_PIXEL) * map.scale / 2.0).floor() * 2.0
		if not map.walkable(p):
			continue
		if around.get_pixelv(at).g8 <= 200:
			if borders >= PLACES / 2:
				continue
			borders += 1
		else:
			if insides >= PLACES / 2:
				continue
			insides += 1
		spots.append(p)

	var view := SubViewport.new()
	view.size = Vector2i(PLACES, 1)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var mat := ShaderMaterial.new()
	mat.shader = load("res://scripts/ground.gdshader")
	for pic in ["ids", "around", "noise", "shapes", "marks"]:
		mat.set_shader_parameter(pic, load("res://art/map/ground_%s.png" % pic))
	var marks: Image = (load("res://art/map/ground_marks.png") as Texture2D).get_image()
	marks.convert(Image.FORMAT_RGB8)
	for y in marks.get_height():
		for x in marks.get_width():
			marks.set_pixel(x, y, Color8(128, 128, marks.get_pixel(x, y).b8))
	mat.set_shader_parameter("marks", ImageTexture.create_from_image(marks))
	mat.set_shader_parameter("origin", z.Areas.ORIGIN * map.scale)
	mat.set_shader_parameter("texel", z.TEX_PIXEL * map.scale)
	var dots := Dots.new()
	dots.spots = spots
	dots.material = mat
	view.add_child(dots)
	root.add_child(view)
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var drawn := view.get_texture().get_image()

	var worst := 0
	var bad := 0
	for i in spots.size():
		var a := drawn.get_pixel(i, 0)
		var b: Color = z.ground(spots[i])
		var off := maxi(absi(a.r8 - b.r8), maxi(absi(a.g8 - b.g8), absi(a.b8 - b.b8)))
		worst = maxi(worst, off)
		bad += int(off > 6)
	print("%s  %d places (%d at borders): %d more than 6 of 255 off, worst %d" % ["PASS" if bad == 0 else "FAIL", PLACES, borders, bad, worst])
	quit(0 if bad == 0 else 1)
