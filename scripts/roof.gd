extends RefCounted
## The leaf roof of the new building system: one panel covers 2 x 2 wall squares, its spot the corner between them.
## It needs a finished frame, wall or gate in one of its squares or directly beside it, and falls without one. Under it
## plants have shade, food keeps longer and nobody outside sees you. Panels that touch are one roof. A roof that
## stands keeps working with the building switch off. The host decides; clients use the same checks to draw and hint.
## Which squares are roofed is worked out only when a build changes (w.roofs is emptied), never per frame.

const T = preload("res://scripts/tune.gd")
const Bridge = preload("res://scripts/bridge.gd")

const KIND := "hut_roof"
const NEEDS := "Needs a frame or a wall beside it."
const FIRE := "The roof would catch fire."


## The corner nearest `at`.
static func snap(at: Vector2) -> Vector2:
	return (at / T.WALL_SIZE).round() * T.WALL_SIZE


static func square(at: Vector2) -> Vector2i:
	return Vector2i((at / T.WALL_SIZE).floor())


## The four squares a panel at `at` covers.
static func cells(at: Vector2) -> Array:
	var c := Vector2i((at / T.WALL_SIZE).round())
	return [c + Vector2i(-1, -1), c + Vector2i(0, -1), c + Vector2i(-1, 0), c]


## The squares a support may stand in: the four and those sharing a side with them.
static func _around(at: Vector2) -> Array:
	var four := cells(at)
	var out := four.duplicate()
	for c in four:
		for d in Bridge.SIDES:
			if not c + d in out:
				out.append(c + d)
	return out


static func _holds_up(w, b: Dictionary) -> bool:
	return b.done and (b.kind == "frame" or w._is_wall(b.kind))


static func supported(w, at: Vector2) -> bool:
	var near := _around(at)
	return w.S.builds.any(func(b): return _holds_up(w, b) and square(b.pos) in near)


# --- what stands where ----------------------------------------------------------

## {cells: {square: [panels]}, group: {square: number of its connected roof}, bare: [ids of panels without support]}
static func data(w) -> Dictionary:
	if w.roofs.is_empty():
		w.roofs = _index(w)
	return w.roofs


static func _index(w) -> Dictionary:
	var at := {}
	var panels: Array = []
	var holds := {}
	for b in w.S.get("builds", []):
		if not b.done:
			continue
		if b.kind == KIND:
			panels.append(b)
			for c in cells(b.pos):
				at.get_or_add(c, []).append(b)
		elif _holds_up(w, b):
			holds[square(b.pos)] = true
	var group := {}
	var n := 0
	for start in at:
		if group.has(start):
			continue
		var open: Array = [start]
		group[start] = n
		while not open.is_empty():
			var c: Vector2i = open.pop_back()
			for d in Bridge.SIDES:
				if at.has(c + d) and not group.has(c + d):
					group[c + d] = n
					open.append(c + d)
		n += 1
	var bare: Array = []
	for b in panels:
		if not _around(b.pos).any(func(c): return holds.has(c)):
			bare.append(b.id)
		elif w.is_host:
			b.erase("fall")   # a support is back before it came down
	return {"cells": at, "group": group, "bare": bare}


static func covers(w, at: Vector2) -> bool:
	return data(w).cells.has(square(at))


## The number of the connected roof over `at`, -1 under open sky.
static func group_at(w, at: Vector2) -> int:
	return data(w).group.get(square(at), -1)


## Is what stands at `at` out of sight for somebody at `from`?
static func hides(w, at: Vector2, from: Vector2) -> bool:
	var g := group_at(w, at)
	return g >= 0 and from.distance_to(at) > T.ROOF_SEE and group_at(w, from) != g


# --- where it may go --------------------------------------------------------------

