extends RefCounted
## Wild animals (chickens, crabs and parrots), bait, the snare and the guard crab. The host decides everything;
## clients only draw what they are sent and ask. Numbers are in tune.gd. The boar and monkey come later.
##
## Animals live in "homes" (map.animal_homes). A home is simulated only while an awake player is near, and its
## state is kept in S.homes, which is never put in the 20 Hz snapshot: each player is sent just the animals
## close to them (see view). Animals are outside the food supply: a home is full again by time alone.

const T = preload("res://scripts/tune.gd")
const Traps = preload("res://scripts/traps.gd")

const SHEETS := {"chicken": preload("res://art/animals/chicken.png"), "crab": preload("res://art/animals/crab.png"), "parrot_red": preload("res://art/animals/parrot_red.png"), "parrot_blue": preload("res://art/animals/parrot_blue.png")}
const META := {"chicken": preload("res://art/animals/chicken.json"), "crab": preload("res://art/animals/crab.json"), "parrot_red": preload("res://art/animals/parrot_red.json"), "parrot_blue": preload("res://art/animals/parrot_blue.json")}
const KINDS := ["chicken", "crab", "parrot_red", "parrot_blue"]
const STATES := ["rest", "walk", "flee", "hide", "sleep", "eat", "pinch", "talk", "fly"]
const UNIT := 4.0 / 3.0   # world units per sheet pixel


# --- homes ----------------------------------------------------------------------

## Every home on this island gets its state: new islands, and islands saved before these animals or numbers.
static func init_homes(w) -> void:
	if not w.S.has("homes"):
		w.S["homes"] = {}
	for h in w.map.animal_homes:
		if not w.S.homes.has(h.key):
			w.S.homes[h.key] = {"kind": h.kind, "pos": h.pos, "max": h.max, "a": []}
		var home: Dictionary = w.S.homes[h.key]
		home["max"] = h.max
		while home.a.size() < h.max:
			home.a.append(_new_animal(w, home))
	for key in w.S.homes:
		w.S.homes[key]["awake"] = false


static func is_parrot(kind: String) -> bool:
	return kind.begins_with("parrot")


static func _new_animal(w, home: Dictionary) -> Dictionary:
	var at: Vector2 = w.map.near_walkable(home.pos + Vector2.from_angle(randf() * TAU) * randf() * 60.0, 10.0)
	var a := {"id": w.S.next_id, "pos": at, "st": "rest", "t": randf() * 2.0, "face": 1.0 if randf() < 0.5 else -1.0, "to": at, "back": 0.0}
	w.S.next_id += 1
	if is_parrot(home.kind):
		_sit(a, _any_tree(w, home))
		a.pos = a.to
	return a


## Every parrot is its own bird: its own tree, seat, fright and memory. Some may happen to share a tree.
static func _sit(a: Dictionary, tree: Vector2) -> void:
	a["tree"] = tree
	a.to = tree + T.PARROT_SEATS[int(a.id) % T.PARROT_SEATS.size()]


## A tree nobody can sit in: down, on its way down, or with an axe at it.
static func _spoiled(w, at: Vector2) -> bool:
	var key := Vector2i(at)
	return w.S.get("cut", {}).has(key) or w.S.get("chips", {}).has(key) or w.S.get("falls", []).any(func(f): return f.key == key)


## The trees and palms within `radius` of `at` that a parrot could sit in.
static func _trees(w, at: Vector2, radius: float) -> Array:
	var trees: Array = w.map.decor.young_near(at, radius).map(func(tr): return tr[0])
	for th in w.map.usable:
		if th.use == "palm" and th.pos.distance_to(at) < radius:
			trees.append(th.pos)
	return trees.filter(func(tree): return not _spoiled(w, tree))


## A tree at random around their home, looking further where trees are few; the home spot where there are none.
static func _any_tree(w, home: Dictionary) -> Vector2:
	var radius: float = T.PARROT_TREE_RANGE
	var trees := _trees(w, home.pos, radius)
	while trees.size() < T.PARROT_TREES_WANTED and radius < T.PARROT_MOVE_RANGE:
		radius += 150.0
		trees = _trees(w, home.pos, radius)
	return trees.pick_random() if not trees.is_empty() else home.pos


