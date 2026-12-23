extends RefCounted
## What Biscu asked for after playing: one section per group. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_playtest.save"

var t          # the self-test (check)
var w
var ann: Dictionary
var bob: Dictionary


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
	w.set_physics_process(false)   # time moves only when a check says so
	w._join_player(61, "Bob")
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	bob.peer = 0
	_fighting()
	_items()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


# --- helpers -------------------------------------------------------------------

func _reset() -> void:
	w.S.builds.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	w.S.picked.clear()
	w.S.cut.clear()
	w.S.fx.clear()
	w.map.walls.clear()
	for p in [ann, bob]:
		p.act = ""
		p.cs = ""
		p.slots = [null, null]
		p.sel = 0
		p.stash = 0
		p.chest = 0
		p.asleep = false
		p.down = false
		p.downs = 0
		p.calm_t = 0.0
		p.input = Vector2.ZERO
		p.want_aim = Vector2.ZERO
		p.want_guard = false
		p.want_strike = false
		p.guard_cd = 0.0
		p.swing = 0.0
		p.buf = ""
		p.stam = T.STAM_MAX
		p.hp = 100.0
		p.hunger = 70.0
		p.thirst = 70.0
		w.points[p.name] = 40
	w.set_ap(true, 6)
	w.S.speed = 1.0
	ann.pos = w.map.test_ground
	bob.pos = w.map.test_ground + Vector2(30, 0)
	ann.aim = Vector2(1, 0)
	bob.aim = Vector2(-1, 0)


func _item(kind: String) -> Dictionary:
	return w._new_item(kind)


## Runs one survivor's clock on for `sec` real seconds.
func _tick(p: Dictionary, sec: float) -> void:
	for i in int(round(sec / 0.02)):
		w._tick_player(p, 0.02, 0.0)


# --- items ---------------------------------------------------------------------

