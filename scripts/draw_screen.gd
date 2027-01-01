extends Control
## The drawing screen: your map or a sign's plank on a wooden board, pen, eraser, three sizes, hold to wipe.
## It paints at once on this computer and tells the host each line; the host has the real picture (drawing.gd).

const Keys = preload("res://scripts/keys.gd")
const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const Flag = preload("res://scripts/flag.gd")
const Graves = preload("res://scripts/graves.gd")

const FRAME := preload("res://art/ui/draw_frame.png")
const PAPER := preload("res://art/ui/map_paper.png")
const PLANK := preload("res://art/ui/sign_board.png")
const DARK := Color("221e1a")
const WOOD := Color("967650")
const WOOD_LIGHT := Color("c4a674")
const WOOD_DARK := Color("54402a")
const CREAM := Color("fdf6e3")

var world
var drawing
var key := ""
var picture             # this screen's copy
var can_write := false
var left := 0           # what the pen in hand can still draw
var dye := 0
var note := ""
var palette := false
var origin := Vector2.ZERO  # upper left in picture pixels, independent of window size
var zoom_index := 0
var panning := false
var pan_start := Vector2.ZERO
var map_brush := 4
var sign_brush := 2
var erasing := false
var brush: int = T.PEN_SIZES[1]
var _ink: Image
var _ink_tex: ImageTexture
var _last := Vector2i(-1, -1)   # the pixel the drag was on, x < 0 = not drawing
var _rubbing := false           # this drag erases (eraser chosen, or the right button)
var _wipe_held := -1.0
var cut_line := PackedVector2Array()   # the line being dragged with the snips, in picture pixels
var _falls: Array = []  # what letting go would cut away
var _corner := 0        # how many points stay put while Shift pulls a straight piece
var straight := false   # a phone's Shift: the switch beside a flag's cut
var _touches := {}      # a phone: finger -> where it is, in this control's units
var _two := false       # two fingers were down: nothing draws until all have lifted
var _pending := Vector2.INF   # a finger that may still turn out to be the first of two
var _apart := 0.0


## How much bigger the buttons and letters are: 1 on a PC.
func _k() -> float:
	return 1.5 if world != null and world.touch != null else 1.0


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_force_pass_scroll_events = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false


func is_map() -> bool:
	return key.begins_with("map:")


func is_cloth() -> bool:
	return key.begins_with("cloth:")


func is_grave() -> bool:
	return key.begins_with("grave:")


## Under a grave's board: who lies there and how long they lived. Nobody can change it.
func _epitaph() -> String:
	for b in world.S.get("builds", []):
		if b.kind == "grave_marker" and key == "grave:%d" % b.cloth:
			var g: Dictionary = Graves.grave_of(world, b)
			if g.is_empty():
				return ""
			if g.days <= 0:
				return g.name
			return "%s, %d day%s" % [g.name, g.days, "" if g.days == 1 else "s"]
	return ""


## Snips in hand at a flag you may change.
func cutting() -> bool:
	return is_cloth() and can_write and dye == 0


func drop_cut() -> void:
	cut_line = PackedVector2Array()
	_falls = []
	queue_redraw()


## The whole picture from the host: on opening, after a wipe, and when what you may do changes.
func show_picture(of: String, pic, write: bool, pen_left: int, pen_dye: int, msg: String, colours: bool) -> void:
	var opening := not visible or key != of
	if opening:
		erasing = false
		world._release_combat()
		world._close_crafting()
		zoom_index = 0
		origin = Vector2.ZERO
	panning = false
	key = of
	palette = colours
	brush = map_brush if is_map() else sign_brush
	picture = pic
	can_write = write
	left = pen_left
	if opening or not palette or dye == 0:
		dye = pen_dye
	note = msg
	_last = Vector2i(-1, -1)
	_wipe_held = -1.0
	drop_cut()
	_touches.clear()
	_two = false
	_pending = Vector2.INF
	_ink = Image.create_empty(pic.wide, pic.high, false, Image.FORMAT_RGBA8)
	for i in pic.pix.size():
		if pic.pix[i] != 0 or is_cloth():
			_put(i)
	_ink_tex = ImageTexture.create_from_image(_ink)
	show()
	queue_redraw()


func close() -> void:
	hide()
	drawing.send_close()