## Why a panel can't stand at `at` (distance and steep ground are asked in world.gd).
static func place_error(w, at: Vector2, free: bool) -> String:
	var map = w.map
	if map.build_banned(at) and not free:
		return "You can't build here: this place stays open for everyone."
	for c in cells(at):
		var mid: Vector2 = (Vector2(c) + Vector2(0.5, 0.5)) * T.WALL_SIZE
		if Bridge.wet(map, c) and not w.deck.has(c):
			return "No roof over water without tiles under it."
		if map.shore != null and map.shore.washed(mid):
			return "The waves would wash it away."
		if map.decor.near_trunk(mid, T.WALL_BLOCK + 2.0):
			return "Too close to a tree."
	for th in map.things:
		if at.distance_to(th.pos) < th.def.get("build_gap", 0.0):
			return "Too close to something. Find an open spot."
	var four := cells(at)
	for b in w.S.builds:
		if b.kind == KIND:
			if absf(b.pos.x - at.x) < T.WALL_SIZE * 2.0 and absf(b.pos.y - at.y) < T.WALL_SIZE * 2.0:
				return "There is already a roof there."
		elif b.kind == w.Chickens.PEN and w.Chickens.pen_cells(b.pos).any(func(c): return c in four):
			return "The chickens need open sky."
	if _over_fire(w, at):
		return FIRE
	return "" if supported(w, at) else NEEDS


## Why the last part can't go in now, or "".
static func finish_error(w, b: Dictionary) -> String:
	if _over_fire(w, b.pos):
		return FIRE
	return "" if supported(w, b.pos) else NEEDS


# --- fire -----------------------------------------------------------------------

static func _hearth(fire: Dictionary) -> bool:
	return fire.get("fits", {}).get("foot", "") == "hearth"


## A fire with flames or embers, and no hearth, under where the panel would go.
static func _over_fire(w, at: Vector2) -> bool:
	var four := cells(at)
	return w.S.builds.any(func(b): return b.kind == "campfire" and b.done and not _hearth(b) \
		and (not b.out or float(b.get("embers", 0.0)) > 0.0) and square(b.pos) in four)


## Would lighting this campfire set a roof alight?
static func would_catch(w, fire: Dictionary) -> bool:
	if fire.get("kind", "") != "campfire" or _hearth(fire):
		return false
	return data(w).cells.get(square(fire.pos), []).any(func(r): return r.get("fits", {}).get("coat", "") != "daub")


# --- food -----------------------------------------------------------------------

## What rots in a stash or chest, or on the ground, under a roof gets back a third of the `passed` world time, never
## past now. A lizard in the stash gives back more, and the two don't add up.
static func keep_food(w, passed: float) -> void:
	if passed <= 0.0 or data(w).cells.is_empty():
		return
	for st in w.S.stashes:
		if covers(w, st.pos) and not st.items.any(func(it): return it.type == "lizard"):
			for it in st.items:
				_keep(w, it, passed)
	for g in w.S.ground:
		if covers(w, g.pos):
			_keep(w, g.item, passed)
	for b in w.S.builds:
		if b.has("shelf") and covers(w, b.pos):
			for it in b.shelf:
				_keep(w, it, passed)


static func _keep(w, it: Dictionary, passed: float) -> void:
	if it.has("born") and w._shelf_life(it) > 0.0:
		it.born = minf(it.born + passed * T.ROOF_KEEP, maxf(it.born, w.S.time))


# --- falling ----------------------------------------------------------------------

## `secs` real seconds (0 while paused): a panel with no support left creaks, then comes down.
static func tick(w, secs: float) -> void:
	if secs <= 0.0:
		return
	for id in data(w).bare.duplicate():
		var b: Dictionary = w._find_by_id(w.S.builds, id)
		if b.is_empty():
			continue
		if not b.has("fall"):
			b["fall"] = T.ROOF_FALL_SECS
			w.noise("knot", b.pos)
			_tell_near(w, b.pos, "The roof creaks.")
			continue
		b.fall -= secs
		if b.fall <= 0.0:
			_fall(w, b)


