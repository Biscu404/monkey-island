extends RefCounted
## The debug menu's rules: what each switch does, who may use it, and that switching everything off
## gives back the normal game. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Debug = preload("res://scripts/debug.gd")

const SAVE := "user://selftest_debug.save"

var t          # the self-test (check)
var w
var ann: Dictionary   # the host
var bob: Dictionary   # a normal player


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func sim(sec: float) -> void:
	for i in roundi(sec / 0.02):
		w._simulate(0.02)


func dbg(what: String, arg: Variant = null) -> void:
	w._on_debug(1, what, arg)


func _reset_people() -> void:
	for p in [ann, bob]:
		p.pos = w.map.test_ground
		p.input = Vector2.ZERO
		p.act = ""
		p.cs = ""
		p.hp = 100.0
		p.stam = T.STAM_MAX
		p.hunger = 70.0
		p.thirst = 70.0
		p.slots = [null, null]
		p.sel = 0
		p.down = false
		p.asleep = false
	bob.pos = w.map.test_ground + Vector2(24, 0)
	bob.aim = Vector2(-1, 0)
	ann.aim = Vector2(1, 0)


func run(selftest) -> void:
	t = selftest
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "small"
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(w)
	w.set_physics_process(false)
	w._join_player(62, "Bob")
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	bob.peer = 0
	_not_for_players()
	_player_mode()
	_grey_boxes()
	_granting()
	_boulders()
	_player()
	_items()
	_world()
	_all_off()
	_saving()
	_reset()
	_leaving()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


const EVERY := [["mode", true], ["god", true], ["ap", true], ["walk", 10], ["slots", 10], ["nohunger", true], ["nothirst", true], ["noclip", true], ["free", true],
	["need", ["food", false]], ["give", ["log", 10]], ["remove_build", null], ["time", 600.0], ["pause", true],
	["hour", 23], ["spots", false], ["dummy", true], ["reset", null], ["all_off", null], ["grant", ["Ann", true]]]


func _not_for_players() -> void:
	_reset_people()
	var before := var_to_str(w.S)
	for c in EVERY:
		w._on_debug(62, c[0], c[1])
	check(var_to_str(w.S) == before, "debug: a normal player can't use any of it")
	dbg("mode", true)
	before = var_to_str(w.S)
	dbg("nonsense", true)
	dbg("give", ["stick", 1])
	dbg("give", "log")
	dbg("walk", 70)
	dbg("time", 5000.0)
	dbg("need", ["luck", true])
	check(var_to_str(w.S) == before, "debug: nonsense from the host changes nothing either")


## The game starts in player mode: the host is refused like anyone else until they switch admin mode on.
func _player_mode() -> void:
	dbg("mode", false)
	_reset_people()
	w.points["Ann"] = 10
	var before := var_to_str(w.S)
	for c in EVERY:
		if c[0] != "mode":
			dbg(c[0], c[1])
	w._on_teleport(1, w.map.test_ground + Vector2(200, 0))
	w._on_cmd(1, "tp", 1)
	w._on_cmd(1, "speed", 1)
	w._on_cmd(1, "ap_give", 0)
	w._on_cmd(1, "ap_zero", 0)
	check(var_to_str(w.S) == before and w.points["Ann"] == 10, "mode: in player mode no testing key or button does anything")
	dbg("mode", "yes")
	check(not ann.get("admin_mode", false), "mode: nonsense doesn't switch it on")

	dbg("mode", true)
	check(ann.admin_mode and not bob.get("admin_mode", false), "mode: admin mode is yours alone")
	w._on_teleport(1, ann.pos + Vector2(100, 0))
	check(ann.pos != w.map.test_ground, "mode: and then you can teleport")

	_reset_people()
	w.S.ground.clear()
	for c in [["god", true], ["ap", true], ["walk", 10], ["slots", 10], ["nohunger", true], ["nothirst", true], ["noclip", true], ["free", true], ["pause", true], ["dummy", true], ["give", ["log", 1]]]:
		dbg(c[0], c[1])
	dbg("mode", false)
	check(not Debug.active(w.S, ann) and not ann.has("dbg") and not w.S.has("paused") and not w.S.players.has(Debug.DUMMY) and ann.slots.size() == T.HAND_SLOTS, "mode: player mode switches running cheats off")
	check(ann.slots[0] != null and ann.slots[0].type == "log", "mode: what you gave yourself stays")
	dbg("mode", true)


