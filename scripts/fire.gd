extends RefCounted
## Campfires, torches, burning builds and clay, and eating (making things is scripts/craft.gd). The host decides; clients use the same checks
## for their hints. Numbers are in tune.gd.

const T = preload("res://scripts/tune.gd")
const Sk = preload("res://scripts/skills.gd")
const Animals = preload("res://scripts/animals.gd")
const Traps = preload("res://scripts/traps.gd")
const Debug = preload("res://scripts/debug.gd")
const TallGrass = preload("res://scripts/tall_grass.gd")
const Building = preload("res://scripts/building.gd")
const Roof = preload("res://scripts/roof.gd")
const Improve = preload("res://scripts/improvements.gd")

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
	if not T.BURN_SECS.has(kind) or burning(e) or clayed(w, e) or Improve.has(e, "daub"):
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
	if it.type == "bottle":
		w._drop_at(p.pos, w._new_item("empty_bottle"))
	if it.type == "cooked_crab":
		p.slots[i] = w._new_item("red_claw")   # what is left of it
	if it.type in ["pumpkin", "cooked_pumpkin"]:
		p.slots[i] = w._new_item("pumpkin_seed")
	if it.type == "half_coconut":
		p.slots[i] = w._new_item("shell")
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
		if float(e.get("embers", 0.0)) > 0.0:
			if selected and is_water(k):
				return "douse"
			return "feed" if T.FUEL.has(k) and w._fire_has_room(e, T.FUEL[k]) else ""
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
	if kind in ["leaf_wall", "log_wall", "gate"]:
		if k == "clay" and not clayed(w, e):
			return "clay"
		if k == "resin" and kind == "log_wall" and not e.get("resin", false):
			return "resin"
	return ""


## Charcoal pieces that can be taken: none while there are flames or embers. A doused fire keeps its own.
static func charcoal_in(e: Dictionary) -> int:
	if e.get("kind", "") != "campfire" or not e.get("done", false) or not e.out or float(e.get("embers", 0.0)) > 0.0 or burning(e):
		return 0
	return int(e.get("char", 0))


## {act, slot} for what E would do, {} for nothing. The selected slot wins; lighting a fire comes before feeding it.
## With an empty hand selected, a cold campfire gives charcoal before anything in the other slot is used.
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
	if u.act == "douse" and e.get("kind", "") == "campfire":
		secs = T.TIME_DOUSE
	if u.act == "ignite" and Roof.would_catch(w, e):
		w._tell(p, Roof.FIRE)
		return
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
	if act == "charcoal" or act == "dip":
		e["char"] = charcoal_in(e) - 1
		if e.char == 0:
			e.erase("doused")
		p.slots[i] = w._new_item("charcoal" if act == "charcoal" else "pen_charcoal")
		return true
	var item: String = p.slots[i].type
	if act == "ignite" and Roof.would_catch(w, e):   # the roof went up while you were at it
		w._tell(p, Roof.FIRE)
		return false
	match act:
		"cook":
			var raw: Array = [i]
			if Improve.has(e, "spit"):   # everything raw you carry, in one go; a lizard only if it's the one you meant
				raw = range(p.slots.size()).filter(func(j): return p.slots[j] != null and T.COOKS_INTO.has(p.slots[j].type) and (j == i or p.slots[j].type != "lizard"))
			for j in raw:
				_cook(w, p, j)
			w._tell(p, "Cooked!")
		"feed":
			_spend(w, p, i)
			feed(e, item, Sk.fuel_mult(w.level(p, "survival")))
		"tinder":
			_spend(w, p, i)
			e["tinder"] = true
		"ignite":
			Sk.earn(w, p, "survival", T.XP_LIGHT)
			e.out = false
			e["tinder"] = false
			e["big"] = false
			resize(e)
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
			douse(w, e)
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


static func _cook(w, p: Dictionary, i: int) -> void:
	var item: String = p.slots[i].type
	if item == "lizard":   # alive until now, and its colour goes with it
		p.slots[i] = w._new_item(T.COOKS_INTO[item])
	else:
		p.slots[i].type = T.COOKS_INTO[item]   # same age: cooking doesn't make it keep longer
	if item in ["crab", "egg", "sweet_potato", "pumpkin", "taro"]:
		p.slots[i].born = w.S.time   # a crab was alive until now; cooked roots and pumpkin keep two days from the fire
	Sk.earn(w, p, "survival", T.XP_COOK)


static func _spend(w, p: Dictionary, i: int) -> void:
	p.slots[i] = null
	w._emptied(p, i)


# --- the campfire itself -------------------------------------------------------

## A branch or log goes on. On embers it burns again at once.
static func feed(e: Dictionary, item: String, mult := 1.0) -> void:
	e.fuel += T.FUEL[item] * mult
	if item == "log":
		var logs: Array = e.get("logs", [])
		logs.append(T.CHAR_CLOCK)   # its own clock to charcoal, which runs only while there are flames
		e["logs"] = logs
	if float(e.get("embers", 0.0)) > 0.0:
		e["embers"] = 0.0
		e.out = false
	resize(e)


## Low or big. The gap between the two numbers stops it flickering.
static func resize(e: Dictionary) -> void:
	if e.fuel >= T.FIRE_BIG_AT - 0.001:
		e["big"] = true
	elif e.fuel < T.FIRE_SMALL_UNDER - 0.001 or not e.has("big"):
		e["big"] = false


## Water: flames or embers go out at once, unburnt wood and charcoal stay. A burning wall or stash is saved.
static func douse(w, e: Dictionary) -> void:
	e.erase("burn")
	if e.get("kind", "") != "campfire":
		return
	e.out = true
	e["tinder"] = false
	e["embers"] = 0.0
	e["big"] = false
	e["doused"] = true
	w._fx("steam", e.pos, e.id)


