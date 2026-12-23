extends RefCounted
## The debug menu's rules (F1). The host runs these, after checking that the sender is the host or an admin
## (world._on_debug). A survivor's own switches are in p.dbg; the island's are S.paused and the test survivor.
## Nothing here outlives a restart or a disconnect.

const T = preload("res://scripts/tune.gd")

const DUMMY := "Test survivor"
const DUMMY_COLOR := Color("9aa0a6")


## Every item in the game, straight from the dials, so a new one shows up in the menu by itself.
static func item_list() -> Array:
	return T.ITEMS.keys()


## Places worth jumping to: [{name, pos}], worked out from the island's own list of things.
static func places(map) -> Array:
	var out: Array = []
	var seen := {}
	var add := func(nm: String, pos: Vector2):
		if nm != "" and not seen.has(nm):
			seen[nm] = true
			out.append({"name": nm, "pos": pos})
	for th in map.usable:
		add.call("%s (%s)" % [th.get("name", th.use), String(th.use)], th.stand)
	for i in map.spawns.size():
		add.call("Beach %d" % (i + 1), map.spawns[i])
	for a in map.area_points:
		add.call(a.name, a.pos)
	for a in map.areas:
		add.call(a.name, a.rect.get_center())
	return out


static func on(p: Dictionary, key: String) -> bool:
	return bool(p.get("dbg", {}).get(key, false))


static func walk_mult(p: Dictionary) -> float:
	return float(p.get("dbg", {}).get("walk", 1))


## Is any cheat running, for `me` or for the whole island? Drives the "Debug on" sign.
static func active(S: Dictionary, me: Dictionary) -> bool:
	for k in me.get("dbg", {}):
		if k == "walk":
			if me.dbg[k] != 1:
				return true
		elif me.dbg[k]:
			return true
	return S.get("paused", false) or S.players.values().any(func(q): return q.get("dummy", false))


static func run(w, p: Dictionary, what: String, arg: Variant) -> void:
	match what:
		"god", "ap", "free":
			if arg is bool:
				_flag(p, what, arg)
		"walk":
			if arg is int and arg in T.DEBUG_WALK:
				_flag(p, "walk", arg)
		"noclip":
			if arg is bool:
				_noclip(w, p, arg)
		"ten":
			if arg is bool:
				_ten(w, p, arg)
		"need":
			if arg is Array and arg.size() == 2 and arg[1] is bool:
				_need(p, str(arg[0]), arg[1])
		"give":
			if arg is Array and arg.size() == 2 and T.ITEMS.has(str(arg[0])) and arg[1] is int:
				for i in clampi(arg[1], 1, 10):
					var it: Dictionary = w._new_item(str(arg[0]))
					var slot: int = w._free_slot(p)
					if slot < 0:
						w._drop_at(p.pos, it)
					else:
						p.slots[slot] = it
		"remove_build":
			_remove_build(w, p)
		"time":
			if arg is float and arg in T.DEBUG_SPEEDS:
				w.S.speed = arg
		"pause":
			if arg is bool:
				if arg:
					w.S["paused"] = true
				else:
					w.S.erase("paused")
		"hour":   # always forwards, so nothing gets younger
			if arg is int and arg >= 0 and arg < 24:
				var at: float = floorf(w.S.time / T.DAY) * T.DAY + arg * 3600.0
				w.S.time = at if at > w.S.time else at + T.DAY
		"prices":
			if arg is String and T.PRICE_SETS.has(arg):
				w.S["prices"] = arg
		"spots":
			if arg is bool:
				_spots(w, arg)
		"dummy":
			if arg is bool:
				remove_dummies(w)
				if arg:
					_dummy(w, p)
		"reset":
			if w.dedicated:
				w._tell(p, "Only a test island you host can be reset.")
			else:
				_reset(w)
		"all_off":
			clear(w, p)
			w.S.erase("paused")
			remove_dummies(w)