## The F1 switch for the grey boxes: off to begin with; on, the edge marks may use the room they took.
func _grey_boxes() -> void:
	var size := Vector2(1280, 720)
	var with: int = w._hud_boxes(size).size()
	check(not w.hide_boxes and with >= 3, "boxes: they are there to begin with")
	w.hide_boxes = true
	check(w._hud_boxes(size).size() == 2 and w._debug_y() < 100.0, "boxes: hidden, only the slots and your admin sign are kept clear")
	w.hide_boxes = false


## An owner makes others admins and takes it back; a made admin can't pass it on.
func _granting() -> void:
	dbg("grant", ["Bob", true])
	check(not w._is_admin("Bob", 62), "grant: not to a name with no key to tie it to")
	w.keys["Bob"] = "bobs-key"
	dbg("grant", ["Bob", true])
	check(w._is_admin("Bob", 62) and not w._is_owner("Bob", 62), "grant: the owner makes Bob an admin, not an owner")
	w._on_debug(62, "mode", true)
	w._on_debug(62, "grant", ["Ann", false])
	w._on_debug(62, "grant", ["Cara", true])
	check(bob.admin_mode and w.S.granted == ["Bob"], "grant: an admin can switch admin mode on but can't make admins")
	dbg("grant", ["Bob", false])
	check(not w._is_admin("Bob", 62) and not bob.get("admin_mode", false), "grant: taken back, and admin mode goes off")
	w.keys.erase("Bob")


## Boulders stop you; one you are already inside lets you walk out.
func _boulders() -> void:
	var rock := []
	for y in 4:
		for x in 4:
			var found: Array = w.map.decor.cell(Vector2i((w.map.test_ground / w.map.decor.CELL).floor()) + Vector2i(x - 2, y - 2)).get("rocks", [])
			if rock.is_empty() and not found.is_empty():
				rock = found[0]
	check(not rock.is_empty() and not w.map.walkable(rock[0]) and w.map.walkable(rock[0], rock[0]) and w.map.decor.in_rock(rock[0]), "boulders: you can't walk in, and can walk out")


