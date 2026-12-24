extends RefCounted
## Campfires, torches, burning builds and clay, and eating (making things is scripts/craft.gd). The host decides; clients use the same checks
## for their hints. Numbers are in tune.gd.

const T = preload("res://scripts/tune.gd")
const Animals = preload("res://scripts/animals.gd")

## What the bar over your head says.
const LABELS := {"add": "Adding", "cook": "Cooking", "feed": "Feeding the fire", "tinder": "Laying tinder",
	"ignite": "Lighting the fire", "torch": "Lighting the torch", "burn": "Setting it alight", "douse": "Putting it out",
	"clay": "Smearing clay", "resin": "Smearing resin", "charcoal": "Taking charcoal", "dip": "Dipping the pen"}


static func is_water(kind: String) -> bool:
	return kind == "bottle" or kind == "shell_water"


static func burning(e: Dictionary) -> bool:
	return float(e.get("burn", 0.0)) > 0.0


static func clayed(w, e: Dictionary) -> bool:
	return float(e.get("clay", 0.0)) > w.S.time


## Would a torch set this finished wall or stash alight?
static func burnable(w, e: Dictionary) -> bool:
	var kind: String = e.get("kind", "leaf_stash")
	if not T.BURN_SECS.has(kind) or burning(e) or clayed(w, e):
		return false
	return kind != "log_wall" or e.get("resin", false)


## The plane still smoulders on the first day.
static func plane_smoulders(w) -> bool:
	return int(w.S.time / T.DAY) + 1 <= T.TORCH_PLANE_DAY


## Eating or drinking what is in slot `i` ran its full time.
static func consume(w, p: Dictionary, i: int, eater := {}) -> void:
	var it = p.slots[i]
	if it == null:
		return
	var fed: Dictionary = p if eater.is_empty() else eater   # someone collapsed is fed from your hand
	fed.hunger = minf(100.0, fed.hunger + T.ITEMS[it.type].food)
	fed.thirst = minf(100.0, fed.thirst + T.ITEMS[it.type].water)
	if it.type == "taro":   # raw, it burns; it never takes the last of anyone's health
		fed.hp = maxf(1.0, fed.hp - T.TARO_BURN)
		w._tell(fed, "Your mouth burns. Taro needs a fire.")
	if it.type == "shell_water":
		use_water(w, p, i)
		return
	p.slots[i] = null
	if it.type == "can":
		w._drop_at(p.pos, w._new_item("empty_can"))   # at your feet, so it never fills a slot by itself
	if it.type == "cooked_crab":
		p.slots[i] = w._new_item("red_claw")   # what is left of it
	if it.type in ["pumpkin", "cooked_pumpkin"]:
		p.slots[i] = w._new_item("pumpkin_seed")
	if it.type == "half_coconut":
		p.slots[i] = w._new_item("shell")
		w._drop_at(p.pos, w._new_item("husk"))
	w._emptied(p, i)


## One drink or one splash out of the water in slot `i`.
static func use_water(w, p: Dictionary, i: int) -> void:
	var it: Dictionary = p.slots[i]
	if it.type == "shell_water":
		it["uses"] = int(it.get("uses", T.TOOLS.shell_water.uses)) - 1
		if it.uses > 0:
			return
		w._tell(p, "The shell cracked.")
	p.slots[i] = null
	w._emptied(p, i)


# --- using what you hold on a campfire, wall or stash ---------------------------

## What the item in slot `i` would do at this finished campfire, wall or stash: an act, or "".
static func _use_of(w, p: Dictionary, e: Dictionary, i: int, selected: bool) -> String:
	var k: String = p.slots[i].type
	var kind: String = e.get("kind", "leaf_stash")
	if burning(e):
		if selected and is_water(k):
			return "douse"
		return "torch" if k == "torch" else ""
	if kind == "campfire":
		if e.out:
			var has := func(want: String) -> bool: return p.slots.any(func(it): return it != null and it.type == want)
			var laid: bool = e.get("tinder", false)
			if e.fuel > 0.0:
				if k == "torch_lit" or (laid and k == "fire_bow"):
					return "ignite"
				if laid and ((k == "flint" and has.call("steel")) or (k == "steel" and has.call("flint"))):
					return "ignite"
			if k == "tinder" and not laid:
				return "tinder"
			if k == "pen" and charcoal_in(e) > 0:
				return "dip"
		else:
			if selected and is_water(k):
				return "douse"
			if k == "torch":
				return "torch"
			if T.COOKS_INTO.has(k):
				return "cook"
		return "feed" if T.FUEL.has(k) and w._fire_has_room(e, T.FUEL[k]) else ""
	# walls and leaf stashes: only what you have selected, so nothing gets burned or used up by accident
	if not selected:
		return ""
	if k == "torch_lit":
		return "burn" if burnable(w, e) else ""
	if kind in ["leaf_wall", "log_wall"]:
		if k == "clay" and not clayed(w, e):
			return "clay"
		if k == "resin" and kind == "log_wall" and not e.get("resin", false):
			return "resin"
	return ""


## Charcoal pieces left in a campfire that burned out. A doused fire still has its wood, so it has none.
static func charcoal_in(e: Dictionary) -> int:
	if e.get("kind", "") != "campfire" or not e.get("done", false) or not e.out or e.fuel > 0.0 or burning(e):
		return 0
	return int(e.get("char", T.CHARCOAL_PER_FIRE))


