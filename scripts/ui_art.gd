extends RefCounted
## The pictures and colours the wheel and the table menu share. The wood and paper are painted by
## tools/gen_ui_art.py, one file per piece in art/ui/.

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const Craft = preload("res://scripts/craft.gd")
const Pix = preload("res://scripts/pix.gd")

const DISC := preload("res://art/ui/wheel_disc.png")
const HUB := preload("res://art/ui/wheel_hub.png")
const PLAQUE := preload("res://art/ui/plaque.png")
const PLAQUE_HOT := preload("res://art/ui/plaque_hot.png")
const PLAQUE_DARK := preload("res://art/ui/plaque_dark.png")
const TAB := preload("res://art/ui/tab.png")
const TAB_ON := preload("res://art/ui/tab_on.png")
const HOLE := preload("res://art/ui/table_spot.png")
const HOLE_FULL := preload("res://art/ui/table_spot_full.png")
const PAPER := preload("res://art/ui/paper.png")
const FRAME := preload("res://art/ui/wood_frame.png")
const TOP := preload("res://art/ui/tabletop.png")

const SLOT := preload("res://art/ui/slot.png")
const SLOT_ON := preload("res://art/ui/slot_on.png")
const TRAY := preload("res://art/ui/slot_tray.png")
const NUM := preload("res://art/ui/num_tab.png")
const NUM_ON := preload("res://art/ui/num_tab_on.png")

const INK := Color("3b2f2f")
const INK_SOFT := Color("7a6450")
const LIGHT := Color("f0e2c4")
const LIGHT_SOFT := Color("c4ad86")
const GOLD := Color("ffd884")

static var _boxes := {}


## A nine-piece box: the corners keep their size, the edges and middle repeat.
static func _box(tex: Texture2D, margin: int) -> StyleBoxTexture:
	if not _boxes.has(tex):
		var sb := StyleBoxTexture.new()
		sb.texture = tex
		sb.set_texture_margin_all(margin)
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
		sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
		_boxes[tex] = sb
	return _boxes[tex]


static func paper(ci: CanvasItem, r: Rect2, tint := Color.WHITE) -> void:
	var sb := _box(PAPER, 8)
	sb.modulate_color = tint
	ci.draw_style_box(sb, r)


static func frame(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_style_box(_box(FRAME, 20), r)


static func tabletop(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_style_box(_box(TOP, 12), r)


## An item's picture, `scale` screen pixels to one of its own.
static func item(ci: CanvasItem, at: Vector2, kind: String, scale: int, tint := Color.WHITE) -> void:
	var tex: Texture2D = Art.ITEM_ART[kind]
	var dim := tex.get_size() * scale
	ci.draw_texture_rect(tex, Rect2((at - dim / 2.0).round(), dim), false, tint)


## The picture of what `id` gives, as large as whole pixels fit into a square `box` wide.
static func picture(ci: CanvasItem, at: Vector2, id: String, box: float) -> void:
	if id in ["frame", "stockpile", "seat", "mat", "bed"]:   # no picture of their own yet
		Art.build(ci, at + Vector2(0, 4), id)
		return
	var tex: Texture2D = Art.PLANT_ART["sprout"] if id == "plant" else (Art.BUILD_ART[id] if Craft.is_build(id) else Art.ITEM_ART[Craft.makes(id)])
	var scale := maxf(1.0, floorf(box / maxf(tex.get_width(), tex.get_height())))
	var dim := tex.get_size() * scale
	if maxf(dim.x, dim.y) > box:
		dim *= box / maxf(dim.x, dim.y)
	ci.draw_texture_rect(tex, Rect2((at - dim / 2.0).round(), dim), false)


## The board the item slots sit in, round all of `slots`. The same on the island and on the crafting table.
static func tray(ci: CanvasItem, slots: Array) -> void:
	if not slots.is_empty():
		ci.draw_style_box(_box(TRAY, 16), slots[0].merge(slots[-1]).grow(10.0))


## One slot, the selected one bigger and gold, its number on a tab above it. `glow` 0..1 grows it; `size` is
## the HUD's scale.
static func slot(ci: CanvasItem, r: Rect2, number: int, selected: bool, glow := 0.0, size := 1.0) -> void:
	var box := r.grow(5.0 * glow)
	ci.draw_texture_rect(SLOT_ON if selected else SLOT, box, false)
	var tab := Rect2(Vector2(box.get_center().x - 13.0 * size, box.position.y - 19.0 * size).round(), Vector2(26, 24) * size)
	ci.draw_texture_rect(NUM_ON if selected else NUM, tab, false)
	ci.draw_set_transform(tab.position, 0.0, Vector2.ONE * size)
	Pix.centred(ci, Vector2(13, 11), str(number % 10), INK if selected else LIGHT, not selected)
	ci.draw_set_transform(Vector2.ZERO)