static func _fall(w, b: Dictionary) -> void:
	if b.has("fit"):
		w.Building.call_off(w, b)
	w.S.builds.erase(b)
	var used: Array = []
	for k in b.cost:
		for n in b.cost[k]:
			used.append(k)
	for n in used.size() / 2:   # every other one of what went in
		w._drop_at(b.pos, w._new_item(used[n * 2]))
	_tell_near(w, b.pos, "A roof fell in.")
	w._index_walls()


static func _tell_near(w, at: Vector2, msg: String) -> void:
	for q in w.S.players.values():
		if at.distance_to(q.pos) <= T.CHAT_RANGE:
			w._tell(q, msg)


# --- pictures (build_art.gd holds them) ---------------------------------------------

## A panel is drawn this much higher than the ground it covers, as if it stood on the walls.
const LIFT := 34.0


## Which panel and which front strip suit the panel at `at`: [picture, strip or ""]. A side is an edge when nothing
## is roofed just past it.
static func look(w, at: Vector2) -> Array:
	var cells_at: Dictionary = data(w).cells
	var four := cells(at)
	var c: Vector2i = four[0]
	var bare := func(a: Vector2i, b: Vector2i) -> bool: return not cells_at.has(c + a) and not cells_at.has(c + b)
	return pick(bare.call(Vector2i(-1, 0), Vector2i(-1, 1)), bare.call(Vector2i(2, 0), Vector2i(2, 1)),
		bare.call(Vector2i(0, -1), Vector2i(1, -1)), bare.call(Vector2i(0, 2), Vector2i(1, 2)))


static func pick(left: bool, right: bool, back: bool, front: bool) -> Array:
	var name := "leaf_roof"
	if left and right:
		name += "_single" if back and front else "_narrow"
	elif back:
		name += "_corner_back_left" if left else ("_corner_back_right" if right else "_edge_back")
	elif left or right:
		name += "_edge_left" if left else "_edge_right"
	var strip := ""
	if front:
		strip = "leaf_roof_front" + ("_both" if left and right else ("_left" if left else ("_right" if right else "")))
	return [name, strip]


static func _put(ci: CanvasItem, at: Vector2, file: String, down: float, tint: Color) -> void:
	var tex: Texture2D = load("res://scripts/build_art.gd").tex(file)
	if tex == null:
		return
	var corner := at - Vector2.ONE * T.WALL_SIZE - Vector2(0, LIFT - down)
	ci.draw_texture_rect(tex, Rect2(corner.round(), tex.get_size() * 2.0), false, tint)


## Leaves over the 2 x 2 squares around `at`, with the edge that hangs over the front.
static func draw(ci: CanvasItem, at: Vector2, tint := Color.WHITE, how := ["leaf_roof_single", "leaf_roof_front_both"]) -> void:
	_put(ci, at, how[0], 0.0, tint)
	if how[1] != "":
		_put(ci, at, how[1], T.WALL_SIZE * 2.0, tint)


## An unfinished panel: its outline, then the two branches and the two layers of leaves.
static func draw_outline(ci: CanvasItem, w, b: Dictionary) -> void:
	var side := Vector2.ONE * T.WALL_SIZE * 2.0
	ci.draw_rect(Rect2(-side / 2.0, side), Color(1, 0.95, 0.7, 0.35), false, 1.0)
	var how := look(w, b.pos)
	draw(ci, Vector2.ZERO, Color(1, 1, 1, 0.6), [how[0] + "_outline", how[1] + "_outline" if how[1] != "" else ""])
	var branches := int(b.cost.branch - b.need.get("branch", 0))
	var leaves := int(b.cost.palm_leaf - b.need.get("palm_leaf", 0))
	for i in branches:
		_put(ci, Vector2.ZERO, "%s_part_branch_%d" % [how[0], i + 1], 0.0, Color.WHITE)
	for i in leaves:
		_put(ci, Vector2.ZERO, "%s_part_palm_leaf_%d" % [how[0], i + 1], 0.0, Color.WHITE)
	if leaves > 1 and how[1] != "":   # the strip is all of the second layer
		_put(ci, Vector2.ZERO, how[1] + "_part_palm_leaf_2", T.WALL_SIZE * 2.0, Color.WHITE)