## Its tree is being chopped: up it goes, to one of the nearest other trees with nobody by it. Where none is
## left, it comes down on open ground, away from whoever is there.
static func _move_tree(w, home: Dictionary, a: Dictionary, people: Array) -> void:
	var old: Vector2 = a.tree
	var trees: Array = _trees(w, old, T.PARROT_MOVE_RANGE).filter(func(at):
		return at.distance_to(old) > 8.0 and at.distance_to(home.pos) < T.PARROT_MOVE_RANGE)
	var clear: Array = trees.filter(func(at): return people.all(func(p): return p.pos.distance_to(at) > T.PARROT_FLUSH))
	if not clear.is_empty():
		trees = clear
	trees.sort_custom(func(x, y): return old.distance_squared_to(x) < old.distance_squared_to(y))
	if not trees.is_empty():
		_sit(a, trees.slice(0, T.PARROT_TREES_WANTED).pick_random())
	else:
		var away := Vector2.RIGHT
		for p in people:
			if p.pos.distance_to(old) < T.PARROT_FLUSH:
				away = p.pos.direction_to(old)
				break
		_sit(a, w.map.near_walkable(old + away * T.PARROT_FLUSH, 10.0))
	flush(w, a)


static func alive(w, a: Dictionary) -> bool:
	return float(a.back) <= w.S.time


static func night(w) -> bool:
	var hour := fmod(w.S.time, T.DAY) / 3600.0
	return hour >= T.ROOST_FROM or hour < T.ROOST_UNTIL


## Players animals react to: awake, on their feet and not tied up.
static func _people(w) -> Array:
	return w.S.players.values().filter(func(p): return not p.asleep and not p.get("down", false) and not Traps.tied(p))


static func _nearest_awake(w, at: Vector2) -> float:
	var best := INF
	for p in w.S.players.values():
		if not p.asleep and not p.get("dummy", false):
			best = minf(best, at.distance_to(p.pos))
	return best


## How close `p` has to be for an animal to notice: walking, standing still, or creeping with guard held.
static func notice_range(p: Dictionary) -> float:
	if p.get("cs", "") == "guard":
		return T.NOTICE_CREEP
	return T.NOTICE_WALK if p.input.length() > 0.1 else T.NOTICE_STILL


# --- time passing ---------------------------------------------------------------

## `dt` real seconds (0 while paused), `gdt` world seconds.
static func tick(w, dt: float, gdt: float) -> void:
	var people := _people(w)
	for key in w.S.homes:
		var home: Dictionary = w.S.homes[key]
		var near := _nearest_awake(w, home.pos)
		if not home.awake and near <= T.HOME_WAKE:
			home.awake = true
			_wake(w, home)
		elif home.awake and near > T.HOME_SLEEP:
			home.awake = false
		if home.awake and dt > 0.0:
			home.acc = float(home.get("acc", 0.0)) + dt
			if home.acc >= T.ANIMAL_STEP - 0.001:   # they think as often as they are sent, not every step
				_tick_home(w, home, people, home.acc)
				home.acc = 0.0
	_tick_snares(w, gdt)
	_tick_guards(w, gdt)


## What happened while nobody was near: animals whose time is up are back, and feathers have fallen.
static func _wake(w, home: Dictionary) -> void:
	for a in home.a:
		if a.back > 0.0 and alive(w, a):
			_respawn(w, home, a)
	if is_parrot(home.kind):
		_feathers(w, home)


static func _respawn(w, home: Dictionary, a: Dictionary) -> void:
	var fresh := _new_animal(w, home)
	w.S.next_id -= 1   # it keeps its own number
	fresh.id = a.id
	a.merge(fresh, true)
	if home.kind == "crab":   # one that comes back in front of you creeps out of hiding
		a.st = "hide"
		a.t = T.CRAB_HIDE_SECS


static func _tick_home(w, home: Dictionary, people: Array, dt: float) -> void:
	for a in home.a:
		if a.back > 0.0 and alive(w, a):
			_respawn(w, home, a)
	if is_parrot(home.kind):
		_parrots(w, home, people, dt)
		return
	# the food lying about that this home could come for, looked up once for all its animals
	var leash := T.CHICKEN_LEASH if home.kind == "chicken" else T.CRAB_LEASH
	var eats: Array = T.BAIT[home.kind]
	var food: Array = w.S.ground.filter(func(g): return eats.has(g.item.type) and g.pos.distance_to(home.pos) < leash)
	for a in home.a:
		if not alive(w, a):
			continue
		if home.kind == "chicken":
			_chicken(w, home, a, people, food, dt)
		else:
			_crab(w, home, a, people, food, dt)


