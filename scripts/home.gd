extends RefCounted
## A home: the more different things stand round a burning campfire, the cosier it is. Cosy means health comes
## back faster and food and water last longer, never anything for a fight. Only with the new building system.
## The host works each burning fire out once a second (b.home = one bit per kind of T.HOME_KINDS) and keeps each
## survivor's time (p.cosy_lv, p.cosy_left in world seconds). Clients only get their own three numbers.

const T = preload("res://scripts/tune.gd")
const Fire = preload("res://scripts/fire.gd")
const Bridge = preload("res://scripts/bridge.gd")
const Building = preload("res://scripts/building.gd")
const Art = preload("res://scripts/art.gd")
const Sk = preload("res://scripts/skills.gd")
const Roof = preload("res://scripts/roof.gd")

const HOUR := T.DAY / 24.0
const STEPS := 20   # how finely the icon empties: the client is told only when a step goes


# --- what a fire has ------------------------------------------------------------------

## A finished campfire with flames or embers. A cold one makes no home.
static func makes_home(b: Dictionary) -> bool:
	return b.kind == "campfire" and b.done and (not b.get("out", true) or float(b.get("embers", 0.0)) > 0.0)


static func count(mask: int) -> int:
	var n := 0
	for i in T.HOME_KINDS.size():
		n += (mask >> i) & 1
	return n


## 0 (no home) to 4 for a fire with this mask.
static func level(mask: int) -> int:
	var n := count(mask)
	return T.HOME_LEVELS.filter(func(need): return n >= need).size()


## How many more kinds the next level takes, 0 at the top.
static func missing(mask: int) -> int:
	var lv := level(mask)
	return 0 if lv >= T.HOME_LEVELS.size() else T.HOME_LEVELS[lv] - count(mask)


static func _near(at: Vector2, pos: Vector2) -> bool:
	return at.distance_to(pos) <= T.HOME_RADIUS


static func _drawn(w, key: String) -> bool:
	var pic = w.drawing.pics.get(key)
	return pic != null and pic.pix.size() > pic.pix.count(0) + pic.pix.count(T.CLOTH_CUT)


## Which kinds of T.HOME_KINDS are round `fire`, one bit each.
static func kinds_at(w, fire: Dictionary) -> int:
	var seen := {}   # build kind (or "drawn_sign", "lamp", ...) -> how many
	var add := func(k: String): seen[k] = seen.get(k, 0) + 1
	for b in w.S.builds:
		if not b.done or Fire.burning(b) or not _near(fire.pos, b.pos):
			continue
		if b.kind == "sign":
			if _drawn(w, "sign:%d" % b.id):
				add.call("drawn_sign")
		elif b.kind == "flag":
			if b.has("cloth") and _drawn(w, "cloth:%d" % b.cloth):
				add.call("drawn_flag")
		else:
			add.call(b.kind)
		if b.get("lit", false):
			add.call("lit_lamp")
		if not b.get("shelf", []).is_empty():
			add.call("full_shelf")
	for st in w.S.stashes:
		if st.get("kind", "") == "chest" and not Fire.burning(st) and _near(fire.pos, st.pos):
			add.call("chest")
	var low := Bridge.cell(fire.pos - Vector2.ONE * T.HOME_RADIUS)
	var high := Bridge.cell(fire.pos + Vector2.ONE * T.HOME_RADIUS)
	for y in range(low.y, high.y + 1):
		for x in range(low.x, high.x + 1):
			var c := Vector2i(x, y)
			if w.deck.get(c, 0) == Bridge.PLANK and _near(fire.pos, Bridge.centre(c)) and not Bridge.wet(w.map, c):
				add.call("floor")   # a bridge is no floor
	var mask := 0
	for i in T.HOME_KINDS.size():
		var row: Dictionary = T.HOME_KINDS[i]
		var n := 0
		for k in row.builds:
			n += seen.get(k, 0)
		if n >= int(row.n):
			mask |= 1 << i
	return mask


## Host, once a second: every burning fire, and a line to whoever is there when its home goes up a level.
static func tick(w) -> void:
	w.homes_here.clear()
	var on := Building.on(w)
	for b in w.S.builds:
		if b.kind != "campfire":
			continue
		var mask := kinds_at(w, b) if on and makes_home(b) else 0
		var lv := level(mask)
		if int(b.get("home", 0)) != mask:
			if mask == 0:
				b.erase("home")
			else:
				b["home"] = mask
		if lv > int(b.get("cosy_said", 0)):
			for p in w.S.players.values():
				if not p.asleep and _near(b.pos, p.pos):
					w._tell(p, T.HOME_SAID[lv - 1])
		if lv != int(b.get("cosy_said", 0)):
			b["cosy_said"] = lv
		if lv > 0:
			w.homes_here.append({"pos": b.pos, "lv": lv})


