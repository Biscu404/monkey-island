extends RefCounted
## The hills of sector 1. Shapes come from hills_data.gd (made by tools/gen_hills.py with the pictures), so what
## looks like rock is what stops you. There are no height levels: a rocky hill is a ring of blocked ground with
## openings at the slopes, and its top is ordinary ground, drawn below everybody.

const T = preload("res://scripts/tune.gd")
const Data = preload("res://scripts/hills_data.gd")

var blocked: Array = []   # [{poly, rect}] rock
var steep: Array = []     # [{poly, rect}] slopes with their mouths, and slow strips: nothing is built here
var slow: Array = []      # [{poly, rect}] walked at T.SLOPE_PACE
var slopes: Array = []    # [{poly, rect}]
var pictures: Array = []  # [{file, at, light, hill}] in drawing order, world units
var mids := {}            # hill -> its middle, world units
var _textures := {}
var _images := {}
var _items: Array = []    # canvas items: the pictures, then their added light
var _add_material: CanvasItemMaterial


func _init() -> void:
	for name in Data.HILLS:
		var h: Dictionary = Data.HILLS[name]
		var mid: Vector2 = h.at * T.MAP_SCALE
		mids[name] = mid
		for poly in h.blocked:
			blocked.append(_entry(_moved(poly, mid)))
		for poly in h.slopes:
			var s := _moved(poly, mid)
			slopes.append(_entry(s))
			for wide in Geometry2D.offset_polygon(s, T.SLOPE_CLEAR, Geometry2D.JOIN_ROUND):
				steep.append(_entry(wide))
		for poly in h.slow:
			slow.append(_entry(_moved(poly, mid)))
			steep.append(slow.back())
		var snapped := (mid / 2.0).round() * 2.0
		for pic in h.pictures:
			pictures.append({"file": pic[0], "at": snapped + Vector2(pic[1], pic[2]), "light": false, "hill": name})
		pictures.append({"file": h.light[0], "at": snapped + Vector2(h.light[1], h.light[2]), "light": true, "hill": name})