static func _chicken(w, home: Dictionary, a: Dictionary, people: Array, food: Array, dt: float) -> void:
	if night(w):
		a.st = "sleep"
		return
	if a.st == "sleep":
		a.st = "rest"
		a.pos = w.map.near_walkable(a.pos, 10.0)
	var away := Vector2.ZERO
	for p in people:
		var d: float = a.pos.distance_to(p.pos)
		var sees := notice_range(p) * (1.3 if a.st == "flee" else 1.0)
		if d < sees:
			away += (a.pos - p.pos).normalized() * (sees - d + 1.0)
	a.t -= dt
	if away != Vector2.ZERO:
		a.st = "flee"
		a.t = T.CHICKEN_FLEE_SECS
	if a.st == "flee":
		if away == Vector2.ZERO:
			away = a.pos - a.to   # keep going the way it was running
		if a.pos.distance_to(home.pos) > T.CHICKEN_LEASH:
			away = away.normalized() + (home.pos - a.pos).normalized() * 0.8
		a.to = a.pos - away.normalized() * 10.0
		_step(w, a, away.normalized(), T.CHICKEN_RUN * dt)
		if a.t <= 0.0:
			a.st = "rest"
			a.t = randf_range(0.5, 2.0)
		return
	if a.st == "eat":
		if a.t <= 0.0:
			_eat(w, a)
		return
	var bait := _bait(food, a.pos)
	if not bait.is_empty():
		if a.pos.distance_to(bait.pos) > 9.0:
			a.st = "walk"
			_step(w, a, (bait.pos - a.pos).normalized(), T.CHICKEN_WALK * dt)
		else:
			a.st = "eat"
			a.t = T.BAIT_EAT_SECS
			a.to = bait.pos
		return
	_wander(w, home, a, T.CHICKEN_WALK, T.CHICKEN_ROAM, dt)


static func _crab(w, home: Dictionary, a: Dictionary, people: Array, food: Array, dt: float) -> void:
	var scared := false
	var wary := false
	var caught := false
	for p in people:
		var d: float = a.pos.distance_to(p.pos)
		if p.act == "catch" and p.act_target.get("id", -1) == a.id:
			caught = true   # somebody's hand is over it: it holds still
		if notice_range(p) == T.NOTICE_WALK and d < T.NOTICE_WALK:
			scared = true
		elif d < T.NOTICE_CREEP and not behind(a, p.pos):
			wary = true   # creeping or standing in front of it: it stops and raises its claws, and can pinch
	a.t -= dt
	if a.st == "pinch" and a.t > 0.0:
		return
	if caught:
		a.st = "rest"
		return
	if scared:
		a.st = "hide"
		a.t = T.CRAB_HIDE_SECS
		return
	if a.st == "hide" and a.t > 0.0:
		return
	if wary:
		a.st = "rest"
		a.t = 0.5
		return
	if a.st == "eat":
		if a.t <= 0.0:
			_eat(w, a)
		return
	var bait := _bait(food, a.pos)
	if not bait.is_empty():
		if a.pos.distance_to(bait.pos) > 9.0:
			a.st = "walk"
			_step(w, a, (bait.pos - a.pos).normalized(), T.CRAB_WALK * dt)
		else:
			a.st = "eat"
			a.t = T.BAIT_EAT_SECS
			a.to = bait.pos
		return
	_wander(w, home, a, T.CRAB_WALK, T.CRAB_ROAM, dt)


static func _wander(w, home: Dictionary, a: Dictionary, speed: float, roam: float, dt: float) -> void:
	if a.st == "walk":
		if a.pos.distance_to(a.to) > 4.0 and a.t > 0.0:
			_step(w, a, (a.to - a.pos).normalized(), speed * dt)
			return
		a.st = "rest"
		a.t = randf_range(1.0, 4.0)
		return
	if a.st != "rest":
		a.st = "rest"
		a.t = randf_range(0.5, 2.0)
	if a.t <= 0.0:
		a.st = "walk"
		a.t = 6.0
		a.to = home.pos + Vector2.from_angle(randf() * TAU) * randf() * roam
		if absf(a.to.x - a.pos.x) > 4.0:
			a.face = signf(a.to.x - a.pos.x)
		elif randf() < 0.3:
			a.face = -a.face


## One step towards `dir`; when that way is shut, the nearest open way to the side. A cornered animal stays put.
static func _step(w, a: Dictionary, dir: Vector2, dist: float) -> void:
	var was: Vector2 = a.pos
	for turn in [0.0, 0.8, -0.8, 1.6, -1.6, 2.3, -2.3]:
		var to: Vector2 = w.map.move(was, dir.rotated(turn) * dist)
		if was.distance_to(to) > dist * 0.6:
			a.pos = to
			break
	if absf(a.pos.x - was.x) > 0.05:
		a.face = signf(a.pos.x - was.x)
	if a.pos != was:
		Traps.walked(w, was, a.pos)   # animals set off rattle alarms


