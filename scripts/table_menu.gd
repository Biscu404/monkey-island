extends RefCounted
## The crafting table's menu (E at a table): what it can make on the left, the chosen thing's blueprint lying on
## the tabletop with one place for each part, and your own slots underneath. E or a click on a slot adds a part;
## a click on a part takes it back; what the table made waits on it until somebody picks it up.
## The host decides (craft.gd); this only draws it and says what was clicked.

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const Craft = preload("res://scripts/craft.gd")
const Ui = preload("res://scripts/ui_art.gd")

const PANEL := Vector2(760, 520)
const CARD := Vector2(196, 72)
const SPOT := 64.0
const SLOT := 68.0
const ACTS := ["put", "takeback", "pickup"]


## The recipe shown: what the parts on the table are becoming, else the one you clicked.
static func shown(w, b: Dictionary, pick: String) -> String:
	var plan := Craft.table_plan(w, b.get("on", []))
	if plan != "":
		return plan
	return pick if Craft.table_ids().has(pick) else Craft.table_ids()[0]


## {panel, cards: [{id, rect}], board, spots: [{kind, rect, on}], ready: [Rect2], slots: [Rect2]}.
## `on` = which thing on the table lies in that place, -1 for an empty one.
static func layout(w, b: Dictionary, size: Vector2, pick: String, slot_count: int) -> Dictionary:
	var panel := Rect2(((size - PANEL) / 2.0).round(), PANEL)
	var cards: Array = []
	var ids := Craft.table_ids()
	for i in ids.size():
		cards.append({"id": ids[i], "rect": Rect2(panel.position + Vector2(28, 92 + i * (CARD.y + 10)), CARD)})
	var board := Rect2(panel.position + Vector2(244, 68), Vector2(488, 320))

	var id := shown(w, b, pick)
	var kinds: Array = []
	var parts := Craft.parts(w, id)
	for k in parts:
		for n in parts[k]:
			kinds.append(k)
	var on: Array = b.get("on", [])
	var used := {}
	var spots: Array = []
	var left := board.get_center().x - (kinds.size() * (SPOT + 14.0) - 14.0) / 2.0
	for i in kinds.size():
		var at := -1
		for n in on.size():
			if not used.has(n) and on[n].type == kinds[i]:
				at = n
				used[n] = true
				break
		spots.append({"kind": kinds[i], "rect": Rect2(Vector2(left + i * (SPOT + 14.0), board.position.y + 210).round(), Vector2.ONE * SPOT), "on": at})

	var ready: Array = []
	var made: Array = b.get("ready", [])
	var from := board.get_center().x - (made.size() * (96.0 + 12.0) - 12.0) / 2.0
	for i in made.size():
		ready.append(Rect2(Vector2(from + i * 108.0, board.position.y + 70).round(), Vector2(96, 96)))

	var step := minf(SLOT + 12.0, (PANEL.x - 80.0) / slot_count)
	var width := minf(SLOT, step - 6.0)
	var x := panel.get_center().x - (slot_count * step - (step - width)) / 2.0
	var slots: Array = []
	for i in slot_count:
		slots.append(Rect2(Vector2(x + i * step, panel.end.y - 104).round(), Vector2(width, width)))
	return {"panel": panel, "cards": cards, "board": board, "spots": spots, "ready": ready, "slots": slots}


## What is under `at`: {recipe: id}, {on: n}, {ready: n}, {slot: i}, {inside: true}, or {} for outside the menu.
static func hit(w, b: Dictionary, size: Vector2, pick: String, slot_count: int, at: Vector2) -> Dictionary:
	var l := layout(w, b, size, pick, slot_count)
	for c in l.cards:
		if c.rect.has_point(at):
			return {"recipe": c.id}
	for i in l.ready.size():
		if l.ready[i].has_point(at):
			return {"ready": i}
	for s in l.spots:
		if s.on >= 0 and l.ready.is_empty() and s.rect.has_point(at):
			return {"on": s.on}
	for i in l.slots.size():
		if l.slots[i].has_point(at):
			return {"slot": i}
	return {"inside": true} if l.panel.has_point(at) else {}