# --- what a survivor gets -------------------------------------------------------------

## Several fires near each other don't add up: the best one counts.
static func at_home(w, p: Dictionary) -> int:
	var best := 0
	for h in w.homes_here:
		if _near(h.pos, p.pos):
			best = maxi(best, h.lv)
	return best


## Host, every tick of an awake survivor: `dt` real seconds, `gdt` world seconds.
static func tick_player(w, p: Dictionary, dt: float, gdt: float) -> void:
	if not Building.on(w):
		for k in ["home_at", "home_in", "cosy_lv", "cosy_left"]:
			p.erase(k)
		return
	var at := at_home(w, p)
	p["home_at"] = at
	p["home_in"] = float(p.get("home_in", 0.0)) + dt if at > 0 else 0.0
	var lv := int(p.get("cosy_lv", 0))
	var left := float(p.get("cosy_left", 0.0))
	# ten real seconds at home fill the time; a weaker home doesn't replace a stronger one that is still running
	if at > 0 and p.home_in >= T.HOME_SETTLE and (at >= lv or left <= 0.0):
		lv = at
		left = T.HOME_STAYS[at - 1] * HOUR
	else:
		left = maxf(0.0, left - gdt)
	p["cosy_lv"] = lv if left > 0.0 else 0
	p["cosy_left"] = left


static func _carried(p: Dictionary) -> int:
	return int(p.get("cosy_lv", 0)) if float(p.get("cosy_left", 0.0)) > 0.0 else 0


static func _level_of(p: Dictionary) -> int:
	return maxi(int(p.get("home_at", 0)), _carried(p))


## Times the normal speed hunger drops at, on top of `needs` (the Survival level), never below half altogether.
static func need_mult(p: Dictionary, needs: float, bar: String) -> float:
	var from: int = T.HOME_HUNGER_FROM if bar == "food" else T.HOME_THIRST_FROM
	if _level_of(p) < from:
		return needs
	return maxf(needs * (1.0 - T.HOME_NEED_CUT), minf(needs, T.HOME_NEED_FLOOR))


## Times the normal healing: the home's (only at home, and only after a quiet minute) or the Survival level's,
## whichever is larger.
static func heal_mult(p: Dictionary, survival: float) -> float:
	var at := int(p.get("home_at", 0))
	if at == 0 or float(p.get("calm_t", 0.0)) < T.HOME_CALM:
		return survival
	return maxf(survival, T.HOME_HEAL_TOP if at >= T.HOME_LEVELS.size() else T.HOME_HEAL)


## Asleep within reach of a finished bed under a roof: health comes back at the normal speed, also when hungry.
static func sleep_heal(w, p: Dictionary, gdt: float) -> void:
	if not Building.on(w) or p.down or p.hp >= 100.0:
		return
	for b in w.S.builds:
		if b.kind == "bed" and b.done and not Fire.burning(b) and p.pos.distance_to(b.pos) <= T.BED_REACH and Roof.group_at(w, b.pos) >= 0:
			p.hp = minf(100.0, p.hp + T.REGEN_HP_PER_DAY / T.DAY * gdt)
			p["slept"] = true
			return


# --- what a survivor sees -------------------------------------------------------------

## [level, at home, how full in STEPS] for the icon; level 0 = no icon.
static func view(p: Dictionary) -> Array:
	var lv := _level_of(p)
	if lv == 0:
		return [0, false, 0]
	var home: bool = int(p.get("home_at", 0)) == lv
	var fill := STEPS
	if not home:
		fill = clampi(ceili(float(p.cosy_left) / (T.HOME_STAYS[lv - 1] * HOUR) * STEPS), 1, STEPS)
	return [lv, home, fill]


static func says(v: Array) -> String:
	if not v[1]:
		return "Still warm from home."
	return T.HOME_TIPS[v[0] - 1]


## The icon, beside the needs board. A stand-in until it is drawn: the leaf shade's picture, emptying from the top,
## and one small lit window for each level.
static func icon_rect() -> Rect2:
	return Rect2(Vector2(234, 12), Vector2(64, 74))


