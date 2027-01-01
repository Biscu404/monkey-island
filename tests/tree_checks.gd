extends RefCounted
## Cutting trees down: the giants (two axes), the fall, what it leaves and how it grows back.
## Run by selftest.gd, on the small test island. The rules for where trees grow are checked on sector 1.

const Plants := preload("res://scripts/plants.gd")
const World = preload("res://scripts/world.gd")
const Felling = preload("res://scripts/felling.gd")
const Decor = preload("res://scripts/island_decor.gd")
const Debug = preload("res://scripts/debug.gd")
const T = preload("res://scripts/tune.gd")
const Vines = preload("res://scripts/vines.gd")

const SAVE := "user://selftest_tree.save"

var t          # the self-test (check)
var w
var ann: Dictionary
var bob: Dictionary
var cat: Dictionary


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
	w._join_player(62, "Cat")
	for nm in ["Bob", "Cat"]:
		w.S.players[nm].peer = 0
	_people()
	_two_axes()
	_points_and_fights()
	_fall_and_drops()
	_vines()
	_hurt()
	_roof()
	_regrow()
	_saving()
	_dummy()
	_sizes()
	_free_wood()
	_medium_and_small()
	_fallen()
	_old_island()
	_art()
	_palms()
	_old_save_palms()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	_sector()


func _people() -> void:
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	cat = w.S.players["Cat"]


func _reset(axe := "stone_axe") -> void:
	for key in w.S.cut.keys():
		w.clear_cut(key)
	w.S.chips.clear()
	w.S.falls.clear()
	w.S.ground.clear()
	w.S.builds.clear()
	w.S.fx.clear()
	w.S.erase("trees_safe")
	w.map.walls.clear()
	w.S.homes.clear()   # a chicken that wanders up takes the axe instead of the trunk
	w.set_ap(true, 6)
	for p in [ann, bob, cat]:
		p["sxp"] = 0   # no Survival bonus carried over from an earlier check
		p.xp = {}
		p.act = ""
		p.cs = ""
		p.slots = [w._new_item(axe), null]
		p.sel = 0
		p.asleep = false
		p.down = false
		p.hp = 100.0
		p.fought = 0.0
		p.input = Vector2.ZERO
		p.erase("dbg")
		p.pos = w.map.test_ground + Vector2(0, 300)
		w.points[p.name] = 20


## The big trees placed for testing: 0 kapok, 1 fig.
func _giant(species: int) -> Dictionary:
	for tree in w.map.decor.trees_near(Vector2(2400, 2000), 700.0):
		if tree.size == "big" and tree.look == species and tree.pos.y < 2100 and tree.pos.x > 1900:
			return tree
	return {}


## One swing of `p`'s axe from `side` of the tree.
func _swing(p: Dictionary, tree: Dictionary, side := -1.0) -> void:
	p.pos = tree.pos + Vector2(side * (tree.block + 28.0), 0)
	p.aim = Vector2(-side, 0)
	p.swing_item = w._held_type(p)
	p.heavy = false
	w._resolve_strike(p)


func _swings(p: Dictionary, tree: Dictionary, n: int, side := -1.0) -> void:
	for i in n:
		_swing(p, tree, side)


func _cut_of(p: Dictionary, tree: Dictionary) -> int:
	return int(w.S.chips.get(tree.key, {}).get("by", {}).get(p.name, 0))


func _on_ground(kind: String) -> Array:
	return w.S.ground.filter(func(g): return g.item.type == kind)


func _fell(tree: Dictionary, side := -1.0) -> void:
	_swings(ann, tree, 12, side)
	_swings(bob, tree, 12, -side)


func _land() -> void:
	Felling.tick(w, T.LEAN_SECS + T.FALL_SECS + 0.01)


func _two_axes() -> void:
	_reset()
	var tree := _giant(0)
	check(not tree.is_empty() and not _giant(1).is_empty(), "the small island has one big tree of each kind")
	_swings(ann, tree, 12)
	check(_cut_of(ann, tree) == T.TREE_SIZES.big.most and w.S.falls.is_empty(), "one survivor cuts half of a giant in 12 swings")
	w.fall_view.update(0.0)
	check(w.map.decor.now[tree.key].cuts == [[-1.0, 3]], "one survivor's cut shows on their side only")
	var uses: int = ann.slots[0].uses
	w.S.fx.clear()
	_swings(ann, tree, 3)
	check(_cut_of(ann, tree) == T.TREE_SIZES.big.most and w.S.fx.any(func(f): return f.kind == "bounce") and ann.slots[0].uses == uses, "then the axe bounces off")
	_swings(bob, tree, 6, 1.0)
	bob.pos = w.map.test_ground   # a swing that reaches him would never cut
	_swings(cat, tree, 5, 1.0)
	check(w.S.falls.is_empty(), "three can share the work")
	_swing(cat, tree, 1.0)
	check(w.S.falls.size() == 1 and w.S.falls[0].side == -1.0, "it falls to the side of the first cut")
	check(ann.slots[0].uses == 60 - T.TREE_SIZES.big.wear and bob.slots[0].uses == 60 - T.TREE_SIZES.big.wear and cat.slots[0].uses == 60 - T.TREE_SIZES.big.wear, "each axe that cut wears 5 uses")

	_reset("flint_axe")
	_swings(ann, tree, 16, 1.0)
	_swings(bob, tree, 15, -1.0)
	check(w.S.falls.is_empty(), "a flint axe needs 16 swings each")
	_swing(bob, tree, -1.0)
	check(w.S.falls.size() == 1 and w.S.falls[0].side == 1.0, "first cut on the right: it falls right")

	_reset()
	ann["dbg"] = {"alone": true}
	_swings(ann, tree, 24)
	check(w.S.falls.size() == 1, "\"one axe is enough\" lets one survivor fell a giant")
	_reset()
	check(Felling.most(ann, "stone_axe", "big") == T.TREE_SIZES.big.most and not T.TOOLS.stone_axe.get("fells_alone", false), "no axe can fell alone yet")
	_swings(ann, tree, 3)
	Felling.tick(w, T.CUT_HEAL_SECS + 1.0)
	check(w.S.chips.is_empty(), "a cut left alone closes up")


