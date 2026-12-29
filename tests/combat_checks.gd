extends RefCounted
## The flint knife, the flint spear and throwing (scripts/shots.gd). Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const Shots = preload("res://scripts/shots.gd")
const Craft = preload("res://scripts/craft.gd")
const Sk = preload("res://scripts/skills.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_combat.save"

var t
var w
var ann: Dictionary
var bob: Dictionary
var at: Vector2


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	w = _world()
	_numbers()
	_knife()
	_knife_jobs()
	_spear()
	_spear_fishing()
	_throwing()
	_throw_stops()
	_throw_items()
	_charge_moves()
	_heavy_time()
	_saving()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _world():
	var out = World.new()
	out.setup(true, "Ann", false)
	out.island_id = "small"
	out.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(out)
	out.set_physics_process(false)
	ann = out.S.players["Ann"]
	out._join_player(61, "Bob")
	bob = out.S.players["Bob"]
	bob.peer = 0   # nobody on the other end: nothing is sent
	return out


# --- helpers -------------------------------------------------------------------

## This island's clock, run forward `sec` seconds (selftest's own sim() runs another world).
func _sim(sec: float) -> void:
	var done := 0.0
	while done < sec:
		w._simulate(0.02)
		done += 0.02

## Both survivors fresh on open ground, Bob `gap` units east of Ann, facing each other.
func _reset(gap := 80.0) -> void:
	w.S.builds.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	w.S.shots.clear()
	w.map.walls.clear()
	w.S.speed = 1.0
	w.set_ap(false, 6)
	at = w.map.test_ground
	for p in [ann, bob]:
		var d: Dictionary = w._combat_defaults()
		for k in d:
			p[k] = d[k]
		p.hp = 100.0
		p.hunger = 100.0
		p.thirst = 100.0
		p.hurt = 0.0
		p.swing = 0.0
		p.tied = 0.0
		p.act = ""
		p.input = Vector2.ZERO
		p.slots = [null, null]
		p.asleep = false
		p.xp = {}   # skill and Survival levels change times and stamina: start from none
		p["sxp"] = 0
	ann.pos = at
	bob.pos = at + Vector2(gap, 0)
	_face(ann, Vector2.RIGHT)
	_face(bob, Vector2.LEFT)


func _face(p: Dictionary, dir: Vector2) -> void:
	p.aim = dir
	p.want_aim = dir


func _give(p: Dictionary, kind: String) -> void:
	p.slots[0] = w._new_item(kind)
	p.sel = 0


## A tap: press and let go at once, then time for the swing to land.
func _tap(p: Dictionary) -> void:
	w._press_strike(p)
	p.want_strike = false


func _throw(target: Vector2, secs := 1.5) -> void:
	w._on_throw(1, target)
	_sim(secs)


func _lying(kind: String) -> Array:
	return w.S.ground.filter(func(g): return g.item.type == kind)


func _count(kind: String) -> int:
	var n: int = _lying(kind).size() + w.S.shots.filter(func(s): return s.item.type == kind).size()
	for p in w.S.players.values():
		n += p.slots.filter(func(it): return it != null and it.type == kind).size()
	return n


# --- the weapons ----------------------------------------------------------------

func _numbers() -> void:
	var k: Dictionary = T.WEAPONS.flint_knife
	check(k.reach == 34.0 and k.arc == 90.0 and k.wind == 0.22 and k.recover == 0.28 and k.quick == [4, 6] and k.heavy == [9, 13], "knife: the dials")
	var s: Dictionary = T.WEAPONS.flint_spear
	check(s.reach == 74.0 and s.arc == 35.0 and s.wind == 0.50 and s.recover == 0.50 and s.quick == [7, 10] and s.heavy == [13, 18], "spear: the dials")
	check(T.TOOLS.flint_knife.uses == 40 and T.TOOLS.flint_spear.uses == 25, "knife 40 uses, spear 25")
	check(Craft.parts(w, "flint_knife") == {"flint": 1, "fibre": 1} and Craft.parts(w, "flint_spear") == {"branch": 2, "flint": 1, "fibre": 1}, "what they are made of")
	check(Craft.points(w, "flint_knife") == 1 and Craft.points(w, "flint_spear") == 1, "making a weapon costs a point")
	check(T.WHEEL.any(func(g): return g.name == "Fight" and g.ids == ["flint_knife", "flint_spear"]), "a Fight group on the wheel")


func _knife() -> void:
	_reset(30.0)
	_give(ann, "flint_knife")
	_tap(ann)
	check(is_equal_approx(ann.stam, T.STAM_MAX - 8.0), "a knife strike costs 8 stamina")
	_sim(0.3)
	check(t.hurt_by(bob, [4, 6]), "a knife quick hit from the front does 4-6")
	var all := true
	for i in 20:
		_reset(30.0)
		_give(ann, "flint_knife")
		_face(bob, Vector2.RIGHT)
		_tap(ann)
		_sim(0.3)
		all = all and t.hurt_by(bob, [8, 12])
	check(all, "a knife quick hit from behind does 8-12")
	_reset(30.0)
	_give(ann, "flint_axe")
	_face(bob, Vector2.RIGHT)
	_tap(ann)
	_sim(0.6)
	check(t.hurt_by(bob, [8, 9], T.BACK_MULT), "other weapons still do x1.5 from behind")


func _knife_jobs() -> void:
	_reset()
	_give(ann, "flint_knife")
	var spot := {}
	for s in w.spots_near(ann.pos, 3000.0):
		if s.ready and s.item in T.KNIFE_PICKS:
			spot = s
			break
	if spot.is_empty():
		w.S.picked.clear()
		for s in w.spots_near(ann.pos, 3000.0):
			if s.ready and s.item in T.KNIFE_PICKS:
				spot = s
				break
	check(not spot.is_empty(), "there is something a knife cuts faster")
	if spot.is_empty():
		return
	ann.pos = spot.pos
	w._on_cmd(1, "interact", {"kind": "spot", "key": spot.key})
	check(ann.act == "gather" and is_equal_approx(ann.act_len, T.MATERIALS[spot.item].secs * 0.5), "a knife halves the time to pick %s" % spot.item)
	_sim(ann.act_len + 0.1)
	check(ann.slots[0] != null and ann.slots[0].uses == 39, "and that job wears the knife once")
	_reset(30.0)
	_give(ann, "flint_knife")
	bob.tied = 60.0
	w._on_cmd(1, "revive", 0)
	check(ann.act == "cut" and is_equal_approx(ann.act_len, T.TIME_CUT * 0.5), "a knife halves the time to cut someone loose")
	_sim(ann.act_len + 0.1)
	check(bob.tied == 0.0 and ann.slots[0].uses == 39, "which wears it once too")
	ann.slots[0].uses = 1
	bob.tied = 60.0
	bob.tie_wait = 0.0
	w._on_cmd(1, "revive", 0)
	_sim(T.TIME_CUT)
	check(ann.slots[0] == null, "after its last job it breaks")


func _spear() -> void:
	_reset(68.0)
	_give(ann, "flint_spear")
	_tap(ann)
	_sim(0.6)
	check(t.hurt_by(bob, [7, 10]), "a spear hits what stands ahead at 68")
	_reset(68.0)
	_give(ann, "flint_spear")
	bob.pos = ann.pos + Vector2.from_angle(deg_to_rad(45)) * 68.0
	_tap(ann)
	_sim(0.6)
	check(bob.hp == 100.0, "and misses someone 45 degrees to the side at 68")


func _spear_fishing() -> void:
	_reset()
	var spot: Dictionary = w.map.thing("fish", 0)
	ann.pos = spot.stand
	bob.pos = spot.stand + Vector2(0, 200)
	_give(ann, "flint_spear")
	w.S.stock[spot.key] = w.stock_cap(spot.key)   # a full spot: more than that is clamped down
	var caught := 0
	var before: float = w.S.stock[spot.key]
	var casts := 0
	for i in 10:
		ann.slots[1] = null
		w._on_cmd(1, "interact", {})
		if ann.act != "fish":
			break
		casts += 1
		ann.act_t = ann.act_len
		_sim(0.05)
		caught += int(ann.slots[1] != null)
	check(casts == 10, "E fishes with a spear, no rod")
	check(ann.slots[0].uses == 15, "one use of the spear for every try")
	check((before - w.S.stock[spot.key] > 0.5) == (caught > 0), "spear fish come out of the same stock")
	check(T.SPEAR_FISH_CHANCE == 0.35, "35% a try")


# --- throwing ---------------------------------------------------------------------

func _throwing() -> void:
	_reset(150.0)
	_give(ann, "flint_spear")
	w._on_throw(1, bob.pos)
	check(ann.cs == "throw" and is_equal_approx(ann.stam, T.STAM_MAX - 10.0), "a throw winds up and costs 10 stamina")
	_sim(0.3)
	check(ann.slots[0] != null and bob.hp == 100.0, "nothing leaves the hand before the wind-up is over")
	_sim(1.0)
	check(t.hurt_by(bob, [12, 16]), "a thrown spear hits for 12-16")
	check(ann.slots[0] == null and _count("flint_spear") == 1 and _lying("flint_spear").size() == 1, "and lies on the ground, once")
	check(_lying("flint_spear")[0].item.uses == 24, "the throw wore it once")
	check(_lying("flint_spear")[0].pos.distance_to(bob.pos) < 60.0, "it dropped where it hit")

	_reset(150.0)
	_give(ann, "stone")
	w._raise_guard(bob)
	bob.want_guard = true
	bob.guard_t = 5.0
	_throw(bob.pos)
	check(bob.hp == 100.0 and _lying("stone").size() == 1, "a guard blocks a throw")

	_reset(150.0)
	_give(ann, "flint_knife")
	w._on_throw(1, bob.pos)
	_sim(T.THROW_WIND)
	bob.want_guard = true
	w._raise_guard(bob)
	var parried := false
	for i in 40:
		_sim(0.02)
		parried = parried or w.S.fx.any(func(f): return f.kind == "parry")
	check(parried and bob.hp == 100.0 and ann.cs != "stagger", "a parried throw does not stagger the thrower")

	_reset(150.0)
	_give(ann, "flint_spear")
	w._on_throw(1, bob.pos)
	var stepped := false
	for i in 60:
		_sim(0.02)
		if not stepped and not w.S.shots.is_empty() and w.S.shots[0].pos.distance_to(bob.pos) < 40.0:
			bob.cs = "step"
			bob.cs_t = 0.0
			bob.cs_len = T.STEP_TIME
			bob.step_dir = Vector2.ZERO
			stepped = true
	check(stepped and bob.hp == 100.0 and _count("flint_spear") == 1, "a step dodges a throw")

	_reset(150.0)
	_give(ann, "flint_spear")
	_face(bob, Vector2.RIGHT)
	_throw(bob.pos)
	check(t.hurt_by(bob, [12, 16], T.BACK_MULT), "a throw in the back does x1.5")

	_reset(150.0)
	_give(ann, "flint_spear")
	bob.hp = 1.0
	_throw(bob.pos)
	check(bob.down and bob.down_by == "Ann", "the thrower is the one who did it")

	_reset(150.0)
	_give(ann, "stone")
	var x: float = bob.pos.x
	_throw(bob.pos)
	check(is_equal_approx(bob.pos.x - x, T.KNOCKBACK / 3.0), "a throw pushes a third as far")

	_reset(150.0)
	_give(ann, "stone_axe")
	_throw(bob.pos)
	check(t.hurt_by(bob, [5, 7]), "a thrown axe does half its quick damage")

	_reset(150.0)
	_give(ann, "berries")
	_throw(bob.pos)
	check(bob.hp == 100.0 and _count("berries") == 1, "what is no weapon does no harm")


func _throw_stops() -> void:
	_reset(400.0)
	_give(ann, "branch")
	_throw(ann.pos + Vector2(1000, 0))
	check(_lying("branch").size() == 1 and absf(_lying("branch")[0].pos.x - ann.pos.x - T.THROW_RANGE) < 2.0, "it flies 260 units at most")

	_reset(200.0)
	_give(ann, "flint_spear")
	var cell := Vector2i(((at + Vector2(90, 0)) / T.WALL_SIZE).floor())
	for dy in [-1, 0, 1]:
		w.map.walls[cell + Vector2i(0, dy)] = true
	_throw(bob.pos)
	check(bob.hp == 100.0 and _lying("flint_spear").size() == 1 and _lying("flint_spear")[0].pos.x < at.x + 90.0, "a wall stops a throw")

	_reset(500.0)
	_give(ann, "stone")
	var wet := Vector2.INF
	var stand := Vector2.INF
	for y in range(1500, 2000, 10):
		for x in range(2000, 3200, 40):
			var q: Vector2 = Vector2(x, y) * w.map.scale
			var from: Vector2 = q + Vector2(0, 200)
			if w.map.is_water(q) and w.map.walkable(from) and not w.map.decor.blocked(from.lerp(q, 0.5)):
				wet = q
				stand = from
				break
		if wet.is_finite():
			break
	check(wet.is_finite(), "found a shore to throw from")
	if wet.is_finite():
		ann.pos = stand
		_throw(wet)
		var g := _lying("stone")
		check(g.size() == 1 and w.map.walkable(g[0].pos) and not w.map.is_water(g[0].pos), "what would sink washes up on the shore")


func _throw_items() -> void:
	_reset(500.0)
	_give(ann, "stone")
	w._on_throw(1, ann.pos + Vector2(200, 0))
	_sim(T.THROW_WIND + 0.1)
	check(w.S.shots.size() == 1 and ann.slots[0] == null and _count("stone") == 1, "in mid-flight it is in the air and nowhere else")
	ann.asleep = true
	_sim(1.0)
	check(_count("stone") == 1 and _lying("stone").size() == 1, "it lands even when the thrower has left")

	_reset(500.0)
	_give(ann, "stone")
	w._on_throw(1, ann.pos + Vector2(200, 0))
	ann.slots[0] = null   # robbed or dropped during the wind-up
	_sim(1.0)
	check(w.S.shots.is_empty() and _count("stone") == 0, "nothing flies if it left the hand")

	_reset(500.0)
	_give(ann, "stone")
	ann.tied = 30.0
	w._on_throw(1, ann.pos + Vector2(200, 0))
	check(ann.cs != "throw", "no throwing while tied")
	ann.tied = 0.0
	w._raise_guard(ann)
	w._on_throw(1, ann.pos + Vector2(200, 0))
	check(ann.cs != "throw", "no throwing while guarding")

	_reset(500.0)
	_give(ann, "flint_knife")
	ann.slots[0].uses = 1
	_throw(ann.pos + Vector2(150, 0))
	check(_count("flint_knife") == 0, "a knife on its last job breaks when it lands")

	_reset(500.0)
	_give(ann, "torch_lit")
	_throw(ann.pos + Vector2(150, 0))
	var torch := _lying("torch_lit")
	check(torch.size() == 1 and torch[0].item.left < T.TORCH_SECS and torch[0].item.left > T.TORCH_SECS - 3.0, "a burning torch lies there, still burning")

	_reset(500.0)
	_give(ann, "shell_water")
	var fire := {"id": w.S.next_id, "kind": "campfire", "pos": ann.pos + Vector2(150, 0), "done": true, "out": false, "fuel": 100000.0, "owner": "Ann", "need": {}}
	w.S.next_id += 1
	w.S.builds.append(fire)
	_throw(fire.pos)
	check(fire.out and _count("shell_water") == 0, "a thrown shell of water puts out a campfire and is used up")


func _saving() -> void:
	_reset(500.0)
	_give(ann, "flint_spear")
	w._on_throw(1, ann.pos + Vector2(200, 0))
	_sim(T.THROW_WIND + 0.1)
	w._save()
	w.S = {}
	w._load_save()
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	check(w.S.shots.is_empty() and _lying("flint_spear").size() == 1, "saved in mid-flight, it lies on the ground after loading")
	w.S.erase("shots")
	w._save()
	w.S = {}
	w._load_save()
	check(w.S.has("shots"), "an old save gets the new fields")


## The heavy charges sooner with the Fighting level: 1.8 s for a beginner, 1.2 s one below the top, 0.9 s at the top.
func _heavy_time() -> void:
	var top: int = T.COMBAT_BAR_MAX
	check(is_equal_approx(Sk.heavy_hold(0), 1.8) and is_equal_approx(Sk.heavy_hold(top - 1), 1.2)
		and is_equal_approx(Sk.heavy_hold(top), 0.9), "heavy charge: 1.8 s, 1.2 s, 0.9 s")
	for lv in top:
		check(Sk.heavy_hold(lv + 1) < Sk.heavy_hold(lv) and Sk.heavy_hold(lv) <= T.HEAVY_HOLD, "each Fighting level charges sooner: %d" % (lv + 1))
	for bar in ["melee", "ranged"]:   # the Fighting level is the higher bar
		_reset()
		var before: Dictionary = ann.get("xp", {})
		ann.xp = {bar: Sk.xp_for_level(top)}
		w._press_strike(ann)
		_sim(T.HEAVY_HOLD_MASTER - 0.05)
		check(not ann.heavy and ann.heavy_hold == T.HEAVY_HOLD_MASTER, "a %s master is not charged just before 0.9 s" % bar)
		_sim(0.1)
		check(ann.heavy, "and is charged at 0.9 s")
		ann.xp = before


## Dash while charging (not once it is heavy), and right click to drop an attack for the shield.
func _charge_moves() -> void:
	_reset()
	w._press_strike(ann)
	_sim(0.6)
	var stam: float = ann.stam
	ann.input = Vector2.UP
	w._on_cmd(1, "step", 0)
	ann.input = Vector2.ZERO
	w._set_aim(ann, Vector2.DOWN)
	check(ann.cs == "step" and w.charging(ann) and ann.stam < stam and ann.aim.angle_to(Vector2.DOWN) > 1.0,
		"space mid-charge dashes and keeps the attack, without a free spin")
	_sim(T.STEP_TIME + 0.02)
	check(ann.cs == "wind" and ann.cs_t > 0.8 and not ann.heavy, "the dash counts toward the charge")
	_sim(T.HEAVY_HOLD - ann.cs_t + 0.05)
	check(ann.heavy, "and it still charges into a heavy")
	w._on_cmd(1, "step", 0)
	check(ann.cs == "wind" and ann.buf == "step", "no dash once it is heavy")

	_reset(20.0)   # a tap, then a dash: the hit lands when the dash ends
	_tap(ann)
	ann.input = Vector2.UP
	w._on_cmd(1, "step", 0)
	ann.input = Vector2.ZERO
	ann.pos = at + Vector2(0, T.STEP_DIST)
	_sim(T.STEP_TIME + 0.06)
	check(ann.cs == "recover" and bob.hp < 100.0, "a tap carried through a dash still swings")

	for heavy in [false, true]:
		_reset(20.0)
		w._press_strike(ann)
		_sim(T.HEAVY_HOLD + 0.05 if heavy else 0.1)
		stam = ann.stam
		w._on_cmd(1, "guard_down", 0)
		check(ann.cs == "guard" and not ann.heavy and ann.stam == stam and bob.hp == 100.0,
			"right click turns a %s wind-up into a guard; the stamina stays spent" % ("heavy" if heavy else "light"))
		_sim(T.HEAVY_MAX_HOLD)
		check(bob.hp == 100.0, "and the dropped attack never lands")

	_reset(20.0)   # a released heavy, a moment before it lands
	w._press_strike(ann)
	_sim(T.HEAVY_HOLD + 0.05)
	ann.want_strike = false
	_sim(0.1)
	w._on_cmd(1, "guard_down", 0)
	_sim(1.0)
	check(ann.cs == "guard" and bob.hp == 100.0, "a released heavy can still be called off")

	_reset()
	w._press_strike(ann)
	_sim(0.1)
	w._on_cmd(1, "step", 0)
	w._on_cmd(1, "guard_down", 0)
	_sim(T.STEP_TIME + T.STEP_RECOVER + 0.05)
	check(ann.cs == "guard", "right click during a mid-charge dash: the shield comes up after it")

	_reset(150.0)
	_give(ann, "stone")
	w._on_throw(1, bob.pos)
	_sim(0.1)
	w._on_cmd(1, "guard_down", 0)
	_sim(1.0)
	check(ann.cs == "guard" and ann.slots[0] != null and bob.hp == 100.0, "right click calls off a throw; the item stays in hand")

	_reset(20.0)   # a hit still breaks a charge carried through a dash
	w._press_strike(ann)
	w._on_cmd(1, "step", 0)
	ann.cs_t = T.STEP_IFRAMES
	ann.pos = at
	_tap(bob)
	bob.cs_t = bob.cs_len
	w._tick_combat(bob, 0.001)
	check(ann.cs == "stagger" and not w.charging(ann), "a hit after the dodge window breaks a dashing charge")
