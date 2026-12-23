extends RefCounted
## One way to make things. Everything starts as a blueprint and is filled by dragging things onto it:
## small things in your hands (hand recipes), planks and rope on the crafting table (table recipes), and
## buildings on the ground (world.gd). Also: what a survivor has discovered, for the notebook.
## The host decides; clients use the same checks to draw pop-ups and hints. Recipes are in tune.gd.

const T = preload("res://scripts/tune.gd")
const Debug = preload("res://scripts/debug.gd")

const UNFINISHED := "unfinished"   # the item type of a half-made thing in your hand


# --- recipes --------------------------------------------------------------------

## The hand or table recipe called `id`, or {}.
static func recipe(id: String) -> Dictionary:
	for r in T.RECIPES:
		if r.id == id:
			return r
	return {}


## Everything that goes into `id` (a recipe or a building) at this island's prices.
static func parts(w, id: String) -> Dictionary:
	if w.S.get("prices", "A") == "B" and T.PRICES_B.has(id):
		return T.PRICES_B[id]
	if T.BUILDS.has(id):
		return T.BUILDS[id].cost
	return recipe(id).parts


## The thing a recipe or building gives, for its name and picture.
static func makes(id: String) -> String:
	return id if T.BUILDS.has(id) else recipe(id).makes


static func label(id: String) -> String:
	return T.BUILDS[id].label if T.BUILDS.has(id) else T.ITEMS[recipe(id).makes].label


## "hand", "table" or "ground".
static func place_of(id: String) -> String:
	return "ground" if T.BUILDS.has(id) else recipe(id).at


static func item_label(it: Dictionary) -> String:
	if it.type == UNFINISHED:
		return "Half-made %s" % label(it.of).to_lower()
	return T.ITEMS[it.type].label


static func points(w, id: String) -> int:
	return int(recipe(id).get("points", 0)) if w.S.ap_on else 0


## "1 fibre, 2 flint": what a half-made thing is still waiting for.
static func need_text(need: Dictionary) -> String:
	var out: Array = []
	for k in need:
		if need[k] > 0:
			out.append("%d %s" % [need[k], T.ITEMS[k].label.to_lower()])
	return ", ".join(out)


# --- discovery ------------------------------------------------------------------

## Is `id` in this survivor's notebook? Once every part has been held, or once made.
static func discovered(w, p: Dictionary, id: String) -> bool:
	if Debug.on(p, "free") or p.get("made", {}).has(id):
		return true
	var known: Dictionary = p.get("known", {})
	return parts(w, id).keys().all(func(k): return known.has(k))


## Every recipe and building there is, in the notebook's order.
static func all_ids() -> Array:
	var out: Array = []
	for place in ["hand", "table"]:
		for r in T.RECIPES:
			if r.at == place:
				out.append(r.id)
	out.append_array(T.BUILDS.keys())
	return out


## Remembers what is in `p`'s hands, and says so when that puts something new in the notebook.
static func notice(w, p: Dictionary, quiet := false) -> void:
	if not p.has("known"):
		p["known"] = {}
		p["made"] = {}
	var fresh: Array = []
	for it in p.slots:
		if it == null:
			continue
		var held: Array = it.parts if it.type == UNFINISHED else [it]
		for part in held:
			if not p.known.has(part.type):
				fresh.append(part.type)
	if fresh.is_empty():
		return
	var before := all_ids().filter(func(id): return discovered(w, p, id))
	for k in fresh:
		p.known[k] = true
	if quiet:
		return
	var new_names: Array = []
	for id in all_ids():
		var word: String = label(id).to_lower()
		if discovered(w, p, id) and not before.has(id) and not new_names.has(word):
			new_names.append(word)
	if not new_names.is_empty():
		w._tell(p, "New in your notebook (B): %s." % ", ".join(new_names))


static func made(w, p: Dictionary, id: String) -> void:
	if not p.has("made"):
		notice(w, p, true)
	p.made[id] = true


# --- making things in your hands --------------------------------------------------