func _pay_at_the_fall() -> void:
	# a medium tree (2 points): one survivor can finish what another began
	for extra in [1, 2]:
		_reset()
		var tree := _one("medium")
		w.points["Ann"] = 20
		w.points["Bob"] = 20
		for i in extra:
			_swing_at(ann, tree)
		_until_down(bob, tree)
		check(w.points["Bob"] == 18 and w.points["Ann"] == (20 if extra == 1 else 18), "whoever swung %d time(s) before another felled it: %s" % [extra, "pays nothing" if extra == 1 else "pays too"])
	_reset()
	var t := _one("medium")
	w.points["Ann"] = 20
	for i in 2:
		_swing_at(ann, t)
	w.points["Ann"] = 1
	var before := _cut_of(ann, t)
	_swing_at(ann, t)
	check(_cut_of(ann, t) == before and w.points["Ann"] == 1, "points spent elsewhere halfway: the next swing bounces")
	_until_down(bob, t)
	check(w.points["Ann"] == 0, "a helper with 1 point left on a price of 2 ends at 0")
	_reset()
	t = _one("medium")
	w.points["Ann"] = 20
	for i in 2:
		_swing_at(ann, t)
	w.S.chips[t.key].paid.append("Ann")
	_until_down(bob, t)
	check(w.points["Ann"] == 20, "an old save's half-cut, already paid tree takes no second payment")


func _points_and_fights() -> void:
	_reset()
	var tree := _giant(1)
	_swings(ann, tree, 5)
	check(w.points["Ann"] == 20 and not w.S.chips.is_empty(), "a hit takes no points: they are taken when the tree falls")
	_pay_at_the_fall()
	_reset()
	w.points["Ann"] = 2
	_swing(ann, tree)
	check(w.S.chips.is_empty() and w.points["Ann"] == 2, "too few points: no cut")
	_reset()
	_swing(ann, tree)
	bob.pos = ann.pos + Vector2(30, 0)
	var hp: float = bob.hp
	var before := _cut_of(ann, tree)
	ann.aim = Vector2(1, 0)
	ann.swing_item = "stone_axe"
	w._resolve_strike(ann)
	check(bob.hp < hp and _cut_of(ann, tree) == before, "a swing that reaches a survivor never cuts")
	bob.pos = w.map.test_ground
	_swing(ann, tree)
	_swing(bob, tree, 1.0)
	check(_cut_of(ann, tree) == before and _cut_of(bob, tree) == 0 and w.points["Bob"] == 20, "no cutting right after a fight, at no cost")
	Felling.tick(w, T.FOUGHT_SECS + 0.1)
	_swing(ann, tree)
	check(_cut_of(ann, tree) > before, "5 seconds later it cuts again")


func _fall_and_drops() -> void:
	var counts := {}
	for n in 30:
		_reset()
		var tree := _giant(0)
		_fell(tree)
		check(n > 0 or (w.S.cut.is_empty() and w.S.ground.is_empty()), "nothing drops while it is still falling")
		_land()
		var logs := _on_ground("log")
		var leaves := _on_ground("palm_leaf")
		counts[leaves.size()] = true
		if n == 0:
			check(w.S.cut.has(tree.key) and w.S.big.has(tree.key) and logs.size() == T.TREE_SIZES.big.logs, "the giant is down: exactly 24 logs")
			check(logs.all(func(g): return w.map.walkable(g.pos) and g.pos.x < tree.pos.x), "all logs lie on open ground along the fall")
			check(not w.map.walkable(tree.pos), "its stump still blocks")
	check(counts.keys().all(func(k): return k >= 2 and k <= 4) and counts.size() == 3, "2 to 4 leaves (%s)" % [counts.keys()])
	check(T.ITEMS.palm_leaf.label == "Leaf", "the item is just called Leaf")

	# beside water and buildings: still 24 logs, none in the water or in a build
	_reset()
	var lake := _giant(1)
	w.S.builds.append({"id": 9002, "kind": "campfire", "pos": lake.pos + Vector2(120, 0), "owner": "Ann", "need": {}, "done": true, "fuel": 0.0, "out": true})
	for i in 5:
		Felling.land(w, {"key": Vector2i(2930, 1900), "size": "big", "side": -1.0}, false)
	var logs := _on_ground("log")
	check(logs.size() == 5 * T.TREE_SIZES.big.logs and logs.all(func(g): return w.map.walkable(g.pos)), "beside the lake every log is on dry ground")
	_reset()
	w.S.builds.append({"id": 9002, "kind": "campfire", "pos": lake.pos + Vector2(120, 0), "owner": "Ann", "need": {}, "done": true, "fuel": 0.0, "out": true})
	Felling.land(w, {"key": lake.key, "size": "big", "side": 1.0}, false)
	check(_on_ground("log").all(func(g): return g.pos.distance_to(lake.pos + Vector2(120, 0)) >= 30.0), "no log inside a build")


## Vines on a trunk: bare once picked, off a third at a time with the cutting, items when the tree lands.
func _vines() -> void:
	_reset()
	var decor = w.map.decor
	var tree := _giant(0)
	var other := _giant(1)
	for tr in [tree, other]:   # exactly two vine spots on each, whatever grew there
		var mats: Array = decor.cell(decor._cell_of(tr.pos)).mats
		for m in Vines.spots(decor, tr.key):
			mats.erase(m)
		for x in [-20.0, 20.0]:
			mats.append([tr.pos + Vector2(x, 40.0), "vine", 0.0, tr.key])
	var grown: Array = Vines.spots(decor, tree.key)
	var view = w.fall_view
	view.update(0.0)   # forget the cuts of the checks before
	check(grown.size() == 2 and view.vine_frame(tree.key, grown) == 0, "a tree with vines wears them")
	w.S.picked[Vector2i(grown[0][0])] = w.S.time
	check(view.vine_frame(tree.key, grown) == 0, "one of two vines picked: still on the trunk")
	w.S.picked[Vector2i(grown[1][0])] = w.S.time
	check(view.vine_frame(tree.key, grown) == -1, "all picked: the trunk is bare")
	w.S.picked.erase(Vector2i(grown[1][0]))
	view.seen = true
	var shown: Array = []
	var due: Array = []
	for i in 30:   # both axes, one swing at a time, until just short of falling
		if w.S.falls.is_empty() and Felling.total(w.S.chips.get(tree.key, {"by": {}, "size": "big"})) < 72:
			_swing(ann if i % 2 == 0 else bob, tree, -1.0 if i % 2 == 0 else 1.0)
		view.update(0.0)
		w.clock += 2.0
		var at: int = view.vine_frame(tree.key, grown)
		var want: int = Felling.total(w.S.chips[tree.key]) * 3 / T.TREE_SIZES.big.need * Vines.PART
		if not at in shown:
			shown.append(at)
			due.append(want)
	check(shown == [0, 10, 20] and due == shown, "the vines drop a third at a time (%s)" % [shown])
	w.S.chips[tree.key].left = 0.0
	Felling.tick(w, 0.01)
	view.update(0.0)
	check(view.vine_frame(tree.key, grown) == 0, "a cut left alone closes up, vines and all")
	_fell(tree)
	view.update(0.0)
	check(view.anims.get(tree.key, {}).has("vines"), "what hangs drops as the tree goes over")
	_land()
	check(_on_ground("vine").size() == 1, "the unpicked vine lies at the foot, the picked one doesn't")
	check(view.vine_frame(other.key, Vines.spots(decor, other.key)) == 0, "the next tree keeps its vines")
	for tr in [tree, other]:
		w.S.picked.clear()


