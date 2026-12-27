extends RefCounted
## What a bot can see from where it stands: BOT_SIGHT units, and like a player it cannot see somebody under the
## leaf roof from outside their circle. It sees the slot somebody has in hand (drawn for everyone) but never
## what else they carry, and never inside a stash. Sounds arrive separately (bot.heard).

const T = preload("res://scripts/tune.gd")
const Traps = preload("res://scripts/traps.gd")

const LEAF_REVEAL := 106.0   # world.gd REVEAL_RADIUS + 6: how near you must be to see somebody under the leaves


## Can `p` see a survivor at `at`?
static func sees(w, p: Dictionary, at: Vector2) -> bool:
	var d: float = p.pos.distance_to(at)
	if d > T.BOT_SIGHT:
		return false
	return d <= LEAF_REVEAL or not w.map.decor.under_canopy(at + Vector2(0, -16))


static func look(b, p: Dictionary) -> void:
	var w = b.w
	var now: float = w.S.time
	b.in_sight.clear()
	for q in w.S.players.values():
		if q.name == p.name or not sees(w, p, q.pos):
			continue
		if p.pos.distance_to(q.pos) > T.GRASS_SEE and b.mgr.hidden_in_grass(q):
			continue
		b.in_sight[q.name] = true
		var r: Dictionary = b.mem.person(q.name, now)
		r.pos = q.pos
		r.seen = now
		r.down = q.down
		r.tied = Traps.tied(q)
		r.asleep = q.asleep
		r.cs = q.cs
		r.held = "" if q.asleep or q.down else w._held_type(q)

	for palm in w.map.decor.palms_near(p.pos, T.BOT_SIGHT):
		if w.map.decor.coconut_cap([palm.pos, "palm", palm.look]) > 0:
			b.mem.see_place("palm:%d,%d" % [palm.key.x, palm.key.y], "coconut", palm.pos + Vector2(0, 20), w.coconuts(palm.key) > 0, now)
	for bush in w.map.decor.bushes_near(p.pos, T.BOT_SIGHT):
		if not w.bush_hidden(bush.pos):
			b.mem.see_place("berries:%d,%d" % [bush.key.x, bush.key.y], "berries", bush.pos, w.berries_on(bush.key) > 0, now)
	for th in w.map.usable:
		if not (th.use in ["water", "wreck"]) or p.pos.distance_to(th.stand) > T.BOT_SIGHT:
			continue
		var key := "%s:%d" % [th.use, th.id]
		match th.use:
			"water":
				b.mem.see_place(key, "water", th.stand, w.stock_left(th.key) > 0, now)
			"wreck":
				b.mem.see_place(key, "wreck", th.stand, w._wreck_left() > 0, now)

	if w.map.lake_key != "":
		var edge: Vector2 = w.map.lake_edge(p.pos)
		if p.pos.distance_to(edge) <= T.BOT_SIGHT and w.map.inside(edge):
			b.mem.see_place("water:-1", "water", edge + (p.pos - edge).normalized() * (T.LAKE_REACH * 0.5), w.stock_left(w.map.lake_key) > 0, now)

	# things lying about: what there is now, within sight
	b.food_seen.clear()
	b.stones_seen.clear()
	for g in w.S.ground:
		var far: float = p.pos.distance_to(g.pos)
		if far > T.BOT_SIGHT or far > T.GRASS_SEE and w.map.decor.grass.covers(g.pos):
			continue
		var it: Dictionary = T.ITEMS[g.item.type]
		if g.item.type == "stone":
			b.stones_seen.append({"pos": g.pos, "point": {"kind": "ground", "id": g.id}})
		elif it.food > 0.0:
			b.food_seen.append({"pos": g.pos, "point": {"kind": "ground", "id": g.id}, "type": g.item.type})
	for r in w.plants.values():   # planted food that is ripe is picked like a wild spot (bots never plant)
		if r.stage == 3 and r.kind != "strange" and r.kind != "taro" and p.pos.distance_to(r.pos) <= T.BOT_SIGHT:
			var gives: String = T.PLANTS[r.kind].gives
			if T.ITEMS[gives].food > 0.0:
				b.food_seen.append({"pos": r.pos, "point": {"kind": "plant", "id": r.id}, "type": gives})
	var share: float = w._mat_share()
	for s in b.mgr.stone_spots(p.pos, T.BOT_SIGHT):
		if w._spot_ready(s.key, s.rank, share, "stone"):
			b.stones_seen.append({"pos": s.pos, "point": {"kind": "spot", "key": s.key}})
	for st in b.stones_seen:
		b.mem.see_place("stone:%d:%d" % [int(st.pos.x), int(st.pos.y)], "stone", st.pos, true, now)
