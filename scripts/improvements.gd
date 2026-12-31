extends RefCounted
## What the improvements on walls and gates do once they are on (the rows are T.FITS, building.gd puts them in):
## stone foot, spikes, shelf, lamp, bell and daub. b.fits = {place: id}. They keep doing it with the building
## switch off, except the two that change breaking. The host decides; clients use the same checks for their hints.

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const Sk = preload("res://scripts/skills.gd")

const LABELS := {"lamp_fill": "Filling the lamp", "lamp_light": "Lighting the lamp", "bell_muffle": "Stuffing it with moss",
	"shelf_put": "Putting it on the shelf", "shelf_take": "Taking it off the shelf"}
const NOT_ON_A_SHELF := ["torch_lit", "lizard"]   # one burns, one walks off


static func has(b: Dictionary, id: String) -> bool:
	return id in b.get("fits", {}).values()


static func _selected(w, p: Dictionary) -> String:
	var i: int = w._sel(p)
	return "" if i < 0 or p.slots[i] == null else p.slots[i].type


## Filling and lighting a lamp, and muffling a bell: they go before anything else the thing in hand would do here.
static func use_first(w, p: Dictionary, b: Dictionary) -> Dictionary:
	if float(b.get("burn", 0.0)) > 0.0:
		return {}
	var held := _selected(w, p)
	if has(b, "lamp") and not b.get("lit", false):
		if held == "resin" and float(b.get("oil", 0.0)) <= 0.0:
			return {"act": "lamp_fill", "slot": w._sel(p)}
		if held in ["torch_lit", "fire_bow"] and float(b.get("oil", 0.0)) > 0.0:
			return {"act": "lamp_light", "slot": w._sel(p)}
	if has(b, "bell") and held == "moss" and not b.get("quiet", false):
		return {"act": "bell_muffle", "slot": w._sel(p)}
	return {}


## The shelf: what you have selected goes on, else the last thing comes off.
static func use_shelf(w, p: Dictionary, b: Dictionary) -> Dictionary:
	if not has(b, "shelf") or float(b.get("burn", 0.0)) > 0.0:
		return {}
	var held := _selected(w, p)
	var items: Array = b.get("shelf", [])
	if held != "" and not held in NOT_ON_A_SHELF and items.size() < T.SHELF_HOLDS:
		return {"act": "shelf_put", "slot": w._sel(p)}
	if not items.is_empty() and w._free_slot(p) >= 0:
		return {"act": "shelf_take", "slot": -1}
	return {}


static func start(w, p: Dictionary, b: Dictionary, u: Dictionary) -> void:
	var secs: float = T.TIME_ADD
	if u.act == "shelf_take" and b.owner != p.name:   # taking from somebody else's, as from a stash
		secs = Sk.steal_time(T.TIME_TAKE, w.level(p, "sneaking"))
	w._start(p, u.act, secs, LABELS[u.act], {"id": b.id})


## The end of one of the acts above. Asked again: things change while you work.
static func finish(w, p: Dictionary, b: Dictionary, act: String) -> void:
	if b.is_empty():
		w._tell(p, "It's gone.")
		return
	var u: Dictionary = w.build_use(p, b)
	if u.get("act", "") != act:
		w._tell(p, "That doesn't work now.")
		return
	var i: int = u.slot
	match act:
		"lamp_fill":
			_spend(w, p, i)
			b["oil"] = T.LAMP_SECS
		"lamp_light":
			b["lit"] = true
			if p.slots[i].type == "fire_bow":
				var bow: Dictionary = p.slots[i]
				bow["uses"] = int(bow.get("uses", T.TOOLS.fire_bow.uses)) - 1
				if bow.uses <= 0:
					_spend(w, p, i)
					w._tell(p, "Your fire bow wore out.")
		"bell_muffle":
			_spend(w, p, i)
			b["quiet"] = true
		"shelf_put":
			if not b.has("shelf"):
				b["shelf"] = []
			b.shelf.append(p.slots[i])
			_spend(w, p, i)
		"shelf_take":
			p.slots[w._free_slot(p)] = b.shelf.pop_back()


static func _spend(w, p: Dictionary, i: int) -> void:
	p.slots[i] = null
	w._emptied(p, i)


static func hint(w, me: Dictionary, b: Dictionary, u: Dictionary) -> String:
	match u.act:
		"lamp_fill": return "E: put resin in the lamp"
		"lamp_light": return "E: light the lamp"
		"bell_muffle": return "E: stuff the bell with moss"
		"shelf_put": return "E: put %s on the shelf" % T.ITEMS[me.slots[u.slot].type].label.to_lower()
	return "E: take %s off the shelf" % T.ITEMS[b.shelf.back().type].label.to_lower()


## How many shelves `owner` has, the started ones too.
static func shelves(w, owner: String) -> int:
	return w.S.builds.filter(func(b): return b.owner == owner and (has(b, "shelf") or b.get("fit", {}).get("id", "") == "shelf")).size()


## The real things that are on or in what `b` carries: they drop when it is broken, burns or is replaced.
static func contents(w, b: Dictionary) -> Array:
	var out: Array = b.get("shelf", []).duplicate()
	if float(b.get("oil", 0.0)) > 0.0 and not b.get("lit", false):   # unburnt resin
		out.append(w._new_item("resin"))
	return out


