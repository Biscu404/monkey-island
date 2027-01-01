extends RefCounted
## The debug menu's rules (F1). The host runs these, after checking that the sender is the host or an admin
## with admin mode on (world._on_debug). The mode is p.admin_mode; a survivor's own switches are in p.dbg; the
## island's are S.paused and the test survivor.
## Nothing here outlives a restart or a disconnect.

const Settings = preload("res://scripts/settings.gd")
const Chickens = preload("res://scripts/chickens.gd")
const Washup = preload("res://scripts/washup.gd")
const T = preload("res://scripts/tune.gd")
const Sk = preload("res://scripts/skills.gd")

const DUMMY := "Test survivor"
const DUMMY_COLOR := Color("9aa0a6")


## Every item in the game, straight from the dials, so a new one shows up in the menu by itself.
static func item_list() -> Array:
	var out: Array = T.ITEMS.keys()
	out.sort_custom(func(a, b): return T.ITEMS[a].label.naturalnocasecmp_to(T.ITEMS[b].label) < 0)
	return out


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
		add.call("Start %d" % (i + 1), map.spawns[i])
	for a in map.area_points:
		add.call(a.name, a.pos)
	for a in map.areas:
		add.call(a.name, a.rect.get_center())
	return out


static func on(p: Dictionary, key: String) -> bool:
	return bool(p.get("dbg", {}).get(key, false))


static func walk_mult(p: Dictionary) -> float:
	return float(p.get("dbg", {}).get("walk", 1.0))


static func slot_count(p: Dictionary) -> int:
	return int(p.get("dbg", {}).get("slots", T.HAND_SLOTS))


## Is any cheat running, for `me` or for the whole island? Drives the "Debug on" sign.
static func active(S: Dictionary, me: Dictionary) -> bool:
	if walk_mult(me) != 1.0 or slot_count(me) != T.HAND_SLOTS:
		return true
	for k in me.get("dbg", {}):
		if k != "walk" and k != "slots" and me.dbg[k]:
			return true
	return S.get("paused", false) or S.get("trees_safe", false) or S.players.values().any(func(q): return q.get("dummy", false))


