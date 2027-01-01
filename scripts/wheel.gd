extends RefCounted
## The wheel (B): a carved wooden disc with one group of things at a time round it, four tabs under it and a
## paper label saying what the thing under the mouse takes. Picking one gives you its blueprint to put down.
## What you have not discovered yet is a "?". The groups are in tune.gd (WHEEL).

const Keys = preload("res://scripts/keys.gd")
const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const Craft = preload("res://scripts/craft.gd")
const Ui = preload("res://scripts/ui_art.gd")

const RING := 140.0       # from the middle of the wheel to the middle of each thing
const WIDE_RING := 154.0  # the same for a group of more than eight, so the plaques stay apart
const SPOT := 80.0        # a thing's round plaque, across
const DISC := 392.0       # the whole wooden disc, across
const TAB := Vector2(112, 36)
const PAPER := Vector2(520, 76)


## {centre, items: [{id, at}], tabs: [Rect2], paper: Rect2} for group `group` on a `size` screen.
static func layout(size: Vector2, group: int, groups: Array = T.WHEEL) -> Dictionary:
	var centre := Vector2(size.x / 2.0, maxf(DISC / 2.0 + 4.0, size.y / 2.0 - 110.0)).round()
	var ids: Array = groups[group].ids
	var items: Array = []
	for i in ids.size():
		var a := -PI / 2.0 + TAU * i / ids.size()
		items.append({"id": ids[i], "at": (centre + Vector2(cos(a), sin(a)) * (RING if ids.size() <= 8 else WIDE_RING)).round()})
	var tabs: Array = []
	var y := centre.y + DISC / 2.0 + 4.0
	var left := centre.x - (groups.size() * (TAB.x + 6.0) - 6.0) / 2.0
	for i in groups.size():
		tabs.append(Rect2(Vector2(left + i * (TAB.x + 6.0), y).round(), TAB))
	var paper := Rect2(Vector2(centre.x - PAPER.x / 2.0, y + TAB.y + 4.0).round(), PAPER)
	return {"centre": centre, "items": items, "tabs": tabs, "paper": paper}


## The phone's "Make" button, beside the paper label.
static func make_rect(size: Vector2, group: int, groups: Array = T.WHEEL) -> Rect2:
	var paper: Rect2 = layout(size, group, groups).paper
	return Rect2(Vector2(paper.end.x + 8.0, paper.position.y + 6.0), Vector2(96, 64))


## What is under `at`: {item: id}, {tab: n}, {inside: true} for the rest of the wheel, or {} for outside it.
static func hit(size: Vector2, group: int, at: Vector2, groups: Array = T.WHEEL) -> Dictionary:
	var l := layout(size, group, groups)
	for i in l.tabs.size():
		if l.tabs[i].has_point(at):
			return {"tab": i}
	for it in l.items:
		if at.distance_to(it.at) <= SPOT / 2.0:
			return {"item": it.id}
	if at.distance_to(l.centre) <= DISC / 2.0 or l.paper.has_point(at):
		return {"inside": true}
	return {}


static func draw(w, hud: CanvasItem, me: Dictionary, size: Vector2, group: int, mouse: Vector2) -> void:
	var groups := Craft.wheel(w)
	var l := layout(size, group, groups)
	var centre: Vector2 = l.centre
	hud.draw_texture_rect(Ui.DISC, Rect2(centre - Vector2.ONE * DISC / 2.0, Vector2.ONE * DISC), false)
	hud.draw_texture_rect(Ui.HUB, Rect2(centre - Vector2(64, 64), Vector2(128, 128)), false)
	Art.text(hud, centre + Vector2(0, 2), groups[group].name, 20, Ui.INK, Color(0, 0, 0, 0))
	Art.text(hud, centre + Vector2(0, 22), "pick one", 11, Ui.INK_SOFT, Color(0, 0, 0, 0))

	var finger: bool = w.touch != null   # no hovering: what was tapped is what the label shows
	var over: String = w.wheel_pick if finger else ""
	for it in l.items:
		var id: String = it.id
		var found := Craft.discovered(w, me, id)
		var on: bool = mouse.distance_to(it.at) <= SPOT / 2.0
		if finger:
			on = id == over
		elif on:
			over = id
		var tex: Texture2D = Ui.PLAQUE_HOT if on and found else (Ui.PLAQUE if found else Ui.PLAQUE_DARK)
		hud.draw_texture_rect(tex, Rect2(it.at - Vector2.ONE * SPOT / 2.0, Vector2.ONE * SPOT), false)
		if found:
			Ui.picture(hud, it.at, id, 52.0)
		else:
			Art.text(hud, it.at + Vector2(0, 9), "?", 28, Ui.LIGHT_SOFT, Color(0, 0, 0, 0.6))

	for i in l.tabs.size():
		var r: Rect2 = l.tabs[i]
		var here: bool = i == group
		hud.draw_texture_rect(Ui.TAB_ON if here else Ui.TAB, r, false)
		var light: bool = here or r.has_point(mouse)
		Art.text(hud, r.get_center() + Vector2(0, 5), groups[i].name, 14,
			Ui.INK if here else (Ui.LIGHT if light else Ui.LIGHT_SOFT), Color(0, 0, 0, 0) if here else Color(0, 0, 0, 0.55))
	_draw_paper(w, hud, me, l.paper, over)
	if finger and over != "" and Craft.discovered(w, me, over):
		var r := make_rect(size, group, groups)
		hud.draw_texture_rect(Ui.TAB_ON, r, false)
		Art.text(hud, r.get_center() + Vector2(0, 6), "Make", 18, Ui.INK, Color(0, 0, 0, 0))


