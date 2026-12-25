extends RefCounted
## How a flag looks on this computer: the pole, and the cloth with the shape and drawing its owner gave it.
## The pictures are fetched once per change (drawing.gd) and kept as one small texture each. Nothing here
## decides a rule.

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")

const CLOTH := [Color("9aa35a"), Color("858f4a")]   # woven leaves, the two threads
const WOOD := Color("b48854")
const WOOD_LIGHT := Color("e6cc90")
const WOOD_DARK := Color("5a442d")
const EARTH := Color("73664d")
const STRIPS := 8
const WAVE_SPEED := 2.4
const WAVE_HIGH := 3.0
const POLE_BOX := Rect2i(-10, -112, 38, 121)   # round the pole's foot

static var _pole: ImageTexture

var w                  # the world
var kept := {}         # cloth -> {rev, placed, pic, tex, sealed, seen}
var asked := {}        # cloth -> {rev, at}
var _plain := {}       # sealed -> texture of an untouched cloth


## The colour of pixel `i` of a cloth: see-through where cut, a darker edge along the cut.
static func colour(pic, i: int, sealed := false) -> Color:
	var v: int = pic.pix[i]
	if v == T.CLOTH_CUT:
		return Color.TRANSPARENT
	var x: int = i % pic.wide
	var y: int = i / pic.wide
	var col: Color = CLOTH[((x >> 1) + (y >> 1)) & 1] if v == 0 else T.DYES[mini(v, T.DYES.size()) - 1].color
	var by_cut: bool = (x > 0 and pic.pix[i - 1] == T.CLOTH_CUT) or (x < pic.wide - 1 and pic.pix[i + 1] == T.CLOTH_CUT) \
		or (y > 0 and pic.pix[i - pic.wide] == T.CLOTH_CUT) or (y < pic.high - 1 and pic.pix[i + pic.wide] == T.CLOTH_CUT)
	if sealed and (by_cut or y == 0 or y == pic.high - 1 or x == pic.wide - 1):
		return col.lerp(Color(1.0, 0.95, 0.7), 0.55)   # resin catches the light
	return col.darkened(0.35) if by_cut else col


static func image(pic, sealed := false) -> Image:
	var out := Image.create_empty(pic.wide, pic.high, false, Image.FORMAT_RGBA8)
	for i in pic.pix.size():
		out.set_pixel(i % pic.wide, i / pic.wide, colour(pic, i, sealed))
	return out


## A picture arrived from the host.
func got(cloth: int, rev: int, pic) -> void:
	var b: Dictionary = w.drawing.flag_of(cloth)
	kept[cloth] = {"rev": rev, "placed": b.get("placed", 0.0), "pic": pic, "sealed": b.get("sealed", false), "seen": w.clock}
	kept[cloth]["tex"] = ImageTexture.create_from_image(image(pic, kept[cloth].sealed))
	asked.erase(cloth)
	if kept.size() > T.FLAG_TEXTURES:
		var oldest := cloth
		for c in kept:
			if kept[c].seen < kept[oldest].seen:
				oldest = c
		kept.erase(oldest)


## The texture to fly for flag `b`, asking the host once when it changed. A plain cloth until it arrives.
func texture_of(b: Dictionary) -> Texture2D:
	var cloth: int = b.get("cloth", 0)
	var rev: int = b.get("rev", 0)
	var sealed: bool = b.get("sealed", false)
	var have: Dictionary = kept.get(cloth, {})
	if not have.is_empty() and have.placed != b.get("placed", 0.0):
		kept.erase(cloth)   # the island was wiped and the number used again
		have = {}
	if rev > 0 and (have.is_empty() or have.rev != rev):
		var last: Dictionary = asked.get(cloth, {})
		if last.is_empty() or last.rev != rev or w.clock - last.at > T.FLAG_ASK_AGAIN:
			asked[cloth] = {"rev": rev, "at": w.clock}
			w.drawing.ask_cloth.call_deferred(cloth)
	if have.is_empty():
		if not _plain.has(sealed):
			_plain[sealed] = ImageTexture.create_from_image(image(w.drawing.Picture.new(T.FLAG_PIXELS), sealed))
		return _plain[sealed]
	have.seen = w.clock
	if have.sealed != sealed:
		have.sealed = sealed
		have.tex = ImageTexture.create_from_image(image(have.pic, sealed))
	return have.tex


