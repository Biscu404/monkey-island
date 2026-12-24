extends RefCounted
## Chickens, crabs, bait, the snare, the guard crab and what is made from them. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const Animals = preload("res://scripts/animals.gd")
const Craft = preload("res://scripts/craft.gd")
const Fire = preload("res://scripts/fire.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_animals.save"

var t
var w
var ann: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	_world("sector1")
	_numbers()
	_close()
	_world("big")
	_supply()
	_far_and_near()
	_close()
	_world("small")
	_chickens()
	_crabs()
	_sleepers()
	_snare()
	_guard()
	_parrots()
	_made()
	_idles()
	_old_save()
	_close()


func _world(which: String) -> void:
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = which
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(w)
	w.set_physics_process(false)   # time moves only when a check says so
	ann = w.S.players["Ann"]


func _close() -> void:
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


# --- helpers -------------------------------------------------------------------

func _home(kind: String) -> String:
	return w.S.homes.keys().filter(func(k): return w.S.homes[k].kind == kind)[0]


func _run(secs: float) -> void:
	for i in int(secs / 0.05):
		Animals.tick(w, 0.05, 0.0)


func _noon() -> void:
	w.S.time = floorf(w.S.time / T.DAY) * T.DAY + 12.0 * 3600.0


## Ann next to the home of `kind`, far enough not to be noticed, and the home awake.
func _visit(kind: String) -> Dictionary:
	_noon()
	var home: Dictionary = w.S.homes[_home(kind)]
	ann.pos = home.pos + Vector2(600, 0)
	ann.input = Vector2.ZERO
	ann.asleep = false
	Animals.tick(w, 0.05, 0.0)
	return home


func _item(kind: String) -> Dictionary:
	return w._new_item(kind)


# --- the food budget ------------------------------------------------------------

## One game day of growth from empty spots, for `n` survivors: food points per survivor.
func _grown(n: int) -> float:
	w.S.players = {"Ann": ann}
	ann.asleep = false
	for i in range(1, n):
		var p: Dictionary = ann.duplicate(true)
		p.name = "P%d" % i
		w.S.players[p.name] = p
	for k in w.map.stocks:
		if w.map.stocks[k].res != "water":
			w.S.stock[k] = 0.0
	w._grow(T.DAY * 0.1)
	return w.food_held() / n


func _supply() -> void:
	var want: float = T.SUPPLY_SHARE * T.HUNGER_PER_DAY * 0.1
	for n in [1, 4, 8, 20]:
		var got := _grown(n)
		check(absf(got - want) < 0.2, "%d survivors with animals on the island: food still grows 110%% of what they burn (%.1f each)" % [n, got])
	var animal: float = 0.0
	for k in w.S.stock:
		if str(k).begins_with("chicken:") or str(k).begins_with("crab:"):
			animal += w.S.stock[k]
	check(animal == 0.0 and not w.map.stocks.keys().any(func(k): return Animals.KINDS.has(w.map.stocks[k].res)), "animals are outside the food supply")
	w.S.players = {"Ann": ann}


func _numbers() -> void:
	var by := {}
	for h in w.map.animal_homes:
		by[h.kind] = int(by.get(h.kind, 0)) + h.max
		check(w.map.inside(h.pos), "%s is inside sector 1" % h.key)
	check(by.chicken == T.CHICKEN_HOMES.size() * T.FLOCK_SIZE and by.chicken >= 48, "sector 1 has many chickens (%d)" % by.chicken)
	check(by.crab >= 30, "and many crabs (%d)" % by.crab)
	check(by.parrot_red + by.parrot_blue == T.PARROT_HOMES.size() * T.PARROTS_AT_HOME, "and parrots (%d)" % (by.parrot_red + by.parrot_blue))


func _far_and_near() -> void:
	_noon()
	var home: Dictionary = w.S.homes[_home("chicken")]
	ann.pos = home.pos + Vector2(T.HOME_SLEEP + 2000.0, 0)
	Animals.tick(w, 0.05, 0.0)
	check(not home.awake and Animals.view(w, ann.pos).is_empty(), "a survivor far away is sent no animals")
	check(not bytes_to_var(w.snapshot().decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE)).has("homes"), "animals are not in the 20 Hz snapshot")
	ann.pos = home.pos + Vector2(600, 0)
	Animals.tick(w, 0.05, 0.0)
	check(home.awake and Animals.view(w, ann.pos).size() == T.FLOCK_SIZE, "close by, the whole flock is sent")


# --- chickens and crabs ----------------------------------------------------------