static func run(w, p: Dictionary, what: String, arg: Variant) -> void:
	match what:
		"hen_give":
			Chickens.give(w, p)
		"hen_pen":
			Chickens.debug_pen(w, p)
		"hen_morning":
			Chickens.morning(w)
		"hen_health":   # 0 healthy, 1 sad, 2 sick
			if arg is int:
				Chickens.debug_health(w, p, clampi(arg, 0, Chickens.SICK))
		"starve":
			_starve(w, p)
		"dummy_starve":
			if not w.S.players.has(DUMMY):
				_dummy(w, p)
			if w.S.players.get(DUMMY, {}).get("dummy", false):
				_starve(w, w.S.players[DUMMY])
		"skill":   # [bar, level]: set one skill bar, or the Survival level (no action points for it)
			if arg is Array and arg.size() == 2 and arg[1] is int and str(arg[0]) == "survival":
				p["sxp"] = Sk.survivor_xp_for(clampi(arg[1], 0, T.SURVIVOR_MAX))
			if arg is Array and arg.size() == 2 and arg[1] is int and (Sk.SKILLS.has(str(arg[0])) and not Sk.BARS.has(str(arg[0])) or str(arg[0]) in Sk.BARS.fighting):
				if not p.has("xp"):
					p["xp"] = {}
				p.xp[str(arg[0])] = Sk.xp_for_level(clampi(arg[1], 0, Sk.bar_max(str(arg[0]))))
		"noise":
			if arg is Array and arg.size() == 2 and arg[1] is int:
				_noise(w, p, str(arg[0]), arg[1])
		"god", "ap", "free", "alone", "nohunger", "nothirst":
			if arg is bool:
				_flag(p, what, arg)
		"walk":
			if (arg is int or arg is float) and arg >= 1.0 and arg <= T.DEBUG_WALK_MAX:
				_flag(p, "walk", float(arg))
		"noclip":
			if arg is bool:
				_noclip(w, p, arg)
		"slots":
			if arg is int and arg >= T.HAND_SLOTS and arg <= T.DEBUG_SLOTS:
				_slots(w, p, arg)
		"wash":
			if arg is String:
				Washup.debug(w, p, arg)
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
		"clear_drawing":
			_clear_drawing(w, p)
		"flag_kit":
			_flag_kit(w, p)
		"grave_body", "grave_marked", "grave_age", "grave_fall":
			_grave(w, p, what)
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
		"sky":
			if arg is String:
				w.Night.jump(w.S, arg)
		"sky_fast":
			if arg is bool:
				if arg:
					w.S["sky_fast"] = true
				else:
					w.S.erase("sky_fast")
		"prices":
			if arg is String and T.PRICE_SETS.has(arg):
				w.S["prices"] = arg
		"building":
			if arg is String and arg in ["old", "new"] and arg != w.S.get("building", "old"):
				w.S["building"] = arg
				w._tell_all("The new building system is on." if arg == "new" else "Building is back to normal.")
				if Settings.phone:
					Settings.set_value("test.building", arg == "new")
		"home_build":
			if arg is int:
				w.Home.build_here(w, p, arg)
		"home_minute":
			w.Home.minute_left(w, p)
		"spots":
			if arg is bool:
				_spots(w, arg)
		"dummy":
			if arg is bool:
				remove_dummies(w)
				if arg:
					_dummy(w, p)
		"dummy_mode":
			if arg is String and T.DUMMY_MODES.has(arg):
				if not w.S.players.has(DUMMY):
					_dummy(w, p)
				if w.S.players.has(DUMMY) and w.S.players[DUMMY].get("dummy", false):
					w.S.players[DUMMY]["dummy_mode"] = arg
		"grass":
			w.S["burnt"] = {}
			w._grass_changed()
		"reset":
			if w.dedicated:
				w._tell(p, "Only a test island you host can be reset.")
			else:
				_reset(w)
		"animal_add", "animal_here", "animal_reset", "parrots_forget", "lizard_five", "lizard_notails", "lizard_startle":
			w.Animals.debug(w, p, what, arg)
		"regrow":
			for key in w.S.cut.keys():
				w.clear_cut(key)
			w.S.chips.clear()
			w.S.falls.clear()
		"tree_hurt":
			if arg is bool:
				if arg:
					w.S.erase("trees_safe")
				else:
					w.S["trees_safe"] = true
		"all_off":
			clear(w, p)
			_clear_island(w)


## Player mode or admin mode. Leaving admin mode takes your cheats with it, and the island-wide ones too once
## nobody else is still in admin mode. Items you gave yourself are yours to keep.
static func set_mode(w, p: Dictionary, admin: bool) -> void:
	if admin:
		p["admin_mode"] = true
		return
	p.erase("admin_mode")
	clear(w, p)
	if not w.S.players.values().any(func(q): return q.get("admin_mode", false)):
		_clear_island(w)


static func _clear_island(w) -> void:
	w.S.erase("paused")
	w.S.erase("trees_safe")
	w.S.erase("sky_fast")
	remove_dummies(w)


## Takes every cheat off one survivor.
static func clear(w, p: Dictionary) -> void:
	if not p.has("dbg"):
		return
	_noclip(w, p, false)   # first: what drops next should land where you can reach it
	_slots(w, p, T.HAND_SLOTS)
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


static func _slots(w, p: Dictionary, count: int) -> void:
	_flag(p, "slots", count)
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
				p["down_cause"] = ""


## Out of food and water, and collapsed, as if it had just happened.
static func _starve(w, p: Dictionary) -> void:
	if p.down:
		return
	p.hunger = 0.0
	p.thirst = 0.0
	w._collapse(p)


## A sound for this screen only, from one side (0 right, 4 below, 8 left, 12 above) or on the spot (-1).
## "ten" plays ten different ones at once.
static func _noise(w, p: Dictionary, kind: String, dir: int) -> void:
	var kinds: Array = T.NOISE.keys()
	if kind == "ten":
		for i in 10:
			_noise(w, p, kinds[i % kinds.size()], (i * 3) % 16)
		return
	if not T.NOISE.has(kind):
		return
	w.sounds.next_id += 1
	var ev := {"k": kind, "s": 2, "id": w.sounds.next_id}
	if dir < 0:
		ev["at"] = p.pos + Vector2(110, -20)
	else:
		ev["d"] = posmod(dir, 16)
	w.sounds.send(p, ev)