static func _moved(poly: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in poly:
		out.append(p + by)
	return out


static func _entry(poly: PackedVector2Array) -> Dictionary:
	var rect := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		rect = rect.expand(p)
	return {"poly": poly, "rect": rect}


static func _any(list: Array, p: Vector2) -> bool:
	for e in list:
		if e.rect.has_point(p) and Geometry2D.is_point_in_polygon(p, e.poly):
			return true
	return false


func in_rock(p: Vector2) -> bool:
	return _any(blocked, p)


func is_steep(p: Vector2) -> bool:
	return _any(steep, p)


func is_slow(p: Vector2) -> bool:
	return _any(slow, p)


## No plant, rock or loose item is put here: the rock and the slopes.
func keeps_off(p: Vector2) -> bool:
	return _any(blocked, p) or _any(slopes, p) or _any(slow, p)


## Would an oval patch this size lie over any of them? Tall grass spreads well past its own middle.
func touches(p: Vector2, rx: float, ry: float) -> bool:
	var area := Rect2(p - Vector2(rx, ry), Vector2(rx, ry) * 2.0)
	var oval := PackedVector2Array()
	for i in 16:
		oval.append(p + Vector2(cos(i * TAU / 16.0) * rx, sin(i * TAU / 16.0) * ry))
	for list in [blocked, slopes, slow]:
		for e in list:
			if e.rect.intersects(area) and not Geometry2D.intersect_polygons(oval, e.poly).is_empty():
				return true
	return false


## Frees the canvas items; the map calls it when it goes.
func free_items() -> void:
	for rid in _items:
		RenderingServer.free_rid(rid)
	_items.clear()


func _texture(file: String) -> Texture2D:
	if not _textures.has(file):
		_textures[file] = load("res://art/hills/" + file)
	return _textures[file]


## Draws the hills over the ground and under everything else. `colour_at` gives the plain ground colour, which
## the light is tinted with.
func draw(ci: CanvasItem, view: Rect2, colour_at: Callable) -> void:
	if _items.is_empty():
		_add_material = CanvasItemMaterial.new()
		_add_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		for i in 2:
			var rid := RenderingServer.canvas_item_create()
			RenderingServer.canvas_item_set_draw_behind_parent(rid, true)
			RenderingServer.canvas_item_set_default_texture_filter(rid, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_NEAREST)
			_items.append(rid)
		RenderingServer.canvas_item_set_material(_items[1], _add_material.get_rid())
	for i in 2:
		RenderingServer.canvas_item_set_parent(_items[i], ci.get_canvas_item())
		RenderingServer.canvas_item_set_draw_index(_items[i], i + 1)   # over the ground mesh (0)
		RenderingServer.canvas_item_clear(_items[i])
	for pic in pictures:
		var tex := _texture(pic.file)
		var rect := Rect2(pic.at, tex.get_size() * 2.0)
		if not rect.intersects(view):
			continue
		var tint := Color.WHITE
		if pic.light:
			var c: Color = colour_at.call(mids[pic.hill])
			tint = Color(c.r * Data.LIGHT_GAIN, c.g * Data.LIGHT_GAIN, c.b * Data.LIGHT_GAIN)
		RenderingServer.canvas_item_add_texture_rect(_items[1 if pic.light else 0], rect, tex.get_rid(), false, tint)


## The soft hill's light at `p`, added to the plain ground colour `c`, so tree feet match the ground they stand on.
func hill_light(p: Vector2, c: Color, colour_at: Callable) -> Color:
	for pic in pictures:
		if Data.HILLS[pic.hill].kind != "soft":
			continue
		if not _images.has(pic.file):
			_images[pic.file] = _texture(pic.file).get_image()
		var img: Image = _images[pic.file]
		var at := Vector2i(((p - pic.at) / 2.0).floor())
		if at.x < 0 or at.y < 0 or at.x >= img.get_width() or at.y >= img.get_height():
			continue
		var px := img.get_pixelv(at)
		if pic.light:
			var base: Color = colour_at.call(mids[pic.hill])
			c += Color(px.r * base.r, px.g * base.g, px.b * base.b, 0.0) * (Data.LIGHT_GAIN * px.a)
		else:
			c = c.lerp(Color(px.r, px.g, px.b, c.a), px.a)
	return c


## Plain shapes for the zoomed-out map.
func draw_overview(ci: CanvasItem) -> void:
	for name in Data.HILLS:
		var h: Dictionary = Data.HILLS[name]
		var mid: Vector2 = mids[name]
		match h.kind:
			"rock":
				for poly in h.blocked:
					ci.draw_colored_polygon(_moved(poly, mid), Color("8a5a45") if name == "table_rock" else Color("77796c"))
				for poly in h.top:
					ci.draw_colored_polygon(_moved(poly, mid), Color(1, 1, 0.85, 0.18))
			"soft":
				ci.draw_set_transform(mid, 0.0, Vector2(1.0, 0.66))
				ci.draw_circle(Vector2(-90, -90), 520.0, Color(1, 1, 0.8, 0.16))
				ci.draw_set_transform(Vector2.ZERO)
			"bank":
				for poly in h.slow:
					ci.draw_colored_polygon(_moved(poly, mid), Color("7a5a3a"))


## A spot near `p` to stand or lie on: open, and neither rock nor steep.
static func free_spot(map, p: Vector2) -> Vector2:
	var ok := func(q: Vector2) -> bool: return map.walkable(q) and not map.steep(q)
	if ok.call(p):
		return p
	for ring in range(1, 80):
		for k in 16:
			var q: Vector2 = p + Vector2.from_angle(TAU * k / 16.0) * 30.0 * ring
			if ok.call(q):
				return q
	return p


## A save from before the hills, once: whoever and whatever now lies in rock or on a slope goes to free ground,
## and what was built there is taken down with its materials beside it. Everything elsewhere stays as it was.
static func migrate(w) -> void:
	var map = w.map
	if map.hills == null:
		return
	var h = map.hills
	var bad := func(q: Vector2) -> bool: return h.in_rock(q) or h.is_steep(q)
	for b in w.S.builds.duplicate():
		if not bad.call(b.pos):
			continue
		var at := free_spot(map, b.pos)
		var cost: Dictionary = b.get("cost", w.Craft.parts(w, b.kind))
		for k in cost:
			for n in int(cost[k]) - (0 if b.done else int(b.get("need", {}).get(k, 0))):
				w._drop_at(at, w._new_item(k))
		if not b.done and w.points.has(b.owner):
			w.points[b.owner] += int(b.get("paid", 0))
		for it in b.get("items", []):   # a stockpile's pieces
			w._drop_at(at, it)
		if b.kind == w.Chickens.PEN:
			w.Chickens.broken(w, b)
		w.S.builds.erase(b)
	for st in w.S.stashes.duplicate():
		if not bad.call(st.pos):
			continue
		var at := free_spot(map, st.pos)
		for it in st.items:
			w._drop_at(at, it)
		var cost: Dictionary = w.Craft.parts(w, st.get("kind", "leaf_stash"))
		for k in cost:
			for n in int(cost[k]):
				w._drop_at(at, w._new_item(k))
		w.S.stashes.erase(st)
	w.S.alarms = w.S.alarms.filter(func(a): return not (a.has("pos") and bad.call(a.pos)))
	var things: Array = w.S.players.values()
	for key in ["ground", "corpses", "plants", "holes", "earth", "graves", "loose"]:
		things += w.S.get(key, [])
	for home in w.S.homes.values():
		things += home.get("a", [])
	for e in things:
		if e.has("pos") and bad.call(e.pos):
			e.pos = free_spot(map, e.pos)