static func draw_icon(ci: CanvasItem, v: Array) -> void:
	var r := icon_rect()
	var tex: Texture2D = Art.BUILD_ART["leaf_shade"]
	var size := tex.get_size()
	size *= minf((r.size.x - 12.0) / size.x, 44.0 / size.y)
	var box := Rect2(r.position + Vector2((r.size.x - size.x) / 2.0, 8.0 + 44.0 - size.y), size)
	ci.draw_texture_rect(tex, box, false, Color(1, 1, 1, 0.22))
	var k: float = float(v[2]) / STEPS
	var src := tex.get_size()
	ci.draw_texture_rect_region(tex, Rect2(box.position + Vector2(0, box.size.y * (1.0 - k)), Vector2(box.size.x, box.size.y * k)),
		Rect2(0, src.y * (1.0 - k), src.x, src.y * k))
	for i in T.HOME_LEVELS.size():
		var at := r.position + Vector2(9 + i * 12, 60)
		ci.draw_rect(Rect2(at, Vector2(9, 8)), Color("1a100a"))
		if i < v[0]:
			ci.draw_rect(Rect2(at + Vector2(2, 2), Vector2(5, 4)), Color("ffd884"))


## The row over a burning fire: a picture for each kind that counts and an empty round place for each one the next
## level still takes. A kind the survivor has never discovered is not shown, only its place as taken.
static func draw_row(ci: CanvasItem, at: Vector2, me: Dictionary, mask: int) -> void:
	var shown: Array = []
	for i in T.HOME_KINDS.size():
		if mask & (1 << i):
			var row: Dictionary = T.HOME_KINDS[i]
			var known: bool = me.get("known", {}).has(row.pic) or me.get("made", {}).has(row.builds[0])
			shown.append(row.pic if known else "")
	for i in missing(mask):
		shown.append(null)
	if shown.is_empty():
		return
	var half := shown.size() * 9.0 + 4.0
	Art.round_rect(ci, Rect2(at + Vector2(-half, -10.0), Vector2(half * 2.0, 20.0)), Color("4f3624"), 4, Color("241811"), 1)
	for i in shown.size():
		var spot := at + Vector2((i - (shown.size() - 1) / 2.0) * 18.0, 0)
		if shown[i] == null:
			Art.round_rect(ci, Rect2(spot - Vector2(6, 6), Vector2(12, 12)), Color("2b1c12"), 6, Color("c9a46b"), 1)
		elif shown[i] == "":
			Art.round_rect(ci, Rect2(spot - Vector2(6, 6), Vector2(12, 12)), Color("c9a46b"), 6)
		else:
			Art.item(ci, spot, shown[i], 0.75)


# --- test tools (F1) ------------------------------------------------------------------

## A burning fire and the first `n` kinds that can be made out of thin air round `p`.
static func build_here(w, p: Dictionary, n: int) -> void:
	var mid: Vector2 = w.snap_build("frame", p.pos + Vector2(0, -60))
	var put := func(kind: String, at: Vector2) -> Dictionary:
		var cost: Dictionary = w.Craft.parts(w, kind).duplicate()
		if cost.has("soft"):
			cost["dry_grass"] = cost.soft
			cost.erase("soft")
		var b := {"id": w.S.next_id, "kind": kind, "pos": at, "owner": p.name, "cost": cost, "need": {}, "paid": 0,
			"placed": w.S.time, "done": true}
		w.S.next_id += 1
		w.S.builds.append(b)
		return b
	var fire: Dictionary = put.call("campfire", mid)
	fire["fuel"] = T.FUEL.branch * 8.0
	fire["out"] = false
	var made := [
		func(): put.call("seat", mid + Vector2(-60, 10)),
		func(): put.call("mat", mid + Vector2(60, 20)),
		func(): put.call("bed", mid + Vector2(70, -40)),
		func(): put.call("crafting_table", mid + Vector2(-90, -40)),
		func():
			w.S.stashes.append({"id": w.S.next_id, "kind": "chest", "pos": mid + Vector2(-90, 70), "owner": p.name, "items": []})
			w.S.next_id += 1,
		func():
			for i in 8:
				put.call("leaf_wall", mid + Vector2((i - 3.5) * T.WALL_SIZE, -T.WALL_SIZE * 5.0)),
		func():
			for i in 4:
				put.call("hut_roof", Roof.snap(mid + Vector2((i - 1.5) * T.WALL_SIZE * 2.0, -T.WALL_SIZE * 4.0))),
		func():
			for i in 6:
				Bridge.lay(w, Bridge.cell(mid) + Vector2i(i - 3, 4), Bridge.PLANK),
	]
	for i in clampi(n, 0, made.size()):
		made[i].call()
	w._index_walls()


## The time left of your cosy bonus, set to one real minute at this speed.
static func minute_left(w, p: Dictionary) -> void:
	if _carried(p) < T.HOME_HUNGER_FROM:
		w._tell(p, "No cosy time to shorten yet.")
		return
	p["cosy_left"] = 60.0 * w.S.speed