## Wipes the ink off the nearest flag or sign, sealed or not. A flag keeps its shape.
static func _clear_drawing(w, p: Dictionary) -> void:
	var best := {}
	var far: float = T.CLEAR_DRAWING_RANGE
	for b in w.S.builds:
		if b.done and b.kind in ["flag", "sign", "grave_marker"] and p.pos.distance_to(b.pos) < far:
			far = p.pos.distance_to(b.pos)
			best = b
	if best.is_empty():
		w._tell(p, "No flag, sign or grave near you.")
		return
	var key: String = ("sign:%d" % best.id) if best.kind == "sign" else w.drawing.pic_key(best)
	w.drawing._picture(key).wipe()
	best.erase("by")
	if best.kind != "sign":
		w.drawing.changed_cloth(best)
	for peer in w.drawing._viewers(key):
		w.drawing._show(peer)


## Trying graves alone: a body, a finished grave, and making the nearest one older or fall.
static func _grave(w, p: Dictionary, what: String) -> void:
	var at: Vector2 = (p.pos + Vector2(46, 0)).round()
	if what == "grave_body":
		w.S.corpses.append({"id": w.S.next_id, "name": "Maya", "pos": at, "color": p.color, "died": w.S.time, "bot": false, "days": 9})
		w.S.next_id += 1
		return
	if what == "grave_marked":
		var why: String = w.Graves.ground_error(w, at)
		if why != "":
			w._tell(p, why)
			return
		var made: Dictionary = w.Graves.add(w, w.S.next_id, at, "Maya", 9)
		var cost: Dictionary = w.cost_of("grave_marker")
		w.S.builds.append({"id": w.S.next_id + 1, "kind": "grave_marker", "pos": at, "owner": p.name, "cost": cost.duplicate(), "need": {},
			"parts": [], "paid": 0, "placed": w.S.time, "done": true, "fuel": 0.0, "out": false, "cloth": w.S.next_id + 2, "rev": 0, "grave": made.id})
		w.S.next_id += 3
		return
	var best := {}
	for g in w.S.graves:
		if best.is_empty() or p.pos.distance_to(g.pos) < p.pos.distance_to(best.pos):
			best = g
	if best.is_empty() or best.has("fall"):
		w._tell(p, "No grave near you.")
	elif what == "grave_fall":
		if w.Graves.marker_of(w, best).is_empty():
			w._tell(p, "That grave has no marker.")
		else:
			best["fall"] = w.S.time
	else:
		var by: float = 20.0 * T.DAY
		best.since -= by
		if best.has("visit"):
			best.visit -= by
		w._tell(p, "That grave is 20 days older.")


## A finished flag beside you, with snips, both pens and resin, to try it alone.
static func _flag_kit(w, p: Dictionary) -> void:
	var cost: Dictionary = w.cost_of("flag")
	var b := {"id": w.S.next_id, "kind": "flag", "pos": (p.pos + Vector2(46, 0)).round(), "owner": p.name, "cost": cost.duplicate(), "need": {},
		"parts": [], "paid": 0, "placed": w.S.time, "done": true, "fuel": 0.0, "out": false, "cloth": w.S.next_id + 1, "rev": 0}
	w.S.next_id += 2
	w.S.builds.append(b)
	for kind in ["snips", "pen_charcoal", "pen_red", "resin"]:
		var it: Dictionary = w._new_item(kind)
		var slot: int = w._free_slot(p)
		if slot < 0:
			w._drop_at(p.pos, it)
		else:
			p.slots[slot] = it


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
	if w.S.stashes.has(best):
		for it in best.items:
			w._drop_at(best.pos, it)
		w.S.stashes.erase(best)
	else:
		for it in best.get("on", []) + best.get("ready", []) + best.get("items", []):
			w._drop_at(best.pos, it)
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
	d["dummy_mode"] = "still"
	d.color = DUMMY_COLOR
	d.aim = -aim
	d.slots[0] = w._new_item("coconut")   # something to rob
	w.S.players[DUMMY] = d


