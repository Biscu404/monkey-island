extends Control
## The drawing screen: your map or a sign's plank on a wooden board, pen, eraser, three sizes, hold to wipe.
## It paints at once on this computer and tells the host each line; the host has the real picture (drawing.gd).

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")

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
var erasing := false
var brush: int = T.PEN_SIZES[1]
var _ink: Image
var _ink_tex: ImageTexture
var _last := Vector2i(-1, -1)   # the pixel the drag was on, x < 0 = not drawing
var _rubbing := false           # this drag erases (eraser chosen, or the right button)
var _wipe_held := -1.0


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false


func is_map() -> bool:
	return key.begins_with("map:")


## The whole picture from the host: on opening, after a wipe, and when what you may do changes.
func show_picture(of: String, pic, write: bool, pen_left: int, pen_dye: int, msg: String) -> void:
	if not visible:
		erasing = false
		world._release_combat()
		world._close_crafting()
		world.drag_from = -1
	key = of
	picture = pic
	can_write = write
	left = pen_left
	dye = pen_dye
	note = msg
	_last = Vector2i(-1, -1)
	_wipe_held = -1.0
	_ink = Image.create_empty(pic.wide, pic.high, false, Image.FORMAT_RGBA8)
	for i in pic.pix.size():
		if pic.pix[i] != 0:
			_put(i)
	_ink_tex = ImageTexture.create_from_image(_ink)
	show()
	queue_redraw()


func close() -> void:
	hide()
	drawing.send_close()


func _put(i: int) -> void:
	var v: int = picture.pix[i]
	var col: Color = Color.TRANSPARENT if v == 0 else T.DYES[mini(v, T.DYES.size()) - 1].color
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
		drawing.send_stroke(a, b, brush, erase)


# --- where things are -----------------------------------------------------------------

## Screen pixels for one picture pixel: whole numbers, so the pixel art stays crisp.
func _zoom() -> int:
	return maxi(2, int(minf((size.x * 0.9 - 40.0) / picture.wide, (size.y - 300.0) / picture.high)))


func _canvas() -> Rect2:
	var whole := Vector2(picture.wide, picture.high) * _zoom()
	return Rect2(((size - whole) / 2.0 - Vector2(0, 60)).round(), whole)


## [[id, text, rect], ...] of the buttons under the board, none while you may only look.
func _buttons() -> Array:
	if not can_write:
		return []
	var list := [["pen", "Pen", 76], ["eraser", "Eraser", 76], ["", "", 14]]
	var names := ["Small", "Medium", "Big"]
	for i in T.PEN_SIZES.size():
		list.append(["size%d" % T.PEN_SIZES[i], names[i], 76])
	list.append_array([["", "", 14], ["wipe", "Hold to wipe all", 160]])
	var total := -6.0
	for b in list:
		total += b[2] + 6.0
	var at := Vector2((size.x - total) / 2.0, _buttons_y()).round()
	var out: Array = []
	for b in list:
		if b[0] != "":
			out.append([b[0], b[1], Rect2(at, Vector2(b[2], 32))])
		at.x += b[2] + 6.0
	return out


## Under the board, and under the post a sign stands on.
func _buttons_y() -> float:
	return _canvas().end.y + (34.0 if is_map() else 52.0)


func _pixel(at: Vector2) -> Vector2i:
	return Vector2i(((at - _canvas().position) / _zoom()).floor())


# --- input -----------------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if picture == null:
		return
	if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		_wipe_held = -1.0
		_last = Vector2i(-1, -1)
		if not event.pressed:
			queue_redraw()
			return
		for b in _buttons():
			if b[2].has_point(event.position) and event.button_index == MOUSE_BUTTON_LEFT:
				_press(b[0])
				return
		if can_write and _canvas().has_point(event.position):
			_rubbing = erasing or event.button_index == MOUSE_BUTTON_RIGHT
			_last = _pixel(event.position)
			_line(_last, _last)
	elif event is InputEventMouseMotion and _last.x >= 0 and can_write:
		var now := _pixel(event.position).clamp(Vector2i.ZERO, Vector2i(picture.wide - 1, picture.high - 1))
		if now != _last:
			var from := _last
			_last = now
			_line(from, now)


func _press(id: String) -> void:
	if id == "pen" or id == "eraser":
		erasing = id == "eraser"
	elif id.begins_with("size"):
		brush = int(id.trim_prefix("size"))
	elif id == "wipe":
		_wipe_held = 0.0
	queue_redraw()


## Keys while the screen is up (world.gd sends them all here, so nothing else happens under it).
func key_press(event: InputEventKey) -> void:
	var k := event.physical_keycode
	if k == KEY_ESCAPE or k == (KEY_M if is_map() else KEY_E):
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
	Art.text(self, at, s, font_size, col, Color(0, 0, 0, 0.8))


func _draw() -> void:
	if picture == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.25))   # the island stays visible round the board
	var c := _canvas()
	var board := c.grow(22.0)
	if not is_map():   # the post under a sign
		var post := Rect2(Vector2(c.get_center().x - 26, board.end.y), Vector2(52, 24))
		draw_rect(post.grow(4.0), DARK)
		draw_texture_rect(FRAME, post, true)
	draw_rect(board.grow(4.0), DARK)
	draw_texture_rect(FRAME, board, true)
	draw_rect(c.grow(6.0), DARK)
	draw_texture_rect(PAPER if is_map() else PLANK, c, false)
	draw_texture_rect(_ink_tex, c, false)

	var top := board.position.y - 14.0
	_text(Vector2(board.position.x + 70, top), "YOUR MAP" if is_map() else "SIGN", 20)
	if can_write:
		_text(Vector2(board.end.x - 90, top), "Pen: %d / %d" % [maxi(left, 0), T.PEN_PIXELS], 16, Color("ffe7a3"))
	for b in _buttons():
		var r: Rect2 = b[2]
		var on: bool = (b[0] == "pen" and not erasing) or (b[0] == "eraser" and erasing) or b[0] == "size%d" % brush
		draw_rect(r.grow(3.0), CREAM if on else DARK)
		draw_rect(r, WOOD_LIGHT if on else WOOD)
		draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), WOOD_DARK if on else WOOD_LIGHT)
		draw_rect(Rect2(Vector2(r.position.x, r.end.y - 3), Vector2(r.size.x, 3)), WOOD_DARK)
		if b[0] == "wipe" and _wipe_held > 0.0:
			draw_rect(Rect2(r.position, Vector2(r.size.x * _wipe_held / T.WIPE_HOLD, r.size.y)), Color(0.85, 0.3, 0.2, 0.6))
		Art.text(self, r.get_center() + Vector2(0, 5), b[1], 14, DARK, Color(0, 0, 0, 0))
	var under := _buttons_y() + (56.0 if can_write else 20.0)
	if note != "":
		_text(Vector2(size.x / 2.0, under), note, 16)
		under += 22.0
	_text(Vector2(size.x / 2.0, under), "%s or Esc to close%s" % ["M" if is_map() else "E", " · right mouse erases" if can_write else ""], 13)