func _put(i: int) -> void:
	if is_cloth():
		_ink.set_pixel(i % picture.wide, i / picture.wide, Flag.colour(picture, i))
		return
	var v: int = picture.pix[i]
	if v == T.CLOTH_CUT:
		_ink.set_pixel(i % picture.wide, i / picture.wide, Color.TRANSPARENT)
		return
	var col: Color = Color.TRANSPARENT if v == 0 else T.DYES[mini(v, T.DYES.size()) - 1].color
	if is_map() and v > 0 and v <= T.MAP_COLOURS.size():
		col = T.MAP_COLOURS[v - 1][1]
	_ink.set_pixel(i % picture.wide, i / picture.wide, col)


func _apply(changed: Array) -> void:
	if changed.is_empty():
		return
	for i in changed:
		_put(i)
	_ink_tex.update(_ink)
	queue_redraw()


## A line someone else drew on the picture you are looking at.
func other_stroke(a: Vector2i, b: Vector2i, wide: int, value: int, budget: int) -> void:
	if not visible:
		return
	var changed: Array = []
	picture.stroke(a, b, wide, value, budget, changed)
	_apply(changed)


func _line(a: Vector2i, b: Vector2i) -> void:
	var erase := _rubbing
	var changed: Array = []
	left -= picture.stroke(a, b, brush * T.ERASER_MULT if erase else brush, 0 if erase else dye, left, changed)
	_apply(changed)
	if not changed.is_empty():
		drawing.send_stroke(a, b, brush, erase, dye if is_map() else 1)


# --- where things are -----------------------------------------------------------------

## Screen pixels for one picture pixel: whole numbers, so the pixel art stays crisp.
func _zoom() -> int:
	return maxi(2, int(minf((size.x * 0.9 - 40.0) / picture.wide, (size.y - 300.0) / picture.high)))


func _level() -> int:
	return T.MAP_ZOOM[zoom_index]


func _span() -> Vector2:
	return Vector2(T.MAP_PIXELS) / _level()


func _move_to(point: Vector2) -> void:
	origin = point.clamp(Vector2.ZERO, Vector2(T.MAP_PIXELS) - _span())
	queue_redraw()


func _zoom_at(at: Vector2, step: int) -> void:
	var c := _canvas()
	var anchor := (at - c.position) / c.size
	var point := origin + anchor * _span()
	zoom_index = clampi(zoom_index + step, 0, T.MAP_ZOOM.size() - 1)
	_move_to(point - anchor * _span())


func _canvas() -> Rect2:
	if is_map():
		# The game's minimum logical viewport is 1280 by 720 (canvas_items, expand).
		var wider := 134.0 * (_k() - 1.0)
		var left_of := 130.0 if _k() > 1.0 else 0.0   # the phone's Close button stands there
		var scale := minf((size.x - 212 - wider - left_of) / T.MAP_PIXELS.x, (size.y - 80) / T.MAP_PIXELS.y)
		var paper := Vector2(T.MAP_PIXELS) * scale
		var at := ((size - paper - Vector2(164 + wider, 0)) * 0.5).round()
		at.x = maxf(at.x, left_of)
		return Rect2(at, paper)
	var whole := Vector2(picture.wide, picture.high) * _zoom()
	return Rect2(((size - whole) / 2.0 - Vector2(0, 60)).round(), whole)


## [[id, text, rect], ...] of the buttons under the board, none while you may only look.
func _rail() -> Rect2:
	var c := _canvas()
	return Rect2(Vector2(c.end.x + 30, c.position.y), Vector2(134 * _k(), c.size.y))