## Where the cloth hangs, the pole's foot at `at`.
static func cloth_rect(at: Vector2) -> Rect2:
	return Rect2(at + Vector2(3, -T.FLAG_POLE), Vector2(T.FLAG_PIXELS))


## The pole, its heap of earth, ties and shadow: one picture for every flag, so many flags stay cheap.
static func pole() -> Texture2D:
	if _pole == null:
		var img := Image.create_empty(POLE_BOX.size.x, POLE_BOX.size.y, false, Image.FORMAT_RGBA8)
		var oval := func(c: Vector2, rx: float, ry: float, col: Color):
			for y in POLE_BOX.size.y:
				for x in POLE_BOX.size.x:
					if ((Vector2(POLE_BOX.position + Vector2i(x, y)) + Vector2(0.5, 0.5) - c) / Vector2(rx, ry)).length_squared() <= 1.0:
						img.set_pixel(x, y, img.get_pixel(x, y).blend(col))
		var box := func(r: Rect2i, col: Color): img.fill_rect(Rect2i(r.position - POLE_BOX.position, r.size), col)
		var high := int(T.FLAG_POLE)
		oval.call(Vector2(9, 3), 17, 5, Art.SHADOW)
		oval.call(Vector2(0, 1), 9, 4, EARTH)
		oval.call(Vector2(-2, -1), 6, 2, EARTH.lightened(0.2))
		box.call(Rect2i(-3, -high, 6, high), WOOD)
		box.call(Rect2i(-3, -high, 2, high), WOOD_LIGHT)
		box.call(Rect2i(1, -high, 2, high), WOOD_DARK)
		box.call(Rect2i(-4, -high - 3, 8, 3), WOOD_DARK)
		for y in [4, T.FLAG_PIXELS.y - 6]:   # the ties
			box.call(Rect2i(-4, -high + y, 8, 2), WOOD_DARK)
		_pole = ImageTexture.create_from_image(img)
	return _pole


## Draws a standing flag with its foot at the world's local origin (b.pos).
func draw(b: Dictionary, clock: float) -> void:
	w.draw_texture(pole(), Vector2(POLE_BOX.position))
	var tex := texture_of(b)
	var faded := 0.5 if _someone_behind(b.pos) else 1.0
	var wide := T.FLAG_PIXELS.x / STRIPS
	var rect := cloth_rect(Vector2.ZERO)
	var phase := fmod(float(b.get("cloth", 0)), TAU)
	for i in STRIPS:
		var grow := i / float(STRIPS - 1)
		var wave := clock * WAVE_SPEED - i * 0.8 + phase
		var shade := 1.0 + cos(wave) * 0.14 * grow
		w.draw_texture_rect_region(tex, Rect2(rect.position + Vector2(i * wide, roundf(sin(wave) * WAVE_HIGH * grow)), Vector2(wide, T.FLAG_PIXELS.y)),
			Rect2(i * wide, 0, wide, T.FLAG_PIXELS.y), Color(shade, shade, shade, faded))


## Is a survivor this screen may show standing behind the cloth?
func _someone_behind(foot: Vector2) -> bool:
	var rect := cloth_rect(foot)
	for nm in w.S.players:
		var at: Vector2 = w.disp.get(nm, w.S.players[nm].pos)
		if at.y < foot.y and rect.intersects(Rect2(at + Vector2(-11, -46), Vector2(22, 46))) and (nm == w.my_name or not w._hidden_from_me(nm)):
			return true
	return false
