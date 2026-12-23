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
