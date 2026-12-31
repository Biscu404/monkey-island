extends RefCounted
## Chickens that are carried, loose or penned, and the eggs they lay. The wild flocks are in animals.gd.
## The host decides everything here; clients draw what they are sent and ask.
## A carried one is p.hen, loose ones are S.loose, penned ones are the pen's b.hens.

const T = preload("res://scripts/tune.gd")
const Night = preload("res://scripts/night.gd")
const Plants = preload("res://scripts/plants.gd")
const Traps = preload("res://scripts/traps.gd")

const PEN := "chicken_pen"
## The timed E actions, with what the bar says.
const ACTS := {"hen_pick": "Picking up", "pen_in": "Putting it in", "pen_out": "Lifting out", "pen_take": "Taking it out",
	"pen_feed": "Filling the food bowl", "pen_water": "Filling the water bowl", "pen_egg": "Taking an egg", "pen_pet": "Petting"}
const HINTS := {"pen_in": "put the chicken in", "pen_out": "lift a chicken out", "pen_take": "take out the dead chicken",
	"pen_feed": "put berries in", "pen_water": "fill the water", "pen_egg": "take an egg", "pen_pet": "pet"}
const HEALTHY := 0
const SAD := 1
const SICK := 2
const DEAD := 3


static func carrying(p: Dictionary) -> bool:
	return not p.get("hen", {}).is_empty()


## 0 asleep, 1 stirring, 2 panicking.
static func stage(upset: float) -> int:
	if upset >= T.HEN_PANIC:
		return 2
	return 1 if upset >= T.HEN_STIR else 0


## Walking about, not crouching and not standing: what wakes a chicken from `range_` units.
static func _disturbs(p: Dictionary, d: float) -> bool:
	if p.get("sneaking", false) or p.input.length() <= 0.1:
		return false
	return d < (T.CHICKEN_WAKE_SPRINT if p.get("run", false) else T.CHICKEN_WAKE_WALK)


static func _new_hen(w, upset: float, penned: bool) -> Dictionary:
	var h := {"id": w.S.next_id, "upset": upset, "bad": 0, "skip": false, "pen": penned}
	w.S.next_id += 1
	return h


# --- picking up, putting down ----------------------------------------------------

## The sleeping chicken `p` could pick up, or {}. A client knows only what it is shown.
static func near(w, pos: Vector2, only := -1) -> Dictionary:
	var best := {}
	var bd: float = T.HEN_PICK_REACH
	var list: Array = []
	if w.is_host:
		for key in w.S.homes:
			var home: Dictionary = w.S.homes[key]
			if home.kind == "chicken" and home.awake:
				for a in home.a:
					if float(a.back) <= w.S.time:
						list.append(a)
		list.append_array(w.S.get("loose", []).filter(func(a): return a.get("kind", "") == ""))
	else:
		list = w.seen.filter(func(e): return e.kind == "chicken")
	for a in list:
		if a.st == "sleep" and (only < 0 or a.id == only) and pos.distance_to(a.pos) < bd:
			bd = pos.distance_to(a.pos)
			best = a
	return best


static func pick_up(w, p: Dictionary, id: int) -> bool:
	if carrying(p):
		return false
	var a := near(w, p.pos, id)
	if a.is_empty():
		w._tell(p, "It's gone.")
		return false
	var hen := {}
	for b in w.S.get("loose", []):
		if b.id == id:
			hen = {"id": b.id, "upset": 0.0, "bad": b.bad, "skip": b.skip, "pen": b.pen}
			w.S.loose.erase(b)
			break
	if hen.is_empty():   # out of a wild flock: as long gone as a killed one
		a.back = w.S.time + T.CHICKEN_BACK_DAYS * T.DAY
		hen = _new_hen(w, 0.0, false)
	_hold(p, hen)
	return true


static func _hold(p: Dictionary, hen: Dictionary) -> void:
	p["hen"] = hen
	p["crouch_t"] = 0.0
	p["rock"] = []
	p["rock_dir"] = 0.0
	p["cluck_t"] = 0.0


