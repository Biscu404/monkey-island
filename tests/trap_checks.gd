extends RefCounted
## Tying up, rattle alarms, plank tiles, bridges and the islet prize. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const Bridge = preload("res://scripts/bridge.gd")
const Traps = preload("res://scripts/traps.gd")
const IslandMap = preload("res://scripts/island_map.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_traps.save"

var t
var w
var ann: Dictionary
var bob: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	w = _world()
	_tying()
	_alarms()
	_bridges()
	_islet()
	_saving()
	w.deck.clear()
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
	out.deck.clear()
	ann = out.S.players["Ann"]
	out._join_player(61, "Bob")
	bob = out.S.players["Bob"]
	bob.peer = 0   # nobody on the other end: nothing is sent
	return out


# --- helpers -------------------------------------------------------------------

func _item(kind: String):
	return w._new_item(kind)


func _reset() -> void:
	w.S.builds.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	w.S.alarms.clear()
	w.deck.clear()
	w.map.walls.clear()
	w.S.speed = 1.0
	w.set_ap(false, 6)
	for p in [ann, bob]:
		p.pos = w.map.test_ground
		p.down = false
		p.tied = 0.0
		p.tie_wait = 0.0
		p.act = ""
		p.cs = ""
		p.sel = 0
		p.slots = [null, null]
		p.input = Vector2.ZERO
	bob.pos = ann.pos + Vector2(30, 0)


func _e() -> void:
	w._on_cmd(1, "interact", 0)


## Do whatever Ann is doing, to the end.
func _done() -> void:
	w._finish(ann)


# --- tying up -------------------------------------------------------------------

func _tying() -> void:
	_reset()
	ann.slots = [_item("rope"), null]
	w._on_cmd(1, "interact", 0)
	check(ann.act != "tie", "rope does nothing to someone standing")
	_reset()
	ann.slots = [_item("rope"), null]
	bob.down = true
	bob.down_t = 5.0
	_e()
	check(ann.act == "tie", "rope on a knocked-down player starts tying them up")
	_done()
	check(Traps.tied(bob) and not bob.down and ann.slots[0] == null, "they are tied, no longer bleeding, and the rope is used up")
	var at: Vector2 = bob.pos
	bob.input = Vector2.RIGHT
	w._tick_player(bob, 0.5, 0.5)
	check(bob.pos == at, "a tied player can't walk")
	ann.slots = [null, null]
	w._on_cmd(1, "finish", 0)
	check(ann.act == "", "a tied player can't be finished off")
	w._on_cmd(1, "revive", 0)
	check(ann.act == "cut", "a friend can cut them loose")
	_done()
	check(not Traps.tied(bob) and bob.tie_wait > 0.0, "cut loose, and safe from rope for a while")
	_reset()
	bob.down = true
	bob.tie_wait = 10.0
	ann.slots = [_item("rope"), null]
	_e()
	_done()
	check(bob.down and ann.slots[0] != null, "someone just freed can't be tied again")
	_reset()
	bob.tied = T.TIE_SECS
	for i in int(T.TIE_SECS) - 2:
		w._tick_player(bob, 1.0, 1.0)
	check(Traps.tied(bob), "still tied just before 90 s")
	for i in 4:
		w._tick_player(bob, 1.0, 1.0)
	check(not Traps.tied(bob) and T.TIE_SECS <= 90.0, "the knots give by themselves after 90 s")
	_reset()
	bob.tied = 30.0
	bob.slots = [_item("can"), null]
	_e()
	check(ann.act == "rob", "a tied player can be robbed")


# --- rattle alarms ---------------------------------------------------------------

func _string(kind: String) -> Dictionary:
	var a: Vector2 = ann.pos + Vector2(40, -50)
	var b: Vector2 = ann.pos + Vector2(40, 50)
	w._on_build(1, kind, a, b)
	if w.S.builds.is_empty():
		return {}
	w._complete(w.S.builds[0])
	return w.S.alarms[0] if not w.S.alarms.is_empty() else {}


func _walk_through(p: Dictionary, e: Dictionary) -> void:
	w.clock += T.ALARM_AGAIN + 0.1
	Traps.walked(w, e.pos + Vector2(-20, 0), e.pos + Vector2(20, 0))


func _alarms() -> void:
	_reset()
	var e := _string("shell_alarm")
	check(not e.is_empty() and e.left == 1 and w.S.builds.is_empty(), "a shell alarm is strung between two points")
	_walk_through(bob, e)
	check(e.left == 0, "walking through rattles it")
	_walk_through(bob, e)
	check(e.left == 0, "with shells it rattles once and then has to be reset")
	ann.pos = e.pos + Vector2(-30, 0)
	_e()
	check(ann.act == "reset", "E sets it again")
	_done()
	check(e.left == 1, "set again")
	ann.slots = [_item("moss"), null]
	_e()
	check(ann.act == "muffle", "moss in your hand quiets it")
	_done()
	_walk_through(bob, e)
	check(e.quiet and e.left == 1 and ann.slots[0] == null, "a muffled alarm makes no sound")
	_reset()
	e = _string("can_alarm")
	for i in 6:
		_walk_through(bob, e)
	check(not e.is_empty() and e.left == 0 and Traps.rattles(e) == 4, "with empty cans it rattles 4 times")
	check(T.ALARMS.can.range > T.ALARMS.shell.range, "cans are louder")
	ann.pos = e.pos + Vector2(-20, 0)
	w._break(ann, w.break_target(ann))
	check(w.S.alarms.is_empty(), "it can be taken down")
	_reset()
	ann.slots = [_item("can"), null]
	w._on_cmd(1, "slot", 0)
	_done()
	check(w.S.ground.any(func(g): return g.item.type == "empty_can"), "eating beans leaves an empty can")


# --- plank tiles and bridges -------------------------------------------------------

## A dry square on the lake's west bank with at least 14 squares of water to its east.
func _bank() -> Vector2i:
	for y in range(52, 60):
		for x in range(66, 90):
			var c := Vector2i(x, y)
			if Bridge.wet(w.map, c) or not w.map.natural_ground(Bridge.centre(c)):
				continue
			var ok := true
			for i in range(1, 15):
				ok = ok and Bridge.wet(w.map, c + Vector2i(i, 0))
			if ok:
				return c
	return Vector2i.ZERO


func _can(kind: int, c: Vector2i) -> bool:
	return Bridge.place_error(w, kind, c) == ""


func _bridges() -> void:
	_reset()
	var bank := _bank()
	check(bank != Vector2i.ZERO, "found a bank to build from")
	var step := Vector2i.RIGHT
	var west := bank + Vector2i.LEFT
	w.deck[west] = Bridge.PLANK
	var bank_at := Bridge.centre(bank)
	check(_can(Bridge.PLANK, bank), "a plank tile on land is a floor")
	check(not _can(Bridge.PLANK, bank + step), "planks over water need a support on the bank first")
	w.deck[bank] = Bridge.PLANK
	check(w.map.move(bank_at, Vector2(T.WALL_SIZE, 0)).x < bank_at.x + T.WALL_SIZE / 2.0 + 0.1, "the lake can't be walked into")
	w.deck.erase(bank)
	check(_can(Bridge.SUPPORT, bank), "a support goes on the bank")
	Bridge.lay(w, bank, Bridge.SUPPORT)
	check(not _can(Bridge.SUPPORT, bank + step * 8), "a support can't float out on its own")
	var laid := 0
	for i in range(1, 9):
		if not _can(Bridge.PLANK, bank + step * i):
			break
		Bridge.lay(w, bank + step * i, Bridge.PLANK)
		laid += 1
	check(laid == T.BRIDGE_SPAN, "%d tiles at most before a support in the water (%d)" % [T.BRIDGE_SPAN, laid])
	var pier := bank + step * (laid + 1)
	check(_can(Bridge.SUPPORT, pier), "then a support goes in the water")
	Bridge.lay(w, pier, Bridge.SUPPORT)
	check(_can(Bridge.PLANK, pier + step), "and the bridge goes on")
	Bridge.lay(w, pier + step, Bridge.PLANK)
	# walking it
	var p := bank_at
	for i in 40:
		p = w.map.move(p, Vector2(T.WALL_SIZE / 4.0, 0))
	check(p.x > Bridge.centre(pier).x - 4.0, "you can walk out along it")
	# no way on or off except at a support on the bank
	var side := bank + step * 2 + Vector2i.UP
	check(Bridge.wet(w.map, side), "beside the bridge is water")
	check(Bridge.cell(w.map.move(Bridge.centre(bank + step * 2), Vector2(0, -T.WALL_SIZE))) == bank + step * 2, "you don't step off its side into the lake")
	# breaking
	check(Bridge.break_error(w, pier) != "", "a support can't go while tiles hang on it")
	var last := bank + step * (laid)
	check(Bridge.break_error(w, last) == "", "the end of a run held from both sides can go")
	ann.pos = Bridge.centre(last)
	check(Bridge.break_error(w, last) == "Someone is standing on it.", "never under somebody's feet")
	bob.pos = Bridge.centre(last + Vector2i.LEFT)
	ann.pos = bob.pos
	ann.aim = Vector2.RIGHT
	var target: Dictionary = w.break_target(ann)
	check(target.get("cell") == last, "X breaks the tile in front of you")
	w._on_cmd(1, "finish", 0)
	check(ann.act == "break" and ann.act_len >= T.TIME_BREAK_PLANK, "slowly")
	bob.pos = Bridge.centre(last)
	w._tick_player(ann, 0.1, 0.1)
	check(ann.act == "", "stops if somebody walks onto it")
	bob.pos = Bridge.centre(bank)
	w.S.ground.append({"id": 900, "pos": Bridge.centre(last), "item": _item("cutlass")})
	w._on_cmd(1, "finish", 0)
	_done()
	check(not w.deck.has(last) and w.S.ground.any(func(g): return g.id == 900 and g.pos == ann.pos), "broken, and what lay on it comes to you")
	# materials and the outline
	_reset()
	ann.pos = Bridge.centre(west)
	w._on_build(1, "bridge_support", Bridge.centre(bank))
	check(w.S.builds.size() == 1 and w.cost_of("bridge_support") == {"log": 4, "stone": 4, "rope": 2}, "a support costs 4 logs, 4 stones and 2 rope")
	check(w.cost_of("plank_tile") == {"plank": 2, "rope": 1}, "a tile costs 2 planks and 1 rope")
	w._complete(w.S.builds[0])
	check(w.S.builds.is_empty() and w.deck.get(bank) == Bridge.SUPPORT, "a finished support moves to the deck")
	check(bytes_to_var(w.snapshot().decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE)).has("deck") == false, "the deck stays out of the 20-a-second snapshot")


