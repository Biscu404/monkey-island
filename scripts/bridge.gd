extends RefCounted
## Plank tiles and bridge supports. The host decides; clients use the same checks to draw outlines and hints.
## A finished tile is not a build any more: it lives in `deck` (square -> PLANK or SUPPORT), which is sent once
## on joining and then only when it changes, so thousands of tiles cost the island nothing per snapshot.

const T = preload("res://scripts/tune.gd")

const PLANK := 1     # on land a floor, over water a bridge
const SUPPORT := 2   # stands on a bank or in the water and holds the planks
const SIDES: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]


static func cell(p: Vector2) -> Vector2i:
	return Vector2i((p / T.WALL_SIZE).floor())


static func centre(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.5)) * T.WALL_SIZE


static func wet(map, c: Vector2i) -> bool:
	return map.is_water(centre(c))


static func label(kind: int) -> String:
	return T.BUILDS["plank_tile" if kind == PLANK else "bridge_support"].label


static func build_name(kind: int) -> String:
	return "plank_tile" if kind == PLANK else "bridge_support"


## Why nothing of `kind` can be laid on square `c`, or "" if it can.
static func place_error(w, kind: int, c: Vector2i) -> String:
	var map = w.map
	var deck: Dictionary = map.deck
	if deck.has(c):
		return "There is already something laid there."
	var at := centre(c)
	if not map.inside(at):
		return "Nothing can stand there."
	var in_water := wet(map, c)
	if not in_water:
		if not map.natural_ground(at) or map.decor.blocked(at):
			return "Nothing can stand there."
		if map.decor.near_trunk(at, 14.0):
			return "Too close to a tree."
	for th in map.things:
		if at.distance_to(th.pos) < th.def.get("build_gap", 0.0):
			return "Too close to something. Find an open spot."
	var touching := SIDES.any(func(d): return deck.has(c + d))
	if kind == SUPPORT:
		if in_water:
			return "" if touching else "Lay planks out to it first."
		for y in range(-1, 2):
			for x in range(-1, 2):
				if wet(map, c + Vector2i(x, y)):
					return ""
		return "A support goes on a bank or in the water."
	if in_water:
		if not touching:
			return "A bridge starts from a support on the bank."
		var group := run(map, deck, c, c)
		if not group.held:
			return "A bridge starts from a support on the bank."
		if group.size > T.BRIDGE_SPAN:
			return "Too far from a support: put one in the water first (%d tiles at most)." % T.BRIDGE_SPAN
	return ""


## The water planks joined to square `from`, not counting through supports: {size, held}. `extra` is a square
## counted as a plank (one about to be laid), and `gone` one counted as missing (one about to be broken).
## Stops counting past the span, so it never walks more than a few squares of a long bridge.
static func run(map, deck: Dictionary, from: Vector2i, extra := Vector2i.MAX, gone := Vector2i.MAX) -> Dictionary:
	var seen := {from: true}
	var todo: Array[Vector2i] = [from]
	var size := 0
	var held := false
	while not todo.is_empty() and (size <= T.BRIDGE_SPAN or not held):
		var c: Vector2i = todo.pop_back()
		size += 1
		for d in SIDES:
			var n := c + d
			if n == gone or seen.has(n):
				continue
			var k: int = deck.get(n, 0)
			if k == SUPPORT:
				held = true
			elif (k == PLANK or n == extra) and wet(map, n):
				seen[n] = true
				todo.append(n)
	return {"size": size, "held": held}


## Is a survivor standing on the square (or with a foot over its edge)?
static func stood_on(w, c: Vector2i) -> bool:
	var at := centre(c)
	var room := T.WALL_SIZE / 2.0 + T.DECK_FOOT
	for q in w.S.players.values():
		var d: Vector2 = (q.pos - at).abs()
		if d.x < room and d.y < room:
			return true
	return false


## Why square `c` can't be broken right now, or "" if it can.
static func break_error(w, c: Vector2i) -> String:
	var map = w.map
	var deck: Dictionary = map.deck
	if stood_on(w, c):
		return "Someone is standing on it."
	for e in w.S.builds + w.S.stashes:
		if cell(e.pos) == c and e.get("kind", "") != "hut_roof":   # a floor may lie under a roof
			return "Something stands on it. Remove that first."
	for d in SIDES:   # nothing may be left hanging, or further from a support than the span
		var n: Vector2i = c + d
		if deck.get(n, 0) == PLANK and wet(map, n):
			var group := run(map, deck, n, Vector2i.MAX, c)
			if not group.held or group.size > T.BRIDGE_SPAN:
				return "Other tiles hang on this one. Break those first."
	return ""


## The square X would break: the one in front of you, if something is laid there.
static func target(w, p: Dictionary) -> Dictionary:
	var deck: Dictionary = w.map.deck
	if deck.is_empty():
		return {}
	var aim: Vector2 = p.get("aim", Vector2(p.face, 0.0))
	if aim == Vector2.ZERO:
		aim = Vector2(p.face, 0.0)
	var mine := cell(p.pos)
	for reach in [T.DECK_FOOT + 10.0, T.WALL_SIZE, T.WALL_SIZE * 1.5]:
		var c := cell(p.pos + aim.normalized() * reach)
		if c != mine and deck.has(c):
			return {"id": -1, "cell": c, "kind": build_name(deck[c]), "pos": centre(c), "done": true}
	return {}


## The square is finished.
static func lay(w, c: Vector2i, kind: int) -> void:
	w.map.deck[c] = kind
	w._send_deck(c, kind)


## Takes a square up: half of what went in falls where the breaker stands, and whatever lay on it goes there too.
static func take_up(w, p: Dictionary, c: Vector2i) -> void:
	var kind: int = w.map.deck.get(c, 0)
	if kind == 0:
		return
	var why := break_error(w, c)
	if why != "":
		w._tell(p, why)
		return
	for g in w.S.ground:
		if cell(g.pos) == c:
			g.pos = p.pos
	w.map.deck.erase(c)
	w._send_deck(c, 0)
	var used: Array = []
	var cost: Dictionary = w.cost_of(build_name(kind))
	for k in cost:
		for n in cost[k]:
			used.append(k)
	for n in used.size() / 2:
		w._drop_at(p.pos, w._new_item(used[n * 2]))
	w._fx("crack", centre(c))
	w.noise("bridge", centre(c), p)
	w._tell_near(p, "%s broke a %s." % [p.name, label(kind).to_lower()])