func _hurt() -> void:
	_reset()
	var tree := _giant(0)
	_fell(tree)     # falls left
	ann.pos = tree.pos + Vector2(-150, 20)
	bob.pos = tree.pos + Vector2(-180, -20)
	bob.asleep = true
	cat.pos = tree.pos + Vector2(150, 0)
	_land()
	check(ann.hp == 100.0 - T.TREE_HURT, "whoever stands where it lands loses 40")
	check(bob.hp == 100.0 and cat.hp == 100.0, "sleepers and the other side are unharmed")
	_reset()
	_fell(tree)
	ann.pos = tree.pos + Vector2(-150, 0)
	ann.hp = 30.0
	_land()
	check(ann.down and ann.hp == 0.0, "it can knock you out, not kill")
	_reset()
	w.S["trees_safe"] = true
	_fell(tree)
	ann.pos = tree.pos + Vector2(-150, 0)
	_land()
	check(ann.hp == 100.0 and _on_ground("log").size() == T.TREE_SIZES.big.logs, "with \"falling trees hurt\" off it only falls")


func _roof() -> void:
	_reset()
	var tree := _giant(1)
	var under: Vector2 = tree.pos + Vector2(0, -220)
	check(w.map.decor.under_canopy(under), "its leaves hide you")
	_fell(tree)
	_land()
	check(not w.map.decor.under_canopy(under) and w.map.decor.holes_in(Rect2(tree.pos - Vector2(300, 300), Vector2(600, 600))).size() == 1, "the hole in the roof shows people")
	ann.pos = tree.pos + Vector2(-70, 0)
	check(w.find_target(ann.pos, "Ann").get("kind", "") != "tree", "a stump can't be cut")


func _regrow() -> void:
	_reset()
	var tree := _giant(0)
	_fell(tree)
	_land()
	w.S.time += T.TREE_SIZES.small.days * T.DAY + 10.0
	w._spoil()
	check(w.S.cut.has(tree.key), "a big tree is not back after 3 days")
	w.S.ground.clear()
	w.S.time += (T.TREE_SIZES.big.days - T.TREE_SIZES.small.days) * T.DAY
	w.S.builds.append({"id": 9003, "kind": "campfire", "pos": tree.pos + Vector2(50, 0), "owner": "Ann", "need": {}, "done": true, "fuel": 0.0, "out": true})
	w._spoil()
	check(w.S.cut.has(tree.key), "it waits while something is built by the stump")
	w.S.builds.clear()
	ann.pos = tree.pos
	w._spoil()
	check(not w.S.cut.has(tree.key) and not w.S.big.has(tree.key), "after 10 days it grows back, even around a survivor")
	var out: Vector2 = ann.pos
	for i in 30:
		out = w.map.move(out, Vector2(-3, 0))
	check(out.x < tree.pos.x - 50.0, "who is inside can walk out")
	var back := out
	for i in 30:
		back = w.map.move(back, Vector2(3, 0))
	check(back.x <= tree.pos.x - 31.0, "and not in again")
	check(not w.map.walkable(tree.pos), "the trunk is solid")


func _saving() -> void:
	_reset()
	var tree := _giant(0)
	var other := _giant(1)
	_fell(tree)
	_land()
	_swings(ann, other, 3)
	var where: Vector2 = w.map.decor.trees_near(tree.pos + Vector2(0, -100), 800.0)[0].pos
	var third := _medium()
	_swings(ann, third, 12)     # saved in mid fall
	w._save()
	w.S = {}
	w._load_or_new()
	_people()
	check(w.S.cut.has(tree.key) and w.S.big.has(tree.key), "a felled giant stays felled after loading")
	check(w.S.cut.has(third.key) and w.S.falls.is_empty() and w.S.chips.is_empty(), "one caught mid fall is down; unfinished cuts are gone")
	var sent: Dictionary = bytes_to_var(w.snapshot().decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE))
	check(not sent.has("cut") and not sent.has("big") and sent.has("chips"), "felled trees are not in the snapshot")
	check(where != Vector2.ZERO, "trees round about stay where they were")
	var old: Dictionary = str_to_var(FileAccess.get_file_as_string(SAVE))
	for k in ["cut", "big", "chips", "falls"]:
		old.erase(k)
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(var_to_str(old))
	f.close()
	w._load_or_new()
	_people()
	check(w.S.cut.is_empty() and w.S.big.is_empty(), "an old save loads with every tree standing")


func _dummy() -> void:
	_reset()
	var tree := _giant(0)
	_swings(ann, tree, 12)
	ann.pos = tree.pos + Vector2(-60, 60)
	ann["admin_mode"] = true
	ann.aim = Vector2(1, 0)
	w._on_debug(1, "dummy_mode", "chop")
	for i in 900:
		w._simulate(1.0 / 60.0)
		if w.S.cut.has(tree.key):
			break
	check(w.S.cut.has(tree.key), "the test survivor does the second axe's half")
	w._on_debug(1, "regrow", null)
	check(w.S.cut.is_empty(), "\"regrow trees\" brings it back")


# --- the four sizes ----------------------------------------------------------

## The test island's tree of a kind: the one nearest the spawn.
func _one(size: String, look := -1) -> Dictionary:
	var best := {}
	for tree in w.map.decor.trees_near(w.map.spawns[0], 1300.0):
		if tree.size == size and (look < 0 or tree.look == look) and (best.is_empty() or tree.pos.distance_to(w.map.spawns[0]) < best.pos.distance_to(w.map.spawns[0])):
			best = tree
	return best