static func _bait(food: Array, at: Vector2) -> Dictionary:
	var best := {}
	var bd: float = T.BAIT_RANGE
	for g in food:
		var d: float = at.distance_to(g.pos)
		if d < bd:
			bd = d
			best = g
	return best


static func _eat(w, a: Dictionary) -> void:
	for g in w.S.ground:
		if g.pos == a.to:
			w.S.ground.erase(g)
			break
	a.st = "rest"
	a.t = randf_range(1.0, 3.0)


# --- parrots ---------------------------------------------------------------------

## Each parrot by itself: it flies up screeching when somebody walks near its tree, and says what it overheard.
## a.up = seconds still in the air, a.rest = before it can be startled again. Only the feathers are the home's.
static func _parrots(w, home: Dictionary, people: Array, dt: float) -> void:
	_feathers(w, home)
	for a in home.a:
		if not alive(w, a):
			continue
		if not a.has("tree"):   # an island saved when they shared one
			_sit(a, _any_tree(w, home))
		for left in ["rest", "up", "talking"]:
			a[left] = maxf(0.0, float(a.get(left, 0.0)) - dt)
		if _spoiled(w, a.tree):
			_move_tree(w, home, a, people)
		if a.rest <= 0.0:
			for p in people:
				if notice_range(p) == T.NOTICE_WALK and a.tree.distance_to(p.pos) < T.PARROT_FLUSH:
					flush(w, a)
					break
		var perch: Vector2 = a.to
		if a.up > 0.0 or a.pos.distance_to(perch) > 1.0:   # circling, or still on its way
			var next: Vector2 = perch
			if a.up > 0.0:
				var turn: float = (T.PARROT_UP_SECS - a.up) * 2.6 + int(a.id) * 2.1
				next += Vector2.from_angle(turn) * T.PARROT_CIRCLE * Vector2(1.0, 0.45)
			a.face = 1.0 if next.x >= a.pos.x else -1.0
			a.pos = a.pos.move_toward(next, T.PARROT_FLY_SPEED * dt)
			a.st = "fly"
		else:
			a.pos = perch
			a.st = "talk" if a.talking > 0.0 else "rest"
		_gossip(w, a, people)


static func flush(w, a: Dictionary) -> void:
	a["up"] = T.PARROT_UP_SECS
	a["rest"] = T.PARROT_REST_SECS
	a["talking"] = 0.0
	w.noise("screech", a.get("tree", a.pos))


static func feather_of(kind: String) -> String:
	return "feather_red" if kind == "parrot_red" else "feather_blue"


## One feather every half game day, however long nobody was there, at most two waiting.
static func _feathers(w, home: Dictionary) -> void:
	var step: float = T.DAY * T.PARROT_FEATHER_DAYS
	if not home.has("feather_at"):
		home["feather_at"] = w.S.time + step
	if w.S.time < home.feather_at:
		return
	var due := int((w.S.time - home.feather_at) / step) + 1
	home.feather_at += due * step
	var kind := feather_of(home.kind)
	var trees: Array = home.a.map(func(a): return a.get("tree", home.pos))
	if trees.is_empty():
		return
	var waiting: int = w.S.ground.filter(func(g): return g.item.type == kind and trees.any(func(t): return g.pos.distance_to(t) < 90.0)).size()
	for i in mini(due, T.PARROT_FEATHERS_WAITING - waiting):
		w._drop_at(w.map.near_walkable(trees.pick_random() + Vector2.from_angle(randf() * TAU) * randf() * 40.0, 8.0), w._new_item(kind))


## Somebody said `msg`: each parrot close enough keeps part of it, 2 to 6 words in a row, never a name.
static func heard(w, p: Dictionary, msg: String) -> void:
	var names: Array = w.S.players.keys().map(func(n): return str(n).to_lower())
	var words: Array = Array(msg.split(" ", false)).filter(func(word): return not names.any(func(n): return word.to_lower().contains(n)))
	if words.size() < 2:
		return
	for key in w.S.homes:
		var home: Dictionary = w.S.homes[key]
		if not is_parrot(home.kind):
			continue
		for a in home.a:
			if not a.has("tree") or p.pos.distance_to(a.tree) > T.PARROT_EAR:
				continue
			var n := randi_range(2, mini(6, words.size()))
			var from := randi_range(0, words.size() - n)
			a["heard"] = {"text": " ".join(words.slice(from, from + n)), "by": p.name, "at": w.S.time}


