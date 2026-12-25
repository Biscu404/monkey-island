extends RefCounted
## Mining rocks with a pickaxe: sizes, paying at the end, two on a big one, growing back, saving.
## Run by selftest.gd, on the small test island, with rocks put there by the test.

const World = preload("res://scripts/world.gd")
const Felling = preload("res://scripts/felling.gd")
const Mining = preload("res://scripts/mining.gd")
const Craft = preload("res://scripts/craft.gd")
const A = preload("res://scripts/decor_art.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_rock.save"

var t          # the self-test (check)
var w
var ann: Dictionary
var bob: Dictionary
var at: Vector2
var rocks: Array = []   # the foot of every rock the test has put down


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
	w.S.players["Bob"].peer = 0
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	at = w.map.test_ground
	_sizes()
	_paying()
	_two_on_a_big_one()
	_wear()
	_broken_and_back()
	_saving()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


## A rock of this size on open ground, as if it had grown there.
func _rock(size: String, where := Vector2.ZERO) -> Vector2i:
	var idx: int = {"small": 0, "medium": 1, "big": 2}[size]
	var foot: Vector2 = at + where
	var key := Vector2i(foot)
	var d: Dictionary = w.map.decor.cell(w.map.decor._cell_of(foot))
	if not key in rocks:
		var rock: Dictionary = w.map.decor._rock_of([foot, A.ROCKS[idx], "rock"])
		d.bits.append([foot, A.ROCKS[idx], "rock"])
		d.rocks.append([rock.mid, rock.rx, rock.ry, key])
		rocks.append(key)
	return key


func _reset(tool := "stone_pickaxe") -> void:
	for key in w.S.broken.keys():
		w.clear_broken(key)
	for key in rocks:   # one test's rocks are gone for the next
		var d: Dictionary = w.map.decor.cell(w.map.decor._cell_of(Vector2(key)))
		d.bits = d.bits.filter(func(b): return Vector2i(b[0]) != key)
		d.rocks = d.rocks.filter(func(r): return r[3] != key)
	rocks.clear()
	w.S.mines.clear()
	w.S.chips.clear()
	w.S.ground.clear()
	w.S.builds.clear()
	w.S.fx.clear()
	w.map.walls.clear()
	w.set_ap(true, 6)
	for p in [ann, bob]:
		p.act = ""
		p.cs = ""
		p.slots = [w._new_item(tool), null]
		p.sel = 0
		p.asleep = false
		p.down = false
		p.hp = 100.0
		p.fought = 0.0
		p.input = Vector2.ZERO
		p.erase("dbg")
		p.pos = at + Vector2(0, 300)
		w.points[p.name] = 20


func _swing(p: Dictionary, key: Vector2i, n := 1, side := -1.0) -> void:
	for i in n:
		var rock: Dictionary = w.map.decor.rock_at(key)
		p.pos = rock.mid + Vector2(side * (rock.rx + 24.0), 0)
		p.aim = Vector2(-side, 0)
		p.swing_item = w._held_type(p)
		p.heavy = false
		w._resolve_strike(p)
		p.pos = at + Vector2(0, 300)


func _on_ground(kind: String) -> int:
	return w.S.ground.filter(func(g): return g.item.type == kind).size()


func _gone(key: Vector2i) -> bool:
	return w.S.broken.has(key)


func _sizes() -> void:
	_reset("flint_pickaxe")
	var small := _rock("small")
	_swing(ann, small, 2)
	check(not _gone(small) and _on_ground("stone") == 0 and Mining.cracks(w.S)[small][0][1] == 2, "a small rock cracks before it breaks")
	_swing(ann, small)
	check(_gone(small) and _on_ground("stone") == 2 and _on_ground("flint") == 0 and w.points.Ann == 20, "3 swings break a small rock: 2 stones, no flint, free")
	check(ann.slots[0].uses == T.TOOLS.flint_pickaxe.uses - 1, "a broken rock takes 1 from the pickaxe")

	_reset("flint_pickaxe")
	var medium := _rock("medium")
	w.S.fx.clear()
	_swing(ann, medium, 8)
	check(not _gone(medium) and w.S.mines.is_empty() and w.S.fx.any(func(f): return f.kind == "bounce"), "the flint pickaxe bounces off a medium rock")

	_reset()
	medium = _rock("medium")
	_swing(ann, medium, 5)
	check(not _gone(medium) and w.points.Ann == 20, "a medium rock takes no points while it is being mined")
	_swing(ann, medium)
	check(_gone(medium) and _on_ground("stone") == 4 and _on_ground("flint") <= 1 and w.points.Ann == 19, "6 swings break a medium rock: 4 stones, 1 point")
	var reach: bool = w.S.ground.all(func(g): return Felling._free(w, g.pos) and Felling._reached(w, Vector2(medium), g.pos))
	check(reach, "every stone lies where it can be walked to")

	for tool in ["stone_axe", "flint_axe"]:
		_reset(tool)
		var rock := _rock("small")
		_swing(ann, rock, 6)
		check(not _gone(rock) and w.S.mines.is_empty(), "an axe does not mine (%s)" % tool)
	for id in ["flint_pickaxe", "stone_pickaxe"]:
		check(not T.TOOLS[id].has("cut") and T.WEAPONS.has(id) and T.RECIPES.any(func(r): return r.id == id), "%s is made, fights and does not cut" % id)
	check("stone_pickaxe" in Craft.table_ids() and "flint_pickaxe" in T.WHEEL[0].ids, "one is made at the table, one on the ground")


func _paying() -> void:
	_reset()
	var medium := _rock("medium")
	w.points.Ann = 0
	_swing(ann, medium)
	check(w.S.mines.is_empty(), "with no points the first swing does nothing")
	w.points.Ann = 1
	_swing(ann, medium, 3)
	w.points.Ann = 0
	_swing(ann, medium)
	check(Mining.total(w.S.mines[medium]) == 3, "points spent halfway: the next swing bounces")

	_reset()
	medium = _rock("medium")
	_swing(bob, medium)
	_swing(ann, medium, 5)
	check(_gone(medium) and w.points.Ann == 19 and w.points.Bob == 20 and bob.slots[0].uses == T.TOOLS.stone_pickaxe.uses, "one stray swing costs nothing, points or wear")

	_reset()
	medium = _rock("medium")
	_swing(ann, medium, 4)
	Mining.tick(w, T.CUT_HEAL_SECS + 1.0)
	check(w.S.mines.is_empty() and w.points.Ann == 20 and not _gone(medium), "a rock left alone closes up and nobody has paid")


func _two_on_a_big_one() -> void:
	_reset()
	var big := _rock("big")
	_swing(ann, big, 8)
	w.S.fx.clear()
	_swing(ann, big, 3)
	check(not _gone(big) and Mining.total(w.S.mines[big]) == 8 and w.S.fx.any(func(f): return f.kind == "bounce"), "one survivor gets half way through a big rock")
	_swing(bob, big, 8, 1.0)
	check(_gone(big) and w.points.Ann == 19 and w.points.Bob == 19, "a second one finishes it, later is fine, and both pay")
	check(_on_ground("stone") == 10 and _on_ground("flint") <= 1, "a big rock gives 10 stones")
	check(ann.slots[0].uses == T.TOOLS.stone_pickaxe.uses - 1 and bob.slots[0].uses == T.TOOLS.stone_pickaxe.uses - 1, "both pickaxes wear")


func _wear() -> void:
	_reset("flint_pickaxe")
	for i in T.TOOLS.flint_pickaxe.uses:
		check(ann.slots[0] != null, "the flint pickaxe lasts to rock %d" % (i + 1))
		var key := _rock("small", Vector2(0, -20))
		_swing(ann, key, 3)
		w.clear_broken(key)
		w.S.ground.clear()
	check(ann.slots[0] == null, "the flint pickaxe breaks after 8 small rocks")


func _broken_and_back() -> void:
	_reset()
	var medium := _rock("medium")
	var mid: Vector2 = w.map.decor.rock_at(medium).mid
	check(w.map.decor.blocked(mid), "a rock blocks")
	_swing(ann, medium, 6)
	check(not w.map.decor.blocked(mid), "a broken rock can be walked over")
	w.S.ground.clear()
	for p in [ann, bob]:
		p.pos = mid + Vector2(3000, 0)
	w.S.time += T.ROCK_DAYS * T.DAY - 10.0
	Mining.grow(w)
	check(_gone(medium), "not back before 3 days")
	w.S.time += 20.0
	ann.pos = mid + Vector2(500, 0)
	Mining.grow(w)
	check(_gone(medium), "not back while somebody awake is near")
	ann.pos = mid
	ann.asleep = true
	Mining.grow(w)
	check(_gone(medium), "never back on top of a sleeper")
	ann.pos = mid + Vector2(500, 0)
	Mining.grow(w)
	check(not _gone(medium) and w.map.decor.blocked(mid), "then it is back and blocks again")


func _saving() -> void:
	_reset()
	var medium := _rock("medium")
	_swing(ann, medium, 6)
	w.cl_broken(w.S.broken.duplicate())
	check(w.broken.has(medium), "someone who joins is told which rocks are gone")
	w._save()
	w.S.broken.clear()
	w._load_save()
	check(w.S.broken.has(medium) and w.S.mines.is_empty(), "broken rocks survive a save and load")