func _chickens() -> void:
	var home := _visit("chicken")
	var a: Dictionary = home.a[0]
	ann.pos = a.pos + Vector2(100, 0)
	ann.input = Vector2(-1, 0)
	var from: Vector2 = a.pos
	_run(0.3)
	check(a.st == "flee" and a.pos.distance_to(ann.pos) > from.distance_to(ann.pos), "a chicken runs from somebody walking up")
	check(T.CHICKEN_RUN > T.MOVE_SPEED, "and runs faster than a survivor")
	home = _visit("chicken")
	a.st = "rest"
	a.pos = home.pos
	ann.pos = a.pos + Vector2(100, 0)
	ann.input = Vector2(-1, 0)
	ann.cs = "guard"
	_run(0.3)
	check(a.st != "flee", "creeping with the guard held is not noticed at that distance")
	ann.cs = ""
	ann.input = Vector2.ZERO
	a.pos = ann.pos + Vector2(20, 0)
	ann.aim = Vector2(1, 0)
	w.S.ground.clear()
	check(Animals.strike(w, ann, 40.0, 90.0), "one hit kills a chicken")
	var drops: Array = w.S.ground.map(func(g): return g.item.type)
	check(drops.count("feather_white") == T.CHICKEN_FEATHERS and not Animals.alive(w, a), "it leaves its feathers")
	w.S.time += T.CHICKEN_BACK_DAYS * T.DAY + 1.0
	Animals.tick(w, 0.05, 0.0)
	check(Animals.alive(w, a), "and is back after a game day")
	a.st = "sleep"
	a.pos = ann.pos + Vector2(20, 0)
	check(not Animals.strike(w, ann, 40.0, 90.0), "a chicken up in its tree cannot be hit")
	w.S.ground.clear()
	a.st = "rest"
	a.pos = home.pos
	ann.pos = home.pos + Vector2(600, 0)
	w._drop_at(home.pos + Vector2(40, 0), _item("berries"))
	_run(T.BAIT_EAT_SECS + 6.0)
	check(w.S.ground.is_empty(), "chickens come to berries and eat them")


func _crabs() -> void:
	var home := _visit("crab")
	check(home.a.size() == T.CRABS_AT_HOME, "a full place has all its crabs")
	var a: Dictionary = home.a[0]
	a.face = 1.0
	ann.slots = [null, null]
	ann.sel = 0
	ann.hp = 100.0
	ann.pos = a.pos + Vector2(30, 0)
	Animals.press_crab(w, ann, a.id)
	check(ann.hp == 100.0 - T.PINCH_DAMAGE and ann.slots[0] == null, "from the front it pinches")
	a.st = "rest"
	ann.act = ""
	ann.pos = a.pos + Vector2(-30, 0)
	Animals.press_crab(w, ann, a.id)
	check(ann.act == "catch" and ann.act_len == T.TIME_CATCH, "from behind the catch starts")
	var gone: Dictionary = a
	check(Animals.finish_catch(w, ann, a.id) and ann.slots[0].type == "crab", "and ends with a live crab in hand")
	ann.act = ""
	check(not Animals.alive(w, gone), "the caught one is gone")
	w.S.time += T.CRAB_BACK_DAYS * T.DAY + 1.0
	Animals.tick(w, 0.05, 0.0)
	check(Animals.alive(w, gone), "and another has taken its place later")
	var b: Dictionary = home.a[1]
	ann.pos = b.pos + Vector2(120, 0)
	ann.input = Vector2(-1, 0)
	_run(0.1)
	check(b.st == "hide", "a crab hides from somebody walking")
	ann.input = Vector2.ZERO
	ann.slots = [_item("cooked_crab"), null]
	Fire.consume(w, ann, 0)
	check(ann.slots[0] != null and ann.slots[0].type == "red_claw", "eating a cooked crab leaves a claw")


func _sleepers() -> void:
	var home := _visit("chicken")
	var a: Dictionary = home.a[0]
	a.st = "rest"
	ann.pos = a.pos + Vector2(20, 0)
	ann.input = Vector2(-1, 0)
	ann.asleep = true
	check(Animals._people(w).is_empty(), "animals ignore a sleeping survivor")
	var crab: Dictionary = w.S.homes[_home("crab")]
	var hp: float = ann.hp
	_run(1.0)
	check(ann.hp == hp and a.st != "flee" and crab.a.all(func(c): return c.st != "pinch"), "and never touch one")
	ann.asleep = false


# --- the snare ------------------------------------------------------------------