func _medium() -> Dictionary:
	return _one("medium", 0)


## One person, standing at the near side of a tree or log.
func _swing_at(p: Dictionary, tree: Dictionary) -> void:
	var c: Array = tree.circles[tree.circles.size() / 2]
	p.pos = c[0] + Vector2(0, c[1] + 24.0)
	p.aim = Vector2.UP
	p.swing_item = w._held_type(p)
	p.heavy = false
	p.fought = 0.0
	w._resolve_strike(p)


## How many swings until it starts to come down, then it lands. 0: it never did.
func _until_down(p: Dictionary, tree: Dictionary, most := 40) -> int:
	for i in most:
		_swing_at(p, tree)
		if not w.S.falls.is_empty():
			Felling.tick(w, T.LEAN_SECS + T.FALL_SECS + 0.01)
			return i + 1
	return 0


func _sizes() -> void:
	Debug.remove_dummies(w)
	var want := {"fallen": [1, 0, 12, 4, 3, 1, 5.0, 1], "small": [1, 1, 24, 8, 6, 2, 3.0, 1],
		"medium": [1, 2, 40, 14, 10, 5, 5.0, 2], "big": [2, 3, 96, 16, 12, 24, 10.0, 5]}
	for size in want:
		var r: Dictionary = T.TREE_SIZES[size]
		var e: Array = want[size]
		var cost: int = w.ap_cost(r.ap) if r.ap != "" else 0
		var flint := ceili(float(r.most) / T.TOOLS.flint_axe.cut)
		var stone := ceili(float(r.most) / T.TOOLS.stone_axe.cut)
		check([2 if r.most < r.need else 1, cost, r.need, flint, stone, r.logs, r.days, r.wear] == e, "%s tree: people, points, cutting, swings with both axes, logs, days, wear" % size)
	# half widths of the stem: the only thing that says the size
	var halves := {"small": [3, 3], "medium": [6, 8], "big": [16, 17]}
	var fits := true
	for size in Decor.Trees.TREES:
		for k in Decor.Trees.TREES[size]:
			fits = fits and k.half >= halves[size][0] and k.half <= halves[size][1] and k.crowns.size() == 3
	check(fits and Decor.Trees.TREES.big.size() == 4 and Decor.Trees.TREES.medium.size() == 3 and Decor.Trees.TREES.small.size() == 4 and Decor.Trees.FALLEN.size() >= 4,
		"every standing tree's stem fits its size, with three crowns each, and there are four fallen ones")
	var whole := true
	for size in Decor.Trees.TREES:
		for k in Decor.Trees.TREES[size]:
			whole = whole and k.cuts.size() == 3 and k.poses.size() == 7 and k.stump.has_area() and k.trunk.has_area() and k.name != "Trumpet tree"
			whole = whole and (size != "big" or (k.burst.size() == 3 and k.shadow.has_area()))
	check(whole and Decor.Trees.ATLAS.get_width() <= 4096 and Decor.Trees.ATLAS.get_height() <= 4096, "every look can be drawn cut, falling and as a stump, on a sheet under 4096")


func _free_wood() -> void:
	_reset("flint_axe")
	w.points["Ann"] = 0
	for size in ["small", "medium", "big"]:
		var tree := _one(size)
		_swing_at(ann, tree)
		check(w.S.chips.is_empty(), "with 0 points a %s tree can't be cut" % size)
	var logs := 0
	var uses: int = ann.slots[0].uses
	for look in [0, 2]:
		var tree := _one("fallen", look)
		ann["sxp"] = 0   # the first tree's XP must not speed up the second
		ann.xp = {}
		var n := _until_down(ann, tree)
		check(n == 4, "with 0 points a flint axe cuts a fallen dry tree in 4 swings")
	logs = _on_ground("log").size()
	check(logs == 2 and logs >= T.BUILDS.crafting_table.cost.log and w.points["Ann"] == 0, "two of them give the logs for a crafting table, for no points")
	check(_on_ground("palm_leaf").is_empty() and _on_ground("resin").is_empty() and ann.slots[0].uses == uses - 2, "no leaves or resin, and one use of the axe each")
	check(_on_ground("log").all(func(g): return w.map.walkable(g.pos)), "the logs lie where they can be picked up")


func _medium_and_small() -> void:
	for size in ["small", "medium"]:
		_reset("flint_axe")
		var tree := _one(size)
		var swings := _until_down(ann, tree)
		check(swings == {"small": 8, "medium": 14}[size], "a flint axe fells a %s tree in %d swings" % [size, swings])
		check(_on_ground("log").size() == T.TREE_SIZES[size].logs and ann.slots[0].uses == 30 - T.TREE_SIZES[size].wear, "%s: its logs and wear" % size)
		check(ann.hp == 100.0 and _on_ground("log").all(func(g): return g.pos.y < ann.pos.y + 40.0), "it falls away and hurts nobody")
	_reset()
	var big := _one("big", 0)
	_swing(ann, big)
	var told: bool = w.told_big.has(big.key)
	check(told, "someone alone at a big tree is told it takes two")


func _fallen() -> void:
	_reset()
	var tree := _one("fallen", 0)
	check(tree.circles.size() > 3 and tree.circles.all(func(c): return not w.map.walkable(c[0])), "a fallen tree blocks along its length")
	check(not w.map.decor.under_canopy(tree.pos), "and hides nobody")
	ann.pos = tree.pos + Vector2(0, 60)
	check(_until_down(ann, tree) == 3 and w.map.walkable(tree.circles[tree.circles.size() / 2][0]), "cut up with a stone axe in 3, it is gone")
	w.S.ground.clear()
	w.S.time += T.TREE_SIZES.fallen.days * T.DAY + 10.0
	ann.pos = tree.pos + Vector2(300, 0)
	bob.pos = tree.pos + Vector2(2000, 0)
	cat.pos = bob.pos
	w._spoil()
	check(w.S.cut.has(tree.key), "it does not come back while someone is near enough to see")
	ann.pos = tree.pos + Vector2(T.FALLEN_UNSEEN + 50.0, 0)
	w._spoil()
	check(not w.S.cut.has(tree.key), "and comes back when nobody is")