static func draw(w, hud: CanvasItem, me: Dictionary, b: Dictionary, size: Vector2, pick: String, mouse: Vector2) -> void:
	var l := layout(w, b, size, pick, me.slots.size())
	var panel: Rect2 = l.panel
	var id := shown(w, b, pick)
	Ui.frame(hud, panel)
	var title := Rect2(panel.position + Vector2(panel.size.x / 2.0 - 130, 18), Vector2(260, 40))
	Ui.paper(hud, title)
	Art.text(hud, title.get_center() + Vector2(0, 7), "Crafting table", 20, Ui.INK, Color(0, 0, 0, 0))

	for c in l.cards:
		var r: Rect2 = c.rect
		var here: bool = c.id == id
		var found := Craft.discovered(w, me, c.id)
		Ui.paper(hud, r.grow(3.0) if here else r, Color.WHITE if here or r.has_point(mouse) else Color(0.78, 0.75, 0.7))
		if found:
			Ui.picture(hud, Vector2(r.position.x + 34, r.get_center().y), c.id, 40.0)
			var count := int(Craft.recipe(c.id).get("count", 1))
			Art.text(hud, Vector2(r.position.x + 128, r.get_center().y - 2), Craft.label(c.id) + (" x%d" % count if count > 1 else ""), 15, Ui.INK, Color(0, 0, 0, 0))
			Art.text(hud, Vector2(r.position.x + 128, r.get_center().y + 18), Craft.need_text(Craft.parts(w, c.id)), 11, Ui.INK_SOFT, Color(0, 0, 0, 0))
		else:
			Art.text(hud, r.get_center() + Vector2(0, 10), "?", 28, Ui.INK_SOFT, Color(0, 0, 0, 0))

	var board: Rect2 = l.board
	Ui.tabletop(hud, board)
	var found := Craft.discovered(w, me, id)
	var made: Array = b.get("ready", [])
	if not made.is_empty():   # what it made, waiting to be picked up
		Art.text(hud, Vector2(board.get_center().x, board.position.y + 44), "Ready: click to take it", 15, Ui.LIGHT)
		for i in l.ready.size():
			var r: Rect2 = l.ready[i]
			hud.draw_texture_rect(Ui.PLAQUE_HOT if r.has_point(mouse) else Ui.PLAQUE, r, false)
			Ui.item(hud, r.get_center(), made[i].type, 4)
	else:
		# the blueprint: a yellow ghost of the thing, coloured in by as much of it as is on the table
		var need := Craft.parts(w, id).duplicate()
		for it in b.get("on", []):
			need[it.type] -= 1
		if found:
			Art.half_made(hud, Vector2(board.get_center().x, board.position.y + 108), id, Craft.parts(w, id), need, 6.4)
		else:
			Art.text(hud, Vector2(board.get_center().x, board.position.y + 130), "?", 80, Ui.LIGHT_SOFT)
		for s in l.spots:
			var r: Rect2 = s.rect
			var full: bool = s.on >= 0
			hud.draw_texture_rect(Ui.HOLE_FULL if full else Ui.HOLE, r, false)
			if full:
				Ui.item(hud, r.get_center(), s.kind, 3)
				if r.has_point(mouse):
					Art.text(hud, Vector2(r.get_center().x, r.end.y + 16), "take back", 11, Ui.LIGHT)
			elif found:
				Ui.item(hud, r.get_center(), s.kind, 3, Art.BLUEPRINT)
				Art.text(hud, Vector2(r.get_center().x, r.end.y + 16), T.ITEMS[s.kind].label.to_lower(), 11, Ui.LIGHT_SOFT)

	var line := ""
	if me.act in ACTS and me.act_len > 0.0:
		var bar := Rect2(Vector2(panel.get_center().x - 110, board.end.y + 10), Vector2(220, 10))
		hud.draw_rect(bar.grow(2.0), Color(0, 0, 0, 0.5))
		hud.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(me.act_t / me.act_len, 0.0, 1.0), bar.size.y)), Ui.GOLD)
	elif made.is_empty():
		var cost := Craft.points(w, id)
		line = "Click a slot, or press E, to put a part on" + ("" if cost == 0 else "  ·  %d point%s" % [cost, "" if cost == 1 else "s"])
	Art.text(hud, Vector2(panel.get_center().x, board.end.y + 20), line, 12, Ui.LIGHT)

	for i in me.slots.size():
		var r: Rect2 = l.slots[i]
		var sel: bool = i == w._sel(me)
		Art.round_rect(hud, r.grow(3.0) if sel else r, Color(1, 0.97, 0.9, 0.95), 12, w.SLOT_BORDER_SEL if sel or r.has_point(mouse) else w.SLOT_BORDER, 4 if sel else 3)
		if me.slots[i] != null:
			Ui.item(hud, r.get_center(), me.slots[i].type, 3 if r.size.x >= 60 else 2)
		hud.draw_string(ThemeDB.fallback_font, r.position + Vector2(7, 15), str((i + 1) % 10), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("8a6a3a"))
	Art.text(hud, Vector2(panel.get_center().x, panel.end.y - 16), "E: add or take     Esc or B: close", 11, Ui.LIGHT_SOFT)
