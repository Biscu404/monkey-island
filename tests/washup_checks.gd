extends RefCounted
## Things washing ashore: where they may land, when, and what two survivors get out of them. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const Washup = preload("res://scripts/washup.gd")
const T = preload("res://scripts/tune.gd")


func _world(t) -> Node:
	var w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "sector1"
	w.save_path = "user://selftest_washup.save"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(w.save_path))
	t.root.add_child(w)
	w.set_physics_process(false)
	return w


func run(t) -> void:
	print("--- washing ashore")
	var w = _world(t)
	var ann: Dictionary = w.S.players["Ann"]
	w._join_player(61, "Bob")
	var bob: Dictionary = w.S.players["Bob"]
	bob.peer = 0
	ann.asleep = true
	bob.asleep = true
	var map = w.map

	# Where: 2,000 landings, all legal, spread over the whole coast.
	var beach := Washup.spots(map)
	t.check(beach.size() * T.WASH_STEP > 30000.0, "plenty of beach to land on (%d units)" % int(beach.size() * T.WASH_STEP))
	var legal := 0
	var stretch := {}   # 1,000 units of coast -> usable metres of it, and landings on it
	for s in beach:
		var k := [s.x, int((s.y + 0.5) * T.WASH_STEP / 1000.0)]
		var e: Array = stretch.get(k, [0.0, 0])
		e[0] += T.WASH_STEP
		stretch[k] = e
	for i in 2000:
		w.S.wash_last = []
		if not Washup.land(w):
			continue
		var st: Dictionary = w.S.wash
		var ok: bool = map.decor.ground_at(st.pos) == "sand" and map.open_ground(st.pos) and map.open_ground(st.heavy_pos)
		ok = ok and map.spawns.all(func(a): return st.pos.distance_to(a) >= T.WASH_FROM_START)
		if ok:
			legal += 1
		var k := [st.poly, int(st.along / 1000.0)]
		if stretch.has(k):
			stretch[k][1] += 1
	t.check(legal == 2000, "2,000 landings, every one on open sand away from the starts (%d)" % legal)
	var total := 0.0
	for k in stretch:
		total += stretch[k][0]
	var worst := 0.0
	for k in stretch:
		var fair: float = 2000.0 * maxf(stretch[k][0], 400.0) / total
		worst = maxf(worst, stretch[k][1] / fair)
	t.check(worst < 2.2, "no 1,000 units of coast gets much more than its share (worst %.2f times)" % worst)

	# Spacing and builds.
	w.S.wash_last = []
	var close := 0
	var seen: Array = []
	for i in 60:
		if Washup.land(w):
			if seen.slice(-3).any(func(at): return at.distance_to(w.S.wash.pos) < T.WASH_APART):
				close += 1
			seen.append(w.S.wash.pos)
	t.check(close == 0 and w.S.wash_last.size() == 3, "never near one of the last three (%d)" % close)
	w.S.wash_last = []
	var built: Vector2 = seen[0]
	w.S.builds.append({"id": 9001, "type": "campfire", "pos": built, "fuel": 0.0})
	var near := 0
	for i in 300:
		w.S.wash_last = []
		if Washup.land(w) and w.S.wash.pos.distance_to(built) < T.WASH_FROM_BUILDS:
			near += 1
	t.check(near == 0, "never beside something a player built")
	w.S.builds = w.S.builds.filter(func(b): return b.id != 9001)

	# Two new islands, different places.
	var w2 = _world(t)
	w.S.wash_last = []
	Washup.land(w, false)
	Washup.land(w2, false)
	t.check(w.S.wash.pos.distance_to(w2.S.wash.pos) > 1.0, "two islands give different places")
	w2.queue_free()

	# When.
	w.S.wash = {"next": w.S.time - 1.0}
	w.S.wash_last = []
	Washup.tick(w)
	t.check(not w.S.wash.has("pos"), "nothing lands while everyone is asleep")
	ann.asleep = false
	ann.pos = map.spawns[0]
	Washup.tick(w)
	t.check(w.S.wash.has("pos") and w.S.wash.pos.distance_to(ann.pos) >= T.WASH_FROM_AWAKE, "lands away from who is awake")
	var all_far := true
	for i in 200:
		w.S.wash_last = []
		if Washup.land(w):
			ann.pos = w.S.wash.pos + Vector2(100, 0)
			w.S.wash_last = []
			Washup.land(w)
			all_far = all_far and w.S.wash.pos.distance_to(ann.pos) >= T.WASH_FROM_AWAKE
	t.check(all_far, "never appears within sight of an awake survivor")

	var st: Dictionary = w.S.wash
	var things := 0
	for k in st.inside:
		things += st.inside[k]
	t.check(things >= 6 and things <= 8 and st.inside.cloth >= 2, "six to eight things, cloth among them")
	ann.pos = st.pos
	w.S.time = st.born + T.DAY + 1.0
	Washup.tick(w)
	t.check(w.S.wash.has("pos"), "the sea waits while somebody is at it")
	ann.pos = st.pos + Vector2(T.WASH_HELD_BY + 50.0, 0)
	Washup.tick(w)
	t.check(not w.S.wash.has("pos") and w.S.wash.next >= w.S.time + 0.5 * T.DAY, "then takes it, and the next is half a day or more off")

	# Searching and the heavy part.
	bob.asleep = false
	w.S.ap_on = true
	Washup.land(w, false)
	st = w.S.wash
	ann.slots = [null, null, null]
	bob.slots = [null, null, null]
	ann.pos = st.pos
	var target: Dictionary = w.find_target(ann.pos, "Ann")
	t.check(target.get("kind", "") == "wash", "E at the piece searches it (%s)" % target.get("kind", "nothing"))
	var before := Washup.left(st)
	Washup.search(w, ann)
	w._finish(ann)
	t.check(Washup.left(st) == before - 1 and ann.slots.any(func(s): return s != null), "one thing at a time")
	ann.pos = st.heavy_pos
	bob.pos = st.heavy_pos
	target = w.find_target(ann.pos, "Ann")
	t.check(target.get("kind", "") == "wash_heavy", "E at the heavy part pulls it")
	w.points["Ann"] = 1
	Washup.pull(w, ann)
	w._finish(ann)
	t.check(st.heavy and w.points["Ann"] == 1, "alone without the points: nothing is taken")
	var lying: int = w.S.ground.size()
	w.points["Ann"] = 1
	w.points["Bob"] = 0
	Washup.pull(w, ann)
	Washup.pull(w, bob)
	t.check(not st.heavy and ann.act == "" and w.points["Ann"] == 1 and w.points["Bob"] == 0, "two pull it free for nothing")
	t.check(w.S.ground.size() == lying + 4, "2 steel and 2 cloth fall on the sand")
	Washup.land(w, false)
	st = w.S.wash
	w.points["Ann"] = 5
	ann.pos = st.heavy_pos
	Washup.pull(w, ann)
	w._finish(ann)
	t.check(not st.heavy and w.points["Ann"] == 2, "one alone pays three points")

	# Gulls.
	var view := Washup.new()
	var at: Vector2 = st.pos
	var far_sand := T.WASH_GULL_RANGE_BEACH
	var far_in := T.WASH_GULL_RANGE_INLAND
	t.check(Washup.gull_count(st, at + Vector2(far_sand + 100.0, 0)) == 0, "no gull past the beach range")
	t.check(Washup.gull_count(st, at + Vector2(far_sand - 100.0, 0)) == 1, "one just inside it")
	t.check(Washup.gull_count(st, at + Vector2(far_in + 100.0, 0), far_in) == 0, "inland the range is shorter")
	t.check(Washup.gull_count(st, at + Vector2(far_in - 100.0, 0), far_in) == 1, "one just inside the inland range")
	t.check(Washup.gull_count(st, at + Vector2(100, 0)) == 5, "five close by")
	view.fly(map, st, at + Vector2(3000, 0), 0.1)
	t.check(view.gulls > 0.0 and view.gulls < 0.5, "they fade in")
	for i in 100:
		view.fly(map, st, at + Vector2(3000, 0), 0.1)
	t.check(not view.edge_mark(Vector2(1280, 720), at + Vector2(3000, 0), 1.0, []).is_empty(), "and mark the edge of the screen")
	t.check(view.junk.size() > 15, "junk lies along the water (%d)" % view.junk.size())
	var again := Washup.layout(map, st)
	t.check(again == view.junk and view.junk.all(func(j): return map.decor.ground_at(j[0]) == "sand"), "the same junk on every screen, all on sand")
	st.heavy = false
	for k in st.inside:
		st.inside[k] = 0
	for i in 40:
		view.fly(map, st, at, 0.1)
	t.check(view.gulls == 0.0, "gulls leave when it is empty")

	# Saving.
	w.S.wash_last = []
	Washup.land(w, false)
	var kept: Dictionary = w.S.wash.duplicate(true)
	var last: Array = w.S.wash_last.duplicate()
	w._save()
	w.S.wash = {}
	w.S.wash_last = []
	w._load_or_new()
	t.check(w.S.wash == str_to_var(var_to_str(kept)) and w.S.wash_last == last, "save and load keep the piece, what is in it and the last places")
	w.S.erase("wash")
	w.S.erase("wash_last")
	w._save()
	w._load_or_new()
	Washup.tick(w)
	t.check(w.S.wash.has("next") and w.S.wash_last == [], "an old island without them loads")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(w.save_path))
	w.queue_free()