func _old_island() -> void:
	_reset()
	var tree := _one("small")
	var other := _one("medium")
	w.S.builds.append({"id": 9100, "kind": "campfire", "pos": tree.pos, "owner": "Ann", "cost": {}, "need": {}, "paid": 0, "placed": w.S.time, "done": true, "fuel": 0.0, "out": true})
	w.S.stashes.append({"id": 9101, "kind": "chest", "owner": "Bob", "pos": w.map.test_ground, "items": []})
	w.S.ground.append({"id": 9102, "pos": w.map.test_ground + Vector2(60, 0), "item": w._new_item("log")})
	w.set_cut(other.key, w.S.time, false)
	w.S.erase("tree_layout")
	w._save()
	w.S = {}
	w._load_or_new()
	_people()
	check(w.S.builds.size() == 1 and w.S.stashes.size() == 1 and w.S.ground.any(func(g): return g.item.type == "log"), "an old island keeps its builds, stashes and logs")
	check(w.S.cut.is_empty() and w.S.treeless.has(tree.key) and w.map.walkable(tree.pos + Vector2(10, 0)), "all trees stand again, but none where something is built")
	check(not w.map.decor.trees_near(tree.pos, 20.0).any(func(tr): return tr.key == tree.key), "not even a stump there")
	var once: Dictionary = w.S.treeless.duplicate()
	w.set_cut(other.key, w.S.time, false)
	w._save()
	w.S = {}
	w._load_or_new()
	_people()
	check(w.S.treeless == once and w.S.cut.has(other.key), "a second load changes nothing more")
	w.S.builds.clear()
	w.S.ground.clear()
	for p in w.S.players.values():
		p.pos = w.map.test_ground
	w._spoil()
	check(not w.S.treeless.has(tree.key), "the tree is back once the place is free")
	w.S.stashes.clear()


func _art() -> void:
	var sheet: Image = Decor.Trees.ATLAS.get_image()
	var halves := true
	for k in Decor.Trees.TREES.big:
		for r in k.cuts:   # drawn on the right side: nothing left of the middle (a twisted stem leans a pixel)
			var used: Rect2i = sheet.get_region(Rect2i(r)).get_used_rect()
			halves = halves and used.has_area() and used.position.x >= int(k.foot.x) - 1
	check(halves, "one side of a giant is never cut past the middle")
	var used: Array = []
	for dir in ["res://scripts", "res://scripts/islands"]:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".gd") and "spots/small_tree" in FileAccess.get_file_as_string(dir + "/" + f):
				used.append(f)
	check(used.is_empty() and not FileAccess.file_exists("res://art/spots/small_tree.png"), "the old small tree picture is used nowhere")
	for g in load("res://scripts/islands/groups.gd").GROUPS.values():
		check(not ([g.large] + g.mids + g.smalls).any(func(n): return n.begins_with("fallen_log")), "no fallen trunk is only scenery")


# --- where they grow, on sector 1 --------------------------------------------

func _sector() -> void:
	var IslandMap = World.IslandMap
	var m = IslandMap.new("sector1")
	var again = IslandMap.new("sector1")     # a second copy, as a client would build it
	var walk8: float = T.MOVE_SPEED * 8.0
	var walk12: float = T.MOVE_SPEED * 12.0
	var walk15: float = T.MOVE_SPEED * 15.0

	# spacing, on every square around the spawn and in the Great Forest, across square edges
	var apart_ok := true
	var same := true
	var counts := {}
	for centre in [m.spawns[0], Vector2(7253, 12878) * m.scale, Vector2(5300, 4700) * m.scale]:
		var list: Array = m.decor.trees_near(centre, 1800.0).filter(func(t): return not t.size.ends_with("_palm"))   # palms stand in tight groups
		for a in list:
			counts[a.size] = int(counts.get(a.size, 0)) + 1
		for i in list.size():
			for j in range(i + 1, list.size()):
				var a: Dictionary = list[i]
				var b: Dictionary = list[j]
				var d: float = a.pos.distance_to(b.pos)
				var pair := [a.size, b.size]
				var least := 0.0
				if pair == ["big", "big"]:
					least = 210.0
				elif "fallen" in pair:
					least = 100.0 if pair != ["fallen", "fallen"] else 0.0
				elif "small" in pair:
					least = 70.0
				else:
					least = 110.0
				if m.decor.zones != null and (m.decor.zones.heart(a.pos) or m.decor.zones.heart(b.pos)):
					least *= T.HEART_GAP   # deep in a thick forest trunks stand closer
				if d < least - 1.5:
					apart_ok = false
					print("  too close: ", pair, " ", d, " at ", a.pos)
		var k := Vector2i((centre / m.decor.CELL).floor())
		for off in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1)]:
			same = same and m.decor.describe(k + off) == again.decor.describe(k + off)
	print("  trees round three places: ", counts)
	check(apart_ok, "trees keep their distances, big ones the widest")
	check(same, "server and client grow the same trees, fallen ones too")

	# walking time: from inland ground to wood, sampled over the whole sector
	var box: Rect2 = m.bounds
	var places := 0
	var near_wood := 0
	var near_medium := 0
	for y in range(1, 60):
		for x in range(1, 60):
			var p: Vector2 = box.position + box.size * Vector2(x, y) / 60.0
			if not m.inside(p) or not m.natural_ground(p) or not m.decor.ground_at(p) in ["grass", "forest"]:
				continue
			places += 1
			var list: Array = m.decor.trees_near(p, walk12)
			if list.any(func(t): return t.size in ["small", "fallen"] and t.pos.distance_to(p) <= walk8):
				near_wood += 1
			if list.any(func(t): return t.size == "medium"):
				near_medium += 1
	print("  inland places %d: wood within 8 s %d, medium within 12 s %d" % [places, near_wood, near_medium])
	check(places > 150 and near_wood >= places * 0.95, "from 95% of inland ground a small or fallen tree is 8 s away")
	check(near_medium >= places * 0.95, "and a medium tree 12 s away")
	for s in m.spawns:
		var logs: int = m.decor.trees_near(s, walk15).filter(func(t): return t.size == "fallen").size()
		check(logs >= 3, "each start point has 3 fallen dry trees within 15 s (%d)" % logs)

	# nothing to eat or drink is shut in
	var shut := 0
	for th in m.things:
		if m.inside(th.stand) and th.def.get("block", 0.0) == 0.0 and th.def.has("res") and not m.walkable(th.stand):
			shut += 1
			print("  cannot stand at ", th.kind, " ", th.stand)
	check(shut == 0, "every food and water place can still be stood at")
	for s in m.spawns:
		check(m.walkable(s), "every start point is free")
	_sector_palms(m, again)
	_sector_families(m, again)
	_old_forest_size(m, again)
	_snapped(m, again)
	m.decor.finish()
	again.decor.finish()