## The test survivor's turn, every step the host takes: face the nearest awake survivor, then guard or swing.
static func dummy_tick(w, d: Dictionary, dt: float) -> void:
	var mode: String = d.get("dummy_mode", "still")
	d.input = Vector2.ZERO   # it may still be walking from the "chop" job
	if mode != "guard":
		d.want_guard = false
		if d.cs == "guard":
			w._lower_guard(d)
	if d.cs != "wind" or (mode == "heavy" and d.heavy):
		d.want_strike = false   # a tap for a quick one; held just until it has charged for a heavy one
	d["dummy_t"] = maxf(0.0, d.get("dummy_t", 0.0) - dt)
	if mode == "still" or d.down:
		return
	if mode == "save":
		_dummy_save(w, d)
		return
	var target := {}
	var best := INF
	for q in w.S.players.values():
		if not q.asleep and not q.down and not q.get("dummy", false) and d.pos.distance_to(q.pos) < best:
			best = d.pos.distance_to(q.pos)
			target = q
	if target.is_empty():
		return
	w._set_aim(d, (target.pos - d.pos).normalized())   # behind its guard it turns no faster than anyone
	if mode == "guard":
		d.want_guard = true
		if d.cs == "" and d.guard_cd <= 0.0:
			w._raise_guard(d)
	elif d.cs == "" and d.dummy_t <= 0.0 and best <= w._weapon(d).reach:
		d.stam = w.stam_max(d)
		d.dummy_t = T.DUMMY_STRIKE_EVERY
		w._press_strike(d)
		if mode == "quick":
			d.want_strike = false


## The test survivor walks to whoever is down and gets them up, bringing its own berries for the starving.
static func _dummy_save(w, d: Dictionary) -> void:
	var target := {}
	var best := INF
	for q in w.S.players.values():
		if q.down and not q.asleep and not q.get("dummy", false) and d.pos.distance_to(q.pos) < best:
			best = d.pos.distance_to(q.pos)
			target = q
	if target.is_empty():
		return
	if best > T.INTERACT_RANGE * 0.7:
		d.input = (target.pos - d.pos).normalized()
		return
	if d.act != "":
		return
	var slot: int = w._sel(d)
	if w.starving(target) and (slot < 0 or not w._usable(d.slots[slot])):
		slot = w._free_slot(d)
		if slot < 0:
			slot = 0
		d.slots[slot] = w._new_item("berries")
		d.sel = slot
	w._start(d, "revive", T.REVIVE_TIME, "Saving %s" % target.name, {"name": target.name, "slot": slot})


## A new island, with whoever is connected washing up on it as if for the first time.
static func _reset(w) -> void:
	var here: Dictionary = w.peer_names.duplicate()
	var old: Dictionary = w.S
	var admins_on: Array = old.players.values().filter(func(q): return q.get("admin_mode", false)).map(func(q): return q.name)
	if w.bots != null:
		w.bots.drop_all()
	w.S = w._new_world()
	w.S.next_id = old.next_id   # markers already seen on other screens keep their own numbers
	w.S.ap_on = old.ap_on
	w.S.ap_hours = old.ap_hours
	w.S.prices = old.get("prices", "A")
	w.S.building = old.get("building", "old")
	w.S.together = old.get("together", false)
	w.S.granted = old.get("granted", [])
	w.peer_names.clear()
	w.points.clear()
	w.paid.clear()
	w.variety.clear()
	w.given.clear()
	w.points_sent.clear()
	w.respawn_at.clear()
	w.back_at = 0   # a host waiting to come back washes up on the new island at once
	w.map.walls.clear()
	w.drawing.clear()
	w._fresh_island()
	for peer in here:
		w._join_player(peer, here[peer], w.keys.get(here[peer], ""))
	for nm in admins_on:
		if w.S.players.has(nm):
			w.S.players[nm]["admin_mode"] = true
	w._save()