## The chicken leaves the hands and is on the ground.
static func _let_go(w, p: Dictionary, st: String) -> Dictionary:
	var h: Dictionary = p.hen
	p.erase("hen")
	var a := {"id": h.id, "pos": w.map.near_walkable(p.pos + Vector2(14.0 * p.face, 2.0), 8.0), "st": st, "face": p.face,
		"t": T.CHICKEN_FLEE_SECS, "to": p.pos, "upset": h.upset, "bad": h.bad, "skip": h.skip, "pen": h.pen, "quiet": 0.0, "alone": 0.0}
	w.S.loose.append(a)
	return a


static func put_down(w, p: Dictionary) -> void:
	if carrying(p):
		_let_go(w, p, "sleep" if stage(p.hen.upset) == 0 else "flee")


## E with a chicken in the hands: into the pen beside you, or down on the ground.
static func put(w, p: Dictionary) -> void:
	if p.act != "":
		return
	var pen := pen_near(w, p.pos)
	if pen.is_empty():
		put_down(w, p)
	else:
		press(w, p, pen, false)


static func pen_near(w, pos: Vector2) -> Dictionary:
	for b in w.S.builds:
		if b.kind == PEN and b.done and pen_dist(b.pos, pos) < T.PEN_REACH:
			return b
	return {}


## The finished pen a find_target answer points at, or {}.
static func pen_of(w, t: Dictionary) -> Dictionary:
	if t.get("kind", "") != "build":
		return {}
	var b: Dictionary = w._find_by_id(w.S.builds, t.id)
	return b if b.get("kind", "") == PEN and b.done else {}


## It jumps out of the hands, awake.
static func jump(w, p: Dictionary) -> void:
	if not carrying(p):
		return
	var a := _let_go(w, p, "flee")
	w.noise("squawk", a.pos)


static func dashed(w, p: Dictionary) -> void:
	if carrying(p):
		_upset(w, p, T.HEN_DASH)


static func _upset(w, p: Dictionary, amount: float) -> void:
	var h: Dictionary = p.hen
	var by_day: bool = h.pen and not Night.is_night(w.S)
	if by_day and amount > 0.0:
		amount *= T.HEN_DAY_MULT
	var was := stage(h.upset)
	h.upset = clampf(h.upset + amount, T.HEN_DAY_FLOOR if by_day else 0.0, 100.0)
	if was == 0 and stage(h.upset) == 1 and not p.get("hen_told", false):
		p["hen_told"] = true
		w._tell(p, "It's waking up. Crouch to calm it.")
	if h.upset >= 99.999:
		jump(w, p)


static func _tick_carry(w, p: Dictionary, dt: float) -> void:
	if p.asleep or p.get("down", false) or Traps.tied(p) or float(p.get("snared", 0.0)) > 0.0 or p.get("hurt", 0.0) > 0.0:
		jump(w, p)
		return
	var moving: bool = p.input.length() > 0.1
	var crouched: bool = p.get("sneaking", false)
	p["crouch_t"] = float(p.get("crouch_t", 0.0)) + dt if crouched else 0.0
	if not crouched:
		p["rock"] = []
		p["rock_dir"] = 0.0
	elif absf(p.input.x) > 0.1:
		var dir := signf(p.input.x)
		if p.get("rock_dir", 0.0) != 0.0 and dir != p.rock_dir:
			p.rock.append(float(p.get("rock_clock", 0.0)))
		p["rock_dir"] = dir
	p["rock_clock"] = float(p.get("rock_clock", 0.0)) + dt
	p["rock"] = p.get("rock", []).filter(func(at): return p.rock_clock - at <= T.HEN_ROCK_SECS)
	var calm: bool = crouched and p.crouch_t >= T.HEN_CROUCH_WAIT
	p["rocking"] = calm and p.rock.size() >= T.HEN_ROCK_FLIPS
	var rate := 0.0
	if calm:
		rate = -(T.HEN_ROCK if p.rocking else T.HEN_CALM)
	elif not crouched and moving:
		rate = T.HEN_SPRINT if p.get("run", false) else T.HEN_WALK
	_upset(w, p, rate * dt)   # also lifts a day chicken to its floor
	if carrying(p) and stage(p.hen.upset) == 2:
		p["cluck_t"] = float(p.get("cluck_t", 0.0)) - dt
		if p.cluck_t <= 0.0:
			p.cluck_t = T.HEN_CLUCK_EVERY
			w.noise("cluck", p.pos)


