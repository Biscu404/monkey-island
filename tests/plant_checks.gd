extends RefCounted
## Planting: light and soil, growing by the island's clock, planting, picking, pulling up, strange seeds, what
## clients are told, saving. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const Plants = preload("res://scripts/plants.gd")
const Art = preload("res://scripts/art.gd")
const Settings = preload("res://scripts/settings.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_plants.save"
# places on the small test island (islands/small_island.gd)
const SAND := Vector2(2300, 3080)    # south beach, open sun
const WET := Vector2(2600, 1960)     # just south of the lake, clear of the leaves
const SHADE := Vector2(1960, 1882)   # under the leaves of the first giant tree
const TREE := Vector2(1960, 2000)    # ...whose foot is here

var t
var w
var ann: Dictionary
var bob: Dictionary
var earth: Vector2                   # the building ground: earth, sun


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "small"
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(w)
	w.set_physics_process(false)
	w._join_player(61, "Bob")
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	bob.peer = 0
	earth = w.map.test_ground
	Plants.roll_override = -1.0
	_places()
	_ripening()
	_steps_and_saving()
	_planting()
	_picking()
	_pulling()
	_watering()
	_strange()
	_food()
	_wild_spots()
	_old_save()
	_previews()
	Plants.roll_override = -1.0
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


# --- helpers -------------------------------------------------------------------

func _reset() -> void:
	w.S.builds.clear()
	w.S.corpses.clear()   # a body from an earlier death would take E first
	w.S.stashes.clear()
	w.S.ground.clear()
	w.S.picked.clear()
	w.S.plants.clear()
	w.S.cut.clear()
	w.S.big.clear()
	w.plants.clear()
	w.map.walls.clear()
	for p in [ann, bob]:
		p.act = ""
		p.cs = ""
		p.slots = [null, null]
		p.sel = 0
		p.asleep = false
		p.down = false
		p.input = Vector2.ZERO
		p.hp = 100.0
		p.hunger = 70.0
		p.thirst = 70.0
		p.erase("learned")
		w.points[p.name] = 40
	w.set_ap(true, 6)
	w.S.speed = 1.0
	ann.pos = earth
	bob.pos = earth + Vector2(0, 40)


func _item(kind: String) -> Dictionary:
	return w._new_item(kind)


## A plant of `kind` at `at`, put straight in the ground.
func _put(kind: String, at: Vector2, owner := "Ann", strange := false) -> Dictionary:
	var pl: Dictionary = Plants.add(w, kind, at, owner, strange)
	Plants.tick(w)
	return pl


func _count(p: Dictionary, kind: String) -> int:
	return p.slots.filter(func(i): return i != null and i.type == kind).size()


func _ground(kind: String) -> int:
	return w.S.ground.filter(func(g): return g.item.type == kind).size()


func _ripe_after(pl: Dictionary, secs: float) -> bool:
	var was: float = w.S.time
	w.S.time = was + secs
	var out := Plants.stage(w, pl) == Plants.RIPE
	w.S.time = was
	return out


func _finish(p: Dictionary) -> void:
	if p.act != "":
		w._finish(p)


func _plant(peer: int, p: Dictionary, item: String, at: Vector2) -> void:
	p.slots[0] = _item(item)
	p.sel = 0
	p.pos = at + Vector2(0, 30)
	w._on_plant(peer, at)


# --- the checks ----------------------------------------------------------------

func _places() -> void:
	_reset()
	check(Plants.soil_at(w, SAND) == "sand" and Plants.soil_at(w, earth) == "earth" and Plants.soil_at(w, WET) == "wet",
		"soil: sand on the beach, earth on the building ground, wet by the lake")
	check(not Plants.shade_at(w, SAND) and not Plants.shade_at(w, earth) and Plants.shade_at(w, SHADE), "light: sun in the open, shade under the leaves")
	w.set_cut(Vector2i(TREE), w.S.time, true)
	check(not Plants.shade_at(w, SHADE), "a felled giant leaves sun where its leaves were")
	w.clear_cut(Vector2i(TREE))
	check(Plants.shade_at(w, SHADE), "...and shade again once it is back")
	var shade := {"id": w.S.next_id, "kind": "leaf_shade", "pos": earth, "owner": "Ann", "done": true, "cost": {}, "need": {}, "fuel": 0.0, "out": false, "paid": 0, "placed": w.S.time}
	w.S.next_id += 1
	w.S.builds.append(shade)
	check(Plants.shade_at(w, earth + Vector2(55, 0)) and not Plants.shade_at(w, earth + Vector2(65, 0)), "a leaf shade shades 60 units around it")
	check(Plants.mood(w, "carrot", earth) == Plants.HAPPY, "under a leaf shade a carrot on earth is happy")
	w.S.builds.erase(shade)
	check(Plants.mood(w, "carrot", earth) == Plants.SAD and Plants.why(w, "carrot", earth) == "It wants shade.", "in the sun it is sad, and says why")
	check(Plants.mood(w, "palm", SAND) == Plants.HAPPY and Plants.mood(w, "palm", WET) == Plants.SAD and Plants.why(w, "palm", WET) == "It doesn't like this soil.", "a palm loves sand and hates wet")
	check(Plants.mood(w, "berry", SAND) == Plants.OKAY and Plants.mood(w, "berry", earth) == Plants.HAPPY, "berries: any light, earth is best, nothing is hated")
	check(Plants.mood(w, "rope_bush", WET) == Plants.HAPPY and Plants.mood(w, "rope_bush", SAND) == Plants.SAD, "a rope bush loves wet and hates sand")
	check(Plants.why(w, "pumpkin", SHADE) == "It wants more sun.", "a sun plant in the shade wants more sun")


func _ripening() -> void:
	for kind in T.PLANTS:
		_reset()
		for at in [SAND, earth, WET, SHADE]:
			var mood: int = Plants.mood(w, kind, at)
			var need: float = T.PLANTS[kind].first * T.DAY / T.PLANT_SPEED[mood]
			var pl := _put(kind, at)
			check(not _ripe_after(pl, need - 60.0) and _ripe_after(pl, need + 60.0), "%s ripens in %.2f days at mood %d" % [kind, need / T.DAY, mood])
			w.S.plants.erase(pl)
			# watered for one day: that day counts for one and a half
			pl = _put(kind, at)
			pl.water_until = w.S.time + T.DAY
			var wet_need: float = T.PLANTS[kind].first * T.DAY / T.PLANT_SPEED[mood] - (T.WATER_GROW - 1.0) * T.DAY
			check(not _ripe_after(pl, wet_need - 60.0) and _ripe_after(pl, wet_need + 60.0), "%s watered ripens %.2f days sooner at mood %d" % [kind, T.WATER_GROW - 1.0, mood])
			w.S.plants.erase(pl)
	_reset()
	var p := _put("carrot", SHADE)
	var third: float = T.PLANTS.carrot.first * T.DAY / T.PLANT_SPEED[Plants.HAPPY] / 3.0
	var seen: Array = []
	for n in [0.5, 1.5, 2.5, 3.5]:
		w.S.time = p.at + third * n
		seen.append(Plants.stage(w, p))
	check(seen == [0, 1, 2, 3], "sprout, young, full, ripe, a third each (%s)" % str(seen))


func _steps_and_saving() -> void:
	# the same plant: one big jump, and many small steps with a change of light half way
	_reset()
	var a := _put("pumpkin", earth)
	var born: float = w.S.time
	w.S.time = born + T.DAY * 2.0
	var jump: float = Plants.progress(w, a)
	w.S.time = born
	for n in 200:
		w.S.time = born + T.DAY * 2.0 * (n + 1) / 200.0
		Plants.tick(w)
	check(is_equal_approx(Plants.progress(w, a), jump), "small steps and one big jump grow the same")

	_reset()
	var b := _put("palm", SAND)
	born = w.S.time
	w.S.time = born + T.DAY * 3.0
	var half: float = Plants.progress(w, b)
	w.my_name = "Ann"
	w._save()
	w.S = {}
	w._load_or_new()
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	check(w.S.plants.size() == 1 and is_equal_approx(Plants.progress(w, w.S.plants[0]), half) and w.plants.size() == 1, "a plant is saved and loaded as it was")
	w.S.time = born + T.DAY * 8.0 / T.PLANT_SPEED[Plants.HAPPY] + 60.0
	check(Plants.stage(w, w.S.plants[0]) == Plants.RIPE, "...and goes on growing from there")
	ann.asleep = false
	bob.asleep = false


func _planting() -> void:
	_reset()
	_plant(1, ann, "carrot", earth)
	check(ann.act == "plant" and ann.slots[0] != null and w.points.Ann == 40, "planting takes a while, and nothing yet")
	_finish(ann)
	check(w.S.plants.size() == 1 and w.S.plants[0].kind == "carrot" and ann.slots[0] == null and w.points.Ann == 39, "planted: one point and one carrot")
	check(w.S.plants[0].owner == "Ann" and w.plants.size() == 1, "and it is Ann's")

	_plant(1, ann, "carrot", earth + Vector2(30, 0))
	check(ann.act == "" and _count(ann, "carrot") == 1 and w.points.Ann == 39, "too close to another plant: nothing is taken")
	_plant(1, ann, "stone", earth + Vector2(90, 0))
	check(ann.act == "" and w.points.Ann == 39, "a stone does not grow")
	_plant(1, ann, "coconut", earth + Vector2(80, 0))
	check(ann.act == "" and _count(ann, "coconut") == 1, "a palm wants 100 units")
	_plant(1, ann, "coconut", earth + Vector2(110, 0))
	_finish(ann)
	check(w.S.plants.size() == 2 and w.S.plants[1].kind == "palm", "a whole coconut becomes a palm")
	check(Plants.place_error(w, ann, w.map.spawns[0] * 0.0, "carrot") != "", "not in the sea")
	ann.pos = WET
	check(Plants.place_error(w, ann, Vector2(2650, 1600), "carrot") != "", "not in the lake")

	_reset()
	for n in 7:
		_plant(1, ann, "carrot", earth + Vector2(-150 + n * 50, 0))
		_finish(ann)
	check(w.S.plants.size() == 7 and w.points.Ann == 33, "seven plants, seven points")
	_plant(1, ann, "carrot", earth + Vector2(0, 80))
	check(ann.act == "" and w.S.plants.size() == 7 and w.points.Ann == 33, "no eighth")
	_plant(61, bob, "carrot", earth + Vector2(0, 80))
	_finish(bob)
	check(w.S.plants.size() == 8, "the limit is each survivor's own")

	_reset()
	w.points.Ann = 0
	_plant(1, ann, "carrot", earth)
	check(ann.act == "" and w.S.plants.is_empty() and _count(ann, "carrot") == 1, "no points, no planting")

	_reset()
	_plant(1, ann, "carrot", earth)
	_finish(ann)
	var shade_at: Vector2 = earth + Vector2(0, 10)
	check(w.place_error(ann, "campfire", shade_at) != "", "nothing is built on a plant")
	ann.pos = earth + Vector2(0, 100)
	check(w.place_error(ann, "leaf_shade", earth + Vector2(0, 45)) == "", "a leaf shade goes beside it, and covers it")

	_reset()
	_plant(1, ann, "carrot", earth)
	_finish(ann)
	ann.hp = 0.0
	w._die(ann, "test")
	check(w.S.plants.size() == 1 and w.S.plants[0].owner == "", "a dead survivor's plants stay and belong to nobody")
	w.respawn_at.clear()
	w._join_player(1, "Ann")
	ann = w.S.players["Ann"]


func _picking() -> void:
	_reset()
	var pl := _put("carrot", earth)
	ann.pos = earth + Vector2(20, 0)
	bob.pos = earth + Vector2(-20, 0)
	w._on_cmd(1, "interact", 0)
	check(ann.act == "", "an unripe plant gives nothing")
	w.S.time += T.DAY * 20
	Plants.tick(w)
	ann.slots = [_item("stone"), null]
	w._on_cmd(1, "interact", 0)
	w._on_cmd(61, "interact", 0)
	check(ann.act == "pick_plant" and bob.act == "pick_plant", "two can reach for the same plant")
	_finish(ann)
	_finish(bob)
	check(_count(ann, "carrot") == 1 and _ground("carrot") == 2 and _count(bob, "carrot") == 0 and w.S.plants.is_empty() and w.plants.is_empty(),
		"one gets it, what does not fit lands at their feet, and a carrot is gone after one harvest")
	check(w.points.Ann == 40, "picking is free")

	_reset()
	pl = _put("berry", earth)
	ann.pos = earth + Vector2(20, 0)
	for n in T.PLANTS.berry.harvests:
		check(not w.S.plants.is_empty(), "the berry bush is there for harvest %d" % (n + 1))
		w.S.time += T.DAY * 20
		ann.slots = [null, null]
		w._on_cmd(1, "interact", 0)
		_finish(ann)
		check(_count(ann, "berries") == 2, "two berries")
		if n < T.PLANTS.berry.harvests - 1:
			check(Plants.stage(w, pl) == 2, "it grows again from full")
			var again: float = T.PLANTS.berry.every * T.DAY / T.PLANT_SPEED[Plants.HAPPY]
			check(not _ripe_after(pl, again - 60.0) and _ripe_after(pl, again + 60.0), "and is ripe again in %d days" % T.PLANTS.berry.every)
	check(w.S.plants.is_empty(), "then the bush withers and leaves the spot free")

	_reset()
	pl = _put("rope_bush", WET)
	ann.pos = WET + Vector2(20, 0)
	var ripe_in: float = T.PLANTS.rope_bush.first * T.DAY / T.PLANT_SPEED[Plants.HAPPY]
	w.S.time += ripe_in + 60.0
	Plants.tick(w)
	w._on_cmd(1, "interact", 0)
	_finish(ann)
	check(_count(ann, "fibre") == 2 and _ground("rope_cutting") == 0, "two fibre from a rope bush picked at once")
	w.S.time += T.PLANTS.rope_bush.every * T.DAY + T.ROPE_CUTTING_DAYS * T.DAY
	Plants.tick(w)
	ann.slots = [null, null]
	w._on_cmd(1, "interact", 0)
	_finish(ann)
	check(_count(ann, "fibre") == 2 and _ground("rope_cutting") == 1, "left two days ripe, it gives a cutting too")


func _pulling() -> void:
	_reset()
	var pl := _put("sweet_potato", earth, "Bob")
	ann.pos = earth + Vector2(20, 0)
	w._on_cmd(1, "pull", pl.id)
	check(ann.act == "pull" and is_equal_approx(ann.act_len, T.PLANT_PULL_SECS - T.PLANT_HOLD), "holding E starts pulling")
	w._on_cmd(1, "pull_stop", 0)
	check(ann.act == "" and w.S.plants.size() == 1, "letting go stops it")
	w._on_cmd(1, "pull", pl.id)
	_finish(ann)
	check(w.S.plants.is_empty() and w.points.Ann == 39 and _count(ann, "sweet_potato") == 0, "pulling another's sprout costs a point and gives nothing back")
	pl = _put("sweet_potato", earth, "Ann")
	w.S.time += T.DAY * 20
	Plants.tick(w)
	w._on_cmd(1, "pull", pl.id)
	check(ann.act == "uproot", "your own is another action")
	_finish(ann)
	check(w.points.Ann == 39 and _count(ann, "sweet_potato") == 1, "free for the owner, and a full one gives back what was planted")


func _watering() -> void:
	_reset()
	var pl := _put("palm", SAND)
	ann.pos = SAND + Vector2(20, 0)
	ann.slots = [_item("shell_water"), null]
	w._on_cmd(1, "interact", 0)
	check(ann.act == "water_plant" and is_equal_approx(ann.act_len, T.TIME_WATER_PLANT), "a shell of water waters it in a second")
	_finish(ann)
	check(ann.slots[0] != null and ann.slots[0].uses == 1 and pl.water_until > w.S.time and w.plants[pl.id].water and w.points.Ann == 40, "one drink, free, and the soil is dark")
	w._on_cmd(1, "interact", 0)
	check(ann.act == "" and ann.slots[0].uses == 1, "not more than one at a time")
	w.S.time += T.DAY + 60.0
	Plants.tick(w)
	check(not w.plants[pl.id].water, "it dries after a day")


func _strange() -> void:
	_reset()
	Plants.roll_override = 0.0
	ann.pos = earth
	Plants.seed_chance(w, ann)
	check(_count(ann, "strange_seed") == 1, "a strange seed goes in a free slot")
	ann.slots = [_item("stone"), _item("stone")]
	Plants.seed_chance(w, ann)
	check(_ground("strange_seed") == 1, "...else it lands at your feet")
	Plants.roll_override = 0.99
	ann.slots = [null, null]
	Plants.seed_chance(w, ann)
	check(ann.slots == [null, null], "most picks give none")
	check(Plants.roll_override > 1.0 / T.STRANGE_ONE_IN, "1 in 12")

	_reset()
	Plants.roll_override = 0.999   # the last of the three: a rope bush
	_plant(1, ann, "strange_seed", WET)
	_finish(ann)
	var pl: Dictionary = w.S.plants[0]
	check(pl.kind == "rope_bush" and pl.strange, "what it is, is decided when it is planted")
	var rec: Dictionary = w.plants[pl.id]
	check(rec.kind == "strange" and rec.mood == -1 and not str(rec).contains("rope"), "while a sprout nobody is told")
	check(not var_to_str(Plants.all_public(w)).contains("rope_bush"), "nor someone who joins")
	var snap: Dictionary = bytes_to_var(w.snapshot().decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE))
	check(not snap.has("plants") and not var_to_str(snap).contains("rope_bush"), "nor the state sent 20 times a second")
	var third: float = T.PLANTS.rope_bush.first * T.DAY / T.PLANT_SPEED[Plants.HAPPY] / 3.0
	ann.pos = WET + Vector2(30, 0)
	w.toasts.clear()
	w.S.time = pl.at + third + 60.0
	Plants.tick(w)
	check(w.plants[pl.id].kind == "rope_bush" and w.plants[pl.id].mood == Plants.HAPPY, "young: now it shows")
	check(w.toasts.any(func(x): return x.text == "It's a rope bush."), "and its owner is told once")
	w.toasts.clear()
	Plants.tick(w)
	check(w.toasts.is_empty(), "only once")
	w.S.time += third
	Plants.tick(w)
	check(ann.get("learned", {}).has("rope_bush"), "grown to full, its likes are learned")
	Plants.roll_override = -1.0