## Takes every cheat off one survivor.
static func clear(w, p: Dictionary) -> void:
	if not p.has("dbg"):
		return
	_noclip(w, p, false)   # first: what drops next should land where you can reach it
	_ten(w, p, false)
	p.erase("dbg")


static func remove_dummies(w) -> void:
	for nm in w.S.players.keys():
		if w.S.players[nm].get("dummy", false):
			w.S.players.erase(nm)


static func _flag(p: Dictionary, key: String, value: Variant) -> void:
	if not p.has("dbg"):
		p["dbg"] = {}
	p.dbg[key] = value


static func _noclip(w, p: Dictionary, on_now: bool) -> void:
	var was := on(p, "noclip")
	_flag(p, "noclip", on_now)
	if was and not on_now and not w.map.walkable(p.pos):
		var to: Vector2 = w.map.near_walkable(p.pos, 60.0)
		p.pos = to if w.map.walkable(to) else w.map.spawns[w.map.nearest_spawn(p.pos)]


static func _ten(w, p: Dictionary, on_now: bool) -> void:
	_flag(p, "ten", on_now)
	var count: int = T.DEBUG_SLOTS if on_now else T.HAND_SLOTS
	for i in range(count, p.slots.size()):
		if p.slots[i] != null:
			w._drop_at(p.pos, p.slots[i])
	p.slots.resize(count)
	p.sel = clampi(int(p.get("sel", 0)), -1, count - 1)


static func _need(p: Dictionary, kind: String, full: bool) -> void:
	match kind:
		"food": p.hunger = 100.0 if full else 0.0
		"water": p.thirst = 100.0 if full else 0.0
		"health":
			p.hp = 100.0 if full else 1.0   # 0 would be a permanent death
			if full:
				p.down = false


static func _remove_build(w, p: Dictionary) -> void:
	var best := {}
	var bd: float = T.DEBUG_REMOVE_RANGE
	for e in w.S.builds + w.S.stashes:
		var d: float = p.pos.distance_to(e.pos)
		if d < bd:
			bd = d
			best = e
	if best.is_empty():
		w._tell(p, "Nothing built close by.")
		return
	if best.has("items"):
		for it in best.items:
			w._drop_at(best.pos, it)
		w.S.stashes.erase(best)
	else:
		w.S.builds.erase(best)
	w._index_walls()


static func _spots(w, full: bool) -> void:
	for key in w.map.stocks:
		w.S.stock[key] = w.stock_cap(key) if full else 0.0
	for k in w.S.wreck:
		w.S.wreck[k] = T.WRECK_LOOT[k] if full else 0
	if full:
		w.S.picked.clear()
		w.S.erase("emptied")
	else:
		w.S["emptied"] = w.S.time   # every material spot counts as just picked


static func _dummy(w, p: Dictionary) -> void:
	if w.S.players.has(DUMMY):   # somebody really is called that
		return
	var aim: Vector2 = p.get("aim", Vector2(1, 0))
	var at: Vector2 = w.map.near_walkable(p.pos + aim * 46.0)
	var d: Dictionary = w._new_survivor(DUMMY, at, 0)
	d["dummy"] = true
	d.color = DUMMY_COLOR
	d.aim = -aim
	d.slots[0] = w._new_item("coconut")   # something to rob
	w.S.players[DUMMY] = d


## A new island, with whoever is connected washing up on it as if for the first time.
static func _reset(w) -> void:
	var here: Dictionary = w.peer_names.duplicate()
	var old: Dictionary = w.S
	w.S = w._new_world()
	w.S.next_id = old.next_id   # markers already seen on other screens keep their own numbers
	w.S.ap_on = old.ap_on
	w.S.ap_hours = old.ap_hours
	w.S.prices = old.get("prices", "A")
	w.peer_names.clear()
	w.points.clear()
	w.points_sent.clear()
	w.respawn_at.clear()
	w.map.walls.clear()
	w._fresh_island()
	for peer in here:
		w._join_player(peer, here[peer], w.keys.get(here[peer], ""))
	w._save()
