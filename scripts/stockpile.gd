extends RefCounted
## The stockpile of the new building system: a build that holds real items of one kind in `b.items`, for anybody to
## put in and take out. Outlines and started improvements nearby draw from it (building.gd). The host decides.

const T = preload("res://scripts/tune.gd")

const KIND := "stockpile"
const LABELS := {"pile_put": "Stocking", "pile_take": "Taking"}


static func holds() -> int:
	return int(T.NEW_BUILDS[KIND].holds)


## What E does at a finished stockpile: put in what fits, else take one. {act, slot}, or {} for nothing.
static func use(w, p: Dictionary, b: Dictionary) -> Dictionary:
	var items: Array = b.get("items", [])
	if items.size() < holds():
		var i: int = w._slot_with(p, func(k): return k in T.STOCKPILE_KINDS and (items.is_empty() or items[0].type == k))
		if i >= 0:
			return {"act": "pile_put", "slot": i}
	if not items.is_empty() and w._free_slot(p) >= 0:
		return {"act": "pile_take", "slot": -1}
	return {}


## The end of a pile_put or pile_take. Asked again: somebody else may have been quicker.
static func finish(w, p: Dictionary, b: Dictionary, act: String) -> void:
	var u := use(w, p, b)
	if u.get("act", "") != act:
		w._tell(p, "Someone got there first.")
		return
	if act == "pile_take":
		p.slots[w._free_slot(p)] = b.items.pop_back()
		return
	var kind: String = p.slots[u.slot].type
	for i in [u.slot] + range(p.slots.size()):   # all you carry of it
		if b.items.size() < holds() and p.slots[i] != null and p.slots[i].type == kind:
			b.items.append(p.slots[i])
			p.slots[i] = null
			w._emptied(p, i)


## Why nothing happens at this one.
static func nothing_text(b: Dictionary) -> String:
	var items: Array = b.get("items", [])
	if items.is_empty():
		return "Holds %d branches, logs, planks, stones, leaves, clay or dry grass." % holds()
	return "Your hands are full!"


## The nearest stockpile that building `b` may draw a piece from for `p`: their own or the build owner's, close
## enough, with something `wanted` on top. {} if there is none.
static func source(w, p: Dictionary, b: Dictionary, wanted: Callable) -> Dictionary:
	var best := {}
	var bd: float = T.STOCKPILE_REACH
	for s in w.S.builds:
		if s.kind != KIND or not s.done or s.owner not in [p.name, b.owner] or s.get("items", []).is_empty():
			continue
		var d: float = s.pos.distance_to(b.pos)
		if d <= bd and wanted.call(s.items.back().type):
			bd = d
			best = s
	return best
