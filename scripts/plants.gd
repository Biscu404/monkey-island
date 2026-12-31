extends RefCounted
## Planting: light and soil, growing, planting, watering, picking, pulling up and strange seeds.
## The host keeps the plants in S.plants. Nothing is ticked forward: a plant remembers how much it had grown when its
## speed last changed (`grown` at `at`), and the rest is worked out from the island's clock. Every screen draws and
## checks against `w.plants`, the public record of each plant (never the kind of a strange one before it is young);
## the host sends the whole list to whoever joins and after that only what changed. Numbers are in tune.gd.

const PalmArt := preload("res://scripts/palm_art.gd")
const T = preload("res://scripts/tune.gd")
const Fire = preload("res://scripts/fire.gd")
const Bridge = preload("res://scripts/bridge.gd")
const Roof = preload("res://scripts/roof.gd")
const Art = preload("res://scripts/art.gd")

const SAD := 0
const OKAY := 1
const HAPPY := 2
const RIPE := 3              # looks: 0 sprout, 1 young, 2 full, 3 ripe
const LOOKS := ["sprout", "young", "full", "ripe"]
const ACTS := ["plant", "water_plant", "pick_plant", "pull", "uproot"]

static var roll_override := -1.0   # the self-test sets the dice


static func _roll() -> float:
	return roll_override if roll_override >= 0.0 else randf()


# --- what grows from what -------------------------------------------------------

## The plant `item` grows into, "strange" for a strange seed, "" if it does not grow.
static func kind_of(item: String) -> String:
	if item == "strange_seed":
		return "strange"
	for k in T.PLANTS:
		if T.PLANTS[k].seed == item:
			return k
	return ""


# --- light and soil -------------------------------------------------------------

## Under the trees' leaf roof, a built roof or a leaf shade. Everything else is sun, also at night.
static func shade_at(w, at: Vector2) -> bool:
	if w.map.decor.under_canopy(at) or Roof.covers(w, at):
		return true
	return w.S.builds.any(func(b): return b.kind == "leaf_shade" and b.done and at.distance_to(b.pos) <= T.SHADE_REACH)


static func soil_at(w, at: Vector2) -> String:
	if w.map.decor._near(at, "water", T.PLANT_WET):
		return "wet"
	var zones = w.map.zones
	if zones != null and zones.sector:   # the soil the player sees: the soft border wanders off the areas' line
		return "sand" if zones.shown_sand(at) else "earth"
	return "sand" if w.map.decor.ground_at(at) == "sand" else "earth"


static func mood(w, kind: String, at: Vector2) -> int:
	var d: Dictionary = T.PLANTS[kind]
	if why(w, kind, at) != "":
		return SAD
	return HAPPY if soil_at(w, at) == d.loves else OKAY


## Why a plant of `kind` would be sad at `at`, "" if it would not. Light first.
static func why(w, kind: String, at: Vector2) -> String:
	var d: Dictionary = T.PLANTS[kind]
	if d.light != "any" and (d.light == "shade") != shade_at(w, at):
		return "It wants shade." if d.light == "shade" else "It wants more sun."
	return "It doesn't like this soil." if soil_at(w, at) == d.hates else ""


# --- growing --------------------------------------------------------------------

## Puts a plant in the ground (the host). `kind` is what it really is, also under a strange seed.
static func add(w, kind: String, at: Vector2, owner: String, strange := false) -> Dictionary:
	var pl := {"id": w.S.next_id, "kind": kind, "strange": strange, "pos": at, "owner": owner, "grown": 0.0, "at": w.S.time,
		"rate": mood(w, kind, at), "need": T.PLANTS[kind].first * T.DAY, "picks": 0, "water_until": 0.0, "told": false}
	w.S.next_id += 1
	w.S.plants.append(pl)
	_publish(w, pl)
	return pl


## World seconds of "okay" growth it has had towards the next harvest.
static func progress(w, pl: Dictionary) -> float:
	var wet: float = maxf(0.0, minf(w.S.time, pl.water_until) - pl.at)
	return pl.grown + T.PLANT_SPEED[pl.rate] * (maxf(0.0, w.S.time - pl.at) + (T.WATER_GROW - 1.0) * wet)


static func stage(w, pl: Dictionary) -> int:
	var k: float = progress(w, pl) / pl.need
	if k >= 1.0:
		return RIPE
	return 2 if pl.picks > 0 else clampi(int(k * 3.0), 0, 2)   # after a harvest it grows again from full