func _map_buttons() -> Array:
	var r := _rail()
	var at := r.position
	var k := _k()
	var small := Vector2(62, 32) * k
	var out := [["fit", "Fit", Rect2(at + Vector2(68, 46) * k, Vector2(66, 30) * k)]]
	if can_write:
		for i in 2:
			out.append([["pen", "eraser"][i], ["Pen", "Eraser"][i], Rect2(at + Vector2(i * 72, 152) * k, small)])
		for i in T.MAP_SIZES.size():
			var pos := at + Vector2(i % 2 * 72, 226 + i / 2 * 42) * k
			out.append(["size%d" % T.MAP_SIZES[i], ["Fine", "Small", "Medium", "Big"][i], Rect2(pos, small)])
		if palette:
			for i in T.MAP_COLOURS.size():
				var pos := at + (Vector2(1 + i % 4 * 35, 348 + i / 4 * 36) if k == 1.0 else Vector2(1 + i % 4 * 35, 306 + i / 4 * 28) * k)
				out.append(["colour%d" % (i + 1), T.MAP_COLOURS[i][0], Rect2(pos, Vector2(26, 26) * (1.0 if k == 1.0 else k * 0.85))])
		var low := r.size.y - (78.0 if k == 1.0 else 34.0 * k)
		if palette and k > 1.0:
			low = maxf(low, 364.0 * k)   # under the colours on a short board
		out.append(["wipe", "Hold to wipe all", Rect2(at + Vector2(0, low), Vector2(134, 32) * k)])
	return out


func _get_tooltip(at: Vector2) -> String:
	if is_map() and palette:
		for b in _map_buttons():
			if b[0].begins_with("colour") and b[2].has_point(at):
				return b[1]
	return ""


func _buttons() -> Array:
	if is_map():
		return _map_buttons()
	var k := _k()
	if cutting() and k > 1.0:
		return [["straight", "Straight", Rect2(Vector2((size.x - 160.0) / 2.0, _buttons_y()).round(), Vector2(160, 32 * k))]]
	if not can_write or cutting():
		return []
	var list := [["pen", "Pen", 76], ["eraser", "Eraser", 76], ["", "", 14]]
	var names := ["Small", "Medium", "Big"]
	for i in T.PEN_SIZES.size():
		list.append(["size%d" % T.PEN_SIZES[i], names[i], 76])
	list.append_array([["", "", 14], ["wipe", "Hold to wipe all", 160]])
	var total := -6.0
	for b in list:
		b[2] = b[2] * k
		total += b[2] + 6.0
	var at := Vector2((size.x - total) / 2.0, _buttons_y()).round()
	var out: Array = []
	for b in list:
		if b[0] != "":
			out.append([b[0], b[1], Rect2(at, Vector2(b[2], 32 * k))])
		at.x += b[2] + 6.0
	return out


## Under the board, and under the post a sign stands on.
func _buttons_y() -> float:
	return _canvas().end.y + (34.0 if is_map() else 52.0)


func _pixel(at: Vector2) -> Vector2i:
	if is_map():
		var c := _canvas()
		var uv := (at - c.position) / c.size
		return Vector2i((origin + uv * _span()).floor()).clamp(Vector2i.ZERO, T.MAP_PIXELS - Vector2i.ONE)
	return Vector2i(((at - _canvas().position) / _zoom()).floor())


# --- input -----------------------------------------------------------------------------

## A phone: one finger draws, two move and zoom the map (or drop a cut). The first finger also arrives as
## the mouse, in _gui_input.
func _input(event: InputEvent) -> void:
	if _k() == 1.0 or not visible or picture == null \
			or not (event is InputEventScreenTouch or event is InputEventScreenDrag):
		return
	var at: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
	if event is InputEventScreenTouch:
		if not event.pressed:
			_touches.erase(event.index)
			if _touches.is_empty():   # the mouse's own release has already gone by
				_two = false
			return
		_touches[event.index] = at
		if _touches.size() == 2:
			_two = true
			_pending = Vector2.INF
			_last = Vector2i(-1, -1)
			_wipe_held = -1.0
			drop_cut()
			_apart = _spread()
		return
	if not _touches.has(event.index):
		return
	var before := _middle()
	_touches[event.index] = at
	if _touches.size() != 2 or not is_map():
		return
	var mid := _middle()
	_move_to(origin - (mid - before) / _canvas().size * _span())
	var now := _spread()
	if _apart > 0.0 and now / _apart >= 1.25:
		_zoom_at(mid, 1)
		_apart = now
	elif now > 0.0 and _apart / now >= 1.25:
		_zoom_at(mid, -1)
		_apart = now
	queue_redraw()


func _middle() -> Vector2:
	var sum := Vector2.ZERO
	for p in _touches.values():
		sum += p
	return sum / maxi(_touches.size(), 1)


func _spread() -> float:
	var p := _touches.values()
	return p[0].distance_to(p[1]) if p.size() == 2 else 0.0