## The Old Forest's standing trees are bigger, the same on every screen; The Pines keep theirs. The forest plants grow.
func _old_forest_size(m, again) -> void:
	var found := {}
	var plants := {}
	var step := 300.0
	for y in int(m.bounds.size.y / step):
		for x in int(m.bounds.size.x / step):
			var p: Vector2 = m.bounds.position + Vector2(x, y) * step
			var area: String = m.decor.zones.area(p)
			if not area in ["Old Forest", "The Pines"] or found.has(area):
				continue
			var big: Array = m.decor.trees_near(p, 400.0).filter(func(tr): return tr.size == "big" \
					and m.decor.zones.area(tr.pos) == area and not m.decor.zones.burnt(tr.pos))
			if not big.is_empty():
				found[area] = big[0]
	check(found.size() == 2, "a big tree in the Old Forest and one in The Pines")
	var old: Dictionary = found["Old Forest"]
	var pine: Dictionary = found["The Pines"]
	var s := T.OLD_FOREST_TREE_SIZE
	var plain := float(Decor.O.KINDS.giant_tree.block)
	check(is_equal_approx(old.block, plain * s) and is_equal_approx(pine.block, plain), "only the Old Forest trunk is wider")
	check(is_equal_approx(again.decor.trees_near(old.pos, 5.0)[0].block, old.block), "and as wide on the other screen")
	check(m.decor.blocked(old.pos + Vector2(plain + 3.0, 0), old.pos + Vector2(200, 0)), "you walk round the wider bark")
	check(m.decor.hole_of(old.key) == Vector2(old.key) + Decor.BIG_UP * s and m.decor.hole_of(pine.key) == Vector2(pine.key) + Decor.BIG_UP,
			"the hole it leaves is where its higher leaves were")
	for d in m.decor.cells.values():
		for e in d.get("big_pieces", []):
			plants[e[0]] = true
	var Scenery = m.decor.Scenery
	for r in Scenery.regions.values():
		check(Rect2(Vector2.ZERO, Scenery.SHEET).encloses(r), "every plant fits on the sheet")
	for d in [old, pine]:
		var k: Vector2i = m.decor._cell_of(d.pos)
		for j in range(-2, 3):
			for i in range(-2, 3):
				for e in m.decor.cell(k + Vector2i(i, j)).get("big_pieces", []):
					plants[e[0]] = true
	print("  big plants seen: ", plants.keys())
	for list in Scenery.FOREST_PLANTS.values():
		check(list.any(func(n): return plants.has(n)), "forest plants grow there: " + str(list[0]))


## Snapped pines are trees: both sizes, only in The Pines, cut as small ones, the same on every screen.
func _snapped(m, again) -> void:
	var seen := {}
	var found: Array = []
	var where_ok := true
	var step: float = m.decor.CELL
	for y in int(m.bounds.size.y / step):
		for x in int(m.bounds.size.x / step):
			var p: Vector2 = m.bounds.position + Vector2(x + 0.5, y + 0.5) * step
			if seen.size() == 2 or m.decor.zones.area(p) != "The Pines":
				continue
			for rec in m.decor.cell(m.decor._cell_of(p)).young:
				if rec[1] == "snapped_tree":
					seen[rec[2]] = true
					found = rec
					where_ok = where_ok and m.decor.zones.area(rec[0]) == "The Pines" and m.decor.size_of(rec) == "small"
	check(seen.size() == 2 and where_ok, "snapped pines of both sizes stand in The Pines, cut as small trees")
	if found.is_empty():
		return
	var at: Vector2 = found[0]
	check(again.decor.tree_at(Vector2i(at)) == found, "the server has the same one")
	check(m.decor.blocked(at, at + Vector2(200, 0)) and m.decor.trees_near(at, 5.0).size() == 1, "you walk round it and an axe finds it")
	m.decor.cut = {Vector2i(at): 0.0}
	check(m.decor.trees_near(at, 5.0).is_empty() and not m.decor.blocked(at, at + Vector2(200, 0)), "cut, it is gone")
	m.decor.cut = {}


## Each family keeps to its areas, with a few of the other two, the same on the server and in the game.
func _sector_families(m, again) -> void:
	var looks := {"big": ["leafy", "leafy", "pale", "pine"], "medium": ["leafy", "pine", "pale"], "small": ["leafy", "leafy", "pale", "pine"]}
	var all := {"leafy": 0, "pale": 0, "pine": 0}
	var own := {"leafy": 0, "pale": 0, "pine": 0}
	var same := true
	# places spread over the whole island stand in for trees: growing every tree would take far too long
	for y in range(int(m.bounds.position.y), int(m.bounds.end.y), 160):
		for x in range(int(m.bounds.position.x), int(m.bounds.end.x), 160):
			var p := Vector2(x, y)
			if m.decor.ground_at(p) == "":
				continue
			var family: String = m.decor.family_of(p)
			for size in looks:
				var look: int = m.decor._species(size, p)
				all[family] += 1
				own[family] += int(looks[size][look] == family)
				same = same and look == again.decor._species(size, p)
	for family in all:
		var share: float = float(own[family]) / maxi(all[family], 1)
		check(all[family] > 50 and share >= 0.75 and share <= 0.95, "%s areas: %d of %d trees are %s" % [family, own[family], all[family], family])
	check(same, "server and game agree on every tree's look")


# --- palms and their coconuts ------------------------------------------------

## A palm of picture `look` put on the test ground, with `cap` coconuts to its place.
func _palm(look: int, cap := -1) -> Dictionary:
	var decor = w.map.decor
	for i in 2000:
		var p: Vector2 = (w.map.test_ground + Vector2(-260.0 + (i % 40) * 13.0, -200.0 + (i / 40) * 9.0)).round()
		var rec: Array = [p, "palm", look, 0.0]
		if (cap < 0 or decor.coconut_cap(rec) == cap) and decor.trees_near(p, 90.0).is_empty() and w.map.walkable(p):
			decor.cell(decor._cell_of(p)).solids.append(rec)
			return {"pos": p, "key": Vector2i(p), "rec": rec, "size": decor.size_of(rec), "look": look, "block": 12.0, "circles": decor.circles(rec)}
	check(false, "found a place for a palm of picture %d with %d coconuts" % [look, cap])
	return {}