## The hand recipes that take both of these. What the notebook already has comes first; only when
## nothing there fits is something new offered, so the pop-up never shows more than it has to.
static func options(w, p: Dictionary, a: String, b: String) -> Array:
	var all: Array = []
	for r in T.RECIPES:
		if r.at != "hand":
			continue
		var need := parts(w, r.id)
		if need.has(a) and need.has(b) and (a != b or need[a] >= 2):
			all.append(r.id)
	var known := all.filter(func(id):
		if discovered(w, p, id):
			return true
		return parts(w, id).keys().all(func(k): return k == a or k == b or p.get("known", {}).has(k)))
	return known if not known.is_empty() else all


static func _filled(p: Dictionary, i: int) -> bool:
	return i >= 0 and i < p.slots.size() and p.slots[i] != null


## Slot `from` was dragged onto slot `to`. `choice` is the recipe picked in the pop-up, if there was one.
static func combine(w, p: Dictionary, from: int, to: int, choice := "") -> void:
	if from == to or not _filled(p, from) or not _filled(p, to):
		return
	var a: Dictionary = p.slots[from]
	var b: Dictionary = p.slots[to]
	if a.type == UNFINISHED or b.type == UNFINISHED:
		var u := from if a.type == UNFINISHED else to
		_add(w, p, u, to if u == from else from)
		return
	var ids := options(w, p, a.type, b.type)
	if ids.is_empty():
		w._tell(p, "Those don't go together.")
		return
	if choice == "" and ids.size() == 1:
		choice = ids[0]
	if not ids.has(choice):
		w._tell(p, "That can be more than one thing: drag it again and pick.")
		return
	var r := recipe(choice)
	var cost := points(w, choice)
	if not Debug.on(p, "ap") and not Debug.on(p, "free") and cost > int(w.points.get(p.name, 0)):
		w._tell(p, "Not enough points: that costs %d, you have %d." % [cost, int(w.points.get(p.name, 0))])
		return
	var paid := 0 if Debug.on(p, "ap") or Debug.on(p, "free") else cost
	if paid > 0:
		w.points[p.name] = int(w.points.get(p.name, 0)) - paid
	var need: Dictionary = parts(w, choice).duplicate()
	need[a.type] -= 1
	need[b.type] -= 1
	p.act = ""
	if need.values().all(func(n): return n <= 0):
		# the result goes where the recipe's first part was; a kept tool stays in its own slot
		var first: String = parts(w, choice).keys()[0]
		var main := from if a.type == first else to
		var other := to if main == from else from
		var born: float = p.slots[main].born
		if p.slots[main].type == r.get("keep", ""):
			var swap := main
			main = other
			other = swap
		if p.slots[other].type != r.get("keep", ""):
			p.slots[other] = null
		p.slots[main] = null
		_produce(w, p, main, choice, born)
		return
	p.slots[to] = {"type": UNFINISHED, "of": choice, "cost": parts(w, choice).duplicate(), "need": need,
		"parts": [b, a], "paid": paid, "born": w.S.time}
	p.slots[from] = null
	p.sel = to
	notice(w, p)


## One more part onto the half-made thing in slot `u`.
static func _add(w, p: Dictionary, u: int, other: int) -> void:
	var half: Dictionary = p.slots[u]
	var it: Dictionary = p.slots[other]
	if it.type == UNFINISHED:
		w._tell(p, "Finish one thing at a time.")
		return
	if half.need.get(it.type, 0) <= 0:
		w._tell(p, "That %s still needs %s." % [label(half.of).to_lower(), need_text(half.need)])
		return
	half.need[it.type] -= 1
	half.parts.append(it)
	p.slots[other] = null
	p.sel = u
	p.act = ""
	if half.need.values().all(func(n): return n <= 0):
		p.slots[u] = null
		_produce(w, p, u, half.of, w.S.time)