# --- the islet and its prize ------------------------------------------------------

func _islet() -> void:
	var big = IslandMap.get_map("big")
	var tip := Vector2(41383, 39000)
	while big.natural_ground(tip) and tip.y < 40000:
		tip.y += 4.0
	var water := 0.0
	var at := tip
	while big.is_water(at) and at.y < 41000:
		at.y += 4.0
		water += 4.0
	var tiles := water / T.WALL_SIZE
	check(tiles > 6.0 and tiles < 8.5, "the big island's islet is about 7 tiles off the shore (%.1f)" % tiles)
	var w3 = World.new()
	w3.setup(true, "Ann", false)
	w3.island_id = "small"
	w3.save_path = "user://selftest_prize.save"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(w3.save_path))
	t.root.add_child(w3)
	w3.set_physics_process(false)
	var prizes: Array = w3.S.ground.filter(func(g): return g.item.type == "cutlass")
	check(prizes.size() == 1 and w3.map.on_islet(prizes[0].pos), "one weapon lies on the islet")
	w3.S.ground.clear()
	w3._save()
	w3._load_save()
	w3._fresh_island()
	check(not w3.S.ground.any(func(g): return g.item.type == "cutlass"), "it is only ever made once")
	for text in T.ITEM_USE.values():
		check(not "islet" in text.to_lower() and not "cutlass" in text.to_lower(), "no hint mentions it: %s" % text)
	w3.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://selftest_prize.save"))


# --- saves ------------------------------------------------------------------------

func _saving() -> void:
	w.map.deck = w.deck   # the other test world shares the island's map
	_reset()
	var bank := _bank()
	Bridge.lay(w, bank, Bridge.SUPPORT)
	var e := _string("shell_alarm")
	w._save()
	w.deck.clear()
	w._load_save()
	w.deck = w.S.deck
	w.map.deck = w.deck
	check(w.S.deck.get(bank) == Bridge.SUPPORT and w.S.alarms.size() == 1 and w.S.alarms[0].a == e.a, "bridges and alarms are saved")
	w.S.erase("deck")
	w.S.erase("alarms")
	w.S.erase("prize_made")
	w._save()
	w._load_save()
	check(w.S.deck is Dictionary and w.S.alarms is Array, "a save from before them loads")
