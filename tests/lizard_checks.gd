extends RefCounted
## Lizards: where they live, their colours, catching, tails, the hand, the stash and the ground. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const Animals = preload("res://scripts/animals.gd")
const Lizards = preload("res://scripts/lizards.gd")
const Shots = preload("res://scripts/shots.gd")
const Night = preload("res://scripts/night.gd")
const Fire = preload("res://scripts/fire.gd")
const Art = preload("res://scripts/art.gd")
const Craft = preload("res://scripts/craft.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_lizards.save"

var t
var w
var ann: Dictionary
var bob: Dictionary
var spot: Vector2


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	_colours()
	_world("sector1")
	_places()
	_close()
	_world("sector1")
	spot = w.map.near_walkable(ann.pos + Vector2(200, 0), 10.0)
	_catching()
	_tails()
	_startling()
	_ground()
	_stash()
	_saving()
	_close()


func _world(island: String) -> void:
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = island
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(w)
	w.set_physics_process(false)
	w._join_player(99, "Bob")
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	bob.peer = 0
	bob.pos = ann.pos + Vector2(3000, 0)


func _close() -> void:
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _still(p: Dictionary) -> void:
	p.input = Vector2.ZERO
	p.run = false
	p["sneaking"] = false


## Open ground beside where Ann starts.
func _spot() -> Vector2:
	return spot


func _colours() -> void:
	for area in T.LIZARD_SHARES:
		var shares: Array = T.LIZARD_SHARES[area]
		check(shares.reduce(func(a, b): return a + b) == 100, "%s colour shares add up to 100" % area)
		var n := [0, 0, 0, 0]
		for i in 1000:
			n[T.LIZARD_COLOURS.find(Lizards.roll(area))] += 1
		var fair := true
		for i in 4:
			fair = fair and (n[i] == 0 if shares[i] == 0 else absf(n[i] / 10.0 - shares[i]) < 7.0)
		check(fair, "1000 lizards in %s come in its own colours %s" % [area, str(n)])


func _places() -> void:
	var homes: Array = w.map.animal_homes.filter(func(h): return h.kind == "lizard")
	print("lizard homes in sector 1: ", homes.size(), " of ", T.LIZARD_HOMES.size(), " ", homes.map(func(h): return h.key))
	check(homes.size() > 0, "there are lizard homes inside the border")
	check(homes.all(func(h): return w.map.inside(h.pos)), "every lizard home is inside the border")
	check(homes.all(func(h): return w.map.area_at(h.pos) != "Broken Wood"), "no lizard home is in Broken Wood")
	for h in homes:
		var home: Dictionary = w.S.homes[h.key]
		check(home.a.size() == 3 and home.a.all(func(a): return a.look in T.LIZARD_COLOURS), "%s has three coloured lizards" % h.key)
		Lizards.wake(w, home)
		var rock: bool = not w.map.decor.rocks_near(home.stones[0].from, 2.0).is_empty()
		print("  ", h.key, " area=", w.map.area_at(home.pos), " stones=", home.stones.size(), " rock=", rock, " moved=", int(home.pos.distance_to(h.pos)))
		check(home.stones.all(func(s): return w.map.walkable(s.at) and not w.map.steep(s.at) and not w.map.decor.under_canopy(s.at)) or not rock,
			"%s sits in the open" % h.key)


## A home of one lizard on open ground beside Ann.
func _one() -> Dictionary:
	w.S.homes.erase("test:lizard")
	var at: Vector2 = w.map.near_walkable(_spot(), 10.0)
	var home := {"kind": "lizard", "pos": at, "max": 0, "awake": true, "a": [], "stones": [{"at": at + Vector2(150, 0), "from": at + Vector2(130, 0)}]}
	w.S.homes["test:lizard"] = home
	var a := {"id": w.S.next_id, "pos": at, "to": at, "st": "rest", "t": 100.0, "face": 1.0, "back": 0.0, "look": "slate", "notail": 0.0, "dead": 0.0}
	w.S.next_id += 1
	home.a.append(a)
	return a


func _hands(p: Dictionary) -> void:
	for i in p.slots.size():
		p.slots[i] = null
	p.sel = 0
	p.act = ""


func _held(p: Dictionary, kind: String) -> Dictionary:
	for it in p.slots:
		if it != null and it.type == kind:
			return it
	return {}


func _catching() -> void:
	var a := _one()
	_still(ann)
	_hands(ann)
	ann.pos = a.pos + Vector2(20, 0)
	ann["sneaking"] = true
	Lizards.press(w, ann, a.id)
	check(ann.act == "lizard_catch" and ann.act_len <= 0.6, "creeping up takes 0.6 s to catch one")
	check(Lizards.finish(w, ann, a.id) and _held(ann, "lizard").get("look", "") == "slate", "creeping catches a whole lizard of its colour")
	check(a.back > w.S.time and _held(ann, "lizard_tail").is_empty(), "the caught one is gone for a while, and nothing else is in the hand")
	check(Lizards.near(w, a.pos).is_empty(), "a caught one cannot be caught again")

	a = _one()
	_hands(ann)
	_hands(bob)
	ann.pos = a.pos + Vector2(20, 0)
	bob.pos = a.pos + Vector2(-20, 0)
	ann["sneaking"] = true
	bob["sneaking"] = true
	var first: bool = Lizards.finish(w, ann, a.id)
	var second: bool = Lizards.finish(w, bob, a.id)
	check(first and not second and _held(bob, "lizard").is_empty(), "two people grabbing the same one get one lizard between them")

	a = _one()
	_hands(ann)
	_hands(bob)
	_still(ann)
	_still(bob)
	ann["tail_told"] = false
	Lizards.press(w, ann, a.id)
	Lizards.press(w, bob, a.id)
	check(_held(ann, "lizard_tail").get("look", "") == "slate" and _held(ann, "lizard").is_empty(), "standing gives only the tail")
	check(_held(bob, "lizard_tail").is_empty() and a.st == "shed" and ann.get("tail_told", false), "one tail only, and the message was said")
	bob.pos = a.pos + Vector2(3000, 0)


func _tails() -> void:
	var a := _one()
	a.notail = w.S.time + T.DAY
	check(not Lizards.tailed(a, w.S.time) and Lizards.tailed(a, w.S.time + T.DAY + 1.0), "the tail is back after a day")
	_hands(ann)
	_still(ann)
	ann.pos = a.pos + Vector2(20, 0)
	Lizards.press(w, ann, a.id)
	check(_held(ann, "lizard_tail").is_empty() and a.st == "flee", "grabbing a tailless one standing only makes it run")

	a = _one()
	var meat := func(): return w.S.ground.filter(func(g): return g.item.type == "meat").size()
	var before: int = meat.call()
	Lizards.hit(w, {"a": a, "loose": false}, ann.pos)
	check(not Lizards.tailed(a, w.S.time) and a.back == 0.0 and meat.call() == before, "the first blow takes the tail")
	a.st = "flee"
	Lizards.hit(w, {"a": a, "loose": false}, ann.pos)
	check(a.st == "dead" and a.back > w.S.time and meat.call() == before + 1, "the second kills it: one meat")
	check(Animals.view(w, a.pos).any(func(e): return e[1] == a.id), "the dead one is still shown")

	a = _one()
	check(Lizards.shot(w, a.pos + Vector2(-50, 0), a.pos + Vector2(50, 0)) and not Lizards.tailed(a, w.S.time), "a thrown thing is a hit")

	_hands(ann)
	ann.slots[0] = w._new_item("fishing_rod")
	var tail: Dictionary = w._new_item("lizard_tail")
	var rod: Dictionary = T.RECIPES.filter(func(r): return r.id == "rod_lure_tail")[0]
	check(rod.makes == "fishing_rod" and rod.parts.has("lizard_tail") and T.ITEMS.lizard_tail.spoil_days == 1.0 and Art.pic(tail) == "lizard_tail",
		"a tail makes the rod lure and rots in a day")


func _startling() -> void:
	var a := _one()
	var home: Dictionary = w.S.homes["test:lizard"]
	var near := func(dist: float, run: bool, sneak: bool) -> String:
		a.st = "rest"
		a.t = 100.0
		a.pos = home.pos
		ann.pos = home.pos + Vector2(-dist, 0)
		ann.input = Vector2.RIGHT
		ann.run = run
		ann["sneaking"] = sneak
		Lizards.tick_one(w, a, home.stones, [ann], 0.05, false)
		return a.st
	var open: bool = not Lizards._hidden(w, home.pos + Vector2(-100, 0)) and not Lizards._hidden(w, home.pos + Vector2(-180, 0))
	check(open, "the test spot is in the open")
	check(near.call(100.0, false, false) == "flee" and near.call(120.0, false, false) == "rest", "walking startles it within 110")
	check(near.call(180.0, true, false) == "flee" and near.call(210.0, true, false) == "rest", "sprinting startles it within 200")
	check(near.call(20.0, false, true) == "rest", "creeping never does")
	_still(ann)
	ann.pos = home.pos + Vector2(20, 0)
	a.st = "rest"
	Lizards.tick_one(w, a, home.stones, [ann], 0.05, false)
	check(a.st == "rest", "standing still never does")

	var hidden := Vector2.INF
	for patch in w.map.decor.grass.patches_in(w.map.bounds):
		if w.map.decor.grass.covers(patch.pos):
			hidden = patch.pos
			break
	check(hidden != Vector2.INF, "there is tall grass to hide in")
	var quiet := true
	for dist in [41.0, 80.0, 150.0, 220.0]:
		for run in [false, true]:
			a.st = "rest"
			a.t = 100.0
			a.pos = hidden + Vector2(dist, 0)
			ann.pos = hidden
			ann.input = Vector2.RIGHT
			ann.run = run
			Lizards.tick_one(w, a, home.stones, [ann], 0.05, false)
			quiet = quiet and a.st == "rest"
	check(quiet, "somebody hidden never startles one from 41 to 220 units")
	_still(ann)

	a = _one()
	ann.pos = a.pos + Vector2(3000, 0)
	a.pos = home.stones[0].at + Vector2(-60, 0)
	Lizards.startle(w, a, home.stones, ann.pos)
	for i in 20:
		Lizards.tick_one(w, a, home.stones, [], 0.05, false)
	check(a.st == "hide" and Lizards.near(w, a.pos).is_empty(), "startled, it runs to its stone and hides")
	for i in 130:
		Lizards.tick_one(w, a, home.stones, [], 0.05, false)
	check(a.st != "hide", "and comes out after 6 quiet seconds")


func _loose_ones() -> Array:
	return w.S.get("loose", []).filter(Lizards.is_loose)


func _items() -> int:
	return w.S.ground.filter(func(g): return g.item.type == "lizard").size() + w.S.get("flotsam", []).filter(func(f): return f.item.type == "lizard").size()


func _lizard(look: String) -> Dictionary:
	var it: Dictionary = w._new_item("lizard")
	it["look"] = look
	it["notail"] = 0.0
	return it


func _ground() -> void:
	_still(ann)
	ann.pos = w.map.near_walkable(_spot(), 10.0)
	var ways := {
		"dropped": func(): w._drop_at(ann.pos, _lizard("blue")),
		"thrown": func(): Shots.lay(w, ann.pos, _lizard("blue")),
		"lost at sea": func(): w._drop_at(Vector2(-200, -200), _lizard("blue")),
	}
	for way in ways:
		w.S.loose.clear()
		ways[way].call()
		check(_loose_ones().size() == 1 and _loose_ones()[0].look == "blue" and _items() == 0, "%s: one loose lizard of its colour, no item" % way)
	w.S.loose.clear()
	bob.pos = w.map.near_walkable(Vector2(2600, 2700), 10.0)
	_hands(bob)
	bob.slots[0] = _lizard("sand")
	w._die(bob, "test")
	check(_loose_ones().size() == 1 and _loose_ones()[0].look == "sand" and _items() == 0, "the carrier's death lets it go")
	w.respawn_at.erase("Bob")
	w._join_player(99, "Bob")
	bob = w.S.players["Bob"]
	bob.peer = 0

	var a: Dictionary = _loose_ones()[0]
	var seen: Array = Animals.unpack(Animals.view(w, a.pos))
	check(seen.any(func(e): return e.id == a.id and e.kind == "lizard" and e.look == "sand") and not seen.any(func(e): return e.id == a.id and e.kind == "chicken"),
		"a loose lizard is never a chicken")
	a.st = "sleep"
	check(load("res://scripts/chickens.gd").near(w, a.pos, a.id).is_empty(), "and cannot be picked up as one")
	a.st = "rest"
	for i in 24:
		w._drop_at(ann.pos, _lizard("grey"))
	check(_loose_ones().size() == T.LIZARD_LOOSE_MAX, "never more than 20 loose")
	bob.pos = ann.pos + Vector2(3000, 0)
	ann.pos += Vector2(2000, 0)
	for i in 1250:
		Lizards.tick(w, 0.05, [ann, bob])
	check(_loose_ones().is_empty(), "with nobody near for a minute they are gone")


func _stash() -> void:
	w.spoil_at = -1.0
	w.S.stashes.clear()
	var make := func(lizards: int) -> Dictionary:
		var st := {"id": w.S.next_id, "kind": "leaf_stash", "pos": _spot(), "owner": "Ann", "items": [w._new_item("meat")]}
		w.S.next_id += 1
		for i in lizards:
			st.items.append(_lizard("blue"))
		w.S.stashes.append(st)
		return st
	var none: Dictionary = make.call(0)
	var one: Dictionary = make.call(1)
	var two: Dictionary = make.call(2)
	var start: float = w.S.time
	var life: float = w._shelf_life(one.items[0])
	w._spoil()
	for i in 10:
		w.S.time = start + life * 0.15 * (i + 1)
		w._spoil()
	check(none.items.is_empty(), "meat alone rots")
	check(one.items.size() == 2 and two.items.size() == 3, "beside a lizard it lasts longer")
	var age: float = w.S.time - one.items[0].born
	check(absf(age - life * 0.75) < 1.0 and absf(two.items[0].born - one.items[0].born) < 1.0, "twice as long, and two lizards do no more")
	one.items.remove_at(1)
	w._spoil()
	check(one.items.size() == 1, "taking the lizard out rots nothing at once")
	two.items[0].born = w.S.time
	w.S.time += 10.0
	w._spoil()
	check(two.items[0].born <= w.S.time, "born never passes now")
	check(two.items[1].look == "blue", "the colour survives the stash")
	w.S.time = start


func _saving() -> void:
	w.S.loose.clear()
	w.S.stashes.clear()
	_hands(ann)
	ann.pos = w.map.near_walkable(_spot(), 10.0)
	ann.slots[0] = _lizard("sand")
	w.S.stashes.append({"id": w.S.next_id, "kind": "leaf_stash", "pos": ann.pos, "owner": "Ann", "items": [_lizard("slate")]})
	w.S.next_id += 1
	w._drop_at(ann.pos, _lizard("blue"))
	var a := _one()
	w._save()
	w.S.clear()
	w._load_or_new()
	ann = w.S.players["Ann"]
	check(_held(ann, "lizard").get("look", "") == "sand", "saved in a hand")
	check(w.S.stashes.size() == 1 and w.S.stashes[0].items[0].look == "slate", "saved in a stash")
	check(_loose_ones().size() == 1 and _loose_ones()[0].look == "blue", "saved loose")
	check(w.S.homes["test:lizard"].a[0].look == a.look, "a home keeps its colour")

	# an old save: no lizard homes, loose chickens with no kind, a lizard without a look
	for key in w.S.homes.keys():
		if w.S.homes[key].kind == "lizard":
			w.S.homes.erase(key)
	w.S.loose = [{"id": w.S.next_id, "pos": ann.pos, "st": "sleep", "face": 1.0, "t": 0.0, "to": ann.pos, "upset": 0.0, "bad": 0, "skip": false, "pen": false, "quiet": 0.0, "alone": 0.0}]
	w.S.next_id += 1
	Animals.init_homes(w)
	check(w.S.homes.values().any(func(h): return h.kind == "lizard" and h.a.size() == 3), "an old save gets its lizard homes")
	check(_loose_ones().is_empty() and not load("res://scripts/chickens.gd").near(w, ann.pos, w.S.loose[0].id).is_empty(), "no kind is a chicken")
	check(Lizards.look_of({}) == "grey", "no look is grey")