## The next survivor who is not the one it heard gets to hear it, once. Forgotten after a game day.
static func _gossip(w, a: Dictionary, people: Array) -> void:
	var said: Dictionary = a.get("heard", {})
	if said.is_empty():
		return
	if w.S.time - said.at > T.DAY * T.PARROT_MEMORY_DAYS:
		a.erase("heard")
		return
	if a.get("up", 0.0) > 0.0:
		return
	for p in people:
		if p.name != said.by and not p.get("dummy", false) and a.tree.distance_to(p.pos) < T.PARROT_EAR:
			w._tell(p, "A parrot says: \"%s\"" % said.text)
			a["talking"] = T.PARROT_TALK_SECS
			a.erase("heard")
			return


static func forget(w) -> void:
	for key in w.S.homes:
		for a in w.S.homes[key].a:
			a.erase("heard")


# --- hunting ---------------------------------------------------------------------

## A swing of `reach` and `arc` from `p`: a chicken in it dies, parrots fly off. True if anything was hit.
static func strike(w, p: Dictionary, reach: float, arc: float) -> bool:
	var hit := false
	for key in w.S.homes:
		var home: Dictionary = w.S.homes[key]
		if home.kind == "crab" or not home.awake:
			continue
		for a in home.a:
			if not alive(w, a) or a.st == "sleep" or a.st == "fly":
				continue
			var v: Vector2 = a.pos - p.pos
			var d := v.length()
			if d > reach + T.ANIMAL_BODY or (d > 8.0 and absf(p.aim.angle_to(v)) > deg_to_rad(arc) * 0.5):
				continue
			if is_parrot(home.kind):
				flush(w, a)
				hit = true
				continue
			w._fx("cluck", a.pos)
			_drop_chicken(w, a.pos)
			a.back = w.S.time + T.CHICKEN_BACK_DAYS * T.DAY
			hit = true
	return hit


static func _drop_chicken(w, at: Vector2) -> void:
	for n in T.CHICKEN_FEATHERS:
		w._drop_at(at, w._new_item("feather_white"))
	w._drop_at(at, w._new_item("meat"))


## The nearest crab `pos` could reach, not hiding: {home, a} on the host. `only` = that one crab or none.
static func crab_near(w, pos: Vector2, only := -1) -> Dictionary:
	var best := {}
	var bd: float = T.CRAB_CATCH_RANGE
	if w.is_host:
		for key in w.S.homes:
			var home: Dictionary = w.S.homes[key]
			if home.kind != "crab" or not home.awake:
				continue
			for a in home.a:
				if alive(w, a) and a.st != "hide" and (only < 0 or a.id == only) and pos.distance_to(a.pos) < bd:
					bd = pos.distance_to(a.pos)
					best = {"key": key, "home": home, "a": a, "id": a.id, "pos": a.pos, "face": a.face}
	else:
		for e in w.seen:
			if e.kind == "crab" and e.st != "hide" and pos.distance_to(e.pos) < bd:
				bd = pos.distance_to(e.pos)
				best = {"id": e.id, "pos": e.pos, "face": e.face}
	return best


static func behind(a: Dictionary, from: Vector2) -> bool:
	return (from.x - a.pos.x) * a.face <= 4.0


## E on a crab with an empty hand: from the front it pinches at once, from behind the hand creeps over it.
static func press_crab(w, p: Dictionary, id: int) -> void:
	var c := crab_near(w, p.pos, id)
	if c.is_empty():
		return
	if behind(c.a, p.pos):
		w._start(p, "catch", T.TIME_CATCH, "Catching", {"id": id})
	else:
		pinch(w, p, c.a)


static func pinch(w, p: Dictionary, a: Dictionary) -> void:
	if not w.Debug.on(p, "god"):
		p.hp = maxf(1.0, p.hp - T.PINCH_DAMAGE)
		p.hurt = T.HURT_FLASH
	a.st = "pinch"
	a.t = 0.5
	w._fx("pinch", p.pos)
	w._tell(p, "Ow! It pinched you. Come from behind.")