func _food() -> void:
	_reset()
	var held: float = w.food_held()
	var pl := _put("pumpkin", earth)
	w.S.time += T.DAY * 30
	Plants.tick(w)
	check(is_equal_approx(w.food_held(), held) and pl != {}, "planted food is on top of the shared supply")
	ann.slots = [_item("pumpkin"), null]
	ann.hunger = 20.0
	preload("res://scripts/fire.gd").consume(w, ann, 0)
	check(is_equal_approx(ann.hunger, 40.0) and _count(ann, "pumpkin_seed") == 1 and ann.slots[0].type == "pumpkin_seed", "a pumpkin feeds 20 and leaves a seed in the same slot")
	ann.slots = [_item("taro"), null]
	ann.hp = 100.0
	preload("res://scripts/fire.gd").consume(w, ann, 0)
	check(is_equal_approx(ann.hp, 95.0), "raw taro burns: 5 health")
	ann.slots = [_item("taro"), null]
	ann.hp = 3.0
	preload("res://scripts/fire.gd").consume(w, ann, 0)
	check(is_equal_approx(ann.hp, 1.0), "never below 1")
	check(T.ITEMS.sweet_potato.food == 8.0 and T.ITEMS.cooked_sweet_potato.food == 15.0 and T.ITEMS.sweet_potato.spoil_days == 10.0 and T.ITEMS.cooked_sweet_potato.spoil_days == 2.0, "sweet potato 8, cooked 15, 10 days, cooked 2")
	check(T.ITEMS.carrot.food == 10.0 and T.ITEMS.carrot.spoil_days == 5.0 and not T.COOKS_INTO.has("carrot"), "a carrot is 10 and is not cooked")
	check(T.ITEMS.pumpkin.food == 20.0 and T.ITEMS.cooked_pumpkin.food == 40.0 and T.ITEMS.taro.food == 4.0 and T.ITEMS.cooked_taro.food == 20.0, "pumpkin 20 and 40, taro 4 and 20")
	for k in ["pumpkin_seed", "rope_cutting", "strange_seed"]:
		check(T.ITEMS[k].spoil_days == 0.0, "%s does not rot" % k)
	# cooking makes it keep 2 days from the fire, however old it was
	var fire := {"id": w.S.next_id, "kind": "campfire", "pos": earth, "owner": "Ann", "done": true, "out": false, "fuel": 9999.0, "cost": {}, "need": {}, "paid": 0, "placed": w.S.time}
	w.S.next_id += 1
	w.S.builds.append(fire)
	ann.pos = earth + Vector2(30, 0)
	ann.slots = [{"type": "taro", "born": w.S.time - 8.0 * T.DAY}, null]
	preload("res://scripts/fire.gd").finish(w, ann, "cook", fire.id)
	check(ann.slots[0].type == "cooked_taro" and not w._rotten(ann.slots[0]), "an old taro cooked is not rotten at once")