func _snare() -> void:
	var home := _visit("chicken")
	var at: Vector2 = home.pos + Vector2(0, 60)
	var b := {"id": w.S.next_id, "kind": "snare", "pos": at, "owner": "Ann", "cost": {}, "need": {}, "done": true, "armed": true, "wait": 0.0, "fuel": 0.0, "out": false}
	w.S.next_id += 1
	w.S.builds.append(b)
	ann.pos = at + Vector2(100, 0)
	Animals._tick_snares(w, T.SNARE_HOURS * 3600.0 + 1.0)
	check(not b.get("prey", false), "no chicken walks into a snare while somebody is near")
	ann.pos = at + Vector2(2000, 0)
	Animals._tick_snares(w, T.SNARE_HOURS * 3600.0 + 1.0)
	check(b.get("prey", false) and not b.armed, "left alone for two game hours it catches one")
	ann.pos = at + Vector2(30, 0)
	w.S.ground.clear()
	check(Animals.finish_snare(w, ann, "snare_take", b.id) and b.armed and w.S.ground.any(func(g): return g.item.type == "feather_white"), "E takes it out and sets the snare again")
	ann.snared = 0.0
	Animals.walked(w, ann, at + Vector2(-40, 0), at + Vector2(0, 0))
	check(ann.snared == T.SNARE_HOLD and not b.armed, "it holds a person who steps in it")
	ann.snared = 0.0
	b.id = -5
	w.S.builds.append(b.duplicate())
	ann.pos = home.pos
	check(w.place_error(ann, "snare", ann.pos).contains("snares"), "two snares each, no more")
	w.S.builds.clear()


# --- the guard crab --------------------------------------------------------------

func _guard() -> void:
	var crab := _item("crab")
	Animals.stored(ann, crab)
	var st := {"id": w.S.next_id, "kind": "leaf_stash", "pos": ann.pos, "owner": "Ann", "items": [crab, _item("berries")]}
	w.S.next_id += 1
	w.S.stashes = [st]
	check(Animals.thief(w, ann, st).is_empty(), "the guard knows its owner")
	Animals._tick_guards(w, (T.CRAB_NEED_DAYS - T.CRAB_ASK_DAYS * 0.5) * T.DAY)
	check(Animals.wants(crab) == "food and water", "in time it gets hungry and thirsty")
	ann.slots = [_item("berries"), null]
	ann.sel = 0
	check(Animals.finish_feed(w, ann, "crab_feed", st.id) and crab.fed == T.CRAB_NEED_DAYS * T.DAY, "its owner can feed it")
	ann.slots = [_item("bottle"), null]
	check(Animals.finish_feed(w, ann, "crab_drink", st.id), "and give it water")
	ann.asleep = true
	var before: float = crab.fed
	Animals._tick_guards(w, 3600.0)
	check(absf(before - crab.fed - 3600.0 * T.OFFLINE_RATE) < 0.1, "it goes hungry a third as fast while its owner sleeps")
	ann.asleep = false
	var other: Dictionary = ann.duplicate(true)
	other.name = "Bob"
	other.hp = 100.0
	w.S.players["Bob"] = other
	check(not Animals.thief(w, other, st).is_empty() and other.hp == 100.0 - T.PINCH_DAMAGE and Animals.guard_of(st).is_empty(), "it pinches anybody else once, and is gone")
	check(w.sounds.recent.keys().any(func(k): return k[0] == "yelp"), "and the yelp is a sound others can see")
	w.S.players.erase("Bob")
	Animals.stored(ann, crab)
	st.items = [crab]
	Animals._tick_guards(w, T.CRAB_NEED_DAYS * T.DAY + 1.0)
	check(st.items[0].type == "red_claw", "unfed it dies and leaves a claw")
	w.S.stashes.clear()


# --- what is made from the drops -------------------------------------------------