## The catch ran its full time.
static func finish_catch(w, p: Dictionary, id: int) -> bool:
	var c := crab_near(w, p.pos, id)
	if c.is_empty():
		w._tell(p, "It got away.")
		return false
	if not behind(c.a, p.pos):
		pinch(w, p, c.a)
		return false
	var slot: int = w._sel(p)
	if slot < 0 or p.slots[slot] != null:
		slot = w._free_slot(p)
	if slot < 0:
		w._tell(p, "Your hands are full.")
		return false
	p.slots[slot] = w._new_item("crab")
	p.sel = slot
	c.a.back = w.S.time + T.CRAB_BACK_DAYS * T.DAY
	w._tell(p, "Caught a crab!")
	return true


# --- the snare ------------------------------------------------------------------

## What E would do at this finished snare: {act, slot} or {}.
static func snare_use(w, p: Dictionary, b: Dictionary) -> Dictionary:
	if b.get("prey", false):
		return {"act": "snare_take", "slot": -1}
	if not b.get("armed", false):
		return {"act": "snare_set", "slot": -1}
	var i: int = w._sel(p)
	if not b.get("bait", false) and i >= 0 and p.slots[i] != null and p.slots[i].type == "berries":
		return {"act": "snare_bait", "slot": i}
	return {}


static func finish_snare(w, p: Dictionary, act: String, id: int) -> bool:
	var b: Dictionary = w._find_by_id(w.S.builds, id)
	if b.is_empty():
		w._tell(p, "It's gone.")
		return false
	var u := snare_use(w, p, b)
	if u.get("act", "") != act:
		w._tell(p, "That doesn't work now.")
		return false
	match act:
		"snare_take":
			empty_snare(w, b)
			b.armed = true
			w._tell(p, "Took the chicken out. The snare is set again.")
		"snare_set":
			b.armed = true
			b.wait = 0.0
			w._tell(p, "The snare is set.")
		"snare_bait":
			p.slots[u.slot] = null
			w._emptied(p, u.slot)
			b.bait = true
	return true


## The chicken caught in it falls out as feathers, and meat if there was any.
static func empty_snare(w, b: Dictionary) -> void:
	if b.get("prey", false):
		_drop_chicken(w, b.pos)
		b.prey = false


static func _chicken_home_near(w, at: Vector2) -> String:
	var best := ""
	var bd: float = T.SNARE_HOME_RANGE
	for key in w.S.homes:
		var home: Dictionary = w.S.homes[key]
		if home.kind == "chicken" and at.distance_to(home.pos) < bd:
			bd = at.distance_to(home.pos)
			best = key
	return best


## While nobody is near and the chickens are up, a snare close to a flock catches one now and then.
static func _tick_snares(w, gdt: float) -> void:
	if gdt <= 0.0 or night(w):
		return
	for b in w.S.builds:
		if b.kind != "snare" or not b.done or not b.get("armed", false) or b.get("prey", false):
			continue
		if _nearest_awake(w, b.pos) < T.SNARE_QUIET_RANGE:
			continue
		var key := _chicken_home_near(w, b.pos)
		if key == "":
			continue
		b.wait = float(b.get("wait", 0.0)) + gdt
		if b.wait < (T.SNARE_HOURS_BAITED if b.get("bait", false) else T.SNARE_HOURS) * 3600.0:
			continue
		var home: Dictionary = w.S.homes[key]
		var living: Array = home.a.filter(func(a): return alive(w, a))
		if living.is_empty():
			continue
		var a: Dictionary = living[0]
		a.back = w.S.time + T.CHICKEN_BACK_DAYS * T.DAY
		b.prey = true
		b.armed = false
		b.bait = false
		b.wait = 0.0


## Somebody walked from `was` to `now`: a set snare underfoot holds them, and snaps loud.
static func walked(w, p: Dictionary, was: Vector2, now: Vector2) -> void:
	for b in w.S.builds:
		if b.kind != "snare" or not b.done or not b.get("armed", false) or b.get("prey", false):
			continue
		if Geometry2D.get_closest_point_to_segment(b.pos, was, now).distance_to(b.pos) > T.SNARE_STEP:
			continue
		if was.distance_to(b.pos) <= T.SNARE_STEP:
			continue   # already standing in it (just set, or just freed)
		b.armed = false
		b.bait = false
		p["snared"] = T.SNARE_HOLD
		p.act = ""
		if p.cs == "step":
			p.cs = ""
		w._fx("snap", b.pos)
		w._tell(p, "A snare has your foot!")
		w.noise("snap", b.pos, p, [p.name])


static func snares_of(w, nm: String) -> int:
	return w.S.builds.filter(func(b): return b.kind == "snare" and b.owner == nm).size()