func _unpalm(tree: Dictionary) -> void:
	var list: Array = w.map.decor.cell(w.map.decor._cell_of(tree.pos)).solids
	list.erase(tree.rec)


func _by(p: Dictionary, tree: Dictionary) -> void:
	p.pos = tree.pos + Vector2(0, 24)
	p.aim = Vector2.UP


func _pick(p: Dictionary, tree: Dictionary) -> void:
	_by(p, tree)
	p.slots = [null, null]
	p.sel = 0
	p.act = ""
	w._on_cmd(1, "interact", {"kind": "palm", "key": tree.key})
	if p.act == "palm":
		w._finish(p)


func _palms() -> void:
	_reset("flint_axe")
	var names := {"thin_palm": [24, 1, 2, 3, 4, 3.0, 1], "thick_palm": [40, 2, 4, 4, 6, 5.0, 2]}
	for size in names:
		var r: Dictionary = T.TREE_SIZES[size]
		var e: Array = names[size]
		check([r.need, w.ap_cost(r.ap), r.logs, r.leaves[0], r.leaves[1], r.days, r.wear] == e and r.most == r.need and not r.resin, "%s: cutting, point, logs, leaves, days, wear" % size)
	for size in ["small", "medium", "big"]:
		check(T.TREE_SIZES[size].leaves == [2, 4], "%s trees still drop 2 to 4 leaves" % size)
	check(T.COCONUT_SPILL == 0.5 and T.PROTOCOL >= 48, "half the coconuts spill; the protocol went up")

	# each picture: its size, one survivor, the point at the fall, the drops
	for look in 6:
		_reset("flint_axe")
		var tree := _palm(look)
		var thick := look >= 4
		check(tree.size == ("thick_palm" if thick else "thin_palm"), "palm picture %d is %s" % [look, tree.size])
		var had: int = w.points["Ann"]
		_swing_at(ann, tree)
		check(w.S.chips.has(tree.key) and w.points["Ann"] == had, "palm %d: a cut takes no point yet" % look)
		var n := _until_down(ann, tree)
		check(n > 0 and w.S.cut.has(tree.key) and w.points["Ann"] == had - (2 if thick else 1), "palm %d: one survivor fells it, and pays when it falls" % look)
		var logs := _on_ground("log").size()
		var leaves := _on_ground("palm_leaf").size()
		check(logs == (4 if thick else 2) and leaves >= (4 if thick else 3) and leaves <= (6 if thick else 4) and _on_ground("resin").is_empty(), "palm %d: %d logs, %d leaves, no resin" % [look, logs, leaves])
		check(w.S.ground.all(func(g): return w.map.walkable(g.pos)), "palm %d: all of it lies where it can be picked up" % look)
		_unpalm(tree)

	_palm_standing()
	_palm_coconuts()
	_palm_falling()
	_palm_planted()


func _palm_standing() -> void:
	_reset("flint_axe")
	var tree := _palm(4)
	var decor = w.map.decor
	var key: Vector2i = tree.key
	check(decor.blocked(tree.pos + Vector2(3, 0)), "a standing palm blocks the way")
	decor.cell(decor._cell_of(tree.pos)).mats.append([tree.pos + Vector2(30, 20), "palm_leaf", 0.0, key])
	var leaf := Rect2(tree.pos + Vector2(30, 20) - Vector2.ONE, Vector2(2, 2))
	var there: int = decor.mats_in(leaf).size()
	_until_down(ann, tree)
	check(not decor.blocked(tree.pos + Vector2(3, 0)), "its stump does not block")
	check(there == 1 and decor.mats_in(leaf).is_empty(), "the leaf at its foot goes with it")
	check(not decor.trees_near(tree.pos, 8.0).any(func(t): return t.key == key), "and it can't be cut again")
	w.S.time += 3.0 * T.DAY
	_slow_tick()
	check(w.S.cut.has(key), "a thick palm is not back after 3 days")
	w.S.builds.append({"id": w.S.next_id, "kind": "campfire", "pos": tree.pos, "done": true, "parts": {}, "owner": "Ann", "lit": false, "left": 0.0, "slots": []})
	w.S.time += 2.1 * T.DAY
	_slow_tick()
	check(w.S.cut.has(key), "it waits while something is built there")
	w.S.builds.clear()
	w._save()
	w.S.cut.clear()
	w._load_or_new()
	_people()
	check(w.S.cut.has(key) and decor.cut.has(key), "a felled palm is still down after save and load")
	_slow_tick()
	check(not w.S.cut.has(key) and decor.blocked(tree.pos + Vector2(3, 0)) and decor.mats_in(leaf).size() == 1, "then it stands again, with its leaf")
	_unpalm(tree)


## The host's slow tick, where trees grow back.
func _slow_tick() -> void:
	for q in w.S.players.values():
		if q.slots.any(func(it): return it != null and (not T.ITEMS.has(it.get("type", "")) or not T.ITEMS[it.type].has("spoil_days"))):
			print("  BAD slots ", q.name, " ", q.slots)
	w._spoil()