## The improvement `id` is coming off `b`.
static func removed(w, b: Dictionary, id: String) -> void:
	if id == "shelf":
		for it in b.get("shelf", []):
			w._drop_at(b.pos, it)
		b.erase("shelf")
	elif id == "lamp":
		if float(b.get("oil", 0.0)) > 0.0 and not b.get("lit", false):
			w._drop_at(b.pos, w._new_item("resin"))
		b.erase("oil")
		b.erase("lit")
	elif id == "bell":
		b.erase("quiet")
	elif id == "daub":
		b.erase("clay")


## A stranger opened or untied the gate. Moss swallows one ring.
static func ring(w, b: Dictionary, maker: Dictionary) -> void:
	if not has(b, "bell"):
		return
	if b.get("quiet", false):
		b.erase("quiet")
		return
	var noise: String = "can" if b.fit_cost.hook.has("empty_can") else "shell"
	w._fx(T.ALARMS[noise].fx, b.pos)
	w.noise(noise, b.pos, maker)


## `p` works at breaking `b`: by hand, spikes prick every few seconds of it. Never the owner, never with a tool in
## hand, and never below the floor.
static func prick(w, p: Dictionary, b: Dictionary, dt: float) -> void:
	if b.is_empty() or b.owner == p.name or not has(b, "spikes"):
		return
	var tool_: Dictionary = T.TOOLS.get(_selected(w, p), {})
	if tool_.has("cut") or tool_.has("mine"):
		return
	p["spiked"] = float(p.get("spiked", 0.0)) + dt
	if p.spiked < T.SPIKE_EVERY - 0.001:
		return
	p.spiked -= T.SPIKE_EVERY
	if w.Debug.on(p, "god") or p.hp <= T.SPIKE_FLOOR:
		return
	p.hp = maxf(T.SPIKE_FLOOR, p.hp - T.SPIKE_HURT)
	p.hurt = 0.3
	w._tell(p, "The spikes cut your hands.")


## `secs` whole real seconds (none while paused): the lit lamps burn down.
static func burn(w, secs: int) -> void:
	for b in w.S.builds:
		if b.get("lit", false):
			b.oil -= secs
			if b.oil <= 0.0:
				b.erase("oil")
				b.erase("lit")


# --- pictures (stand-ins until the Aseprite drawings are in) ------------------------

## The things that went in, small, at their place on the build.
static func draw(ci: CanvasItem, w, b: Dictionary) -> void:
	if has(b, "daub") and not w.Fire.clayed(w, b):
		Art.coating(ci, b.kind, "clay")
	if has(b, "stone_foot"):
		for x in [-10, 10]:
			Art.item(ci, Vector2(x, 8), "stone", 0.7)
	if has(b, "spikes"):
		for x in [-12, 0, 12]:
			Art.item(ci, Vector2(x, 9), "flint", 0.55)
	if has(b, "shelf"):
		Art.item(ci, Vector2(0, -6), "plank", 1.3)
		var items: Array = b.get("shelf", [])
		for i in items.size():
			Art.item(ci, Vector2((i - 1) * 12.0, -14), Art.pic(items[i]), 0.65)
	if has(b, "lamp"):
		Art.item(ci, Vector2(11, -14), "empty_bottle", 0.85)
		if float(b.get("oil", 0.0)) > 0.0:
			Art.item(ci, Vector2(11, -10), "resin", 0.45)
		if b.get("lit", false):
			Art.item(ci, Vector2(11, -24), "torch_lit", 0.55)
	if has(b, "hearth"):
		for at in [Vector2(-16, 2), Vector2(-9, 10), Vector2(9, 10), Vector2(16, 2)]:
			Art.item(ci, at, "stone", 0.6)
	if has(b, "spit"):
		for x in [-9, 0, 9]:
			Art.item(ci, Vector2(x, -20), "branch", 0.6)
		Art.item(ci, Vector2(-14, -18), "vine" if b.fit_cost.hook.has("vine") else "fibre", 0.5)
	if has(b, "whetstone"):
		Art.item(ci, Vector2(-17, -6), "stone", 0.8)
	if has(b, "saw_edge"):
		Art.item(ci, Vector2(17, -6), "flint", 0.8)
	if has(b, "bell"):
		var made: Dictionary = b.fit_cost.hook
		var kind: String = "empty_can" if made.has("empty_can") else "shell"
		for x in [-12, -4]:
			Art.item(ci, Vector2(x, -14), kind, 0.6)
		if b.get("quiet", false):
			Art.item(ci, Vector2(-8, -12), "moss", 0.6)


## The parts of a started improvement that are in so far.
static func draw_started(ci: CanvasItem, b: Dictionary, row: Dictionary) -> void:
	var y: float = {"foot": 9.0, "hook": -14.0}.get(row.place, -2.0)
	var parts: Array = b.fit.parts
	for i in parts.size():
		Art.item(ci, Vector2((i - (parts.size() - 1) / 2.0) * 11.0, y), Art.pic(parts[i]), 0.6)