# --- loose ----------------------------------------------------------------------

static func _tick_loose(w, a: Dictionary, people: Array, dt: float) -> void:
	var Animals = load("res://scripts/animals.gd")   # (animals.gd preloads this file)
	a.alone = 0.0 if Animals._nearest_awake(w, a.pos) <= T.HEN_GONE_DIST else a.alone + dt
	if a.alone >= T.HEN_GONE_SECS:
		w.S.loose.erase(a)
		return
	var night := Night.is_night(w.S)
	var walked: bool = people.any(func(p): return _disturbs(p, a.pos.distance_to(p.pos)))
	if a.st == "sleep":
		if walked or not night:
			a.st = "rest"
			a.quiet = 0.0
			if walked:
				w.noise("cluck", a.pos)
		return
	a.quiet = 0.0 if walked or not night else a.quiet + dt
	if a.quiet >= T.HEN_SIT_SECS:
		a.st = "sleep"
		a.upset = 0.0
		return
	var eats: Array = [] if night else T.BAIT.chicken
	var food: Array = w.S.ground.filter(func(g): return eats.has(g.item.type) and g.pos.distance_to(a.pos) < T.BAIT_RANGE)
	Animals._chicken_day(w, {"pos": a.pos}, a, people, food, dt)


static func tick(w, dt: float) -> void:
	if dt <= 0.0:
		return
	var look := Night.look(w.S)
	var was: String = w.S.get("hen_look", look)
	w.S["hen_look"] = look
	for p in w.S.players.values():
		if not p.asleep and not p.get("dummy", false):
			p["up_t"] = float(p.get("up_t", 0.0)) + dt
		elif p.asleep:
			p["up_t"] = 0.0
		if carrying(p):
			_tick_carry(w, p, dt)
	var people: Array = w.S.players.values().filter(func(p): return not p.asleep and not p.get("down", false) and not Traps.tied(p))
	for a in w.S.get("loose", []).duplicate():
		if a.get("kind", "") == "lizard":
			continue
		_tick_loose(w, a, people, dt)
	_alarms(w, people, dt)
	if was == "night" and look != "night":
		morning(w)


# --- the pen --------------------------------------------------------------------

static func pen_size() -> Vector2:
	return Vector2(T.PEN_COLS, T.PEN_ROWS) * T.WALL_SIZE


static func pen_rect(at: Vector2) -> Rect2:
	return Rect2(at - pen_size() * 0.5, pen_size())


## How far `pos` is from the fence.
static func pen_dist(at: Vector2, pos: Vector2) -> float:
	var r := pen_rect(at)
	return pos.distance_to(pos.clamp(r.position, r.end))


## The wall squares under a pen standing at `at`.
static func pen_cells(at: Vector2) -> Array:
	var from := Vector2i((pen_rect(at).position / T.WALL_SIZE).round())
	var out: Array = []
	for x in T.PEN_COLS:
		for y in T.PEN_ROWS:
			out.append(from + Vector2i(x, y))
	return out


static func snap(at: Vector2) -> Vector2:
	var half := pen_size() * 0.5
	return ((at - half) / T.WALL_SIZE).round() * T.WALL_SIZE + half


static func shaded(w, at: Vector2) -> bool:
	return pen_cells(at).any(func(c): return Plants.shade_at(w, (Vector2(c) + Vector2(0.5, 0.5)) * T.WALL_SIZE))


static func cell_free(w, c: Vector2i) -> bool:
	return w.map.walkable((Vector2(c) + Vector2(0.5, 0.5)) * T.WALL_SIZE)


## Why a pen can't stand at `at` (what every building must also pass is asked in world.gd).
static func place_error(w, p: Dictionary, at: Vector2) -> String:
	if w.S.builds.any(func(b): return b.kind == PEN and b.owner == p.name):
		return "You already have a chicken pen."
	var cells := pen_cells(at)
	for c in cells:
		if not cell_free(w, c):
			return "Nothing can stand there."
	var r := pen_rect(at)
	if w.S.players.values().any(func(q): return r.grow(T.WALL_BLOCK * 0.5).has_point(q.pos)):
		return "Someone is standing there."
	for list in [w.S.stashes, w.S.builds]:
		for o in list:
			if r.grow(12.0).has_point(o.pos) and o.get("kind", "") != "hut_roof" or (o.get("kind", "") == PEN and r.intersects(pen_rect(o.pos))):
				return "Too close to something already there."
	if shaded(w, at):
		return "Chickens need sun."
	if _shuts_in(w, cells):
		return "That would shut somebody in."
	return ""


