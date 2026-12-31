extends RefCounted
## Writes with the game's own pixel letters (tools/gen_pixel_font.py). One font pixel is 2 screen units, like
## the art. Positions are the letters' top left corner: a capital starts 2 rows (4 units) below it and ends
## 10 rows (20 units) below it, so `at.y = middle - 12` centres a line of text.

const Data = preload("res://scripts/pix_data.gd")
const INK := preload("res://art/ui/font.png")
const EDGE := preload("res://art/ui/font_edge.png")

const PX := 2.0
const MIDDLE := 12.0   # from `at.y` to the middle of a capital


static func width(s: String) -> float:
	var w := 0
	for ch in s:
		w += Data.GLYPHS.get(ch, Data.GLYPHS["?"]).y + 1
	return maxi(w - 1, 0) * PX


## False when a letter is missing from the pixel font: draw that text with the normal font instead.
static func has(s: String) -> bool:
	for ch in s:
		if ch != " " and not Data.GLYPHS.has(ch):
			return false
	return true


## Lines no wider than `limit`, in pixel letters.
static func lines(text: String, limit: float) -> Array:
	var out := [""]
	for word in text.split(" "):
		var both: String = word if out[-1] == "" else out[-1] + " " + word
		if width(both) <= limit or out[-1] == "":
			out[-1] = both
		else:
			out.append(word)
	return out


## `edge` draws the dark rim under the letters; leave it off for dark ink on a light thing.
static func draw(ci: CanvasItem, at: Vector2, s: String, col := Color.WHITE, edge := true, scale := 1) -> void:
	if edge:   # all the rims first, so a rim never covers the letter before it
		_run(ci, EDGE, at, s, Color(1, 1, 1, col.a), 1, scale)
	_run(ci, INK, at, s, col, 0, scale)


static func centred(ci: CanvasItem, mid: Vector2, s: String, col := Color.WHITE, edge := true) -> void:
	draw(ci, Vector2(roundf(mid.x - width(s) / 2.0), mid.y - MIDDLE), s, col, edge)


static func _run(ci: CanvasItem, tex: Texture2D, at: Vector2, s: String, col: Color, grow: int, scale: int) -> void:
	var px := PX * scale
	var x := at.x
	for ch in s:
		var g: Vector2i = Data.GLYPHS.get(ch, Data.GLYPHS["?"])
		var src := Rect2(g.x - grow, 1 - grow, g.y + grow * 2, Data.HIGH + grow * 2)
		if ch != " ":
			ci.draw_texture_rect_region(tex, Rect2(Vector2(x, at.y) - Vector2.ONE * grow * px, src.size * px), src, col)
		x += (g.y + 1) * px