# --- the guard crab -------------------------------------------------------------

## A live crab just stored: it guards the stash for whoever put it there.
static func stored(p: Dictionary, it: Dictionary) -> void:
	if it.type == "crab":
		it["guard"] = p.name
		it["fed"] = T.CRAB_NEED_DAYS * T.DAY
		it["drunk"] = T.CRAB_NEED_DAYS * T.DAY
		it["told"] = false


## It is out of the stash: an ordinary live crab again.
static func unstored(w, it: Dictionary) -> void:
	if it.has("guard"):
		for k in ["guard", "fed", "drunk", "told"]:
			it.erase(k)
		it["born"] = w.S.time


static func guard_of(st: Dictionary) -> Dictionary:
	for it in st.items:
		if it.has("guard"):
			return it
	return {}


static func wants(it: Dictionary) -> String:
	var soon := T.CRAB_ASK_DAYS * T.DAY
	var out: Array = []
	if float(it.get("fed", INF)) < soon:
		out.append("food")
	if float(it.get("drunk", INF)) < soon:
		out.append("water")
	return " and ".join(out)


## Somebody takes from `st`. If it is not the crab's owner, the guard pinches them and runs off. Returns the
## crab that was lost that way, or {}.
static func thief(w, p: Dictionary, st: Dictionary) -> Dictionary:
	var crab := guard_of(st)
	if crab.is_empty() or crab.guard == p.name:
		return {}
	st.items.erase(crab)
	if not w.Debug.on(p, "god"):
		p.hp = maxf(1.0, p.hp - T.PINCH_DAMAGE)
		p.hurt = T.HURT_FLASH
	w._fx("pinch", p.pos)
	w._tell(p, "A crab pinched you! You yelped.")
	w.noise("yelp", p.pos, p, [p.name])
	return crab


## What E would do for the owner of a hungry guard crab holding food or water: {act, slot} or {}.
static func feed_use(w, p: Dictionary, st: Dictionary) -> Dictionary:
	var crab := guard_of(st)
	var i: int = w._sel(p)
	if crab.is_empty() or crab.guard != p.name or i < 0 or p.slots[i] == null:
		return {}
	var kind: String = p.slots[i].type
	var need := wants(crab)
	if w.Fire.is_water(kind):
		return {"act": "crab_drink", "slot": i} if need.contains("water") else {}
	if need.contains("food") and w._usable(p.slots[i]) and not w._is_drink(p.slots[i]):
		return {"act": "crab_feed", "slot": i}
	return {}


static func finish_feed(w, p: Dictionary, act: String, id: int) -> bool:
	var st: Dictionary = w._find_by_id(w.S.stashes, id)
	if st.is_empty():
		w._tell(p, "It's gone.")
		return false
	var u := feed_use(w, p, st)
	if u.get("act", "") != act:
		w._tell(p, "That doesn't work now.")
		return false
	var crab := guard_of(st)
	crab.told = false
	if act == "crab_drink":
		w.Fire.use_water(w, p, u.slot)
		crab.drunk = T.CRAB_NEED_DAYS * T.DAY
	else:
		p.slots[u.slot] = null
		w._emptied(p, u.slot)
		crab.fed = T.CRAB_NEED_DAYS * T.DAY
	return true


## Guard crabs get hungry and thirsty, at a third of the speed while their owner sleeps.
static func _tick_guards(w, gdt: float) -> void:
	if gdt <= 0.0:
		return
	for st in w.S.stashes:
		for i in st.items.size():
			var it: Dictionary = st.items[i]
			if not it.has("guard"):
				continue
			var owner: Dictionary = w.S.players.get(it.guard, {})
			var k := gdt * (T.OFFLINE_RATE if owner.is_empty() or owner.asleep else 1.0)
			it.fed -= k
			it.drunk -= k
			if it.fed <= 0.0 or it.drunk <= 0.0:
				st.items[i] = w._new_item("red_claw")
				if not owner.is_empty():
					w._tell(owner, "Your guard crab died.")
			elif wants(it) != "" and not it.told and not owner.is_empty() and not owner.asleep:
				it.told = true
				w._tell(owner, "Your guard crab needs %s." % wants(it))


# --- what each player is told ----------------------------------------------------

## The animals close to `at`, small: [kind, id, x, y, state, face, lean]. Nothing for a home far away.
static func view(w, at: Vector2) -> Array:
	var out: Array = []
	for key in w.S.homes:
		var home: Dictionary = w.S.homes[key]
		if not home.awake or at.distance_to(home.pos) > T.HOME_WAKE:
			continue
		var kind := KINDS.find(home.kind)
		for a in home.a:
			if not alive(w, a):
				continue
			out.append([kind, a.id, a.pos.x, a.pos.y, STATES.find(a.st), int(a.face)])
	return out