func _palm_coconuts() -> void:
	_reset()
	ann.slots = [null, null]
	var a := _palm(4, 5)
	var b := _palm(2, 2)
	var none := _palm(0, 0)
	check(w.coconuts(a.key) == 5 and w.coconuts(b.key) == 2 and w.coconuts(none.key) == 0, "a full palm holds what its place gives")
	_by(ann, a)
	check(w.find_target(ann.pos, "Ann").get("kind", "") == "palm", "E at the trunk is the coconuts")
	_pick(ann, a)
	check(ann.slots[0] != null and ann.slots[0].type == "coconut" and w.coconuts(a.key) == 4 and w.coconuts(b.key) == 2, "picking takes one from that palm only")
	_by(ann, none)
	check(w.find_target(ann.pos, "Ann").get("kind", "") != "palm", "a palm that never has coconuts offers nothing")
	_pick(ann, a)
	check(w.coconuts(a.key) == 3 and w.S.coco.size() == 1, "only palms that are not full are remembered")
	var sent: PackedByteArray = w.snapshot()
	var snap: Dictionary = bytes_to_var(sent.decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE))
	check(not snap.has("coco"), "they are not sent 20 times a second")
	w.cl_coco(w.S.coco.duplicate(true))
	check(w.coco.size() == 1 and w.coco.has(a.key), "someone who joins is sent them all")
	w.coco.clear()
	w._save()
	w.S.coco.clear()
	w._load_or_new()
	_people()
	ann.peer = 1   # loading leaves everyone asleep
	ann.asleep = false
	check(w.coconuts(a.key) == 3, "and they survive save and load")
	var step: float = T.FOOD_REFILL_HOURS * 3600.0 / 5.0
	w.S.time += step + 1.0
	check(w.coconuts(a.key) == 4, "one coconut at a time comes back")
	w.S.time += step
	_slow_tick()
	check(w.coconuts(a.key) == 5 and w.S.coco.is_empty(), "full again after %d game hours" % int(T.FOOD_REFILL_HOURS))
	for i in 5:
		_pick(ann, a)
	_pick(ann, a)
	check(w.coconuts(a.key) == 0 and ann.act == "" and ann.slots[0] == null, "an empty palm gives nothing")
	w.S.time += T.FOOD_REFILL_HOURS * 3600.0 + 1.0
	check(w.coconuts(a.key) == 5, "an emptied palm is full after its hours")
	# hiding and parrots
	ann.pos = a.pos + Vector2(0, T.SNEAK_CROWN - 5.0)
	check(w.map.decor.under_palm(ann.pos, T.SNEAK_CROWN), "a big palm's crown hides")
	var young := _palm(1)
	check(w.map.decor.palms_near(young.pos, 4.0).size() == 1 and not w.map.decor.under_palm(young.pos + Vector2(0, 1), 3.0), "a young one's does not")
	for t in [a, b, none, young]:
		_unpalm(t)
	w.S.coco.clear()


func _palm_falling() -> void:
	# held or spilled
	for case in [[0.9, 2, 0, 0], [0.1, 0, 2, 0]]:
		_reset("flint_axe")
		var tree := _palm(2, 2)
		w.S.coco[tree.key] = {"n": 1.0, "t": w.S.time}
		Felling.roll_override = case[0]
		_until_down(ann, tree)
		Felling.roll_override = -1.0
		check(_on_ground("half_coconut").size() == case[1] and _on_ground("shell").size() == case[2] and _on_ground("husk").size() == case[3] and _on_ground("coconut").is_empty(),
			"a coconut that %s gives %d halves, %d shell, %d husk" % ["holds" if case[1] > 0 else "spills", case[1], case[2], case[3]])
		check(not w.S.coco.has(tree.key), "and the palm comes back full")
		_unpalm(tree)
	_reset("flint_axe")
	var five := _palm(5, 5)
	_pick(ann, five)
	_pick(ann, five)
	ann.slots = [w._new_item("flint_axe"), null]
	Felling.roll_override = 0.9
	_until_down(ann, five)
	check(_on_ground("half_coconut").size() == 6, "5 coconuts, 2 picked: 3 fall")
	_unpalm(five)
	_reset("flint_axe")
	var bare := _palm(3, 3)
	w.S.coco[bare.key] = {"n": 3.0, "t": w.S.time}
	_until_down(ann, bare)
	check(_on_ground("half_coconut").is_empty() and _on_ground("shell").is_empty(), "an empty palm drops none")
	_unpalm(bare)
	Felling.roll_override = -1.0
	var spilled := 0
	for i in 2000:
		spilled += 1 if Felling.spills() else 0
	check(spilled > 880 and spilled < 1120, "about half spill (%d of 2000)" % spilled)


func _palm_planted() -> void:
	_reset("flint_axe")
	var at: Vector2 = w.map.test_ground + Vector2(150, 140)
	Plants.add(w, "palm", at, "Ann").picks = 1   # picked once: a grown palm
	ann.pos = at + Vector2(0, 26)
	ann.aim = Vector2.UP
	ann.swing_item = w._held_type(ann)
	ann.heavy = false
	var uses: int = ann.slots[0].uses
	w._resolve_strike(ann)
	check(w.S.chips.is_empty() and w.S.plants.size() == 1 and ann.slots[0].uses == uses, "an axe does nothing to a planted palm")
	w.S.plants.clear()


## A save from before coconuts: every palm stands, and the old groves' stocks are forgotten.
func _old_save_palms() -> void:
	_reset()
	w.S.stock["coconut:West beach"] = 2.0
	w.S.erase("coco")
	w._save()
	w._load_or_new()
	_people()
	check(w.S.coco.is_empty() and not w.S.stock.has("coconut:West beach"), "an old save loads, and the old stocks are dropped")
	check(w.map.decor.cut.is_empty(), "with every palm standing")


func _sector_palms(m, again) -> void:
	check(not m.things.any(func(th): return th.kind == "coconut_palm") and not m.stocks.keys().any(func(k): return k.begins_with("coconut:")), "no grove of shared coconuts is left")
	var n := [0, 0, 0]
	var with := [0, 0, 0]
	var ok := true
	var same := true
	var seen := {}
	for y in range(0, 80):
		for x in range(0, 80):
			var p: Vector2 = m.bounds.position + m.bounds.size * Vector2(x, y) / 80.0
			var k: Vector2i = m.decor._cell_of(p)
			if seen.has(k):
				continue
			seen[k] = true
			for t in m.decor.cell(k).solids:
				if not m.decor.is_palm(t):
					continue
				var age: int = t[2] / 2
				var cap: int = m.decor.coconut_cap(t)
				n[age] += 1
				with[age] += 1 if cap > 0 else 0
				ok = ok and (cap == 0 or (cap == 1 if age == 0 else (cap in [2, 3] if age == 1 else cap in [4, 5, 6])))
				same = same and again.decor.coconut_cap(t) == cap and not again.decor.tree_at(Vector2i(t[0])).is_empty()
	var share := [float(with[0]) / maxi(1, n[0]), float(with[1]) / maxi(1, n[1]), float(with[2]) / maxi(1, n[2])]
	print("  palms young, medium, big: ", n, ", with coconuts: ", share)
	check(n[0] > 100 and absf(share[0] - 0.6) < 0.07 and absf(share[1] - 0.9) < 0.05 and share[2] == 1.0, "about 6 in 10 young, 9 in 10 medium and every big palm has coconuts")
	check(ok and same, "within their numbers, and host and client agree")
