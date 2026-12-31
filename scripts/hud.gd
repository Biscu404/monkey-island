extends RefCounted
## The wooden HUD: the pieces world.gd puts on screen. Drawing only, plus the two small rules a test can
## check (when a warning shows, where the sign goes). Everything is laid out at full size and drawn at
## T.UI_SCALE, round the corner or edge it hangs from.

const Settings = preload("res://scripts/settings.gd")
const T = preload("res://scripts/tune.gd")
const Pix = preload("res://scripts/pix.gd")
const Ui = preload("res://scripts/ui_art.gd")

const ICONS := {"food": preload("res://art/ui/icon_food.png"), "water": preload("res://art/ui/icon_water.png"),
	"heart": preload("res://art/ui/icon_heart.png")}
const SUN := preload("res://art/ui/sun.png")

const INK := Color("2b1c12")
const LIGHT := Color("f0e2c4")
const GOLD := Color("ffd884")
const BED := Color("2b1c12")
const WARN := Color("7a2f24")
const FILL := {"food": Color("c58a3a"), "water": Color("5a98b4"), "heart": Color("b8504a"), "stam": Color("8fb060")}
## A phone player may move the bars and the clock (scripts/touch_layout.gd): part -> Transform2D.
static var place := {}


## "Colorblind colours": blue and orange, brighter, nothing that leans on red against green.
const STRONG := {"food": Color("f2c230"), "water": Color("2f8ff0"), "heart": Color("f2761c"), "stam": Color("6fd6ff")}


static func fill(k: String) -> Color:
	return STRONG[k] if Settings.get_value("access.colours") else FILL[k]

# the needs board, at full size, from the screen's top left corner
const NEEDS := Rect2(12, 12, 216, 114)
const ROW_Y := {"food": 36.0, "water": 69.0, "heart": 102.0}
const BAR := Rect2(62, -8, 134, 16)   # x and width on the board, y from the row's middle
const POINTS := Rect2(12, 134, 216, 52)
const CLOCK_SIZE := Vector2(166, 70)




static func begin(ci: CanvasItem, anchor: Vector2, part := "") -> void:
	ci.draw_set_transform_matrix(place.get(part, Transform2D.IDENTITY) * Transform2D(0.0, Vector2.ONE * T.UI_SCALE, 0.0, anchor))


static func end(ci: CanvasItem) -> void:
	ci.draw_set_transform(Vector2.ZERO)


## The wood the slot tray is made of.
static func wood(ci: CanvasItem, r: Rect2, tint := Color.WHITE) -> void:
	var sb: StyleBoxTexture = Ui._box(Ui.TRAY, 16)
	sb.modulate_color = tint
	ci.draw_style_box(sb, r)
	sb.modulate_color = Color.WHITE


# --- the corners ----------------------------------------------------------------------

## Food, water and health, with stamina as a thin bar while it isn't full. `values` 0..100; `low` names the rows
## to turn red-brown; `numbers` names the bars that show their number.
static func needs(ci: CanvasItem, values: Dictionary, stam: float, cap: float, stam_max: float, low: Array, numbers: Array) -> void:
	begin(ci, Vector2.ZERO, "bars")
	wood(ci, NEEDS)
	for k in ["food", "water", "heart"]:
		var y: float = ROW_Y[k]
		if k in low:
			ci.draw_rect(Rect2(NEEDS.position.x + 6, y - 16, NEEDS.size.x - 12, 32), Color(Color("b85a00") if Settings.get_value("access.colours") else WARN, 0.9))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(203, y - 4), Vector2(217, y - 4), Vector2(210, y + 5)]), Color("f0a08a"))
		ci.draw_texture_rect(ICONS[k], Rect2(Vector2(28, y - 11), Vector2(26, 22)), false)
		_bar(ci, Rect2(BAR.position + Vector2(0, y), BAR.size), values[k], fill(k))
		if k in numbers:
			Pix.centred(ci, Vector2(BAR.get_center().x, y), str(int(ceilf(values[k]))), Color.WHITE)
	if stam < cap - 0.5:
		var r := Rect2(BAR.position.x, 116, BAR.size.x, 6)
		_bar(ci, r, stam * 100.0 / stam_max, fill("stam"))
		ci.draw_rect(Rect2(r.position.x + r.size.x * cap / stam_max - 1, r.position.y - 3, 2, r.size.y + 6), LIGHT)
	end(ci)


## Which bar the mouse is on, "" for none. `mouse` in screen units.
static func bar_at(mouse: Vector2) -> String:
	var at: Vector2 = place.get("bars", Transform2D.IDENTITY).affine_inverse() * mouse / T.UI_SCALE
	for k in ROW_Y:
		if Rect2(BAR.position + Vector2(0, ROW_Y[k]), BAR.size).grow(6.0).has_point(at):
			return k
	return ""