## {act, slot} for what E would do, {} for nothing. The selected slot wins; lighting a fire comes before feeding it.
## With an empty hand selected, a burnt-out campfire gives charcoal before anything in the other slot is used.
static func use(w, p: Dictionary, e: Dictionary) -> Dictionary:
	var free: int = w._free_slot(p)
	var take := {"act": "charcoal", "slot": free} if free >= 0 and charcoal_in(e) > 0 else {}
	if not take.is_empty() and (w._sel(p) < 0 or p.slots[w._sel(p)] == null):
		return take
	var later := {}
	for i in [w._sel(p)] + range(p.slots.size()):
		if i < 0 or p.slots[i] == null:
			continue
		var act := _use_of(w, p, e, i, i == w._sel(p))
		if act == "ignite":
			return {"act": act, "slot": i}
		if act != "" and later.is_empty():
			later = {"act": act, "slot": i}
	return later if not later.is_empty() else take


static func start(w, p: Dictionary, e: Dictionary, u: Dictionary) -> void:
	var secs: float = {"cook": T.TIME_COOK, "ignite": T.TIME_IGNITE}.get(u.act, T.TIME_ADD)
	w._start(p, u.act, secs, LABELS[u.act], {"id": e.id})


## A campfire, wall or stash action that ran its full time. False = it didn't happen (so it costs nothing).
static func finish(w, p: Dictionary, act: String, id: int) -> bool:
	var e: Dictionary = w._find_by_id(w.S.builds, id)
	if e.is_empty():
		e = w._find_by_id(w.S.stashes, id)
	if e.is_empty():
		w._tell(p, "It's gone.")
		return false
	var u := use(w, p, e)
	if u.get("act", "") != act:
		w._tell(p, "That doesn't work now.")
		return false
	var i: int = u.slot
	if act == "charcoal":
		e["char"] = charcoal_in(e) - 1
		p.slots[i] = w._new_item("charcoal")
		return true
	if act == "dip":
		e["char"] = charcoal_in(e) - 1
		p.slots[i] = w._new_item("pen_charcoal")
		return true
	var item: String = p.slots[i].type
	match act:
		"cook":
			p.slots[i].type = T.COOKS_INTO[item]   # same age: cooking doesn't make it keep longer
			if item in ["crab", "sweet_potato", "pumpkin", "taro"]:
				p.slots[i].born = w.S.time   # a crab was alive until now; cooked roots and pumpkin keep two days from the fire
			w._tell(p, "Cooked!")
		"feed":
			_spend(w, p, i)
			e.fuel += T.FIRE_BRANCH_HOURS * 3600.0 * T.FUEL[item]
		"tinder":
			_spend(w, p, i)
			e["tinder"] = true
		"ignite":
			e.out = false
			e["tinder"] = false
			if item == "fire_bow":
				var bow: Dictionary = p.slots[i]
				bow["uses"] = int(bow.get("uses", T.TOOLS.fire_bow.uses)) - 1
				if bow.uses <= 0:
					_spend(w, p, i)
					w._tell(p, "Your fire bow wore out.")
		"torch":
			light_torch(w, p, i)
		"douse":
			use_water(w, p, i)
			e.erase("burn")
			if e.get("kind", "") == "campfire":
				e.out = true
				e["tinder"] = false
		"burn":
			e["burn"] = float(T.BURN_SECS[e.get("kind", "leaf_stash")])
			for q in w.S.players.values():
				if q.name != p.name and q.pos.distance_to(e.pos) <= T.SMELL_RANGE:
					w._tell(q, "You smell smoke nearby...")
		"clay":
			_spend(w, p, i)
			e["clay"] = w.S.time + T.CLAY_DAYS * T.DAY
		"resin":
			_spend(w, p, i)
			e["resin"] = true
	return true


static func _spend(w, p: Dictionary, i: int) -> void:
	p.slots[i] = null
	w._emptied(p, i)


static func light_torch(w, p: Dictionary, i: int) -> void:
	p.slots[i] = w._new_item("torch_lit")


# --- time passing ---------------------------------------------------------------

## `secs` real seconds (0 while the island is paused): torches burn down, burning builds burn away.
static func tick(w, secs: float) -> void:
	if secs <= 0.0:
		return
	for p in w.S.players.values():
		for i in p.slots.size():
			if p.slots[i] != null and p.slots[i].type == "torch_lit":
				p.slots[i].left -= secs
				if p.slots[i].left <= 0.0:
					_spend(w, p, i)
					w._tell(p, "Your torch burned out.")
	for g in w.S.ground.duplicate():
		if g.item.type == "torch_lit":
			g.item.left -= secs
			if g.item.left <= 0.0:
				w.S.ground.erase(g)
	for b in w.S.builds.duplicate():
		if burning(b):
			b.burn -= secs
			if b.burn <= 0.0:
				w.S.builds.erase(b)
				w._index_walls()
	for st in w.S.stashes.duplicate():
		if burning(st):
			st.burn -= secs
			if st.burn <= 0.0:   # the stash is lost; what was in it lies in the ashes
				for it in st.items:
					Animals.unstored(w, it)
					w._drop_at(st.pos, it)
				w.S.stashes.erase(st)