func _stroke(at: Vector2) -> void:
	_pending = Vector2.INF
	_last = _pixel(at)
	_line(_last, _last)


func _gui_input(event: InputEvent) -> void:
	if picture == null:
		return
	if _two and event is InputEventMouse:
		return
	if is_map():
		if event is InputEventMouseButton:
			if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_MIDDLE]:
				_last = Vector2i(-1, -1)
				_wipe_held = -1.0
				if event.button_index == MOUSE_BUTTON_MIDDLE:
					panning = event.pressed and _canvas().has_point(event.position)
					pan_start = event.position
				elif event.pressed and _canvas().has_point(event.position):
					_zoom_at(event.position, 1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
				queue_redraw()
				return
		if panning:
			if event is InputEventMouseMotion:
				_move_to(origin - (event.position - pan_start) / _canvas().size * _span())
				pan_start = event.position
			return
	if cutting():
		_cut_input(event)
		return
	if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		_wipe_held = -1.0
		_last = Vector2i(-1, -1)
		if not event.pressed:
			if _pending.is_finite() and can_write:   # a tap: one dot
				_stroke(_pending)
				_last = Vector2i(-1, -1)
			_pending = Vector2.INF
			queue_redraw()
			return
		for b in _buttons():
			if b[2].has_point(event.position) and event.button_index == MOUSE_BUTTON_LEFT:
				_press(b[0])
				return
		if can_write and _canvas().has_point(event.position):
			_rubbing = erasing or event.button_index == MOUSE_BUTTON_RIGHT
			if _k() > 1.0:
				_pending = event.position
			else:
				_stroke(event.position)
	elif event is InputEventMouseMotion and _pending.is_finite():
		if event.position.distance_to(_pending) > 8.0:
			var to: Vector2 = event.position
			_stroke(_pending)
			_gui_input(_motion(to))
	elif event is InputEventMouseMotion and _last.x >= 0 and can_write:
		var pos: Vector2 = event.position
		if is_map():
			var c := _canvas()
			pos = pos.clamp(c.position, c.end - Vector2.ONE * 0.01)
		var now := _pixel(pos).clamp(Vector2i.ZERO, Vector2i(picture.wide - 1, picture.high - 1))
		if now != _last:
			var from := _last
			_last = now
			_line(from, now)


static func _motion(at: Vector2) -> InputEventMouseMotion:
	var e := InputEventMouseMotion.new()
	e.position = at
	return e


## Hold the left button and drag a dotted line; Shift makes straight pieces; the right button drops it.
func _cut_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		drop_cut()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			for b in _buttons():
				if b[2].has_point(event.position):
					_press(b[0])
					return
			start_cut(_cut_point(event.position))
		elif not cut_line.is_empty():
			end_cut()
	elif event is InputEventMouseMotion and not cut_line.is_empty():
		drag_cut(_cut_point(event.position), event.shift_pressed or straight)


## Not held inside the cloth, so a line can run over its edge.
func _cut_point(at: Vector2) -> Vector2:
	return ((at - _canvas().position) / _zoom()).floor().clamp(Vector2(-64, -64), Vector2(picture.wide + 64, picture.high + 64))


func start_cut(at: Vector2) -> void:
	cut_line = PackedVector2Array([at])
	_corner = 1
	_preview()


func drag_cut(at: Vector2, straight: bool) -> void:
	if at == cut_line[cut_line.size() - 1]:
		return
	if straight:
		cut_line.resize(_corner)
	cut_line.append(at)
	if cut_line.size() > T.CUT_POINTS:   # every other one of the older points goes
		var thin := PackedVector2Array()
		for i in cut_line.size():
			if i % 2 == 0 or i == cut_line.size() - 1:
				thin.append(cut_line[i])
		cut_line = thin
	if not straight:
		_corner = cut_line.size()
	_preview()


func end_cut() -> void:
	if not _falls.is_empty():
		drawing.send_cut(cut_line)
	elif picture.cut_along(cut_line).error != "":
		world._toast(picture.cut_along(cut_line).error)
	drop_cut()


func _preview() -> void:
	_falls = picture.cut_along(cut_line).cut
	queue_redraw()


func _press(id: String) -> void:
	if id == "fit":
		zoom_index = 0
		_move_to(Vector2.ZERO)
	elif id.begins_with("colour") and palette and can_write:
		dye = int(id.trim_prefix("colour"))
	elif id == "pen" or id == "eraser":
		erasing = id == "eraser"
	elif id == "straight":
		straight = not straight
	elif id.begins_with("size"):
		brush = int(id.trim_prefix("size"))
		if is_map():
			map_brush = brush
		else:
			sign_brush = brush
	elif id == "wipe":
		_wipe_held = 0.0
	queue_redraw()


## Keys while the screen is up (world.gd sends them all here, so nothing else happens under it).
func key_press(event: InputEventKey) -> void:
	var k := event.physical_keycode
	var action := Keys.of_event(event)
	if k == KEY_ESCAPE and not cut_line.is_empty():
		drop_cut()
	elif k == KEY_ESCAPE or action == ("map" if is_map() else "use"):
		close()


func _process(dt: float) -> void:
	if not visible or _wipe_held < 0.0:
		return
	_wipe_held += dt
	if _wipe_held >= T.WIPE_HOLD:
		_wipe_held = -1.0
		drawing.send_wipe()
	queue_redraw()


# --- drawing ---------------------------------------------------------------------------

func _text(at: Vector2, s: String, font_size: int, col := CREAM) -> void:
	Art.text(self, at, s, int(font_size * _k()), col, Color(0, 0, 0, 0.8))


func _draw_map(c: Rect2) -> void:
	var src := Rect2(origin, _span())
	var ratio := PAPER.get_size() / Vector2(T.MAP_PIXELS)
	draw_texture_rect_region(PAPER, c, Rect2(origin * ratio, _span() * ratio))
	draw_texture_rect_region(_ink_tex, c, src)
	var rail := _rail()
	draw_rect(rail.grow(12), DARK)
	draw_texture_rect(FRAME, rail.grow(9), true)
	draw_rect(rail.grow(6), Color("36271eef"))
	var k := _k()
	var mid := Vector2(rail.get_center().x, rail.position.y)
	_text(mid + Vector2(0, 26) * k, "YOUR MAP", 18)
	_text(mid + Vector2(-36, 67) * k, "%d×" % _level(), 18)
	if can_write:
		_text(mid + Vector2(0, 114) * k, "Ink %d / %d" % [ceili(float(left) / T.MAP_INK), _full()], 14, Color("ffe7a3"))
		draw_rect(Rect2(rail.position + Vector2(0, 124) * k, Vector2(134, 5) * k), DARK)
		draw_rect(Rect2(rail.position + Vector2(0, 124) * k, Vector2(134.0 * left / (T.MAP_INK * _full()), 5) * k), WOOD_LIGHT)
		_text(mid + Vector2(0, 212) * k, "BRUSH", 13)
		if palette and k == 1.0:
			_text(mid + Vector2(0, 332), T.MAP_COLOURS[dye - 1][0], 14)
	else:
		for i in 3:
			_text(mid + Vector2(0, 165 + i * 21) * k, ["Hold a dipped", "pen in your hand", "to draw."][i], 14)
	var base := mid + Vector2(0, rail.size.y)
	if k > 1.0:
		if not palette:
			_text(base - Vector2(0, 98), "Two fingers", 13)
			_text(base - Vector2(0, 74), "move and zoom", 13)
		return
	_text(base - Vector2(0, 172), "Wheel to zoom", 13)
	_text(base - Vector2(0, 151), "Middle drag to pan", 13)
	if can_write:
		_text(base - Vector2(0, 130), "Right click erases", 13)
	_text(base - Vector2(0, 12), Keys.fill("{map} / Esc to close"), 14)


## What the pen in your hand holds when new.
func _full() -> int:
	var me: Dictionary = world.S.get("players", {}).get(world.my_name, {})
	var kind: String = "" if me.is_empty() else world._held_type(me)
	return int(T.TOOLS[kind].uses) if T.TOOLS.has(kind) else T.PEN_PIXELS


func _draw() -> void:
	if picture == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.25))   # the island stays visible round the board
	var c := _canvas()
	var board := c.grow(16.0 if is_map() else 22.0)
	if not is_map() and not is_grave():   # the post under a sign
		var post := Rect2(Vector2(c.get_center().x - 26, board.end.y), Vector2(52, 24))
		draw_rect(post.grow(4.0), DARK)
		draw_texture_rect(FRAME, post, true)
	draw_rect(board.grow(4.0), DARK)
	draw_texture_rect(FRAME, board, true)
	draw_rect(c.grow(6.0), DARK)
	if is_map():
		_draw_map(c)
	else:
		if is_cloth():   # what is cut away shows the dark behind it
			draw_rect(c, DARK)
		elif is_grave():
			draw_rect(c, DARK)
			draw_texture_rect_region(Graves.BOARD, c, Rect2(0, 0, 16, 15))
		else:
			draw_texture_rect(PLANK, c, false)
		draw_texture_rect(_ink_tex, c, false, Color(1, 1, 1, Graves.INK if is_grave() else 1.0))
		if not cut_line.is_empty():
			_draw_cut(c)
		var top := board.position.y - 14.0
		_text(Vector2(board.position.x + 70, top), "FLAG" if is_cloth() else "GRAVE" if is_grave() else "SIGN", 20)
		if can_write and not cutting():
			_text(Vector2(board.end.x - 90, top), "Pen: %d / %d" % [maxi(left, 0), _full()], 16, Color("ffe7a3"))
	for b in _buttons():
		var r: Rect2 = b[2]
		if b[0].begins_with("colour"):
			var id := int(b[0].trim_prefix("colour"))
			draw_rect(r.grow(4), CREAM if id == dye else WOOD_DARK)
			draw_rect(r.grow(1), DARK)
			draw_rect(r, T.MAP_COLOURS[id - 1][1])
			continue
		var on: bool = (b[0] == "straight" and straight) or (b[0] == "pen" and not erasing) or (b[0] == "eraser" and erasing) or b[0] == "size%d" % brush
		draw_rect(r.grow(3.0), CREAM if on else DARK)
		draw_rect(r, WOOD_LIGHT if on else WOOD)
		draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), WOOD_DARK if on else WOOD_LIGHT)
		draw_rect(Rect2(Vector2(r.position.x, r.end.y - 3), Vector2(r.size.x, 3)), WOOD_DARK)
		if b[0] == "wipe" and _wipe_held > 0.0:
			draw_rect(Rect2(r.position, Vector2(r.size.x * _wipe_held / T.WIPE_HOLD, r.size.y)), Color(0.85, 0.3, 0.2, 0.6))
		Art.text(self, r.get_center() + Vector2(0, 5 * _k()), b[1], int(14 * _k()), DARK, Color(0, 0, 0, 0))
	if is_map():
		return
	var k := _k()
	var under := _buttons_y() + (56.0 if can_write and not cutting() else 20.0) * k
	if k > 1.0 and cutting():
		under = _buttons_y() + 32.0 * k + 24.0
	if is_grave():
		_text(Vector2(size.x / 2.0, under), _epitaph(), 16)
		under += 22.0 * k
	if note != "":
		_text(Vector2(size.x / 2.0, under), note, 16)
		under += 22.0 * k
	if cutting() and k > 1.0:
		_text(Vector2(size.x / 2.0 + 330.0, _buttons_y() + 30.0), "Drag a line to cut · a second finger drops it", 14)
		return
	if cutting():
		_text(Vector2(size.x / 2.0, under), "Drag a line to cut · Shift for straight pieces · right mouse drops it", 16)
		under += 22.0
	if k > 1.0:
		return   # the Close button says it
	_text(Vector2(size.x / 2.0, under), "%s or Esc to close%s" % [Keys.name_of("map" if is_map() else "use"), " · right mouse erases" if can_write and not cutting() else ""], 13)


## What would fall turns dark, and the line shows dotted.
func _draw_cut(c: Rect2) -> void:
	var z := float(_zoom())
	for i in _falls:
		draw_rect(Rect2(c.position + Vector2(i % picture.wide, i / picture.wide) * z, Vector2(z, z)), Color(0, 0, 0, 0.6))
	for i in range(1, cut_line.size()):
		var a: Vector2 = c.position + (cut_line[i - 1] + Vector2(0.5, 0.5)) * z
		var b: Vector2 = c.position + (cut_line[i] + Vector2(0.5, 0.5)) * z
		if a.distance_to(b) > 12.0:
			draw_dashed_line(a, b, CREAM, 2.0, 6.0)
		elif i % 2 == 0:
			draw_line(a, b, CREAM, 2.0)