static func _bar(ci: CanvasItem, r: Rect2, value: float, col: Color) -> void:
	ci.draw_rect(r.grow(2.0), Color("1a100a"))
	ci.draw_rect(r, BED)
	if value > 0.5:
		var w := maxf(4.0, snappedf(r.size.x * clampf(value, 0.0, 100.0) / 100.0, 2.0))
		ci.draw_rect(Rect2(r.position, Vector2(w, r.size.y)), col)
		ci.draw_rect(Rect2(r.position, Vector2(w, 2)), col.lightened(0.3))


static func points(ci: CanvasItem, number: String, refill: String, none_left: bool) -> void:
	begin(ci, Vector2.ZERO, "bars")
	wood(ci, POINTS)
	var c := Vector2(POINTS.position.x + 28, POINTS.get_center().y)
	ci.draw_circle(c, 19.0, Color("1a100a"))
	ci.draw_circle(c, 17.0, Color("e2d2ac"))
	Pix.centred(ci, c, number, Color("a02a20") if none_left else INK, false)
	Pix.draw(ci, Vector2(64, POINTS.position.y + 3), "Action points", LIGHT)
	Pix.draw(ci, Vector2(64, POINTS.position.y + 25), refill, GOLD)
	end(ci)


## The day, the time and the sun, top right, with any extra lines on a second board under it.
static func clock(ci: CanvasItem, screen: Vector2, day: String, time: String, extra: Array, picture: Texture2D = SUN) -> void:
	var w := maxf(CLOCK_SIZE.x, maxf(Pix.width(day), Pix.width(time)) + 90.0)
	begin(ci, Vector2(screen.x, 0), "clock")
	var r := Rect2(-12 - w, 12, w, CLOCK_SIZE.y)
	wood(ci, r)
	sky(ci, r.position + Vector2(36, 35), picture)
	Pix.draw(ci, r.position + Vector2(70, 10 if time != "" else 22), day, LIGHT)
	if time != "":
		Pix.draw(ci, r.position + Vector2(70, 34), time, LIGHT)
	if not extra.is_empty():
		var wide := 0.0
		for line in extra:
			wide = maxf(wide, Pix.width(line))
		var b := Rect2(-12 - wide - 24, r.end.y + 6, wide + 24, extra.size() * 22.0 + 10.0)
		wood(ci, b)
		for i in extra.size():
			Pix.draw(ci, b.position + Vector2(12, 5 + i * 22), extra[i], LIGHT)
	end(ci)


## The picture in the clock's round window: the sun or the moon (night.sky_picture).
static func sky(ci: CanvasItem, at: Vector2, picture: Texture2D) -> void:
	ci.draw_texture_rect(picture, Rect2(at - Vector2(26, 26), Vector2(52, 52)), false)


# --- messages ----------------------------------------------------------------------------

## `text` cut into lines no wider than `room` pixel-letter units.
static func lines_of(text: String, room: float) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	for word in text.split(" "):
		var next: String = word if line == "" else line + " " + word
		if line != "" and Pix.width(next) > room:
			out.append(line)
			line = word
		else:
			line = next
	out.append(line)
	return out


static func message_high(text: String, screen: Vector2) -> float:
	return (lines_of(text, screen.x / T.UI_SCALE - 60.0).size() * 22.0 + 12.0) * T.UI_SCALE


## A short message on its own board, centred, with its top at `top`.
static func message(ci: CanvasItem, screen: Vector2, top: float, text: String, col := LIGHT) -> void:
	var lines := lines_of(text, screen.x / T.UI_SCALE - 60.0)
	var w := 0.0
	for line in lines:
		w = maxf(w, Pix.width(line))
	begin(ci, Vector2(screen.x / 2.0, top))
	wood(ci, Rect2(-w / 2.0 - 14, 0, w + 28, lines.size() * 22.0 + 12.0))
	for i in lines.size():
		Pix.centred(ci, Vector2(0, 17 + i * 22), lines[i], col)
	end(ci)


## What a low bar says, once. `said` remembers, per bar, how far it has warned; eating or drinking back above
## T.WARN_AGAIN arms it again. -> "" for nothing to say.
static func warning(said: Dictionary, bar: String, value: float) -> String:
	var at: int = said.get(bar, 0)
	if value > T.WARN_AGAIN:
		said[bar] = 0
	elif value < T.WARN_BAD and at < 2:
		said[bar] = 2
		return "You're starving. Eat now." if bar == "food" else "You need water now."
	elif value < T.WARN_LOW and at < 1:
		said[bar] = 1
		return "You're getting hungry." if bar == "food" else "Your throat is dry. Find water soon."
	return ""