## The island time it became ripe (only asked of a ripe one).
static func ripe_time(pl: Dictionary) -> float:
	var left: float = maxf(0.0, pl.need - pl.grown)
	var speed: float = T.PLANT_SPEED[pl.rate]
	var wet_secs: float = maxf(0.0, pl.water_until - pl.at)
	var fast: float = speed * T.WATER_GROW
	if left <= fast * wet_secs:
		return pl.at + left / fast
	return pl.at + wet_secs + (left - fast * wet_secs) / speed


## Remembers how far it has come, so that a new speed counts from now.
static func _rebase(w, pl: Dictionary) -> void:
	pl.grown = progress(w, pl)
	pl.at = w.S.time


## The host: an axe swung at a grown palm somebody planted cuts nothing, and says what to do instead.
static func swung_at_palm(w, p: Dictionary, reach: float) -> void:
	for pl in w.S.plants:
		if pl.kind == "palm" and (pl.picks > 0 or stage(w, pl) == RIPE):
			var to: Vector2 = pl.pos - p.pos
			if to.length() < reach + 20.0 and to.normalized().dot(p.aim) > 0.4:
				w._tell(p, "Someone planted this palm. Hold E to pull it up.")
				return


# --- what every screen knows ----------------------------------------------------

## What may be told about a plant.
static func public(w, pl: Dictionary) -> Dictionary:
	var s := stage(w, pl)
	var hidden: bool = pl.strange and s < 1
	var m: int = -1 if hidden else mood(w, pl.kind, pl.pos)
	return {"id": pl.id, "pos": pl.pos, "owner": pl.owner, "kind": "strange" if hidden else pl.kind, "stage": s,
		"mood": m, "why": why(w, pl.kind, pl.pos) if m == SAD else "", "water": w.S.time < pl.water_until}


static func all_public(w) -> Array:
	return w.S.plants.map(func(pl): return public(w, pl))


static func _publish(w, pl: Dictionary) -> void:
	var rec := public(w, pl)
	if w.plants.get(pl.id, {}) == rec:
		return
	w.plants[pl.id] = rec
	if w.is_inside_tree() and w.multiplayer.get_peers().size() > 0:
		w.cl_plant.rpc(rec)


static func _remove(w, pl: Dictionary) -> void:
	w.S.plants.erase(pl)
	w.plants.erase(pl.id)
	if w.is_inside_tree() and w.multiplayer.get_peers().size() > 0:
		w.cl_plant_gone.rpc(pl.id)


## A loaded or reset island: everyone starts its list again.
static func reset(w) -> void:
	w.plants.clear()
	for pl in w.S.plants:
		w.plants[pl.id] = public(w, pl)
	if w.is_inside_tree() and w.multiplayer.get_peers().size() > 0:
		w.cl_plants.rpc(w.plants.values())


## Once a second, and when light changes: new speeds, new looks, and what owners learn from them.
static func tick(w) -> void:
	for pl in w.S.plants:
		var s := stage(w, pl)
		if s < RIPE:   # a ripe one is done growing: its light no longer matters
			var m := mood(w, pl.kind, pl.pos)
			if m != pl.rate:
				_rebase(w, pl)
				pl.rate = m
		var q: Dictionary = w.S.players.get(pl.owner, {})
		if not q.is_empty():
			if s >= 2:   # grown to full: this survivor knows where it likes to stand
				if not q.has("learned"):
					q["learned"] = {}
				q.learned[pl.kind] = true
			if pl.strange and not pl.told and s >= 1 and not q.asleep and q.pos.distance_to(pl.pos) <= T.STRANGE_SEEN:
				pl.told = true
				w._tell(q, "It's a %s." % T.PLANTS[pl.kind].label.to_lower())
		_publish(w, pl)


## A dead survivor's plants stay, and belong to nobody.
static func orphan(w, name: String) -> void:
	for pl in w.S.plants:
		if pl.owner == name:
			pl.owner = ""
			_publish(w, pl)


## Is a plant within `room` of `at`? Nothing is built there and nothing grows back.
static func near(w, at: Vector2, room: float) -> bool:
	return w.plants.values().any(func(r): return at.distance_to(r.pos) < room)


static func count_of(w, name: String) -> int:
	return w.plants.values().filter(func(r): return r.owner == name).size()


