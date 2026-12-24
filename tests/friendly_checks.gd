extends RefCounted
## Friendly play, part 1: collapsing from hunger or thirst, being saved with food or water, and calling for help.
## Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const Traps = preload("res://scripts/traps.gd")
const Debug = preload("res://scripts/debug.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_friendly.save"

var t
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
	w.set_physics_process(false)
	ann = w.S.players["Ann"]
	w._join_player(61, "Bob")
	bob = w.S.players["Bob"]
	bob.peer = 0   # nobody on the other end: nothing is sent
	_collapsing()
	_saving_someone()
	_eating_your_own()
	_rope_and_robbing()
	_calling()
	_leaving()
	_old_save()
	_debug_tools()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


# --- helpers -------------------------------------------------------------------

## Both awake, close together, empty handed and well fed.
func _reset() -> void:
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	ann.pos = w.map.test_ground
	bob.pos = ann.pos + Vector2(30, 0)
	w.S.ground.clear()
	for p in [ann, bob]:
		p.merge(w._combat_defaults(), true)
		p.asleep = false
		p.act = ""
		p.input = Vector2.ZERO
		p.hp = 100.0
		p.hunger = 100.0
		p.thirst = 100.0
		p["tied"] = 0.0
		p["tie_wait"] = 0.0
		for i in p.slots.size():
			p.slots[i] = null
	w.sounds.marks.clear()
	w.sounds.own.clear()
	w.sounds.recent.clear()


## The host's steps for these two, `secs` long.
func _wait(secs: float, who: Array = []) -> void:
	for n in int(ceil(secs / 0.1)):
		for p in (who if not who.is_empty() else [ann, bob]):
			if w.S.players.has(p.name):
				w._tick_player(p, 0.1, 0.1)
		w.sounds.tick(0.1)


## Out of food and water with the last of the health about to go.
func _starve(p: Dictionary) -> void:
	p.hunger = 0.0
	p.thirst = 0.0
	p.hp = 0.001
	w._tick_player(p, 0.1, 1.0)


func _hold(p: Dictionary, kind: String, slot := 0) -> void:
	p.slots[slot] = w._new_item(kind)
	p.sel = slot


func _peer(p: Dictionary) -> int:
	return 1 if p.name == "Ann" else 61


func _cmd(p: Dictionary, cmd: String, arg := 0) -> void:
	w._on_cmd(_peer(p), cmd, arg)


func _count(kind: String) -> int:
	var n: int = w.S.ground.filter(func(g): return g.item.type == kind).size()
	for p in w.S.players.values():
		n += p.slots.filter(func(it): return it != null and it.type == kind).size()
	return n


# --- tests ---------------------------------------------------------------------

func _collapsing() -> void:
	_reset()
	_starve(bob)
	check(w.S.players.has("Bob") and bob.down and bob.down_cause == "starving" and bob.hp == 0.0, "starving at 0 health knocks you down")
	check(w.bleed_time(bob) == 180.0 and bob.downs == 0, "180 s to be saved, and it is not counted as a fight knockdown")
	for want in [90.0, 45.0, 45.0]:
		w._stand(bob)
		_starve(bob)
		check(w.bleed_time(bob) == want, "again the same day: %d s" % int(want))
	w._stand(bob)
	w.S.time += T.DAY + 1.0
	_starve(bob)
	check(w.bleed_time(bob) == 180.0, "a game day later it is 180 s again")

	_reset()
	w._down(bob, ann)
	check(w.bleed_time(bob) == T.BLEED_OUT[0] and bob.down_cause == "", "a fight knockdown keeps its own times")

	_reset()
	bob.asleep = true
	bob.hunger = 0.0
	bob.thirst = 0.0
	bob.hp = 0.001
	_wait(5.0, [bob])
	check(w.S.players.has("Bob") and not bob.down, "sleepers never collapse")

	_reset()
	_starve(bob)
	bob.down_t = 179.0
	_wait(0.5, [bob])
	check(w.S.players.has("Bob"), "still alive before the time is up")
	_wait(1.0, [bob])
	check(not w.S.players.has("Bob") and w.S.corpses.back().name == "Bob", "nobody came: death, as before")
	w.respawn_at.clear()
	w._join_player(61, "Bob")
	bob = w.S.players["Bob"]
	bob.peer = 0


func _saving_someone() -> void:
	_reset()
	_starve(bob)
	_cmd(ann, "revive")
	check(ann.act == "", "empty hands save nobody who is starving")
	_hold(ann, "stone")
	_cmd(ann, "revive")
	check(ann.act == "" and ann.slots[0] != null, "nor does a stone")
	_hold(ann, "berries")
	_cmd(ann, "revive")
	check(ann.act == "revive" and ann.act_len == 4.0, "holding food, C saves in 4 s")
	_wait(4.2)
	check(not bob.down and bob.down_cause == "" and bob.hp >= 15.0 and bob.hp < 16.0, "they stand up with 15 health")
	check(bob.hunger >= 14.9 and bob.thirst >= 14.9, "and at least 15 in both bars")
	check(ann.slots[0] == null and ann.hunger > 99.0, "the food is used up, on them")

	_reset()
	_starve(bob)
	_hold(ann, "can")
	_cmd(ann, "revive")
	_wait(4.2)
	check(not bob.down and bob.hunger > 30.0 and _count("can") == 0 and _count("empty_can") == 1, "a can feeds them fully and leaves the empty can")
	_reset()
	_starve(bob)
	_hold(ann, "half_coconut")
	_cmd(ann, "revive")
	_wait(4.2)
	check(not bob.down and ann.slots[0] != null and ann.slots[0].type == "shell" and _count("husk") == 1, "half a coconut leaves the shell and husk")

	_reset()
	_starve(bob)
	_hold(ann, "berries")
	_cmd(ann, "revive")
	_wait(2.0)
	ann.sel = 1
	_wait(2.2)
	check(bob.down and _count("berries") == 1, "switching away from the food: not saved, nothing lost")

	_reset()
	_starve(bob)
	bob.down_t = w.bleed_time(bob) - T.REVIVE_TIME - 0.3
	_hold(ann, "berries")
	_cmd(ann, "revive")
	_wait(4.1, [ann, bob])
	check(w.S.players.has("Bob") and not bob.down, "saved at the last second")

	_reset()
	w._down(bob, ann)
	_cmd(ann, "revive")
	_wait(4.2)
	check(not bob.down and bob.hp >= T.REVIVE_HP, "a fight knockdown is revived with empty hands, as before")


func _eating_your_own() -> void:
	_reset()
	_starve(bob)
	bob.slots[1] = w._new_item("berries")
	bob.sel = 0
	_cmd(bob, "slot", 1)
	check(bob.sel == 1 and bob.act == "", "a starving survivor can select a slot")
	_cmd(bob, "slot", 1)
	check(bob.act == "eat", "and eat what they carry")
	_wait(T.TIME_EAT + 0.2, [bob])
	check(not bob.down and bob.hp >= 15.0 and bob.hunger >= 14.9 and bob.thirst >= 14.9 and bob.slots[1] == null, "eating it stands them up")

	_reset()
	_starve(bob)
	_hold(bob, "stone")
	_cmd(bob, "slot", 0)
	check(bob.act == "" and bob.down, "a stone is no meal")

	_reset()
	w._down(bob, ann)
	_hold(bob, "berries")
	_cmd(bob, "slot", 0)
	check(bob.act == "" and _count("berries") == 1, "knocked down in a fight you still can't eat")

	_reset()
	_starve(bob)
	_hold(bob, "berries")
	_cmd(bob, "slot", 0)
	_cmd(ann, "interact")
	_wait(T.TIME_ROB + 0.2)
	_wait(T.TIME_EAT)
	check(bob.down and _count("berries") == 1 and ann.slots.any(func(it): return it != null and it.type == "berries"), "robbed mid-bite: still down, one berry bunch, with the robber")

	_reset()
	_starve(bob)
	_hold(bob, "berries")
	_cmd(bob, "drop")
	_cmd(bob, "give")
	check(bob.slots[0] != null and bob.act == "", "nothing else works while down")


func _rope_and_robbing() -> void:
	_reset()
	_starve(bob)
	_hold(ann, "rope")
	_cmd(ann, "interact")
	check(ann.act != "tie", "the starving aren't tied up")
	Traps.tie(w, ann, bob, 0)
	check(bob.down and ann.slots[0] != null, "and the rope isn't spent")

	_reset()
	bob["tied"] = T.TIE_SECS
	_starve(bob)
	check(bob.down and not Traps.tied(bob), "collapsing while tied: no longer tied, so they can be fed")

	_reset()
	_starve(bob)
	_cmd(ann, "finish")
	_wait(T.FINISH_TIME + 0.2)
	check(not w.S.players.has("Bob"), "finishing off works on the starving too")
	w.respawn_at.clear()
	w._join_player(61, "Bob")
	bob = w.S.players["Bob"]
	bob.peer = 0


func _calling() -> void:
	_reset()
	_starve(bob)
	_cmd(bob, "revive")
	check(w.sounds.marks.size() == 1 and w.sounds.marks[0].k == "help" and bob.hand > 0.0, "C while down calls for help, with a raised hand")
	check(not w.sounds.marks[0].has("name"), "no name in the call")
	var born: float = w.sounds.marks[0].born
	w.sounds.marks.clear()
	_wait(2.0)
	_cmd(bob, "revive")
	check(w.sounds.marks.is_empty(), "not again within 5 s")
	_wait(3.2)
	check(bob.hand <= 0.0, "the hand comes down")
	_cmd(bob, "revive")
	check(w.sounds.marks.size() == 1 and w.sounds.marks[0].born >= born, "and calls again after 5 s")

	_reset()
	w._down(bob, ann)
	_cmd(bob, "revive")
	check(w.sounds.marks.size() == 1 and w.sounds.marks[0].k == "help", "knocked down in a fight can call too")

	_reset()
	_cmd(bob, "revive")
	check(w.sounds.marks.is_empty() and bob.hand == 0.0, "standing, C calls nobody")

	_reset()
	bob.pos = ann.pos + Vector2(2001, 0)
	_starve(bob)
	w.sounds.marks.clear()
	_cmd(bob, "revive")
	check(w.sounds.marks.is_empty(), "the call carries 2,000, no further")


func _leaving() -> void:
	_reset()
	_starve(bob)
	_hold(ann, "berries")
	_cmd(ann, "revive")
	_wait(2.0)
	w.peer_names[62] = "Ann"
	w._on_peer_disconnected(62)
	_wait(3.0)
	check(bob.down and _count("berries") == 1, "the saver leaves half way: still down, the food still theirs")
	ann.asleep = false
	ann.peer = 1

	_reset()
	_starve(bob)
	w.peer_names[61] = "Bob"
	w._on_peer_disconnected(61)
	_wait(1.0, [bob])
	check(bob.asleep and bob.down and bob.down_t > 0.5, "leaving doesn't stop the clock")
	_hold(ann, "berries")
	_cmd(ann, "revive")
	_wait(4.2)
	check(not bob.down and bob.asleep, "and they can still be saved while gone")


func _old_save() -> void:
	_reset()
	for k in ["down_cause", "starve_downs", "starve_at", "hand"]:
		bob.erase(k)
	w._save()
	w._load_save()
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	check(bob.down_cause == "" and bob.starve_downs == 0 and bob.hand == 0.0, "an older save loads with the new fields filled in")
	ann.asleep = false
	ann.peer = 1
	bob.asleep = false

	_reset()
	_starve(bob)
	w._save()
	w._load_save()
	bob = w.S.players["Bob"]
	check(bob.down and bob.down_cause == "starving" and w.bleed_time(bob) == 180.0, "a collapse survives a restart")
	ann = w.S.players["Ann"]
	ann.asleep = false
	ann.peer = 1


func _debug_tools() -> void:
	_reset()
	Debug.run(w, ann, "starve", null)
	check(ann.down and ann.down_cause == "starving", "F1: starve me")
	Debug.run(w, ann, "need", ["health", true])
	check(not ann.down and ann.down_cause == "", "F1: filling health stands you up")

	_reset()
	bob.asleep = true
	Debug.run(w, ann, "dummy_starve", null)
	var d: Dictionary = w.S.players.get(Debug.DUMMY, {})
	check(not d.is_empty() and d.down and d.down_cause == "starving", "F1: the test survivor collapses")
	_hold(ann, "berries")
	ann.pos = d.pos
	_cmd(ann, "revive")
	_wait(4.2, [ann, d])
	check(not d.down, "and can be saved with food")

	_reset()
	bob.asleep = true
	Debug.run(w, ann, "dummy_mode", "save")
	d = w.S.players[Debug.DUMMY]
	d.pos = ann.pos + Vector2(120, 0)
	Debug.run(w, ann, "starve", null)
	_wait(10.0, [ann, d])
	check(not ann.down and ann.hp >= 15.0, "F1: the test survivor walks over and saves you")
	Debug.remove_dummies(w)
