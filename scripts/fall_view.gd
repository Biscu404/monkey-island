extends Node2D
## Trees being cut and coming down, on this screen only: the cuts and shakes, the fall, the shadow that
## warns, chips and leaves. Sits above the leaf roof. The host's say is S.chips and S.falls (felling.gd);
## what the standing trees should look like this frame goes to island_decor.gd through `decor.now`.

const T = preload("res://scripts/tune.gd")
const Trees = preload("res://scripts/tree_art.gd")
const Felling = preload("res://scripts/felling.gd")

const U := 2.0
const FALL_STEPS := [0.35, 0.25, 0.18, 0.12]   # slow to start, then faster
const LAND_SECS := 0.08
const BURST_SECS := 0.1

var w                 # the world
var anims := {}       # foot -> {pos, giant, side, kind, start}
var shaken := {}      # foot -> [when it was hit, from which side]
var bits: Array = []  # loose chips and leaves: {pos, vel, rect, until, floor}
var seen := false     # the first snapshot has been looked at
var drift := 0.0


func update(dt: float) -> void:
	var decor = w.map.decor
	decor.now.clear()
	if w.S.is_empty():
		return
	for f in w.S.get("falls", []):
		if not anims.has(f.key):
			var t: float = f.t
			if not seen:
				continue   # joined while it was falling: just the result
			anims[f.key] = {"pos": Vector2(f.key), "giant": f.giant, "side": f.side, "kind": f.kind, "start": w.clock - t}
	seen = true
	for key in w.S.get("chips", {}):
		var chip: Dictionary = w.S.chips[key]
		var state := {}
		if chip.giant:
			var first := int(chip.by.get(chip.first, 0))
			var rest := Felling.total(chip) - first
			var cuts: Array = []
			for c in [[chip.side, first], [-chip.side, rest]]:
				if c[1] > 0:
					cuts.append([c[0], clampi(ceili(c[1] * 3.0 / T.GIANT_ONE_MOST), 1, 3)])
			state["cuts"] = cuts
			if Felling.total(chip) >= T.GIANT_HITS * T.LEAN_AT:
				state["lean"] = chip.side
		decor.now[key] = state
	for key in shaken.keys():
		var age: float = w.clock - shaken[key][0]
		if age > 0.12:
			shaken.erase(key)
			continue
		var state: Dictionary = decor.now.get(key, {})
		state["shake"] = 1 if age < 0.06 else 2
		state["small"] = [0, shaken[key][1]]
		decor.now[key] = state
	for key in anims.keys():
		var a: Dictionary = anims[key]
		var t: float = w.clock - a.start
		if a.giant:
			if t > T.LEAN_SECS + T.FALL_SECS + LAND_SECS + BURST_SECS * 3.0:
				anims.erase(key)
				continue
			if t < T.LEAN_SECS + T.FALL_SECS + LAND_SECS or not decor.cut.has(key):
				decor.now[key] = {"gone": true}
			else:
				decor.now.erase(key)
		else:
			if t > T.SMALL_FALL_SECS:
				anims.erase(key)
				continue
			var frame := 0 if t < 0.06 else (1 if t < 0.21 else (2 if t < 0.33 else (3 if t < 0.42 else 4)))
			decor.now[key] = {"small": [frame, a.side]}
	_drift_leaves(dt)
	for b in bits:
		b.vel.y += b.fall * dt
		b.pos += b.vel * dt
		if b.pos.y > b.floor:
			b.pos.y = b.floor
			b.vel = Vector2.ZERO
	bits = bits.filter(func(b): return b.until > w.clock)
	queue_redraw()


## Leaves come loose on the side a giant is about to fall to.
func _drift_leaves(dt: float) -> void:
	drift -= dt
	if drift > 0.0:
		return
	drift = 0.07
	for key in anims:
		var a: Dictionary = anims[key]
		if not a.giant or w.clock - a.start > T.LEAN_SECS:
			continue
		var from: Vector2 = a.pos + Vector2(a.side * randf_range(0.0, 150.0), randf_range(-200.0, -80.0))
		bits.append({"pos": from, "vel": Vector2(a.side * randf_range(4, 30), randf_range(30, 60)), "fall": 8.0,
			"rect": Trees.LEAVES[randi() % Trees.LEAVES.size()], "until": w.clock + 2.4, "floor": a.pos.y + randf_range(-30, 40)})