## Why `p` can't plant `item` at `at`, or "" if they can (points aside). Screens use it for the outline.
static func place_error(w, p: Dictionary, at: Vector2, item: String) -> String:
	var kind := kind_of(item)
	if kind == "":
		return "Hold something that grows."
	if count_of(w, p.name) >= T.PLANT_MOST:
		return "You can't look after more than seven."
	for r in w.plants.values():
		if at.distance_to(r.pos) < (T.PALM_GAP if kind == "palm" or r.kind == "palm" else T.PLANT_GAP):
			return "Too close to another plant."
	var why_not: String = w.place_error(p, "campfire", at)   # wherever a campfire may stand...
	if why_not != "":
		return why_not
	if w.deck.has(Bridge.cell(at)) or w.map.rivers.any(func(e): return w.map._in(e, at)):   # ...but in soil
		return "It needs soil."
	if w.map.rocks.any(func(r): return r.distance_to(at) < T.PLANT_ROCK):
		return "It needs soil."
	return ""


# --- doing things ---------------------------------------------------------------

static func _find(w, id) -> Dictionary:
	for pl in w.S.plants:
		if pl.id == id:
			return pl
	return {}


## "Plant" on the wheel, clicked at `at`.
static func start_plant(w, p: Dictionary, at: Vector2) -> void:
	var item: String = w._held_type(p)
	var err := place_error(w, p, at, item)
	if err != "":
		w._tell(p, err)
		return
	w._start(p, "plant", T.TIME_PLANT, "Planting", {"at": at, "slot": w._sel(p), "item": p.slots[w._sel(p)]})


## E at a plant: pick it if it is ripe, else water it with what is in your hand.
static func interact(w, p: Dictionary, id: int) -> void:
	var pl := _find(w, id)
	if pl.is_empty():
		return
	if stage(w, pl) == RIPE:
		w._start(p, "pick_plant", T.TIME_PICK_PLANT, "Picking", {"id": id})
	elif w._held_type(p) == "shell_water":
		if w.S.time < pl.water_until:
			w._tell(p, "It is still wet.")
		else:
			w._start(p, "water_plant", T.TIME_WATER_PLANT, "Watering", {"id": id})


## E held down at a plant.
static func start_pull(w, p: Dictionary, id: int) -> void:
	var pl := _find(w, id)
	if pl.is_empty() or p.pos.distance_to(pl.pos) > T.INTERACT_RANGE or p.cs != "":
		return
	var own: bool = pl.owner == p.name
	w._start(p, "uproot" if own else "pull", T.PLANT_PULL_SECS - T.PLANT_HOLD, "Pulling it up", {"id": id})
	if p.act == ("uproot" if own else "pull"):
		w.noise("pull", pl.pos, p)


static func stop_pull(p: Dictionary) -> void:
	if p.act in ["pull", "uproot"]:
		p.act = ""


static func _give(w, p: Dictionary, kind: String) -> void:
	var it: Dictionary = w._new_item(kind)
	var slot: int = w._free_slot(p)
	if slot < 0:
		w._drop_at(p.pos, it)   # what doesn't fit lands at your feet
	else:
		p.slots[slot] = it


## An action of ACTS that ran its full time. False = it didn't happen (so it costs nothing).
static func finish(w, p: Dictionary, act: String, target: Dictionary) -> bool:
	if act == "plant":
		var i: int = target.slot
		if not is_same(p.slots[i], target.item):
			return false
		var err := place_error(w, p, target.at, target.item.type)
		if err != "":
			w._tell(p, err)
			return false
		var kind := kind_of(target.item.type)
		var strange := kind == "strange"
		if strange:
			kind = T.STRANGE_KINDS[mini(int(_roll() * T.STRANGE_KINDS.size()), T.STRANGE_KINDS.size() - 1)]
		add(w, kind, target.at, p.name, strange)
		p.slots[i] = null
		w._emptied(p, i)
		return true
	var pl := _find(w, target.id)
	if pl.is_empty() or p.pos.distance_to(pl.pos) > T.INTERACT_RANGE * 1.5:
		w._tell(p, "Someone got there first." if pl.is_empty() else "Too far away.")
		return false
	match act:
		"water_plant":
			if w._held_type(p) != "shell_water" or w.S.time < pl.water_until or stage(w, pl) == RIPE:
				return false
			Fire.use_water(w, p, w._sel(p))
			_rebase(w, pl)
			pl.water_until = w.S.time + T.WATER_DAYS * T.DAY
		"pick_plant":
			if stage(w, pl) != RIPE:
				w._tell(p, "Someone got there first.")
				return false
			var d: Dictionary = T.PLANTS[pl.kind]
			var cutting: bool = pl.kind == "rope_bush" and w.S.time - ripe_time(pl) >= T.ROPE_CUTTING_DAYS * T.DAY
			for n in d.count:
				_give(w, p, d.gives)
			if cutting:
				_give(w, p, "rope_cutting")
			pl.picks += 1
			if d.harvests > 0 and pl.picks >= d.harvests:   # it withers and leaves the spot free
				_remove(w, pl)
				return true
			pl.grown = 0.0
			pl.at = w.S.time
			pl.need = d.every * T.DAY
			pl.rate = mood(w, pl.kind, pl.pos)
		"pull", "uproot":
			if stage(w, pl) >= 2:   # full grown: you get back what is planted to grow it
				_give(w, p, T.PLANTS[pl.kind].seed)
			w.noise("pull", pl.pos, p)
			_remove(w, pl)
			return true
	_publish(w, pl)
	return true


