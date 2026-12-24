extends RefCounted
## The wooden HUD: the pieces world.gd puts on screen. Drawing only, plus the two small rules a test can
## check (when a warning shows, where the sign goes). Everything is laid out at full size and drawn at
## T.UI_SCALE, round the corner or edge it hangs from.

const T = preload("res://scripts/tune.gd")
const Pix = preload("res://scripts/pix.gd")
const Ui = preload("res://scripts/ui_art.gd")

const KEY := preload("res://art/ui/key.png")
const KEY_GOLD := preload("res://art/ui/key_gold.png")
const MOUSE_LEFT := preload("res://art/ui/mouse_left.png")
const MOUSE_RIGHT := preload("res://art/ui/mouse_right.png")
const ICONS := {"food": preload("res://art/ui/icon_food.png"), "water": preload("res://art/ui/icon_water.png"),
	"heart": preload("res://art/ui/icon_heart.png")}
const SUN := preload("res://art/ui/sun.png")

const INK := Color("2b1c12")
const LIGHT := Color("f0e2c4")
const GOLD := Color("ffd884")
const BED := Color("2b1c12")
const WARN := Color("7a2f24")
const FILL := {"food": Color("c58a3a"), "water": Color("5a98b4"), "heart": Color("b8504a"), "stam": Color("8fb060")}

# the needs board, at full size, from the screen's top left corner
const NEEDS := Rect2(12, 12, 216, 114)
const ROW_Y := {"food": 36.0, "water": 69.0, "heart": 102.0}
const BAR := Rect2(62, -8, 134, 16)   # x and width on the board, y from the row's middle
const POINTS := Rect2(12, 134, 216, 52)
const CLOCK_SIZE := Vector2(166, 70)

const KEY_HIGH := 30.0
const ROW_HIGH := 34.0

static var _key_box := {}


static func begin(ci: CanvasItem, anchor: Vector2) -> void:
	ci.draw_set_transform(anchor, 0.0, Vector2.ONE * T.UI_SCALE)


static func end(ci: CanvasItem) -> void:
	ci.draw_set_transform(Vector2.ZERO)


## The wood the slot tray is made of.
static func wood(ci: CanvasItem, r: Rect2, tint := Color.WHITE) -> void:
	var sb: StyleBoxTexture = Ui._box(Ui.TRAY, 16)
	sb.modulate_color = tint
	ci.draw_style_box(sb, r)
	sb.modulate_color = Color.WHITE


## The name a mouse action is written with in a list of actions.
static func is_mouse(key: String) -> bool:
	return key == "LMB" or key == "RMB"


static func key_width(key: String) -> float:
	return 22.0 if is_mouse(key) else maxf(28.0, Pix.width(key) + 14.0)


## A light key cap (gold for the main action), or a small mouse with the button marked. `at` is its top left.
static func keycap(ci: CanvasItem, at: Vector2, key: String, main: bool) -> void:
	if is_mouse(key):
		ci.draw_texture_rect(MOUSE_LEFT if key == "LMB" else MOUSE_RIGHT, Rect2(at + Vector2(0, 4), Vector2(22, 22)), false)
		return
	var tex: Texture2D = KEY_GOLD if main else KEY
	if not _key_box.has(tex):
		var sb := StyleBoxTexture.new()
		sb.texture = tex
		sb.texture_margin_left = 4
		sb.texture_margin_right = 4
		sb.texture_margin_top = 4
		sb.texture_margin_bottom = 6
		_key_box[tex] = sb
	var w := key_width(key)
	ci.draw_style_box(_key_box[tex], Rect2(at, Vector2(w, KEY_HIGH)))
	Pix.centred(ci, at + Vector2(w / 2.0, 13.0), key, INK, false)


## Actions are [key, label]; two to a row.
static func acts_size(acts: Array) -> Vector2:
	var wide := 0.0
	for i in range(0, acts.size(), 2):
		var w := 0.0
		for a in acts.slice(i, i + 2):
			w += key_width(a[0]) + 8.0 + Pix.width(a[1]) + (18.0 if w > 0.0 else 0.0)
		wide = maxf(wide, w)
	return Vector2(wide, ceili(acts.size() / 2.0) * ROW_HIGH)


static func draw_acts(ci: CanvasItem, at: Vector2, acts: Array) -> void:
	for i in acts.size():
		if i % 2 == 0:
			var x := at.x
			var y := at.y + i / 2 * ROW_HIGH
			for n in range(i, mini(i + 2, acts.size())):
				var a: Array = acts[n]
				keycap(ci, Vector2(x, y), a[0], n == 0)
				x += key_width(a[0]) + 8.0
				Pix.draw(ci, Vector2(x, y + 1), a[1], LIGHT)
				x += Pix.width(a[1]) + 18.0


# --- the sign beside the thing you can use ------------------------------------------

## `sign`: {title, note, items: [item kinds] or null, spaces, acts}
static func sign_size(sign: Dictionary) -> Vector2:
	var acts := acts_size(sign.acts)
	var w := acts.x
	var h := acts.y
	if sign.title != "":
		w = maxf(w, Pix.width(sign.title))
		h += 24.0
	if sign.spaces > 0:
		w = maxf(w, sign.spaces * 32.0)
		h += 38.0
	if sign.note != "":
		w = maxf(w, Pix.width(sign.note))
		h += 24.0
	return Vector2(w + 28.0, h + 14.0)


## Where the items of a stash sign are, from the sign's top left, at full size.
static func sign_item_at(sign: Dictionary, i: int) -> Vector2:
	var w := sign_size(sign).x
	return Vector2(w / 2.0 - sign.spaces * 16.0 + 16.0 + i * 32.0, 9.0 + (24.0 if sign.title != "" else 0.0) + 18.0)