func _parrots() -> void:
	_noon()
	var key: String = _home("parrot_red")
	var home: Dictionary = w.S.homes[key]
	var others: Dictionary = w.S.players.duplicate()
	ann.pos = home.pos + Vector2(600, 0)
	ann.asleep = false
	Animals.tick(w, 0.05, 0.0)
	var a: Dictionary = home.a[0]
	var trees := {}
	for one in home.a:
		trees[one.tree] = true
	check(trees.size() > 1, "parrots pick their own trees (%d of %d differ)" % [trees.size(), home.a.size()])
	ann.pos = a.tree + Vector2(200, 0)
	ann.input = Vector2(-1, 0)
	ann.cs = "guard"
	_run(0.2)
	check(a.st != "fly", "creeping does not disturb parrots")
	ann.cs = ""
	_run(0.2)
	check(a.st == "fly", "walking in sends one up")
	check(home.a.all(func(o): return o.st != "fly" or o.tree.distance_to(ann.pos) < T.PARROT_FLUSH + 20.0), "parrots further off stay where they are")
	ann.input = Vector2.ZERO
	_run(T.PARROT_UP_SECS + 1.0)
	check(a.st == "rest" and a.rest > 50.0, "it settles, and stays put for a minute")
	ann.pos = a.tree + Vector2(50, 0)
	Animals.heard(w, ann, "meet Ann at the old camp tonight")
	check(a.has("heard") and not a.heard.text.to_lower().contains("ann"), "a parrot keeps part of a line, without names")
	var n: int = a.heard.text.split(" ").size()
	check(n >= 2 and n <= 6, "two to six words of it")
	_run(0.2)
	check(a.has("heard"), "it does not repeat it to the one who said it")
	var bob: Dictionary = ann.duplicate(true)
	bob.name = "Bob"
	bob.peer = 0
	w.S.players["Bob"] = bob
	ann.pos = home.pos + Vector2(900, 0)
	_run(0.2)
	check(not a.has("heard"), "the next visitor hears it, once")
	w.S.players = others
	Animals.heard(w, ann, "too far away to hear")
	check(not a.has("heard"), "from far off they hear nothing")
	w.S.ground.clear()
	w.S.time += T.DAY * 3.0
	Animals.tick(w, 0.05, 0.0)
	ann.pos = home.pos + Vector2(600, 0)
	Animals.tick(w, 0.05, 0.0)
	var down: int = w.S.ground.filter(func(g): return g.item.type == "feather_red").size()
	check(down == T.PARROT_FEATHERS_WAITING, "feathers fall under their tree, at most two waiting (%d)" % down)
	var old: Vector2 = a.tree
	ann.pos = old + Vector2(40, 0)
	ann.input = Vector2.ZERO
	w.S.chips[Vector2i(old)] = {"pos": old, "giant": false, "side": 1.0, "first": "Ann", "by": {}, "axes": {}, "paid": [], "left": 999.0}
	_run(0.2)
	check(a.tree.distance_to(old) > 8.0 and a.st == "fly", "an axe in its tree sends a parrot to another")
	_run(T.PARROT_UP_SECS + 5.0)
	check(a.st == "rest" and a.pos.distance_to(a.tree) < 40.0, "it flies there and sits")
	w.S.chips.erase(Vector2i(old))
	var second: Vector2 = a.tree
	w.S.cut[Vector2i(second)] = w.S.time
	_run(T.PARROT_UP_SECS + 5.0)
	check(a.tree.distance_to(second) > 8.0 and a.pos.distance_to(second) > 40.0, "it never sits where a tree has fallen")
	w.S.cut.erase(Vector2i(second))
	ann.slots = [_item("head_band"), null]
	ann.slots[0]["color"] = "red"
	ann.sel = 0

	ann.act = "wear"
	ann.act_target = {"slot": 0, "item": ann.slots[0]}
	w._finish(ann)
	check(ann.get("band", "") == "red" and ann.slots[0] == null, "a head band is worn, in no slot")


func _made() -> void:
	for id in ["snare", "quill_pen", "rod_lure", "snips", "hook_rod", "pen_red", "band_white", "band_red", "band_blue"]:
		check(Craft.parts(w, id).keys().all(func(k): return T.ITEMS.has(k)), "%s is made of real items" % id)
	check(Craft.variants("fishing_rod") == ["fishing_rod"], "a rod lure is not another way to make a rod")
	var rod := _item("fishing_rod")
	rod.uses = 7
	ann.slots = [null, null]
	var b := {"id": -7, "kind": "rod_lure", "parts": [rod, _item("feather_white")]}
	Craft.finish(w, ann, b)
	check(ann.slots[0].uses == 7 and ann.slots[0].lure == T.LURE_CASTS, "the lure goes onto the very rod that was used")
	check(w.drawing.dye_of("pen_quill") == w.drawing.dye_of("pen_charcoal") and w.drawing.dye_of("pen_red") == 2, "the quill writes black and the red pen red")


func _idles() -> void:
	for kind in Animals.KINDS:
		var played := {}
		for turn in 200:
			played[Animals.idle_of(kind, 7, turn * T.IDLE_EVERY + 0.1)[0]] = true
		check(T.IDLE_EXTRAS[kind].all(func(tag): return played.has(tag)) and played.has("perch" if Animals.is_parrot(kind) else "idle"), "a calm %s plays each of its extra idles, and rests in between" % kind)


func _old_save() -> void:
	w.S.erase("homes")
	w._save()
	w._load_or_new()
	check(w.S.homes.has("chicken:Test flock") and w.S.homes["chicken:Test flock"].a.size() == T.FLOCK_SIZE and w.S.homes.has("parrot_red:Test parrots"), "an island saved before animals loads with them")
