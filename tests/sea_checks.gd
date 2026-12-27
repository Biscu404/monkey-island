extends RefCounted
## The sea: its three depths, wading, planks at sea, bodies drifting ashore and seawater. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const IslandMap = preload("res://scripts/island_map.gd")
const Bridge = preload("res://scripts/bridge.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_sea.save"
const WEST := Vector2(-1, 0)

var t


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	for id in ["sector1", "small"]:
		_island(id)
	_bodies()


## A west-facing beach you can walk off: the westmost such point of the coast, with open sea to the west.
func _west(map) -> Vector2:
	var best := Vector2(1e9, 0)
	for p in map.D.LAND:
		var poly: PackedVector2Array = map._poly(p)
		for i in poly.size():
			var v: Vector2 = poly[i].lerp(poly[(i + 1) % poly.size()], 0.5)
			if v.x >= best.x or not map.walkable(v + Vector2(48, 0)) or not map.inside(v + WEST * 500.0):
				continue
			var open := true
			for d in range(-48, 500, 8):
				var q: Vector2 = v + WEST * d
				open = open and (map.walkable(q) or (map.depth(q) != "land" and not map.decor.blocked(q)))
			if open and map.depth(v + WEST * 900.0) == "swim" and map.depth(v + WEST * 150.0) == "wade":
				best = v
	return best


func _island(id: String) -> void:
	var map = IslandMap.new(id)
	check(map.shore != null, id + " has a shore picture")
	var at := _west(map)
	var shallow := at + WEST * 150.0
	check(map.depth(at + Vector2(60, 0)) == "land", id + ": inland is land")
	check(map.depth(shallow) == "wade", id + ": by the beach you stand")
	check(map.depth(at + WEST * 900.0) == "swim", id + ": further out is swim depth")
	check(map.depth(at + WEST * 1950.0) == "deep", id + ": then deep")
	check(not map.walkable(shallow), id + ": the shallows are not dry ground")
	check(map.shore.washed(at + Vector2(8, 0)) and not map.shore.washed(at + Vector2(300, 0)), id + ": the waves reach the edge only")
	var dry_only := at + Vector2(40, 0)
	for i in 60:
		dry_only = map.move(dry_only, WEST * 4.0)
	check(map.walkable(dry_only), id + ": animals and bots stay dry")
	var p := at + Vector2(40, 0)
	var was: float = map.wade_mult(p)
	var jump := 0.0
	for i in 700:
		p = map.move(p, WEST, true)
		var now: float = map.wade_mult(p)
		jump = maxf(jump, absf(now - was))
		was = now
	check(map.swimming(p) and map.shore.coast(p) > T.WADE_DEPTH + 100.0, id + ": you wade out and on into swim depth (%d)" % roundi(map.shore.coast(p)))
	check(jump <= 0.003, id + ": no 1-unit step changes speed more than 0.3%% (%.4f)" % jump)
	var edge: float = map.wade_mult(at + WEST * T.WADE_DEPTH)
	check(edge > 0.5 and edge < 0.7, id + ": about 60%% speed where your feet leave the ground (%.2f)" % edge)
	check(map.walkable(map.ashore(p)), id + ": the sea gives a body back to dry ground")
	for i in range(0, map.D.SPAWNS.size(), 2):
		check(not map.in_water(Vector2(map.D.SPAWNS[i], map.D.SPAWNS[i + 1]) * map.scale), id + ": nobody wakes in the water")
	# planks at sea: on and off them only at a support
	var c := Bridge.cell(shallow)
	var side := Bridge.centre(c) + Vector2(T.WALL_SIZE, 0)
	map.deck[c] = Bridge.PLANK
	check(map.move(side, WEST * T.WALL_SIZE, true).x > side.x - T.WALL_SIZE, id + ": planks block a wader like a low wall")
	map.deck[c] = Bridge.SUPPORT
	check(map.move(side, WEST * T.WALL_SIZE, true).x <= side.x - T.WALL_SIZE + 1.0, id + ": a support lets you up from the water")
	check(map.move(Bridge.centre(c), Vector2(T.WALL_SIZE, 0), true).x >= side.x - 1.0, id + ": and down into it")
	map.deck.erase(c)
	if not map.islet.is_empty():
		var mid: Vector2 = map.islet.rect.get_center()
		var closed := true
		for k in 64:
			var dir := Vector2.from_angle(TAU * k / 64.0)
			var stopped := false
			for i in 600:
				if map.depth(mid + dir * i * 8.0) == "swim":
					stopped = true
					break
			closed = closed and stopped
		check(closed, id + ": the islet cannot be waded to")


func _bodies() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	var w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "sector1"
	w.save_path = SAVE
	t.root.add_child(w)
	w.set_physics_process(false)
	w.set_process(false)
	var ann: Dictionary = w.S.players["Ann"]
	var wet := _west(w.map) + WEST * 250.0
	ann.pos = wet
	w._knock(ann, "test")
	check(ann.has("drift"), "knocked down in the water, you drift")
	for i in 60:
		if ann.has("drift"):
			w._drift(ann, 0.1)
	check(not ann.has("drift") and w.map.walkable(ann.pos), "and end up on dry sand")
	w._stand(ann)
	ann.pos = wet
	for i in ann.slots.size():
		ann.slots[i] = null
	check(w.at_sea(ann), "with empty hands at sea you can drink it")
	ann.pos = wet + Vector2(700, 0)
	check(not w.at_sea(ann), "but not inland")
	w.queue_free()