## Would these squares leave somebody with no way out? A short flood from each person standing near.
static func _shuts_in(w, cells: Array) -> bool:
	var taken := {}
	for c in cells:
		taken[c] = true
	var centre := Vector2.ZERO
	for c in cells:
		centre += (Vector2(c) + Vector2(0.5, 0.5)) * T.WALL_SIZE / cells.size()
	for q in w.S.players.values():
		if q.pos.distance_to(centre) > T.WALL_SIZE * 5.0:
			continue
		var from := Vector2i((q.pos / T.WALL_SIZE).floor())
		var seen := {from: true}
		var queue: Array = [from]
		var out := false
		while not queue.is_empty() and not out:
			var c: Vector2i = queue.pop_back()
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var n: Vector2i = c + d
				if seen.has(n) or taken.has(n) or w.map.walls.has(n) or not cell_free(w, n):
					continue
				if (n - from).length() > 7.0:
					out = true
					break
				seen[n] = true
				queue.append(n)
		if not out:
			return true
	return false


## The fields a finished pen has.
static func stock(w, b: Dictionary) -> void:
	if b.has("hens"):
		return
	b["hens"] = []
	b["food"] = 0
	b["water"] = 0
	b["eggs"] = []
	b["lack"] = ""
	b["pets"] = 0
	b["alarm"] = false
	b["owner_born"] = w.S.players.get(b.owner, {}).get("born", 0)


static func living(b: Dictionary) -> Array:
	return b.get("hens", []).filter(func(h): return h.bad < DEAD)


static func _dead(b: Dictionary) -> Dictionary:
	for h in b.get("hens", []):
		if h.bad >= DEAD:
			return h
	return {}


## The chicken `p` could pet, or {}.
static func pettable(w, p: Dictionary, b: Dictionary) -> Dictionary:
	if Night.is_night(w.S) or carrying(p):
		return {}
	for h in living(b):
		if h.bad < SICK and int(h.get("petted", {}).get(p.name, -1)) != int(w.S.get("mornings", 0)):
			return h
	return {}


## What E would do at this pen if tapped, and if held: {tap, hold}, "" for nothing.
static func choose(w, p: Dictionary, b: Dictionary) -> Dictionary:
	var out := {"tap": "", "hold": ""}
	if not b.get("done", false) or not b.has("hens"):
		return out
	var full: bool = b.hens.size() >= T.PEN_HOLDS
	var i: int = w._sel(p)
	var held: String = p.slots[i].type if i >= 0 and p.slots[i] != null else ""
	if carrying(p):
		if not full:
			out.tap = "pen_in"
		return out
	if not living(b).is_empty():
		out.hold = "pen_out"
	if not _dead(b).is_empty():
		out.tap = "pen_take"
	elif held == "berries" and b.food < T.PEN_BERRIES:
		out.tap = "pen_feed"
	elif load("res://scripts/fire.gd").is_water(held) and b.water < T.PEN_DRINKS:
		out.tap = "pen_water"
	elif not b.eggs.is_empty() and w._free_slot(p) >= 0:
		out.tap = "pen_egg"
	elif not pettable(w, p, b).is_empty():
		out.tap = "pen_pet"
	return out


## Starts the tap or hold action of the pen.
static func press(w, p: Dictionary, b: Dictionary, held: bool) -> void:
	var c := choose(w, p, b)
	var act: String = c.hold if held else c.tap
	if act == "":
		if carrying(p):
			w._tell(p, "The pen is full.")
		elif b.has("eggs") and not b.eggs.is_empty() and w._free_slot(p) < 0:
			w._tell(p, "Your hands are full!")
		return
	var secs: float = T.PEN_PET_SECS if act == "pen_pet" else T.PEN_ACT_SECS
	var t := {"id": b.id}
	if act == "pen_pet":
		t["hen"] = pettable(w, p, b).id
	w._start(p, act, secs, ACTS[act], t)