static func unpack(list: Array) -> Array:
	return list.map(func(e): return {"kind": KINDS[e[0]], "id": e[1], "pos": Vector2(e[2], e[3]), "st": STATES[e[4]], "face": float(e[5])})


# --- drawing --------------------------------------------------------------------

## The frame of `tag` at `t` seconds: a tag that doesn't loop holds its last one.
static func _frame(kind: String, tag: String, t: float) -> int:
	var d: Dictionary = META[kind].data.tags[tag]
	var total := 0.0
	for ms in d.ms:
		total += ms / 1000.0
	var left := fmod(t, total) if d.loop else minf(t, total - 0.001)
	for i in d.ms.size():
		left -= d.ms[i] / 1000.0
		if left < 0.0:
			return i
	return d.ms.size() - 1


static func tag_of(kind: String, st: String) -> String:
	if kind == "chicken":
		return {"rest": "idle", "walk": "walk", "flee": "flap", "sleep": "sleep", "eat": "peck"}.get(st, "idle")
	if is_parrot(kind):
		return {"talk": "talk", "fly": "fly"}.get(st, "perch")
	return {"rest": "idle", "walk": "walk", "eat": "eat", "pinch": "pinch", "hide": "hide"}.get(st, "idle")


## A calm animal now and then plays one of its extra idles (T.IDLE_EXTRAS).
## `t` = seconds it has been calm. Returns [tag, seconds into it].
static func idle_of(kind: String, id: int, t: float) -> Array:
	var base := "perch" if is_parrot(kind) else "idle"
	var extras: Array = T.IDLE_EXTRAS[kind].filter(func(k): return META[kind].data.tags.has(k))
	var turn := int(t / T.IDLE_EVERY)
	var roll := hash(Vector2i(id, turn))
	if extras.is_empty() or turn == 0 or roll % 100 >= T.IDLE_EXTRA_PERCENT:
		return [base, t]
	var tag: String = extras[(roll / 100) % extras.size()]
	var into := t - turn * T.IDLE_EVERY
	var length := 0.0
	for ms in META[kind].data.tags[tag].ms:
		length += ms / 1000.0
	return [tag, into] if into < length else [base, t]


## One animal frame with its feet on `at`.
static func draw_frame(ci: CanvasItem, kind: String, tag: String, t: float, at: Vector2, face: float, tint := Color.WHITE) -> void:
	var meta: Dictionary = META[kind].data
	var size := Vector2(meta.frame[0], meta.frame[1])
	var foot := Vector2(meta.foot[0], meta.foot[1])
	var src := Rect2(Vector2(_frame(kind, tag, t), meta.tags[tag].row) * size, size)
	ci.draw_set_transform(at, 0.0, Vector2(face, 1.0))
	ci.draw_texture_rect_region(SHEETS[kind], Rect2(-foot * UNIT, size * UNIT), src, tint)
	ci.draw_set_transform(Vector2.ZERO)


# --- the debug menu --------------------------------------------------------------

static func debug(w, p: Dictionary, what: String, arg: Variant) -> void:
	match what:
		"animal_add", "animal_here":
			if not (arg is String and KINDS.has(arg)):
				return
			var at: Vector2 = w.map.near_walkable(p.pos + p.get("aim", Vector2(1, 0)) * 60.0, 10.0)
			var key: String = "test:" + arg
			if not w.S.homes.has(key):
				w.S.homes[key] = {"kind": arg, "pos": at, "max": 0, "awake": true, "a": []}
			var home: Dictionary = w.S.homes[key]
			var a := {}
			if what == "animal_here":
				var bd := INF
				for k in w.S.homes:
					if w.S.homes[k].kind == arg:
						for other in w.S.homes[k].a:
							if other.pos.distance_to(p.pos) < bd and alive(w, other):
								bd = other.pos.distance_to(p.pos)
								a = other
			if a.is_empty():
				home.pos = at
				a = _new_animal(w, home)
				home.a.append(a)
			a.back = 0.0
			a.pos = at
			a.to = at
			if is_parrot(home.kind):
				a["tree"] = at
			a.st = "rest"
			a.t = 3.0
		"animal_reset":
			w.S.homes.clear()
			init_homes(w)
		"parrots_forget":
			forget(w)