func on_fx(f: Dictionary) -> void:
	var key := Vector2i(f.pos)
	match f.kind:
		"chop", "bounce":
			var p: Dictionary = w.S.players.get(w.my_name, {})
			var side := 1.0
			var chip: Dictionary = w.S.get("chips", {}).get(key, {})
			if not chip.is_empty():
				side = chip.side if chip.giant else -chip.side
			elif not p.is_empty():
				side = signf(f.pos.x - p.pos.x + 0.01)
			shaken[key] = [w.clock, side]
			if f.kind == "chop":
				_burst_of(f.pos + Vector2(0, -26), Trees.CHIPS, 9, 90.0, f.pos.y + 14.0)
		"crash":
			_burst_of(f.pos + Vector2(0, -20), Trees.LEAVES, 30, 190.0, f.pos.y + 30.0)


func _burst_of(at: Vector2, rects: Array, n: int, speed: float, floor_y: float) -> void:
	for i in n:
		bits.append({"pos": at + Vector2(randf_range(-10, 10), randf_range(-8, 8)),
			"vel": Vector2(randf_range(-speed, speed), randf_range(-speed * 1.3, -10.0)), "fall": 420.0,
			"rect": rects[randi() % rects.size()], "until": w.clock + randf_range(0.6, 1.1), "floor": floor_y + randf_range(-10, 10)})


## Standing by a part-cut giant, the circle opens so the cuts in the trunk can be seen.
func cutting(pos: Vector2) -> bool:
	var chips: Dictionary = w.S.get("chips", {})
	return chips.values().any(func(c): return c.giant and c.pos.distance_to(pos) < 90.0)


## Is a giant coming down near `pos`? The see-through circle opens wide so it can be watched.
func watching(pos: Vector2) -> bool:
	return anims.values().any(func(a): return a.giant and w.clock - a.start < T.LEAN_SECS + T.FALL_SECS + 0.1 and a.pos.distance_to(pos) < 400.0)


func _draw() -> void:
	for key in anims:
		var a: Dictionary = anims[key]
		if not a.giant:
			continue
		var t: float = w.clock - a.start
		var tree: Dictionary = Trees.TREES[a.kind]
		var down: float = T.LEAN_SECS + T.FALL_SECS
		if t < down + LAND_SECS:
			# the warning: a soft shadow slides out over where it will land
			var slide := Vector2(-a.side * 70.0 * (1.0 - clampf(t / T.LEAN_SECS, 0.0, 1.0)), 0)
			_pose(tree.shadow, a.pos + slide, a.side, Color(1, 1, 1, 0.34 * clampf(t, 0.0, 1.0)))
		var frame := 0
		if t >= down:
			frame = 6
		elif t >= T.LEAN_SECS:
			var left := t - T.LEAN_SECS
			frame = 2
			while frame < 5 and left >= FALL_STEPS[frame - 2]:
				left -= FALL_STEPS[frame - 2]
				frame += 1
		elif t >= T.LEAN_SECS * 0.3:
			frame = 1
		if t < down + LAND_SECS:
			_pose(tree.poses[frame], a.pos, a.side)
		else:
			var n := clampi(int((t - down - LAND_SECS) / BURST_SECS), 0, 2)
			if n == 0:
				_pose(tree.poses[6], a.pos, a.side, Color(1, 1, 1, 0.55))
			_pose(tree.burst[n], a.pos, a.side)
	for b in bits:
		var r: Rect2 = b.rect
		draw_texture_rect_region(Trees.ATLAS, Rect2((b.pos - r.size * U * 0.5).round(), r.size * U), r)


## A lean, fall, burst or shadow picture with its foot on `at`. Drawn falling right; mirrored for left.
func _pose(r: Rect2, at: Vector2, side: float, tint := Color.WHITE) -> void:
	var foot := Trees.POSE_FOOT
	if side < 0.0:
		foot.x = r.size.x - foot.x
	var dst := Rect2((at - foot * U).round(), r.size * U)
	if side < 0.0:
		dst.size.x = -dst.size.x
	draw_texture_rect_region(Trees.ATLAS, dst, r, tint)