## Draws the sign with its top left at `at`; `side` says which way it points at the thing: "right" means the
## sign stands right of the thing.
static func draw_sign(ci: CanvasItem, at: Vector2, sign: Dictionary, side: String) -> void:
	var size := sign_size(sign)
	begin(ci, at)
	wood(ci, Rect2(Vector2.ZERO, size))
	var tip := Color("38261a")
	match side:
		"right": ci.draw_colored_polygon(PackedVector2Array([Vector2(1, size.y / 2 - 8), Vector2(-9, size.y / 2), Vector2(1, size.y / 2 + 8)]), tip)
		"left": ci.draw_colored_polygon(PackedVector2Array([Vector2(size.x - 1, size.y / 2 - 8), Vector2(size.x + 9, size.y / 2), Vector2(size.x - 1, size.y / 2 + 8)]), tip)
		"above": ci.draw_colored_polygon(PackedVector2Array([Vector2(size.x / 2 - 8, size.y - 1), Vector2(size.x / 2, size.y + 9), Vector2(size.x / 2 + 8, size.y - 1)]), tip)
	var y := 8.0
	if sign.title != "":
		Pix.centred(ci, Vector2(size.x / 2.0, y + 11), sign.title, GOLD)
		y += 24.0
	if sign.spaces > 0:
		for i in sign.spaces:
			var c := sign_item_at(sign, i)
			ci.draw_rect(Rect2(c - Vector2(14, 14), Vector2(28, 28)), Color(0, 0, 0, 0.35))
			if i < sign.items.size():
				Ui.item(ci, c, sign.items[i], 2)
		y += 38.0
	if sign.note != "":
		Pix.centred(ci, Vector2(size.x / 2.0, y + 11), sign.note, LIGHT)
		y += 24.0
	var acts := acts_size(sign.acts)
	draw_acts(ci, Vector2((size.x - acts.x) / 2.0, y + 2), sign.acts)
	end(ci)


## Where a sign of `size` goes, in screen units: beside `thing` on the side away from `me`, else the other side,
## else above (or below). It never covers `me`, `thing` or anything in `taken`. `keep` is the side it is on now,
## which wins while it still fits, so it doesn't jump about. -> {at, side}
static func place_sign(size: Vector2, thing: Rect2, me: Rect2, screen: Vector2, taken: Array, keep := "") -> Dictionary:
	var away := "right" if thing.get_center().x >= me.get_center().x else "left"
	var sides: Array = [away, "left" if away == "right" else "right", "above", "below"]
	if keep != "":
		sides.push_front(keep)
	var fallback := {}
	for side in sides:
		var at := Vector2.ZERO
		var mid := thing.get_center()
		match side:
			"right": at = Vector2(thing.end.x + 12.0, mid.y - size.y / 2.0)
			"left": at = Vector2(thing.position.x - 12.0 - size.x, mid.y - size.y / 2.0)
			"above": at = Vector2(mid.x - size.x / 2.0, thing.position.y - 12.0 - size.y)
			"below": at = Vector2(mid.x - size.x / 2.0, maxf(thing.end.y, me.end.y) + 12.0)
		if side == "above":
			at.y = minf(at.y, me.position.y - 12.0 - size.y)
		at = at.snapped(Vector2(2, 2))
		var r := Rect2(at, size)
		if fallback.is_empty():
			fallback = {"at": at.clamp(Vector2.ONE * 8.0, screen - size - Vector2.ONE * 8.0), "side": side}
		if Rect2(Vector2.ONE * 4.0, screen - Vector2.ONE * 8.0).encloses(r) and not r.intersects(me) and not r.intersects(thing) \
				and not taken.any(func(b): return r.intersects(b)):
			return {"at": at, "side": side}
	return fallback


# --- the corners ----------------------------------------------------------------------

## Food, water and health, with stamina as a thin bar while it isn't full. `values` 0..100; `low` names the rows
## to turn red-brown; `numbers` names the bars that show their number.
static func needs(ci: CanvasItem, values: Dictionary, stam: float, cap: float, stam_max: float, low: Array, numbers: Array) -> void:
	begin(ci, Vector2.ZERO)
	wood(ci, NEEDS)
	for k in ["food", "water", "heart"]:
		var y: float = ROW_Y[k]
		if k in low:
			ci.draw_rect(Rect2(NEEDS.position.x + 6, y - 16, NEEDS.size.x - 12, 32), Color(WARN, 0.85))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(203, y - 4), Vector2(217, y - 4), Vector2(210, y + 5)]), Color("f0a08a"))
		ci.draw_texture_rect(ICONS[k], Rect2(Vector2(28, y - 11), Vector2(26, 22)), false)
		_bar(ci, Rect2(BAR.position + Vector2(0, y), BAR.size), values[k], FILL[k])
		if k in numbers:
			Pix.centred(ci, Vector2(BAR.get_center().x, y), str(int(ceilf(values[k]))), Color.WHITE)
	if stam < cap - 0.5:
		var r := Rect2(BAR.position.x, 116, BAR.size.x, 6)
		_bar(ci, r, stam * 100.0 / stam_max, FILL.stam)
		ci.draw_rect(Rect2(r.position.x + r.size.x * cap / stam_max - 1, r.position.y - 3, 2, r.size.y + 6), LIGHT)
	end(ci)


## Which bar the mouse is on, "" for none. `mouse` in screen units.
static func bar_at(mouse: Vector2) -> String:
	var at := mouse / T.UI_SCALE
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
	begin(ci, Vector2.ZERO)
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
	begin(ci, Vector2(screen.x, 0))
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