func _player() -> void:
	_reset_people()
	dbg("god", true)
	dbg("nohunger", true)
	dbg("nothirst", true)
	w._on_cmd(62, "strike_down", 0)
	w._on_cmd(62, "strike_up", 0)
	sim(0.5)
	check(ann.hp == 100.0, "debug: can't be hurt")
	w.S.speed = 600.0
	sim(5.0)
	check(ann.hunger == 70.0 and ann.thirst == 70.0 and bob.hunger < 70.0, "debug: no hunger or thirst, others still get hungry")
	w.S.speed = 60.0
	dbg("god", false)
	dbg("nohunger", false)
	w.S.speed = 600.0
	sim(5.0)
	check(ann.hunger < 70.0 and ann.thirst == 70.0, "debug: no thirst works on its own")
	w.S.speed = 60.0
	dbg("nothirst", false)

	_reset_people()
	w.points["Ann"] = 0
	dbg("ap", true)
	w._on_build(1, "campfire", ann.pos + Vector2(60, 0))
	check(w.S.builds.size() == 1 and w.points["Ann"] == 0, "debug: endless points pay for nothing")
	w.S.builds.clear()
	dbg("ap", false)
	w._on_build(1, "campfire", ann.pos + Vector2(60, 0))
	check(w.S.builds.is_empty(), "debug: with it off, no points means no outline")

	_reset_people()
	dbg("walk", 5)
	ann.input = Vector2(1, 0)
	var from: Vector2 = ann.pos
	sim(0.2)
	check(absf(ann.pos.x - from.x - T.MOVE_SPEED * 5.0 * 0.2) < 2.0, "debug: walking speed x5")
	dbg("walk", 1)

	_reset_people()
	dbg("slots", 5)
	check(ann.slots.size() == 5 and bob.slots.size() == 2, "debug: five item slots from the slider")
	dbg("slots", 10)
	check(ann.slots.size() == 10 and bob.slots.size() == 2, "debug: ten item slots, for you only")
	w._on_cmd(1, "slot", 9)
	check(ann.sel == 9, "debug: the tenth slot can be selected")
	ann.slots[1] = {"type": "can", "born": w.S.time}
	ann.slots[5] = {"type": "log", "born": w.S.time}
	ann.slots[9] = {"type": "rope", "born": w.S.time}
	var on_ground: int = w.S.ground.size()
	dbg("slots", 2)
	check(ann.slots.size() == 2 and ann.slots[1].type == "can" and ann.sel < 2 and w.S.ground.size() == on_ground + 2, "debug: back to two slots, the extras drop")

	_reset_people()
	var wet := Vector2(2650, 1800) * float(w.map.scale)   # the middle of the test lake
	check(not w.map.walkable(wet), "debug: the lake is not somewhere to stand")
	dbg("noclip", true)
	ann.pos = wet
	ann.input = Vector2(1, 0)
	sim(0.1)
	check(ann.pos.x > wet.x and not w.map.walkable(ann.pos), "debug: walk through water")
	ann.input = Vector2.ZERO
	dbg("noclip", false)
	check(w.map.walkable(ann.pos), "debug: switching it off puts you back on land")

	_reset_people()
	for kind in ["food", "water", "health"]:
		dbg("need", [kind, false])
	check(ann.hunger == 0.0 and ann.thirst == 0.0 and ann.hp == 1.0, "debug: empty food, water and health (health stops at 1)")
	for kind in ["food", "water", "health"]:
		dbg("need", [kind, true])
	check(ann.hunger == 100.0 and ann.thirst == 100.0 and ann.hp == 100.0, "debug: fill them")


func _items() -> void:
	_reset_people()
	w.S.ground.clear()
	dbg("give", ["stone_axe", 1])
	check(ann.slots[0].type == "stone_axe" and ann.slots[0].uses == T.TOOLS.stone_axe.uses, "debug: give a tool, ready to use")
	dbg("give", ["log", 10])
	check(ann.slots[1].type == "log" and w.S.ground.size() == 9, "debug: what doesn't fit lands at your feet")
	check(Debug.item_list().size() == T.ITEMS.size() and Debug.item_list().all(func(k): return T.ITEMS.has(k)) and not Debug.item_list().has("stick") and not Debug.item_list().has("rock"), "debug: the list is every item in the game, no stick or rock")
	check(Debug.places(w.map).any(func(p): return p.pos.distance_to(w.map.wreck) < 80.0), "debug: the wreck is in the list of places")

	_reset_people()
	w.S.ground.clear()
	w.S.builds.clear()
	w.S.stashes.clear()
	ann.stash = 0
	dbg("free", true)
	w.points["Ann"] = 0
	w._on_build(1, "campfire", ann.pos + Vector2(70, 0))
	check(w.S.builds.size() == 1 and w.S.builds[0].done, "debug: free building finishes a campfire at once")
	w._on_build(1, "leaf_stash", ann.pos + Vector2(-90, 0))
	check(w.S.stashes.size() == 1, "debug: a stash too")
	dbg("free", false)

	w.S.stashes[0].items.append({"type": "can", "born": 0.0})
	w.S.ground.clear()
	ann.pos = w.S.stashes[0].pos + Vector2(20, 0)
	dbg("remove_build")
	check(w.S.stashes.is_empty() and w.S.builds.size() == 1 and w.S.ground.size() == 1, "debug: remove the closest build (a stash's things drop)")
	ann.pos = w.S.builds[0].pos
	dbg("remove_build")
	check(w.S.builds.is_empty(), "debug: and the next one")


