extends RefCounted
## The shore picture of an island (tools/gen_shore.gd makes it): how far a point is from the coast and how wide the
## sand is there. The server, the players and the sea shader read the same picture.

const T = preload("res://scripts/tune.gd")
const PATH := "res://art/sea/shore_%s.res"

var img: Image
var from := Vector2.ZERO
var cell := 32.0
var w := 0
var h := 0
var v := PackedByteArray()      # coast, width, smoothed coast, as half floats
var noise: Image                # two slow noises, for the ragged edge and the waves' timing
static var _noise: Image


## The island's picture, or null if none was made (then the island has no depths and the sea looks as before).
static func open(which: String):
	if not ResourceLoader.exists(PATH % which):
		return null
	var s := new()
	s.img = load(PATH % which)
	s.from = s.img.get_meta("from")
	s.cell = s.img.get_meta("cell")
	s.w = s.img.get_width()
	s.h = s.img.get_height()
	s.v = s.img.get_data()
	s.noise = _noise_picture()
	return s


static func _noise_picture() -> Image:
	if _noise == null:
		var two: Array = []
		for k in 2:
			var n := FastNoiseLite.new()
			n.seed = 41 + k
			n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
			n.frequency = 0.02
			two.append(n.get_seamless_image(256, 256))
		_noise = Image.create_empty(256, 256, false, Image.FORMAT_RGB8)
		for y in 256:
			for x in 256:
				_noise.set_pixel(x, y, Color(two[0].get_pixel(x, y).r, two[1].get_pixel(x, y).r, 0.0))
	return _noise


## One of the three numbers at `p`, blended between the squares so that it never jumps.
func _at(p: Vector2, k: int) -> float:
	var x := clampf((p.x - from.x) / cell - 0.5, 0.0, w - 1.001)
	var y := clampf((p.y - from.y) / cell - 0.5, 0.0, h - 1.001)
	var ix := int(x)
	var iy := int(y)
	var i := (iy * w + ix) * 6 + k * 2
	var j := i + w * 6
	return lerpf(lerpf(v.decode_half(i), v.decode_half(i + 6), x - ix), lerpf(v.decode_half(j), v.decode_half(j + 6), x - ix), y - iy)


## Units from the coast: plus is out to sea, minus is inland.
func coast(p: Vector2) -> float:
	return _at(p, 0)


## The same, with the corners rounded as the waves are drawn.
func look(p: Vector2) -> float:
	return _at(p, 2)


## How far inland the waves run up here: less where the sand is narrow, never onto grass.
func reach(p: Vector2) -> float:
	return minf(_at(p, 1) * T.WAVE_SAND_PART, T.WAVE_REACH)


## Do the waves (or the sea itself) cover or wet the ground at `p`?
func washed(p: Vector2) -> bool:
	return look(p) > -reach(p)


## When the next wave is at its highest at `p` after `now` (the same timing as the shader's).
func next_wave(p: Vector2, now: float) -> float:
	var n := noise.get_pixel(posmod(int(p.x / T.WAVE_NOISE * 256.0), 256), posmod(int(p.y / T.WAVE_NOISE * 256.0), 256)).g
	return now + fposmod(0.38 - (now / T.WAVE_PERIOD + n * 0.9), 1.0) * T.WAVE_PERIOD
