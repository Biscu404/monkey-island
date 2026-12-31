extends RefCounted
## What the improvements on walls and gates do once they are on (the rows are T.FITS, building.gd puts them in):
## stone foot, spikes, shelf, lamp, bell and daub. b.fits = {place: id}. They keep doing it with the building
## switch off, except the two that change breaking. The host decides; clients use the same checks for their hints.

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const Sk = preload("res://scripts/skills.gd")
const BuildArt = preload("res://scripts/build_art.gd")
const Roof = preload("res://scripts/roof.gd")
const Damage = preload("res://scripts/damage.gd")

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


# --- pictures -------------------------------------------------------------------------

# what goes into each, back to front, by the names of the part pictures
const LAYERS := {"daub": ["clay", "dry_grass"], "stone_foot": ["stone"], "spikes": ["resin", "flint"],
	"shelf": ["plank", "tie"], "lamp": ["empty_bottle", "tie"], "bell": ["tie", "shell", "empty_can"],
	"hearth": ["clay", "stone"], "spit": ["branch", "tie"], "whetstone": ["clay", "stone"], "saw_edge": ["flint", "rope"]}


## A picture that lies over the campfire (36 x 32, the fire at 6, 5 in it) or the crafting table (same size).
static func _over(ci: CanvasItem, kind: String, file: String, tint := Color.WHITE) -> void:
	var tex: Texture2D = BuildArt.tex(file)
	if tex == null:
		return
	var at := Art.build_rect(Vector2.ZERO, kind).position
	if kind == "campfire":
		at -= Vector2(6, 5) * 2.0
	ci.draw_texture_rect(tex, Rect2(at, tex.get_size() * 2.0), false, tint)


## The shelf shows its front, or the face of a wall seen from the side that has nothing built against it.
static func _shelf_file(how: String) -> String:
	if how in ["_side", "_tee_left"]:
		return "shelf_side"
	return "shelf_side_left" if how == "_tee_right" else "shelf"


## The things that went in, over the finished build and its damage.
static func draw(ci: CanvasItem, w, b: Dictionary, tint := Color.WHITE) -> void:
	var roof: bool = b.kind == Roof.KIND
	if has(b, "daub"):
		if roof:
			var how: Array = Roof.look(w, b.pos)
			Roof._put(ci, Vector2.ZERO, "daub_" + how[0], 0.0, tint)
			if how[1] != "":
				Roof._put(ci, Vector2.ZERO, "daub_" + how[1], T.WALL_SIZE * 2.0, tint)
		else:
			BuildArt.put(ci, Vector2.ZERO, "daub_" + BuildArt.face(w, b), tint)
	Damage.draw(ci, w, b, tint)
	if b.get("fits", {}).is_empty() or roof:
		return
	for id in ["whetstone", "saw_edge"]:
		if has(b, id):
			_over(ci, "crafting_table", id)
	var how := BuildArt.on_shape(w, b)
	for id in ["stone_foot", "spikes"]:
		if has(b, id):
			BuildArt.put(ci, Vector2.ZERO, id + how)
	if has(b, "shelf"):
		var file := _shelf_file(how)
		BuildArt.put(ci, Vector2.ZERO, file)
		var items: Array = b.get("shelf", [])
		for i in items.size():   # standing on the front board, or one under the other down a side
			var at := Vector2((i - 1) * 10.0, -13)
			if file != "shelf":
				at = Vector2(11 if file == "shelf_side" else -11, -23 + i * 10)
			Art.item(ci, at, Art.pic(items[i]), 0.6)
	if has(b, "lamp"):
		var file := "lamp_full" if float(b.get("oil", 0.0)) > 0.0 else "lamp"
		if b.get("lit", false):
			file = "lamp_burning_%d" % (int(w.clock * 7.0 + b.id) % 3 + 1)
		BuildArt.put(ci, Vector2.ZERO, file)
	if has(b, "bell"):
		var side := "_side" if BuildArt.side_on(how) else ""
		var noise: String = "empty_can" if b.fit_cost.hook.has("empty_can") else "shell"
		BuildArt.put(ci, Vector2.ZERO, "bell_" + noise + side)
		if b.get("quiet", false):
			BuildArt.put(ci, Vector2.ZERO, "bell_moss" + side)


## The hearth lies under the campfire.
static func draw_under(ci: CanvasItem, b: Dictionary) -> void:
	if b.kind != "campfire":
		return
	if has(b, "hearth"):
		_over(ci, "campfire", "hearth")
	elif b.get("fit", {}).get("id", "") == "hearth":   # its parts too: clay over the flames would hide them
		_parts(ci, b, "hearth")


## The spit stands over its flames.
static func draw_above(ci: CanvasItem, b: Dictionary) -> void:
	if b.kind == "campfire" and has(b, "spit"):
		_over(ci, "campfire", "spit")


## The outline and the parts of a started improvement that are in so far.
static func draw_started(ci: CanvasItem, b: Dictionary, row: Dictionary) -> void:
	if row.id != "hearth":   # draw_under has it
		_parts(ci, b, row.id)


static func _parts(ci: CanvasItem, b: Dictionary, id: String) -> void:   # `ci` is the world, which draws itself
	var order: Array = LAYERS[id]
	var seen := {}
	var rows: Array = []   # [layer, material, which one]
	for kind in b.fit.parts:
		var mat: String = "tie" if kind in ["vine", "fibre"] else kind
		var count := mat
		if id == "bell" and mat != "tie":
			count = "rattle"   # a shell and a can hang side by side
		seen[count] = seen.get(count, 0) + 1
		rows.append([order.find(mat), mat, seen[count]])
	rows.sort()
	var how := BuildArt.on_shape(ci, b)
	var base := id + how   # stone foot and spikes follow the wall's shape
	match id:
		"daub": base = "daub_" + (Roof.look(ci, b.pos)[0] if b.kind == Roof.KIND else BuildArt.face(ci, b))
		"shelf": base = _shelf_file(how)
		"lamp": base = "lamp"
		"bell": base = "bell_%s%s" % ["empty_can" if "empty_can" in b.fit.parts else "shell", "_side" if BuildArt.side_on(how) else ""]
		"hearth", "spit", "whetstone", "saw_edge": base = id
	var files: Array = [[base + "_outline", Color(1, 1, 1, 0.6)]]
	for r in rows:
		var of := base
		if id == "bell" and r[1] != "tie":
			of = "bell_%s%s" % [r[1], "_side" if BuildArt.side_on(how) else ""]
		files.append(["%s_part_%s_%d" % [of, r[1], r[2]], Color.WHITE])
	for f in files:
		if b.kind == Roof.KIND:
			Roof._put(ci, Vector2.ZERO, f[0], 0.0, f[1])
		elif b.kind in ["campfire", "crafting_table"]:
			_over(ci, b.kind, f[0], f[1])
		else:
			BuildArt.put(ci, Vector2.ZERO, f[0], f[1])