func _world() -> void:
	_reset_people()
	dbg("time", 1.5)
	check(w.S.speed == 1.5, "debug: time speed x1.5")
	dbg("pause", true)
	var at: float = w.S.time
	sim(1.0)
	check(w.S.time == at and ann.hunger == 70.0, "debug: pause stops the world clock")
	dbg("pause", false)
	sim(1.0)
	check(w.S.time > at, "debug: and it goes on")
	dbg("time", 60.0)
	for h in [8, 12, 18, 23]:
		at = w.S.time
		dbg("hour", h)
		check(w.S.time > at and w.S.time - at <= T.DAY and is_equal_approx(fmod(w.S.time, T.DAY), h * 3600.0), "debug: jump forward to %02d:00" % h)

	dbg("spots", false)
	check(w.food_held() == 0.0 and w._wreck_left() == 0, "debug: empty all food spots and the wreck")
	check(w.S.stock.values().all(func(v): return v == 0.0), "debug: water too")
	var spot: Array = w.map.decor.mats_in(Rect2(w.map.test_ground - Vector2(900, 900), Vector2(1800, 1800)))
	check(not spot.is_empty() and not w._spot_ready(Vector2i(spot[0][0]), 0.0, 1.0, spot[0][1]), "debug: and material spots")
	dbg("spots", true)
	check(w.food_held() > 0.0 and w._wreck_left() > 0 and w._spot_ready(Vector2i(spot[0][0]), 0.0, 1.0, spot[0][1]), "debug: refill them all")

	_reset_people()
	bob.asleep = true
	dbg("dummy", true)
	var d: Dictionary = w.S.players.get(Debug.DUMMY, {})
	check(not d.is_empty() and not d.asleep and w.map.walkable(d.pos), "debug: a test survivor stands by you")
	var stood: Vector2 = d.pos
	sim(2.0)
	check(d.pos == stood and d.hunger == 70.0, "debug: it stands still and never starves")
	ann.pos = stood + Vector2(-24, 0)
	ann.aim = Vector2(1, 0)
	w._on_cmd(1, "strike_down", 0)
	w._on_cmd(1, "strike_up", 0)
	sim(0.5)
	check(d.hp < 100.0, "debug: you can hit it")
	ann.cs = ""
	ann.pos = d.pos + Vector2(-20, 0)
	ann.slots = [{"type": "can", "born": w.S.time}, null]
	w._on_cmd(1, "give", 0)
	sim(T.TIME_GIVE + 0.1)
	check(ann.slots[0] == null and d.slots.any(func(it): return it != null and it.type == "can"), "debug: give it things")
	w._down(d, ann)
	sim(1.0)
	ann.slots = [null, null]
	ann.pos = d.pos + Vector2(-20, 0)
	w._on_cmd(1, "interact", 0)
	sim(T.TIME_ROB + 0.1)
	check(ann.slots[0] != null, "debug: rob it")
	var corpses: int = w.S.corpses.size()
	w._die(d, "test")
	check(not w.S.players.has(Debug.DUMMY) and w.S.corpses.size() == corpses and not w.S.legacy.has(Debug.DUMMY) and not w.points.has(Debug.DUMMY), "debug: a dead test survivor leaves no record")
	dbg("dummy", true)
	dbg("dummy", false)
	check(not w.S.players.has(Debug.DUMMY), "debug: remove it")


func _all_off() -> void:
	_reset_people()
	check(not Debug.active(w.S, ann), "debug: no sign when nothing is on")
	for c in [["god", true], ["ap", true], ["walk", 10], ["slots", 10], ["nohunger", true], ["nothirst", true], ["noclip", true], ["free", true], ["pause", true], ["dummy", true]]:
		dbg("all_off")
		dbg(c[0], c[1])
		check(Debug.active(w.S, ann), "debug: the sign shows with %s on" % c[0])
	for c in [["god", true], ["ap", true], ["walk", 10], ["slots", 10], ["nohunger", true], ["nothirst", true], ["noclip", true], ["free", true], ["pause", true]]:
		dbg(c[0], c[1])
	dbg("all_off")
	check(not Debug.active(w.S, ann) and ann.slots.size() == T.HAND_SLOTS and not ann.has("dbg") and not w.S.has("paused") and not w.S.players.has(Debug.DUMMY), "debug: one button turns it all off")
	_reset_people()
	w.points["Ann"] = 10
	w._on_build(1, "campfire", ann.pos + Vector2(60, 0))
	check(w.points["Ann"] == 8 and not w.S.builds[0].done, "debug: afterwards building costs and needs materials again")
	w.S.builds.clear()
	ann.input = Vector2(1, 0)
	var from: Vector2 = ann.pos
	sim(0.2)
	check(absf(ann.pos.x - from.x - T.MOVE_SPEED * 0.2) < 1.0, "debug: and walking is normal again")