static func _produce(w, p: Dictionary, slot: int, id: String, born: float) -> void:
	var r := recipe(id)
	for n in int(r.get("count", 1)):
		var it: Dictionary = w._new_item(r.makes)
		if T.ITEMS[r.makes].spoil_days > 0.0:
			it.born = born   # cracking a coconut doesn't make it keep longer
		if n == 0:
			p.slots[slot] = it
		else:
			w._drop_at(p.pos, it)
	p.sel = slot
	made(w, p, id)
	notice(w, p)


## Gives back every part of the half-made thing in slot `i`, and the points it cost.
static func take_apart(w, p: Dictionary, i: int) -> void:
	if not _filled(p, i) or p.slots[i].type != UNFINISHED:
		return
	var half: Dictionary = p.slots[i]
	p.slots[i] = null
	for n in half.parts.size():
		var free: int = w._free_slot(p)
		if n == 0:
			p.slots[i] = half.parts[n]
		elif free >= 0:
			p.slots[free] = half.parts[n]
		else:
			w._drop_at(p.pos, half.parts[n])
	if half.paid > 0 and w.points.has(p.name):
		w.points[p.name] += half.paid
	p.act = ""
	w._tell(p, "Taken apart.")


# --- the crafting table -----------------------------------------------------------

static func _counts(items: Array) -> Dictionary:
	var out := {}
	for it in items:
		out[it.type] = out.get(it.type, 0) + 1
	return out


## The table recipe these items are on the way to, or "".
static func table_plan(w, items: Array) -> String:
	var have := _counts(items)
	if have.is_empty():
		return ""
	for r in T.RECIPES:
		if r.at != "table":
			continue
		var need := parts(w, r.id)
		if have.keys().all(func(k): return need.get(k, 0) >= have[k]):
			return r.id
	return ""


static func _fits_table(w, b: Dictionary, kind: String) -> bool:
	return kind != UNFINISHED and table_plan(w, b.get("on", []) + [{"type": kind}]) != ""


## What E (or a drag, with `only` >= 0) would do at this table: {act, slot}, or {}.
static func table_use(w, p: Dictionary, b: Dictionary, only := -1) -> Dictionary:
	var on: Array = b.get("on", [])
	if only >= 0:
		if _filled(p, only):
			return {"act": "put", "slot": only} if _fits_table(w, b, p.slots[only].type) else {}
		return {"act": "takeback", "slot": only} if not on.is_empty() else {}
	var free: int = w._free_slot(p)
	var back := {"act": "takeback", "slot": free} if free >= 0 and not on.is_empty() else {}
	var sel: int = w._sel(p)
	if not back.is_empty() and (sel < 0 or p.slots[sel] == null):
		return back   # an empty hand takes back, before anything in the other slot goes on
	var i: int = w._slot_with(p, func(k): return _fits_table(w, b, k))
	return {"act": "put", "slot": i} if i >= 0 else back


## A "put" or "takeback" that ran its full time.
static func table_finish(w, p: Dictionary, b: Dictionary, act: String, only := -1) -> void:
	var u := table_use(w, p, b, only)
	if u.get("act", "") != act:
		w._tell(p, "That doesn't work now.")
		return
	if not b.has("on"):
		b["on"] = []
	var i: int = u.slot
	if act == "takeback":
		p.slots[i] = b.on.pop_back()
		notice(w, p)
		return
	var on: Array = b.on + [p.slots[i]]
	var id := table_plan(w, on)
	var need := parts(w, id)
	var have := _counts(on)
	var full: bool = need.keys().all(func(k): return have.get(k, 0) >= need[k])
	if full and points(w, id) > int(w.points.get(p.name, 0)):
		w._tell(p, "Not enough points.")
		return
	p.slots[i] = null
	w._emptied(p, i)
	if not full:
		b.on = on
		return
	if points(w, id) > 0:
		w.points[p.name] -= points(w, id)
	b.on = []
	var r := recipe(id)
	for n in int(r.get("count", 1)):
		w._drop_at(b.pos + Vector2(0, 26), w._new_item(r.makes))
	made(w, p, id)
	w._tell(p, "Made: %s." % T.ITEMS[r.makes].label.to_lower())
