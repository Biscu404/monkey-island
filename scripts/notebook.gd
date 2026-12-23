extends RefCounted
## The notebook (B): only what you have discovered, each with pictures of its parts. Small things are made by
## dragging in your hands or on the table, so their pages only show how. A building is placed from here.
## Also the little pop-up when two things can become more than one.

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const Craft = preload("res://scripts/craft.gd")

const TILE := Vector2(150, 74)
const GAP := 6.0
const HEAD := 22.0
const SECTIONS := [["hand", "In your hands: drag one onto the other"], ["table", "On the crafting table: put the parts on top"],
	["ground", "On the ground: click to place, then drag the parts onto it"]]
const PICK := 62.0   # one picture of the pop-up


## {panel, tiles: [{id, rect}], heads: [{text, at}]} for what `me` has discovered, centred on a `size` screen.
static func layout(w, me: Dictionary, size: Vector2) -> Dictionary:
	var cols := maxi(1, int((size.x - 40.0) / (TILE.x + GAP)))
	cols = mini(cols, 6)
	var wide := cols * (TILE.x + GAP) - GAP + 24.0
	var y := 36.0
	var tiles: Array = []
	var heads: Array = []
	for section in SECTIONS:
		var ids := Craft.all_ids().filter(func(id): return Craft.place_of(id) == section[0] and Craft.discovered(w, me, id))
		if ids.is_empty():
			continue
		heads.append({"text": section[1], "at": Vector2(wide / 2.0, y + 12.0)})
		y += HEAD
		for i in ids.size():
			var row: int = i / cols
			var in_row := mini(cols, ids.size() - row * cols)
			var left := (wide - in_row * (TILE.x + GAP) + GAP) / 2.0
			tiles.append({"id": ids[i], "rect": Rect2(Vector2(left + (i % cols) * (TILE.x + GAP), y + row * (TILE.y + GAP)), TILE)})
		y += ceili(ids.size() / float(cols)) * (TILE.y + GAP) + 4.0
	var tall := maxf(y + 22.0, 110.0)
	wide = maxf(wide if not tiles.is_empty() else 0.0, 460.0)
	var shift := Vector2((size.x - wide) / 2.0, maxf(8.0, (size.y - 130.0 - tall) / 2.0))
	var inner := cols * (TILE.x + GAP) - GAP + 24.0
	var nudge := Vector2((wide - inner) / 2.0, 0.0)
	for t in tiles:
		t.rect.position += shift + nudge
	for h in heads:
		h.at += shift + nudge
	return {"panel": Rect2(shift, Vector2(wide, tall)), "tiles": tiles, "heads": heads}


## The recipe or building under `at` (screen), or "".
static func id_at(w, me: Dictionary, size: Vector2, at: Vector2) -> String:
	for t in layout(w, me, size).tiles:
		if t.rect.has_point(at):
			return t.id
	return ""


static func draw(w, hud: CanvasItem, me: Dictionary, size: Vector2, mouse: Vector2) -> void:
	var l := layout(w, me, size)
	Art.round_rect(hud, l.panel, Color(0.1, 0.15, 0.2, 0.93), 10, w.SLOT_BORDER, 2)
	Art.text(hud, Vector2(size.x / 2.0, l.panel.position.y + 22), "Notebook", 17, w.SLOT_BORDER_SEL)
	if l.tiles.is_empty():
		Art.text(hud, Vector2(size.x / 2.0, l.panel.position.y + 62), "Nothing yet. Pick things up and pages appear.", 14, Color.WHITE)
	for h in l.heads:
		Art.text(hud, h.at, h.text, 12, Color("b8f0ff"))
	for t in l.tiles:
		var id: String = t.id
		var r: Rect2 = t.rect
		var on: bool = r.has_point(mouse)
		Art.round_rect(hud, r, Color(1, 0.97, 0.9, 0.93), 10, w.SLOT_BORDER_SEL if on else w.SLOT_BORDER, 3 if on else 1)
		var name_s := Craft.label(id)
		var count := int(Craft.recipe(id).get("count", 1)) if not T.BUILDS.has(id) else 1
		if count > 1:
			name_s += " x%d" % count
		if Craft.points(w, id) > 0 or (T.BUILDS.has(id) and w.ap_cost(id) > 0):
			var n: int = Craft.points(w, id) if not T.BUILDS.has(id) else w.ap_cost(id)
			name_s += "  (%d pt)" % n
		Art.text(hud, Vector2(r.get_center().x, r.position.y + 14), name_s, 11, Art.INK, Color(0, 0, 0, 0))
		picture(hud, Vector2(r.position.x + 25, r.position.y + 44), id, 38.0)
		var parts := Craft.parts(w, id)
		var keep: String = "" if T.BUILDS.has(id) else Craft.recipe(id).get("keep", "")
		var step := minf(26.0, (r.size.x - 56.0) / parts.size())
		var x := r.position.x + 56.0 + step / 2.0
		for k in parts:
			Art.item(hud, Vector2(x, r.position.y + 42), k, 1.0)
			Art.text(hud, Vector2(x, r.position.y + 68), "keep" if k == keep else str(parts[k]), 10, Art.INK, Color(0, 0, 0, 0))
			x += step
	Art.text(hud, Vector2(size.x / 2.0, l.panel.end.y - 7), "B or Esc: close", 11, Color("b8f0ff"))


## The picture of what `id` gives, fitted into a square `box` wide.
static func picture(ci: CanvasItem, at: Vector2, id: String, box: float) -> void:
	var tex: Texture2D = Art.BUILD_ART[id] if T.BUILDS.has(id) else Art.ITEM_ART[Craft.makes(id)]
	var dim := tex.get_size() * (box / maxf(tex.get_width(), tex.get_height()))
	ci.draw_texture_rect(tex, Rect2(at - dim / 2.0, dim), false)


# --- the pop-up -------------------------------------------------------------------

## One square per choice, in a row above the slot bar.
static func pick_rects(count: int, size: Vector2) -> Array:
	var left := size.x / 2.0 - (count * (PICK + GAP) - GAP) / 2.0
	var out: Array = []
	for i in count:
		out.append(Rect2(Vector2(left + i * (PICK + GAP), size.y - 196.0), Vector2(PICK, PICK)))
	return out


static func draw_pick(w, hud: CanvasItem, ids: Array, size: Vector2, mouse: Vector2) -> void:
	var rects := pick_rects(ids.size(), size)
	var around: Rect2 = rects[0].merge(rects[-1]).grow(10.0)
	around = around.grow_individual(30, 18, 30, 0)
	Art.round_rect(hud, around, Color(0.1, 0.15, 0.2, 0.93), 10, w.SLOT_BORDER, 2)
	Art.text(hud, Vector2(size.x / 2.0, around.position.y + 17), "Make what?", 13, w.SLOT_BORDER_SEL)
	for i in ids.size():
		var r: Rect2 = rects[i]
		var on: bool = r.has_point(mouse)
		Art.round_rect(hud, r, Color(1, 0.97, 0.9, 0.93), 10, w.SLOT_BORDER_SEL if on else w.SLOT_BORDER, 3 if on else 1)
		picture(hud, r.get_center(), ids[i], 46.0)
		if on:
			Art.text(hud, Vector2(r.get_center().x, around.position.y - 8), Craft.label(ids[i]), 13, Color.WHITE)