func _items() -> void:
	# pointing: that one, else the nearest
	_reset()
	w.S.ground.append({"id": 700, "pos": ann.pos + Vector2(12, 0), "item": _item("can")})
	w.S.ground.append({"id": 701, "pos": ann.pos + Vector2(40, 0), "item": _item("bottle")})
	var p: Dictionary = w.point_at_ground(ann.pos, ann.pos + Vector2(41, 3))
	check(p == {"kind": "ground", "id": 701}, "the mouse on the farther item points at it")
	check(w.point_at_ground(ann.pos, ann.pos + Vector2(0, -90)).is_empty(), "the mouse on empty ground points at nothing")
	w._on_cmd(1, "interact", p)
	w._finish(ann)
	check(ann.slots[0] != null and ann.slots[0].type == "bottle" and w.S.ground.size() == 1, "E takes exactly the one pointed at")
	w._on_cmd(1, "interact", 0)
	w._finish(ann)
	check(ann.slots[1] != null and ann.slots[1].type == "can", "without pointing, the nearest")
	_reset()
	w.S.ground.append({"id": 702, "pos": ann.pos + Vector2(500, 0), "item": _item("can")})
	w._on_cmd(1, "interact", {"kind": "ground", "id": 702})
	check(ann.act == "", "pointing out of reach takes nothing")
	for junk in [{"kind": "ground", "id": "x"}, {"kind": "stash", "id": 1}, {"kind": "spot", "key": 3}, {}]:
		w._on_cmd(1, "interact", junk)
	check(ann.act == "", "nonsense from a client is ignored")

	# in a chest
	_reset()
	w.S.stashes.append({"id": 710, "kind": "chest", "pos": ann.pos + Vector2(30, 0), "owner": "Ann", "items": [_item("can"), _item("bottle"), _item("coconut")]})
	w._on_cmd(1, "interact", {"kind": "stash", "id": 710, "i": 2})
	w._finish(ann)
	check(ann.slots[0] != null and ann.slots[0].type == "coconut" and w.S.stashes[0].items.size() == 2, "from a chest, exactly the one pointed at")
	w._on_cmd(1, "interact", {"kind": "stash", "id": 710, "i": 1})
	w.S.stashes[0].items.pop_back()   # somebody else takes it first
	w._finish(ann)
	check(ann.slots[1] == null and w.S.stashes[0].items.size() == 1, "gone meanwhile: you don't get a different one")
	var cells: Array = w.stash_view_cells(w.S.stashes[0], Vector2(1280, 720))
	check(cells.size() == w.stash_slots(w.S.stashes[0]), "the opened view has a box for every space")

	# the selection after dropping or using up
	_reset()
	ann.slots = [_item("can"), _item("bottle")]
	ann.sel = 1
	w._on_cmd(1, "drop", 0)
	check(ann.sel == 0, "after dropping, the first slot that holds something is selected")
	_reset()
	ann.slots = [_item("can"), _item("bottle")]
	w._on_cmd(1, "slot", 0)
	w._finish(ann)
	check(ann.slots[0] == null and ann.sel == 1, "after eating it up too")
	_reset()
	ann.slots = [null, _item("flint_axe")]
	ann.sel = 1
	ann.slots[1].uses = 1
	w._wear(ann)
	check(ann.slots[1] == null and ann.sel == 1, "with nothing left, the selection stays")
	_reset()
	ann.slots = [_item("can"), _item("bottle")]
	w.my_name = "Ann"
	var q := InputEventKey.new()
	q.physical_keycode = KEY_Q
	q.pressed = true
	w._unhandled_input(q)
	q.echo = true
	for i in 5:
		w._unhandled_input(q)
	check(ann.slots[0] == null and ann.slots[1] != null, "holding Q drops one item, not two")

	# the number again: food is eaten, anything else is put away
	_reset()
	ann.slots = [_item("branch"), _item("can")]
	w._on_cmd(1, "slot", 0)
	check(ann.sel == -1 and w._weapon(ann).label == "Fists" and ann.slots[0] != null, "pressing the selected number again selects nothing")
	w._on_cmd(1, "drop", 0)
	w._on_cmd(1, "store", 0)
	w._on_cmd(1, "give", 0)
	check(ann.slots[0] != null and ann.slots[1] != null and ann.act == "", "with nothing selected there is nothing to drop, store or give")
	w._on_cmd(1, "slot", 0)
	check(ann.sel == 0 and w._weapon(ann).label == "Branch", "and once more takes it back")
	w._on_cmd(1, "slot", 1)
	w._on_cmd(1, "slot", 1)
	check(ann.act == "eat", "with food selected, the number again still eats it")

	# the card
	var card := " | ".join(w.item_card("stone_axe", {"type": "stone_axe", "born": w.S.time, "uses": 7}))
	check("Damage 10-14, heavy 20-28" in card and "Uses left: 7 of %d" % T.TOOLS.stone_axe.uses in card, "the card: what it is for, damage and uses (%s)" % card)
	check("Food +20, Water +5" in " ".join(w.item_card("coconut")), "food shows what it gives")
	for k in T.ITEMS:
		check(T.ITEM_USE.has(k) and w.item_card(k).size() >= 2, "%s has a card" % k)
	for k in T.BUILDS:
		check(w.item_card(k).size() >= 2, "the %s recipe has a card" % k)

	# the spot on the edge of its square: taking it used to say someone else got there first
	_reset()
	var strays := 0
	var bad := 0
	for island in [w.map, World.IslandMap.get_map("big")]:
		var k := Vector2i((island.spawns[0] / island.decor.CELL).floor())
		for y in range(-3, 4):
			for x in range(-3, 4):
				for m in island.decor.cell(k + Vector2i(x, y)).mats:
					if Vector2i((m[0] / island.decor.CELL).floor()) == k + Vector2i(x, y):
						continue
					strays += 1
					bad += int(not island.decor.mats_in(Rect2(m[0] - Vector2.ONE, Vector2.ONE * 2.0)).has(m))
	check(strays > 0 and bad == 0, "spots that lie over the edge of their square are still found where they are (%d)" % strays)


# --- fighting ------------------------------------------------------------------