## The timed action ran its full time.
static func finish(w, p: Dictionary, act: String, t: Dictionary) -> void:
	if act == "hen_pick":
		pick_up(w, p, t.id)
		return
	var b: Dictionary = w._find_by_id(w.S.builds, t.id)
	if b.is_empty() or pen_dist(b.pos, p.pos) > T.PEN_REACH + 8.0:
		return
	var c := choose(w, p, b)
	if act != (c.hold if act == "pen_out" else c.tap):
		w._tell(p, "Not needed any more.")
		return
	var i: int = w._sel(p)
	match act:
		"pen_in":
			var h: Dictionary = p.hen
			p.erase("hen")
			b.hens.append({"id": h.id, "bad": h.bad, "skip": true, "petted": {}})
		"pen_out":
			var list := living(b)
			var h: Dictionary = list.back()
			b.hens.erase(h)
			_hold(p, {"id": h.id, "upset": 0.0 if Night.is_night(w.S) else T.HEN_PANIC, "bad": h.bad, "skip": h.skip, "pen": true})
		"pen_take":
			b.hens.erase(_dead(b))
			for n in T.CHICKEN_FEATHERS:
				w._drop_at(p.pos, w._new_item("feather_white"))
		"pen_feed":
			p.slots[i] = null
			b.food += 1
		"pen_water":
			load("res://scripts/fire.gd").use_water(w, p, i)
			b.water = T.PEN_DRINKS
		"pen_egg":
			var born: float = b.eggs.pop_front()
			var egg: Dictionary = w._new_item("egg")
			egg.born = born
			p.slots[w._free_slot(p)] = egg
		"pen_pet":
			var h := pettable(w, p, b)
			if h.is_empty():
				return
			h.petted[p.name] = int(w.S.get("mornings", 0))
			b.pets += 1
			b["pet"] = {"hen": h.id, "by": p.name}
			w.noise("peep", b.pos)


## A broken pen: the chickens run loose, eggs and berries fall, the water is lost.
static func broken(w, b: Dictionary) -> void:
	for h in b.get("hens", []):
		if h.bad >= DEAD:
			for n in T.CHICKEN_FEATHERS:
				w._drop_at(b.pos, w._new_item("feather_white"))
			continue
		w.S.loose.append({"id": h.id, "pos": w.map.near_walkable(b.pos + Vector2(randf_range(-30, 30), randf_range(-18, 18)), 8.0),
			"st": "flee", "face": 1.0, "t": T.CHICKEN_FLEE_SECS, "to": b.pos, "upset": 0.0, "bad": h.bad, "skip": h.skip, "pen": true,
			"quiet": 0.0, "alone": 0.0})
	for born in b.get("eggs", []):
		var egg: Dictionary = w._new_item("egg")
		egg.born = born
		w._drop_at(b.pos, egg)
	for n in int(b.get("food", 0)):
		w._drop_at(b.pos, w._new_item("berries"))


# --- the morning ----------------------------------------------------------------

## Each pen, one chicken at a time: a berry, a drink, the sun.
static func morning(w) -> void:
	w.S["mornings"] = int(w.S.get("mornings", 0)) + 1
	for b in w.S.builds:
		if b.kind == PEN and b.done and b.has("hens"):
			_pen_morning(w, b)


static func _pen_morning(w, b: Dictionary) -> void:
	var owner: Dictionary = w.S.players.get(b.owner, {})
	if not owner.is_empty() and owner.get("born", 0) != b.get("owner_born", 0):
		owner = {}   # a new survivor of the same name is not the one who built it
	var here: bool = not owner.is_empty() and not owner.asleep
	var counts: bool = here and float(owner.get("up_t", 0.0)) >= T.PEN_OWNER_SECS
	var sun := not shaded(w, b.pos)
	var lacks := {}
	var died := ""
	for h in living(b):
		var food: bool = b.food > 0
		var water: bool = b.water > 0
		var all := food and water and sun
		if not here and (not all or b.eggs.size() >= T.PEN_EGGS):
			continue   # nobody is minding it: everything waits
		if food:
			b.food -= 1
		if water:
			b.water -= 1
		if all:
			h.bad = HEALTHY
			if b.eggs.size() < T.PEN_EGGS:
				_lay(w, b, h)
		else:
			var what := "food" if not food else ("water" if not water else "sun")
			lacks[what] = true
			if counts and not h.skip:
				h.bad += 1
				if h.bad >= DEAD:
					died = what
		h.skip = false
	b.lack = "water" if lacks.has("water") else ("food" if lacks.has("food") else ("sun" if lacks.has("sun") else ""))
	if not counts:
		return
	for what in lacks:
		w._tell(owner, "Your chickens need %s." % what)
	if died != "":
		w._tell(owner, "One of your chickens died. It had no %s." % died)


