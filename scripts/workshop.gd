extends RefCounted
## Fire and table in the new building system: what the crafting table gets (whetstone, saw edge) and what it does
## with them (mending tools, three planks). Whetstone, saw edge, hearth and spit are rows of T.FITS. The campfire's
## two are put in like any improvement (building.gd) and work in fire.gd; the table's two are cards in its menu,
## filled on the tabletop, and end in b.fits. The host decides; clients use the same checks to draw the menu.

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const Craft = preload("res://scripts/craft.gd")
const Building = preload("res://scripts/building.gd")
const Improve = preload("res://scripts/improvements.gd")
const Sk = preload("res://scripts/skills.gd")
const BuildArt = preload("res://scripts/build_art.gd")

const BENCH := ["whetstone", "saw_edge"]   # cards that change the table itself
const MEND := "mend"
const LABELS := {"whetstone": "Whetstone", "saw_edge": "Saw edge", MEND: "Mend a tool"}


static func is_card(id: String) -> bool:
	return LABELS.has(id)


## Every card of this table's menu: the recipes, then what the building system adds. A card with parts already
## lying on the table stays when the switch is thrown, so that it can be finished or taken back.
static func cards(w, b: Dictionary) -> Array:
	var out: Array = Craft.table_ids()
	var plan: String = b.get("plan", "")
	for id in BENCH:
		if not Improve.has(b, id) and (Building.on(w) or plan == id):
			out.append(id)
	if Improve.has(b, "whetstone") and Building.on(w) or plan == MEND:
		out.append(MEND)
	return out


# --- mending ------------------------------------------------------------------------

static func is_tool(kind: String) -> bool:
	return T.MENDS.has(kind)


## The most uses `it` had when it was new to whoever made it.
static func first_max(it: Dictionary) -> int:
	return int(it.get("max0", it.get("max", T.TOOLS[it.type].uses)))


static func _max_after(it: Dictionary, times: int) -> int:
	return roundi(first_max(it) * (1.0 - T.MEND_LOSS * times))


## Why `it` can't join what lies on the table for mending, or "".
static func mend_error(it: Dictionary, on: Array) -> String:
	var tools: Array = on.filter(func(x): return is_tool(x.type))
	var pieces: Array = on.filter(func(x): return not is_tool(x.type))
	if is_tool(it.type):
		var name: String = T.ITEMS[it.type].label.to_lower()
		if not tools.is_empty():
			return "One tool at a time."
		if not pieces.is_empty() and pieces[0].type != T.MENDS[it.type]:
			return "A %s is mended with %s." % [name, Building.word(T.MENDS[it.type])]
		var times := int(it.get("mends", 0))
		if times >= T.MEND_TIMES:
			return "The %s can't be mended again." % name
		if _max_after(it, times + 1) <= int(it.get("uses", T.TOOLS[it.type].uses)):
			return "The %s isn't worn enough to mend yet." % name   # it would come back with less than it has
		return ""
	if not it.type in T.MENDS.values() or not pieces.is_empty():
		return "Mending doesn't need %s." % T.ITEMS[it.type].label.to_lower()
	if not tools.is_empty() and T.MENDS[tools[0].type] != it.type:
		return "A %s is mended with %s." % [T.ITEMS[tools[0].type].label.to_lower(), Building.word(T.MENDS[tools[0].type])]
	return ""


## Could these things be lying there on the way to a mending?
static func mend_holds(items: Array) -> bool:
	var on: Array = []
	for it in items:
		if mend_error(it, on) != "":
			return false
		on.append(it)
	return true


## The tool and its piece are both there: full again, up to a lower top.
static func mend(items: Array) -> Dictionary:
	var it: Dictionary = items.filter(func(x): return is_tool(x.type))[0]
	var times := int(it.get("mends", 0)) + 1
	it["max0"] = first_max(it)
	it["mends"] = times
	it["max"] = _max_after(it, times)
	it["uses"] = it.max
	return it


## The places on the blueprint: the tool (or "" while none lies there) and the piece it takes.
static func mend_spots(items: Array) -> Array:
	var tool_ := ""
	var piece := ""
	for it in items:
		if is_tool(it.type):
			tool_ = it.type
		else:
			piece = it.type
	if tool_ != "":
		piece = T.MENDS[tool_]
	return [tool_, piece]


## Is there something in these hands that only a table with these cards would take?
static func in_hands(p: Dictionary) -> bool:
	return p.slots.any(func(it): return it != null and (it.type in ["clay", "flint"] or is_tool(it.type) and mend_error(it, []) == ""))


# --- the table's own improvements ---------------------------------------------------

## The last part of a whetstone or saw edge lies on the table: it is built into it.
static func build(w, p: Dictionary, b: Dictionary, id: String, items: Array) -> void:
	var row := Building.fit(id)
	if not b.has("fits"):
		b["fits"] = {}
		b["fit_cost"] = {}
	var used := {}
	for it in items:
		used[it.type] = used.get(it.type, 0) + 1
		b.cost[it.type] = b.cost.get(it.type, 0) + 1
	b.fits[row.place] = id
	b.fit_cost[row.place] = used
	Sk.earn(w, w.S.players.get(b.owner, {}), "building", T.XP_BUILD_POINT * int(row.points))
	w._tell(p, "The crafting table has %s now." % row.label)


## How many of `id` this table makes at a time.
static func count(b: Dictionary, id: String) -> int:
	if id == "plank" and Improve.has(b, "saw_edge"):
		return T.SAW_PLANKS
	return int(Craft.recipe(id).get("count", 1))


## The wrapped handle of a mended tool, over its picture: `at` and `s` as given to Art.item.
static func wrap(ci: CanvasItem, it: Dictionary, at: Vector2, s: float) -> void:
	if int(it.get("mends", 0)) > 0:
		Art.item_layer(ci, at, BuildArt.tex("mended_" + it.type), s)