## `secs` real seconds of one campfire.
static func _campfire(w, b: Dictionary, secs: float) -> void:
	if b.out:
		if float(b.get("embers", 0.0)) > 0.0:
			b["embers"] = maxf(0.0, b.embers - secs)
		return
	var rate := 1.0 / T.HEARTH_FUEL if Improve.has(b, "hearth") else 1.0   # fuel used each second of flames
	var flames := minf(secs, b.fuel / rate)
	b.fuel -= flames * rate
	var logs: Array = b.get("logs", [])
	for i in range(logs.size() - 1, -1, -1):
		logs[i] -= flames
		if logs[i] <= 0.001:
			logs.remove_at(i)
			b["char"] = mini(T.CHAR_MOST, int(b.get("char", 0)) + T.CHAR_PER_LOG)
			b.erase("doused")
			w._fx("charred", b.pos, b.id)
	if b.fuel <= 0.001:
		b.fuel = 0.0
		b.out = true
		b["tinder"] = false
		b["big"] = false
		b["embers"] = T.EMBER_SECS
	else:
		resize(b)


static func burn(w, secs: float) -> void:
	if secs <= 0.0:
		return
	for b in w.S.builds:
		if b.kind == "campfire" and b.done:
			_campfire(w, b, secs)


## The radius of the light a campfire (or a burning wall or stash) gives, 0 for none.
static func light_radius(e: Dictionary) -> float:
	if burning(e):
		return T.BURN_LIGHT
	if e.get("lit", false):
		return T.LAMP_LIGHT
	if e.get("kind", "") != "campfire" or not e.get("done", false):
		return 0.0
	if not e.out:
		return T.FIRE_BIG_LIGHT if e.get("big", false) else T.FIRE_LOW_LIGHT
	return T.FIRE_EMBER_LIGHT if float(e.get("embers", 0.0)) > 0.0 else 0.0


## Islands saved while fires burned on game time: the wood becomes real seconds (6 game hours = 1 branch = 60 s),
## and a burnt-out fire keeps its charcoal. Done once.
static func convert_old(S: Dictionary) -> void:
	if S.get("fire_secs", false):
		return
	S["fire_secs"] = true
	for b in S.get("builds", []):
		if b.get("kind", "") != "campfire" or not b.get("done", false):
			continue
		if b.fuel <= 0.0 and b.out and not b.has("char"):
			b["char"] = T.OLD_CHARCOAL
		b.fuel = minf(T.FIRE_MAX_SECS, b.fuel / (6.0 * 3600.0) * T.FUEL.branch)
		resize(b)


# --- fire hurts -----------------------------------------------------------------

## Flames under a survivor's feet at `at`: a burning campfire, or burning grass.
static func in_flames(w, at: Vector2) -> bool:
	for b in w.S.builds:
		if b.kind == "campfire" and b.done and not b.out and at.distance_to(b.pos) <= T.FLAME_REACH:
			return true
	for k in w.S.get("burnt", {}):
		if w.S.burnt[k].left > 0.0:
			var g: Dictionary = w.map.decor.grass.patch(k)
			if not g.is_empty() and TallGrass.inside(g, at):
				return true
	return false


## A step from `from` to `to` that goes into (or deeper into) flames. Bots and animals don't take one.
static func into_fire(w, from: Vector2, to: Vector2) -> bool:
	for b in w.S.builds:
		if b.kind == "campfire" and b.done and not b.out:
			var d: float = to.distance_to(b.pos)
			if d < T.FIRE_AVOID and d < from.distance_to(b.pos):
				return true
	for k in w.S.get("burnt", {}):
		if w.S.burnt[k].left > 0.0:
			var g: Dictionary = w.map.decor.grass.patch(k)
			if not g.is_empty() and TallGrass.inside(g, to) and not TallGrass.inside(g, from):
				return true
	return false


## `dir`, or the nearest way to the side of it that stays out of the flames.
static func round_fires(w, from: Vector2, dir: Vector2) -> Vector2:
	for turn in [0.0, 0.8, -0.8, 1.6, -1.6, 2.3, -2.3]:
		var d := dir.rotated(turn)
		if not into_fire(w, from, from + d * 14.0):
			return d
	return dir


## The same 2 health in the same rhythm, however many fires. The rhythm runs on after stepping out, so hopping
## in and out neither saves nor costs anything.
static func _scorch(w, p: Dictionary, secs: float) -> void:
	var was := float(p.get("burn_cd", 0.0))
	var left := was - secs
	if left > 0.0001:
		p["burn_cd"] = left
		return
	p["burn_cd"] = 0.0
	if p.asleep or p.down or Traps.tied(p) or Debug.on(p, "god") or not in_flames(w, p.pos):
		return
	p["burn_cd"] = T.FLAME_HURT_EVERY + (left if was > 0.0 else 0.0)
	p.hp -= T.FLAME_HURT
	w._fx("scorch", p.pos)
	if p.hp <= 0.0:
		w._down(p, {})


static func light_torch(w, p: Dictionary, i: int) -> void:
	var long := float(p.slots[i].get("long", 1.0))
	p.slots[i] = w._new_item("torch_lit")
	if long != 1.0:
		p.slots[i]["long"] = long
		p.slots[i].left *= long


# --- time passing ---------------------------------------------------------------

## `secs` real seconds (0 while the island is paused): torches burn down, burning builds burn away.
static func tick(w, secs: float) -> void:
	if secs <= 0.0:
		return
	for p in w.S.players.values():
		_scorch(w, p, secs)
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
				if b.has("fit"):
					Building.call_off(w, b)
				for it in Improve.contents(w, b):   # what was on it lies in the ashes
					w._drop_at(b.pos, it)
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