## The paper label: the name, a picture and a number for each part, and the points.
static func _draw_paper(w, hud: CanvasItem, me: Dictionary, r: Rect2, id: String) -> void:
	Ui.paper(hud, r)
	var mid := r.get_center()
	if not Craft.all_ids().any(func(i): return Craft.discovered(w, me, i)):
		Art.text(hud, mid + Vector2(0, -6), "You know nothing yet.", 15, Ui.INK, Color(0, 0, 0, 0))
		Art.text(hud, mid + Vector2(0, 16), "Pick something up: a branch, a stone, a leaf.", 11, Ui.INK_SOFT, Color(0, 0, 0, 0))
		return
	if id == "":
		var finger: bool = w.touch != null
		Art.text(hud, mid + Vector2(0, -6), ("Tap" if finger else "Point at") + " something to see what it takes.", 13, Ui.INK, Color(0, 0, 0, 0))
		var how := "Swipe: next group.   Tap outside to close." if finger else Keys.fill("Mouse wheel: next group.   {wheel} or Esc: close.")
		Art.text(hud, mid + Vector2(0, 16), how, 11, Ui.INK_SOFT, Color(0, 0, 0, 0))
		return
	if not Craft.discovered(w, me, id):
		Art.text(hud, mid + Vector2(0, -6), "Not discovered yet", 15, Ui.INK, Color(0, 0, 0, 0))
		Art.text(hud, mid + Vector2(0, 16), "Pick up new things and see what turns up.", 11, Ui.INK_SOFT, Color(0, 0, 0, 0))
		return
	if id == "plant":
		var points: int = Craft.points(w, id)
		Art.text(hud, mid + Vector2(0, -6), "Plant" + ("  ·  %d point" % points if points > 0 else ""), 15, Ui.INK, Color(0, 0, 0, 0))
		Art.text(hud, mid + Vector2(0, 16), "Hold something that grows.", 11, Ui.INK_SOFT, Color(0, 0, 0, 0))
		return
	var recipe: Dictionary = {} if Craft.is_build(id) else Craft.recipe(id)
	var name_s := Craft.label(id)
	if int(recipe.get("count", 1)) > 1:
		name_s += " x%d" % int(recipe.count)
	var variants := Craft.variants(id)
	if Craft.takes_knife(id):
		name_s += "  ·  one of these + a stone or knife you keep"
	var cost := Craft.points(w, id)
	if cost > 0:
		name_s += "  ·  %d point%s" % [cost, "" if cost == 1 else "s"]
	Art.text(hud, Vector2(mid.x, r.position.y + 24), name_s, 15, Ui.INK, Color(0, 0, 0, 0))
	# the parts as pictures; where one of several will do (tinder), all of them with "or" between
	var keep: String = recipe.get("keep", "")
	var cells: Array = []   # [kind, text after it]
	var any: Array = []
	var parts := Craft.parts(w, id)
	for k in parts:
		if variants.size() > 1 and k != keep:
			for v in variants:
				for alt in Craft.parts(w, v):
					if alt != keep:
						any.append(alt)
		else:
			cells.append([k, "back after" if k == keep else "x%d" % parts[k]])
	if Craft.takes_knife(id):   # with names: the pictures alone did not say what they were
		cells = []
		for n in any.size():
			cells.append([any[n], T.ITEMS[any[n]].label + (" or" if n < any.size() - 1 else "  +")])
		cells.append_array([["stone", "Stone or"], [Craft.KNIFE, "Knife"]])
	else:
		for n in any.size():
			cells.insert(n, [any[n], "or" if n < any.size() - 1 else "x1"])
	var widths: Array = cells.map(func(c): return 36.0 + Art.text_width(c[1], Art.least) + 6.0)
	var x: float = mid.x - widths.reduce(func(a, b): return a + b, 0.0) / 2.0
	for n in cells.size():
		Ui.item(hud, Vector2(x + 18.0, r.position.y + 50), cells[n][0], 2)
		hud.draw_string(ThemeDB.fallback_font, Vector2(x + 36.0, r.position.y + 55), cells[n][1], HORIZONTAL_ALIGNMENT_LEFT, -1, Art.least, Ui.INK)
		x += widths[n]