## Picking dry grass, moss or wild berries can turn up a seed nobody can name.
static func seed_chance(w, p: Dictionary) -> void:
	if _roll() >= 1.0 / T.STRANGE_ONE_IN:
		return
	_give(w, p, "strange_seed")
	w._tell(p, "There was a strange seed in it.")


# --- on screen ------------------------------------------------------------------

## One plant, drawn with its foot at the canvas origin (`rec.pos` in the world). Its mood shows only here:
## happy stands bright, sad hangs pale. Watered soil is darker.
static func draw(w, rec: Dictionary, me: Vector2, tint := Color.WHITE) -> void:
	if rec.water:
		Art.ellipse(w, Vector2.ZERO, 16, 7, Color(0.18, 0.12, 0.08, 0.5))
	var col: Color = tint * (Color(1.12, 1.12, 1.05) if rec.mood == HAPPY else Color.WHITE)
	if rec.kind == "palm" and rec.stage >= 2:   # the same palm that grows on the beach
		var pale := Color(0.85, 0.8, 0.6) if rec.mood == SAD else Color.WHITE
		w.map.decor.draw_palm(w, Vector2.ZERO, 2, float(rec.id) * 1.7, w.clock, me - rec.pos, col * pale, 0.0, rec.pos)
		if rec.stage == RIPE:
			var art: Dictionary = PalmArt.PALMS[PalmArt.picture(2, rec.pos)]
			for n in 4:
				w.draw_texture_rect_region(PalmArt.ATLAS, Rect2((art.nuts[n] - (PalmArt.NUT.size * 0.5).floor()) * 2.0, PalmArt.NUT.size * 2.0), PalmArt.NUT, col)
		return
	var art := "sprout"
	if rec.stage > 0 and rec.kind != "strange":
		art = "%s_%s%s" % [rec.kind, LOOKS[rec.stage], "_sad" if rec.mood == SAD else ""]
	var tex: Texture2D = Art.PLANT_ART[art]
	var size := tex.get_size() * 2.0
	var faded: bool = me.y < rec.pos.y and me.y > rec.pos.y - size.y and absf(me.x - rec.pos.x) < size.x / 2.0 and size.y > 56.0
	w.draw_texture_rect(tex, Rect2(Vector2(-size.x / 2.0, 6.0 - size.y).round(), size), false, Color(col, col.a * (0.5 if faded else 1.0)))



## Is there something E would do to this plant, with what `me` holds?
static func useful(w, me: Dictionary, rec: Dictionary) -> bool:
	return rec.stage == RIPE or (not me.is_empty() and w._held_type(me) == "shell_water" and not rec.water)


## The sign beside a plant: its name, its look in one word and what E does. No numbers.
static func plate(w, me: Dictionary, rec: Dictionary) -> Dictionary:
	var title := "Something is growing."
	if rec.kind != "strange":
		title = "%s, %s" % [T.PLANTS[rec.kind].label, LOOKS[rec.stage]]
	var acts: Array = []
	if rec.stage == RIPE:
		acts.append(["E", "Pick"])
	elif useful(w, me, rec):
		acts.append(["E", "Water"])
	acts.append(["Hold E", "Pull up"])
	return {"title": title, "note": rec.why, "items": [], "spaces": 0, "acts": acts, "thing": {"kind": "plant", "id": rec.id, "pos": rec.pos}}


static func hint(w, me: Dictionary, rec: Dictionary) -> String:
	return " · ".join(plate(w, me, rec).acts.map(func(a): return "%s: %s" % [a[0], a[1].to_lower()]))