func _wild_spots() -> void:
	_reset()
	var big = World.IslandMap.get_map("small")
	var found := {}
	for y in range(-1, 6):
		for x in range(-1, 6):
			for m in big.decor.cell(Vector2i(x, y)).mats:
				found[m[1]] = m[0]
	check(found.has("carrot") and found.has("pumpkin"), "wild carrots and pumpkins grow on the small island")
	if not found.has("carrot"):
		return
	var key := Vector2i(found.carrot)
	w.S.picked[key] = w.S.time
	var born: float = w.S.time
	w.S.time = born + T.DAY * 1.0
	w._spoil()
	check(w.S.picked.has(key) and not w._spot_ready(key, 0.0, 1.0, "carrot"), "a picked carrot is not back after a day")
	w.S.time = born + T.DAY * T.MATERIALS.carrot.regrow + 60.0
	w._spoil()
	check(w._spot_ready(key, 0.0, 1.0, "carrot"), "it is after three")
	w.S.picked[key] = w.S.time - T.DAY * 10
	var pl := _put("carrot", found.carrot)
	check(not w._spot_ready(key, 0.0, 1.0, "carrot"), "a picked spot waits while a plant is in its place")
	w.S.plants.erase(pl)
	w.plants.erase(pl.id)
	var tree := Vector2i(TREE)
	w.S.cut[tree] = w.S.time - T.DAY * 100
	w.S.big[tree] = true
	_put("carrot", TREE + Vector2(30, 0))
	w._spoil()
	check(w.S.cut.has(tree), "a tree does not grow back over a plant")