static func _lay(w, b: Dictionary, h: Dictionary) -> void:
	b.eggs.append(w.S.time)
	b["laid"] = h.id
	if h.get("petted", {}).values().any(func(m): return int(m) == int(w.S.mornings) - 1) and randf() < T.PEN_FEATHER_CHANCE:
		var waiting: int = w.S.ground.filter(func(g): return g.get("pen", -1) == b.id).size()
		if waiting < T.PEN_FEATHERS:
			w._drop_at(w.map.near_walkable(b.pos + Vector2(randf_range(-20, 20), pen_size().y * 0.5 + 22.0), 8.0), w._new_item("feather_white"))
			w.S.ground.back()["pen"] = b.id


# --- the alarm ------------------------------------------------------------------

static func _alarms(w, people: Array, dt: float) -> void:
	var night := Night.is_night(w.S)
	for b in w.S.builds:
		if b.kind != PEN or not b.done or not b.has("hens"):
			continue
		var t: Dictionary = w.pen_t.get(b.id, {"awake": 0.0, "cluck": 0.0})
		var stranger: bool = night and not living(b).is_empty() \
			and people.any(func(p): return p.name != b.owner and _disturbs(p, pen_dist(b.pos, p.pos)))
		t.cluck -= dt
		if stranger:
			t.awake = T.PEN_ALARM_SECS
			if t.cluck <= 0.0:
				t.cluck = T.HEN_CLUCK_EVERY
				w.noise("cluck", b.pos)
		else:
			t.awake = maxf(0.0, t.awake - dt) if night else 0.0
		w.pen_t[b.id] = t
		if b.alarm != (t.awake > 0.0):
			b.alarm = t.awake > 0.0


# --- F1 --------------------------------------------------------------------------

static func give(w, p: Dictionary) -> void:
	if not carrying(p):
		_hold(p, _new_hen(w, 0.0, false))


## A finished pen beside `p` with two chickens, three berries and full water.
static func debug_pen(w, p: Dictionary) -> Dictionary:
	var at := Vector2.INF
	for off in [Vector2(96, 0), Vector2(-96, 0), Vector2(0, 80), Vector2(0, -80), Vector2(160, 0), Vector2(-160, 0)]:
		var to := snap(p.pos + off)
		if pen_cells(to).all(func(c): return cell_free(w, c)) and not shaded(w, to):
			at = to
			break
	if at == Vector2.INF:
		w._tell(p, "No sunny open ground beside you.")
		return {}
	var b := {"id": w.S.next_id, "kind": PEN, "pos": at, "owner": p.name, "cost": w.cost_of(PEN).duplicate(), "need": {},
		"parts": [], "paid": 0, "placed": w.S.time, "done": true, "fuel": 0.0, "out": false}
	w.S.next_id += 1
	stock(w, b)
	for i in 2:
		b.hens.append({"id": w.S.next_id, "bad": 0, "skip": false, "petted": {}})
		w.S.next_id += 1
	b.food = 3
	b.water = T.PEN_DRINKS
	w.S.builds.append(b)
	w._index_walls()
	return b


## Every chicken in the pen nearest `p` made sad, sick or healthy.
static func debug_health(w, p: Dictionary, bad: int) -> void:
	var best := {}
	for b in w.S.builds:
		if b.kind == PEN and b.done and (best.is_empty() or p.pos.distance_to(b.pos) < p.pos.distance_to(best.pos)):
			best = b
	for h in best.get("hens", []):
		h.bad = bad
