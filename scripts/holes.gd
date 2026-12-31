extends RefCounted
## The digging stick's holes and fresh earth (items plan, part 4). The host decides everything.
## Closed holes are secret: nothing about them is in the snapshot or the island's parts. A hole goes only
## to its owner, and an open one also to whoever opened it. Fresh earth is an anonymous spot for those near.

const T = preload("res://scripts/tune.gd")

const COVERS := ["moss", "dry_grass", "palm_leaf"]   # what hides fresh earth


## Open soft ground: sand, grass or forest floor, with nothing built on it.
static func soft(w, at: Vector2) -> bool:
	if not w.map.decor.ground_at(at) in ["sand", "grass", "forest"]:
		return false
	if not w.map.walkable(at) or w.map.is_water(at) or w.map.build_banned(at) or w.map.steep(at):
		return false
	if not w.map.deck.is_empty() and w.map.deck.has(w.Bridge.cell(at)):
		return false
	for e in w.S.stashes + w.S.builds:
		if at.distance_to(e.pos) < T.HOLE_CLEAR and e.get("kind", "") != "hut_roof":
			return false
	return true


## The holes this computer knows: all of them on the host, what it was sent otherwise.
static func _holes(w) -> Array:
	return w.S.get("holes", []) if w.is_host else w.dug_view.holes


static func _earth(w) -> Array:
	return w.S.get("earth", []) if w.is_host else w.dug_view.earth


static func _knows(h: Dictionary, nm: String) -> bool:
	return h.owner == nm or h.get("by", "") == nm


## The open hole `nm` can reach, or {}.
static func open_at(w, pos: Vector2, nm: String) -> Dictionary:
	for h in _holes(w):
		if h.open and _knows(h, nm) and pos.distance_to(h.pos) < T.INTERACT_RANGE:
			return h
	return {}


## Fresh earth within reach, or {}.
static func earth_at(w, pos: Vector2) -> Dictionary:
	for e in _earth(w):
		if pos.distance_to(e.pos) < T.INTERACT_RANGE:
			return e
	return {}


static func by_id(w, id: int) -> Dictionary:
	return w._find_by_id(_holes(w), id)


static func owned(w, nm: String) -> int:
	return w.S.holes.filter(func(h): return h.owner == nm).size()


## The dig is done: a hole that was there opens again, else a new empty one, else only fresh earth.
static func dig(w, p: Dictionary) -> void:
	var at: Vector2 = p.pos
	if w._held_type(p) != "digging_stick" or not soft(w, at):
		return
	w._wear_slot(p, w._sel(p))
	for h in w.S.holes:
		if at.distance_to(h.pos) < T.HOLE_FIND:
			_open(w, h, p.name)
			w._tell(p, "There is something here!" if not h.items.is_empty() else "An empty hole.")
			return
	if owned(w, p.name) >= T.HOLE_MAX:
		_fresh(w, at)
		w._tell(p, "Nothing here. You already have %d holes." % T.HOLE_MAX)
		return
	var hole := {"id": w.S.next_id, "pos": at, "owner": p.name, "made": w.S.time, "items": [], "open": false, "left": 0.0, "by": ""}
	w.S.next_id += 1
	w.S.holes.append(hole)
	_open(w, hole, p.name)
	w._tell(p, "Nothing here.")


static func _open(w, h: Dictionary, by: String) -> void:
	h.open = true
	h.by = by
	h.left = T.HOLE_OPEN_SECS
	# opened ground is no longer "fresh earth"
	w.S.earth = w.S.earth.filter(func(e): return e.pos.distance_to(h.pos) >= T.HOLE_FIND)


static func _fresh(w, at: Vector2) -> void:
	w.S.earth = w.S.earth.filter(func(e): return e.pos.distance_to(at) >= 10.0)
	w.S.earth.append({"id": w.S.next_id, "pos": at, "until": w.S.time + T.HOLE_EARTH_DAYS * T.DAY})
	w.S.next_id += 1


## Fill it in: what is inside stays inside. An empty one is gone.
static func close(w, h: Dictionary) -> void:
	h.open = false
	h.by = ""
	h.left = 0.0
	if h.items.is_empty():
		w.S.holes.erase(h)
	_fresh(w, h.pos)


static func take(w, p: Dictionary, id: int) -> void:
	var h := by_id(w, id)
	var slot: int = w._free_slot(p)
	if h.is_empty() or not h.open or h.items.is_empty() or slot < 0 or p.pos.distance_to(h.pos) >= T.INTERACT_RANGE:
		return
	p.slots[slot] = h.items.pop_back()


static func store(w, p: Dictionary, id: int, i: int) -> void:
	var h := by_id(w, id)
	if h.is_empty() or not h.open or i < 0 or p.slots[i] == null or h.items.size() >= T.HOLE_PLACES:
		return
	if p.pos.distance_to(h.pos) >= T.INTERACT_RANGE:
		return
	h.items.append(p.slots[i])
	p.slots[i] = null
	w._emptied(p, i)


## Moss, dry grass or a leaf in hand, on fresh earth: hidden at once.
static func cover(w, p: Dictionary) -> void:
	var i: int = w._sel(p)
	var e := earth_at(w, p.pos)
	if e.is_empty() or i < 0 or not w._held_type(p) in COVERS:
		return
	w.S.earth.erase(e)
	p.slots[i] = null
	w._emptied(p, i)


static func tick(w, dt: float) -> void:
	for h in w.S.holes.duplicate():
		if not h.open:
			continue
		h.left -= dt
		if h.left <= 0.0:
			close(w, h)
	if w.S.earth.any(func(e): return w.S.time >= e.until):
		w.S.earth = w.S.earth.filter(func(e): return w.S.time < e.until)


## What one survivor may hear about.
static func view(w, nm: String, pos: Vector2) -> Dictionary:
	var holes := []
	for h in w.S.holes:
		if _knows(h, nm) and (h.open or h.owner == nm):
			holes.append({"id": h.id, "pos": h.pos, "owner": h.owner, "by": h.by, "open": h.open, "items": h.items if h.open else []})
	var earth := []
	for e in w.S.earth:
		if pos.distance_to(e.pos) < T.HOLE_SEE:
			earth.append({"id": e.id, "pos": e.pos})
	return {"holes": holes, "earth": earth}
