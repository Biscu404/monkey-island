extends RefCounted
## The first playtest's fixes: building progress, one branch and one stone, the build range, short prompts and dry
## grass on the small island. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const Art = preload("res://scripts/art.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_feedback.save"

var t
var w
var ann: Dictionary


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
	ann = w.S.players["Ann"]
	_progress()
	_prompts()
	_range()
	_dry_grass()
	_old_save()
	_hover()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _reset() -> void:
	w.S.builds.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	ann.pos = w.map.test_ground
	ann.slots = [null, null]
	ann.sel = 0
	ann.act = ""
	ann.stash = 0
	w.points["Ann"] = 40


func _place(kind: String, off := Vector2(50, 0)) -> Dictionary:
	var n: int = w.S.builds.size()
	w._on_build(1, kind, ann.pos + off)
	return w.S.builds[-1] if w.S.builds.size() > n else {}


func _add(b: Dictionary, material: String) -> void:
	ann.slots = [{"type": material, "born": w.S.time}, null]
	ann.pos = b.pos + Vector2(-40, 0)
	w._on_cmd(1, "interact", 0)
	w._finish(ann)


func _progress() -> void:
	for kind in T.BUILDS:
		var wanted := {}
		for part in Art.BUILD_PARTS[kind]:
			wanted[part[0]] = maxi(wanted.get(part[0], 0), part[1])
			check(ResourceLoader.exists("res://art/builds/%s_part_%s_%d.png" % [kind, part[0], part[1]]), "%s has a picture for %s %d" % [kind, part[0], part[1]])
		check(wanted == T.BUILDS[kind].cost or wanted == T.PRICES_B.get(kind), "%s has one picture per material it costs" % kind)
		check(ResourceLoader.exists("res://art/builds/%s_outline.png" % kind), "%s has an outline picture" % kind)

	_reset()
	var b := _place("campfire")
	check(w.build_parts(b).is_empty(), "a new outline has nothing filled in")
	check(w.missing_text(b) == "branch 0/2 · stone 0/2 · dry grass 0/1", "it lists all it needs: " + w.missing_text(b))
	_add(b, "stone")
	check(w.build_parts(b) == ["campfire_part_stone_1"], "one stone fills half the ring")
	check(w.missing_text(b) == "branch 0/2 · stone 1/2 · dry grass 0/1", "and counts it: " + w.missing_text(b))
	_add(b, "branch")
	_add(b, "stone")
	check(w.build_parts(b) == ["campfire_part_stone_1", "campfire_part_stone_2", "campfire_part_branch_1"], "branches colour the logs")
	check(w.missing_text(b) == "branch 1/2 · dry grass 0/1", "what is complete leaves the count")
	check(w.count_target(b.pos + Vector2(60, 0)).get("id", -1) == b.id, "standing close shows the count")
	check(w.count_target(b.pos + Vector2(T.BUILD_COUNT_RANGE + 5.0, 0)).is_empty(), "standing far doesn't")
	# what another player is sent is enough to draw the same thing
	var seen: Dictionary = bytes_to_var(var_to_bytes(w.S))
	check(w.build_parts(seen.builds[0]) == w.build_parts(b), "every player gets the same progress")


func _prompts() -> void:
	_reset()
	var b := _place("campfire")
	ann.pos = b.pos + Vector2(-30, 0)
	w.my_name = "Ann"
	ann.slots = [{"type": "stone", "born": 0.0}, null]
	check(w._hint(ann) == "E: add stone", "outline prompt: " + w._hint(ann))
	ann.slots = [null, null]
	check(w._hint(ann) == "X: remove blueprint", "empty-handed at your own outline: " + w._hint(ann))
	b.done = true
	b.fuel = 12.0 * 3600.0
	ann.slots = [{"type": "fish", "born": w.S.time}, null]
	check(w._hint(ann) == "E: cook fish", "fire prompt: " + w._hint(ann))
	ann.slots = [{"type": "branch", "born": 0.0}, null]
	check(w._hint(ann) == "E: add branch (12 h of wood)", "feeding prompt: " + w._hint(ann))
	ann.act = "eat"
	check(w._hint(ann) == "", "no prompt while you are busy")
	ann.act = ""


func _range() -> void:
	check(is_equal_approx(T.BUILD_REACH, 90.0 * 1.5), "you can build one and a half times as far as before")
	_reset()
	check(w.place_error(ann, "campfire", ann.pos + Vector2(T.BUILD_REACH - 2.0, 0)) == "", "just inside the range is fine")
	check(w.place_error(ann, "campfire", ann.pos + Vector2(T.BUILD_REACH + 2.0, 0)) != "", "just outside it is too far")


func _dry_grass() -> void:
	var placed: Array = w.map.D.mat_spots.filter(func(s): return s[0] == "dry_grass")
	for s in placed:
		var found: Array = w.spots_near(s[1], 3.0)
		check(w.map.walkable(s[1]) and w.map.decor.ground_at(s[1]) == "sand" and found.size() == 1 and found[0].item == "dry_grass",
			"a dry grass tuft on the sand at %s" % s[1])
	var close := 0
	for s in w.spots_near(w.map.spawns[0], 900.0):
		close += int(s.item == "dry_grass" and s.ready)
	check(close >= 5, "the small island's beach has plenty of dry grass near the spawn (%d)" % close)


func _old_save() -> void:
	_reset()
	var old_stick := {"type": "stick", "born": 0.0}
	var old_rock := {"type": "rock", "born": 0.0}
	ann.slots = [old_stick.duplicate(), old_rock.duplicate()]
	w.S.ground.append({"id": 900, "pos": ann.pos, "item": old_stick.duplicate()})
	w.S.stashes.append({"id": 901, "pos": ann.pos, "owner": "Ann", "items": [old_rock.duplicate()]})
	w._save()
	w._load_or_new()
	ann = w.S.players["Ann"]
	check(ann.slots[0].type == "branch" and ann.slots[1].type == "stone", "an old save's stick and rock in hand become branch and stone")
	check(w.S.ground.any(func(g): return g.item.type == "branch") and w.S.stashes[0].items[0].type == "stone", "on the ground and in stashes too")
	check(not T.ITEMS.has("stick") and not T.ITEMS.has("rock") and not T.WEAPONS.has("stick") and not T.WEAPONS.has("rock"), "the old stick and rock are gone")
	var br: Dictionary = T.WEAPONS.branch
	var st: Dictionary = T.WEAPONS.stone
	check([br.reach, br.arc, br.wind, br.recover] == [66.0, 70.0, 0.40, 0.40], "a branch swings like the old stick, a little shorter")
	check([st.reach, st.arc, st.wind, st.recover] == [40.0, 90.0, 0.65, 0.60], "a stone swings like the old rock")


## Hovering opens a stash only where you could already see into it: standing next to it.
func _hover() -> void:
	_reset()
	var at: Vector2 = ann.pos + Vector2(40, 0)
	w.S.stashes.append({"id": 900, "pos": at, "owner": "Ann", "items": []})
	var on := at + Vector2(0, -10)
	check(w.hover_stash(ann.pos, on).get("id", 0) == 900, "the mouse on a stash beside you opens it")
	check(w.hover_stash(ann.pos, at + Vector2(200, 0)).is_empty(), "the mouse away from it does not")
	check(w.hover_stash(at + Vector2(T.INTERACT_RANGE + 5.0, 0), on).is_empty(), "nor can you look into it from further off")