func _fighting() -> void:
	var want := {"": [[2, 5], [6, 10]], "branch": [[4, 6], [8, 12]], "stone": [[5, 7], [10, 14]], "flint_axe": [[8, 11], [16, 22]], "stone_axe": [[10, 14], [20, 28]]}
	for k in want:
		var wp: Dictionary = T.FIST if k == "" else T.WEAPONS[k]
		var label: String = wp.label
		for heavy in [false, true]:
			var lo := 999.0
			var hi := 0.0
			for i in 250:
				_reset()
				if k != "":
					ann.slots[0] = _item(k)
				ann.heavy = heavy
				w._resolve_strike(ann)
				lo = minf(lo, 100.0 - bob.hp)
				hi = maxf(hi, 100.0 - bob.hp)
			var r: Array = want[k][int(heavy)]
			check(lo == r[0] and hi == r[1], "%s, %s hit: %d to %d damage (%d to %d)" % [label, "heavy" if heavy else "quick", r[0], r[1], lo, hi])
	_reset()
	ann.slots[0] = _item("coconut")
	check(w._weapon(ann).label == "Fists", "with food selected you fight with your fists")

	check(T.WEAPONS.branch.reach < T.WEAPONS.stone_axe.reach, "the branch reaches less far than an axe")

	# the shield: 90 degrees, and you turn slowly behind it
	_reset()
	w._raise_guard(bob)
	bob.want_guard = true
	bob.guard_t = 1.0
	ann.pos = bob.pos + Vector2.from_angle(PI - deg_to_rad(40.0)) * 30.0
	w._land(ann, bob, 4.0, false)
	check(bob.hp == 100.0, "the shield stops a hit 40 degrees off")
	ann.pos = bob.pos + Vector2.from_angle(PI - deg_to_rad(55.0)) * 30.0
	w._land(ann, bob, 4.0, false)
	check(bob.hp == 96.0, "but not one 55 degrees off")
	check(w.guard_arc(bob) == 90.0, "the shield covers 90 degrees")
	_reset()
	w._raise_guard(bob)
	bob.want_guard = true
	w._set_aim(bob, Vector2(1, 0))   # turn right round
	_tick(bob, 0.5)
	var turned := rad_to_deg(absf(Vector2(-1, 0).angle_to(bob.aim)))
	check(absf(turned - T.GUARD_TURN * 0.5) < 4.0, "guarding, you turn slowly (%d degrees in half a second)" % turned)
	bob.want_guard = false
	_tick(bob, 0.02)
	check(bob.cs == "" and bob.aim.is_equal_approx(Vector2(1, 0)), "lowering the shield, you face where you point at once")
	w._set_aim(bob, Vector2(0, 1))
	check(bob.aim.is_equal_approx(Vector2(0, 1)), "without it you turn at once")

	# the time to be saved: 90, 60, 30, and 90 again after 10 calm minutes
	_reset()
	var times := []
	for i in 4:
		w._down(bob, ann)
		times.append(w.bleed_time(bob))
		ann.pos = bob.pos + Vector2(-30, 0)
		w._finish_downed(ann, "revive", {"name": "Bob"}, 0)
	check(times == [90.0, 60.0, 30.0, 30.0], "the time to be saved: %s" % str(times))
	ann.pos = bob.pos + Vector2(-30, 0)
	w._land(ann, bob, 4.0, false)
	check(bob.hp < T.REVIVE_HP, "no immunity after a revive")
	bob.calm_t = 0.0
	_tick(bob, T.BLEED_CALM - 1.0)
	w._down(bob, ann)
	check(w.bleed_time(bob) == 30.0, "not yet 10 minutes without a fight")
	bob.down = false
	bob.hp = 100.0
	bob.calm_t = T.BLEED_CALM - 0.01
	_tick(bob, 0.04)
	w._down(bob, ann)
	check(w.bleed_time(bob) == 90.0, "after 10 minutes without a fight it is 90 again")
	bob.down_t = 0.0
	_tick(bob, 89.0)
	check(w.S.players.has("Bob"), "still alive after 89 s")