func _old_save() -> void:
	_reset()
	w.my_name = "Ann"
	w._save()
	var real := ProjectSettings.globalize_path(SAVE)
	var old: Dictionary = str_to_var(FileAccess.get_file_as_string(real))
	old.erase("plants")
	var f := FileAccess.open(real, FileAccess.WRITE)
	f.store_string(var_to_str(old))
	f.close()
	w.S = {}
	w._load_or_new()
	check(w.S.plants == [] and w.S.players.has("Ann"), "a save from before planting loads, with no plants")


## What you see before you put something down: shape, pose and light, never red against green alone.
func _previews() -> void:
	_reset()
	var was_calm: bool = Settings.get_value("access.calm")
	var was_colours: bool = Settings.get_value("access.colours")
	Settings.set_value("access.colours", false)
	for art in ["sprout", "sprout_good", "sprout_poor", "sprout_flat"]:
		check(Art.PLANT_ART[art].get_size() == Vector2(28, 28), "%s is 28 by 28" % art)
	for art in ["berry_bush", "berry_bush_empty"]:
		check(Art.PLACE_ART[art].get_size() == Vector2(32, 24), "%s is 32 by 24" % art)
	for art in ["berry_ripe", "berry_ripe_sad"]:
		check(Art.PLANT_ART[art].get_size() == Vector2(32, 24), "%s is 32 by 24" % art)
	for item in ["cooked_fish", "cooked_big_fish", "cooked_crab"]:
		check(Art.ITEM_ART[item].get_size() == Vector2(16, 16), "%s is 16 by 16" % item)

	ann.learned = {}
	check(w.plant_look(ann, "carrot", earth, true).art == "sprout", "an unknown kind looks plain on any ground")
	check(w.plant_look(ann, "carrot", earth, false).art == "sprout_flat", "where nothing can go the seedling lies flat")
	ann.learned = {"carrot": true}
	check(Plants.mood(w, "carrot", earth) == Plants.SAD and w.plant_look(ann, "carrot", earth, true).art == "sprout_poor", "poor ground droops")
	var shade := {"id": w.S.next_id, "kind": "leaf_shade", "pos": earth, "owner": "Ann", "done": true, "cost": {}, "need": {}, "fuel": 0.0, "out": false, "paid": 0, "placed": w.S.time}
	w.S.next_id += 1
	w.S.builds.append(shade)
	check(w.plant_look(ann, "carrot", earth, true).art == "sprout_good", "good ground stands tall")
	check(w.plant_look(ann, "strange", earth, true).art == "sprout", "a strange seed gives nothing away")
	Settings.set_value("access.colours", true)
	check(w.plant_look(ann, "carrot", earth, true).ring == World.RING_HAPPY[1] and w.plant_look(ann, "carrot", earth, false).ring == World.RING_REFUSED[1],
		"Colorblind colours: blue and orange rings")
	check(World.ghost_tint(true).b > World.ghost_tint(true).r and World.ghost_tint(false).r > World.ghost_tint(false).b,
		"Colorblind colours: a blue and an orange ghost")
	Settings.set_value("access.colours", false)
	w.S.builds.erase(shade)

	w.points.Ann = 40
	w.my_name = "Ann"
	for at in [ann.pos + Vector2(40, 0), ann.pos + Vector2(T.BUILD_REACH + 50.0, 0)]:
		var ok: bool = w.ghost_ok(ann, "leaf_wall", at)
		check(ok == (w.place_error(ann, "leaf_wall", at) == ""), "the ghost says what placing says")
		check(World.ghost_tips("leaf_wall", ok) == not ok, "a wall tips over exactly when it can't stand there")
		check(not World.ghost_tips("plank_tile", ok), "a floor only goes dark")
	check(World.ghost_tint(true).get_luminance() > 2.0 * World.ghost_tint(false).get_luminance(), "bright where it can, dark where it can't")
	var tight := World.ghost_line(Vector2(120, 0), true)
	var slack := World.ghost_line(Vector2(120, 0), false)
	check(tight[6].y == 0.0 and slack[6].y > 6.0 and slack[0] == Vector2.ZERO and slack[12] == Vector2(120, 0), "the alarm line sags when it isn't allowed")
	ann.learned = {}
	Settings.set_value("access.colours", was_colours)
	Settings.set_value("access.calm", was_calm)