func _saving() -> void:
	_reset_people()
	for c in [["god", true], ["slots", 10], ["nohunger", true], ["nothirst", true], ["pause", true], ["dummy", true]]:
		dbg(c[0], c[1])
	ann.slots[7] = {"type": "rope", "born": w.S.time}
	w._save()
	w._load_or_new()
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	check(not ann.has("dbg") and ann.slots.size() == 2 and not w.S.has("paused") and not w.S.players.has(Debug.DUMMY), "debug: no cheat survives a restart")
	check(w.S.ground.any(func(g): return g.item.type == "rope"), "debug: what was in the extra slots is on the ground")
	ann.asleep = false
	ann.peer = 1
	dbg("mode", true)
	dbg("god", true)
	w.peer_names[63] = "Bob"
	w.admins = ["Bob"]
	w.keys["Bob"] = "k"
	bob.asleep = false
	bob.peer = 63
	w._on_debug(63, "mode", true)
	w._on_debug(63, "god", true)
	check(bob.dbg.god, "debug: a named admin can use it")
	w._on_peer_disconnected(63)
	check(not bob.has("dbg"), "debug: leaving switches your cheats off")
	dbg("all_off")
	w.admins = []


## Admin mode ends when you leave or the island restarts, and island-wide cheats end with the last admin.
func _leaving() -> void:
	_reset_people()
	dbg("mode", true)
	w.peer_names[63] = "Bob"
	w.admins = ["Bob"]
	w.keys["Bob"] = "k"
	bob = w.S.players["Bob"]
	bob.asleep = false
	bob.peer = 63
	w._on_debug(63, "mode", true)
	dbg("pause", true)
	dbg("mode", false)
	check(w.S.get("paused", false), "mode: another admin still in admin mode keeps the clock paused")
	w._on_peer_disconnected(63)
	check(not bob.get("admin_mode", false) and not w.S.has("paused"), "mode: the last admin leaving ends admin mode and the pause")
	w._join_player(63, "Bob", "k")
	check(not bob.get("admin_mode", false), "mode: you come back in player mode")
	dbg("mode", true)
	w._save()
	w._load_or_new()
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	check(not ann.get("admin_mode", false), "mode: a restarted island starts in player mode")
	w.admins = []


func _reset() -> void:
	_reset_people()
	w.S.builds.append({"id": 999, "kind": "campfire", "pos": ann.pos, "owner": "Ann", "need": {}, "done": true, "fuel": 100.0, "out": false})
	w.S.time += T.DAY * 3.0
	ann.xp = {"fishing": 500}
	w.points["Ann"] = 3
	var next_id: int = w.S.next_id
	dbg("mode", true)
	dbg("reset")
	ann = w.S.players["Ann"]
	check(ann.admin_mode, "mode: resetting the test island keeps you in admin mode")
	check(w.S.builds.is_empty() and w.S.time < T.DAY and ann.xp.is_empty() and w.points["Ann"] == T.AP_START and ann.slots == [null, null], "debug: reset gives a fresh island")
	check(w.S.players.size() == w.peer_names.size() and w.S.players.has("Ann") and w.S.next_id >= next_id and w.S.island == "small", "debug: with you on it")
	w.dedicated = true
	w.admins = ["Ann"]
	w.keys["Ann"] = "k"
	w.S.time += T.DAY * 3.0
	dbg("reset")
	check(w.S.time > T.DAY * 3.0, "debug: the online island can't be reset from the menu")
	w.dedicated = false
	w.admins = []
