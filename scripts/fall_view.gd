extends Node2D
## Trees being cut and coming down, on this screen only: the cuts and shakes, the fall, the shadow that
## warns, chips and leaves. Sits above the leaf roof. The host's say is S.chips and S.falls (felling.gd);
## what the standing trees should look like this frame goes to island_decor.gd through `decor.now`.

const Vines := preload("res://scripts/vines.gd")
const ROCK_PICS := preload("res://art/rocks.png")
const PalmArt := preload("res://scripts/palm_art.gd")
const T = preload("res://scripts/tune.gd")
const Trees = preload("res://scripts/tree_art.gd")
const Felling = preload("res://scripts/felling.gd")

const U := 2.0
const FALL_STEPS := [0.35, 0.25, 0.18, 0.12]   # slow to start, then faster
const LAND_SECS := 0.08
const BURST_SECS := 0.1

var w                 # the world
var anims := {}       # foot -> {pos, giant, side, kind, start}
var shaken_at := {}   # foot -> when it was last hit: coconuts swing longer than the trunk shakes
var shaken := {}      # foot -> [when it was hit, from which side]
var bits: Array = []  # loose chips and leaves: {pos, vel, rect, until, floor}
var seen := false     # the first snapshot has been looked at
var vine_cuts := {}   # tree -> {from, to, start}: the vine frames of a part-cut tree
var drift := 0.0


func update(dt: float) -> void:
	var decor = w.map.decor
	decor.now.clear()
	decor.vine_frame = vine_frame
	if w.S.is_empty():
		return
	var joined := not seen
	for f in w.S.get("falls", []):
		if not anims.has(f.key):
			var t: float = f.t
			if not seen:
				continue   # joined while it was falling: just the result
			if f.size != "fallen":
					anims[f.key] = {"pos": Vector2(f.key), "size": f.size, "side": f.side, "kind": f.kind, "start": w.clock - t}
					_drop_vines(f.key, anims[f.key])
					_drop_nuts(f)
	seen = true
	for key in w.S.get("chips", {}):
		var chip: Dictionary = w.S.chips[key]
		var state := {}
		var need: int = T.TREE_SIZES[chip.size].need
		if chip.size == "big":
			# each side stops at the middle: what one axe does past its half shows on the other side
			var half_work: int = T.TREE_SIZES.big.most
			var first := mini(int(chip.by.get(chip.first, 0)), half_work)
			var rest := Felling.total(chip) - first
			var cuts: Array = []
			for c in [[chip.side, first], [-chip.side, rest]]:
				if c[1] > 0:
					cuts.append([c[0], clampi(ceili(c[1] * 3.0 / half_work), 1, 3)])
			state["cuts"] = cuts
			if Felling.total(chip) >= need * T.LEAN_AT:
				state["lean"] = chip.side
		elif chip.size == "fallen":
			state["stage"] = clampi(ceili(Felling.total(chip) * 3.0 / need), 1, 3)
		else:
			state["cuts"] = [[chip.side, clampi(ceili(Felling.total(chip) * 3.0 / need), 1, 3)]]
		decor.now[key] = state
	_cut_vines(joined)
	for key in shaken.keys():
		var age: float = w.clock - shaken[key]
		if age > 0.12:
			shaken.erase(key)
			continue
		var state: Dictionary = decor.now.get(key, {})
		state["shake"] = 1 if age < 0.06 else 2
		decor.now[key] = state
	for key in anims.keys():
		var a: Dictionary = anims[key]
		var t: float = w.clock - a.start
		var last: float = T.LEAN_SECS + T.FALL_SECS + LAND_SECS + BURST_SECS * 3.0 if a.size == "big" else T.SMALL_FALL_SECS
		if t > last:
			anims.erase(key)
			continue
		if a.size != "big" or t < T.LEAN_SECS + T.FALL_SECS + LAND_SECS or not decor.cut.has(key):
			decor.now[key] = {"gone": true}   # the stump stands, what broke off is drawn here
		else:
			decor.now.erase(key)
	_drift_leaves(dt)
	for b in bits.duplicate():   # a falling coconut bursts where it lands
		if b.get("burst", false) and b.pos.y >= b.floor:
			bits.erase(b)
			_burst_of(b.pos, Trees.CHIPS, 4, 60.0, b.floor)
	for b in bits:
		b.vel.y += b.fall * dt
		b.pos += b.vel * dt
		if b.pos.y > b.floor:
			b.pos.y = b.floor
			b.vel = Vector2.ZERO
	bits = bits.filter(func(b): return b.until > w.clock)
	queue_redraw()


## The vines come off a third at a time with the cutting. `joined`: it was cut before we came, so no drop is played.
func _cut_vines(joined: bool) -> void:
	var chips: Dictionary = w.S.get("chips", {})
	for key in chips:
		var chip: Dictionary = chips[key]
		if not chip.size in ["big", "medium"]:
			continue
		var to := Vines.parts(Felling.total(chip), T.TREE_SIZES[chip.size].need) * Vines.PART
		var was: int = vine_cuts.get(key, {}).get("to", 0)
		if to != was:
			vine_cuts[key] = {"from": to if joined else was, "to": to, "start": w.clock}
	for key in vine_cuts.keys():
		if not chips.has(key):   # healed, or it is coming down
			vine_cuts.erase(key)


## The frame a part-cut tree's vines are at.
func _cut_frame(key: Vector2i) -> int:
	var c: Dictionary = vine_cuts.get(key, {})
	if c.is_empty():
		return 0
	return mini(c.to, c.from + 1 + int((w.clock - c.start) * Vines.FPS)) if c.to > c.from else c.to


## What island_decor.gd draws on a standing trunk: -1 once every vine spot of the tree is picked.
func vine_frame(key: Vector2i, grown: Array) -> int:
	return _cut_frame(key) if _vines_left(grown) else -1


func _vines_left(grown: Array) -> bool:
	var share: float = w._mat_share()
	return grown.any(func(m): return w._spot_ready(Vector2i(m[0]), m[2], share, m[1]))


## The last hit: what still hangs drops to the foot while the tree goes over, over the falling picture.
func _drop_vines(key: Vector2i, a: Dictionary) -> void:
	var decor = w.map.decor
	if not a.size in ["big", "medium"] or decor.is_burnt(a.pos) or not _vines_left(Vines.spots(decor, key)):
		return
	var tree: Dictionary = Trees.TREES[a.size][a.kind]
	var from := _cut_frame(key)
	var secs: float = Felling.fall_secs(a.size)   # then they lie there as items
	a["vines"] = {"pics": Vines.picture(decor, key, a.size, a.kind), "from": from, "secs": secs,
		"fps": maxf(Vines.FPS, (Vines.LAST - from) / secs),
		"scale": decor.tree_scale(a.pos),
		"dst": Rect2((a.pos - tree.foot * Vines.U * decor.tree_scale(a.pos)).round(), (tree.trunk as Rect2).size * Vines.U * decor.tree_scale(a.pos))}


func _falling_vines(a: Dictionary, t: float) -> void:
	var v: Dictionary = a.get("vines", {})
	if not v.is_empty() and t < v.secs:
		Vines.draw(self, v.pics, v.dst, mini(Vines.LAST, v.from + 1 + int(t * v.fps)), Color.WHITE, v.scale)


## The coconuts of a falling palm: down they come, to burst where the crown lands.
func _drop_nuts(f: Dictionary) -> void:
	for i in int(f.get("nuts", 0)):
		var art: Dictionary = PalmArt.PALMS[PalmArt.picture(f.kind, Vector2(f.key))]
		var at: Vector2 = Vector2(f.key) + art.nuts[i] * U
		var floor_y: float = f.key.y + randf_range(-4.0, 10.0)
		var secs := sqrt(2.0 * maxf(8.0, floor_y - at.y) / 900.0)
		var length: float = T.THICK_PALM_FALL_LENGTH if f.size == "thick_palm" else T.THIN_PALM_FALL_LENGTH
		bits.append({"pos": at, "vel": Vector2(f.side * length * randf_range(0.6, 1.0) / secs, 0.0), "fall": 900.0, "burst": true,
			"tex": PalmArt.ATLAS, "rect": PalmArt.LITTLE_NUT if art.small else PalmArt.NUT, "until": w.clock + 2.0, "floor": floor_y})


## Leaves come loose on the side a giant is about to fall to.
func _drift_leaves(dt: float) -> void:
	drift -= dt
	if drift > 0.0:
		return
	drift = 0.07
	for key in anims:
		var a: Dictionary = anims[key]
		if a.size != "big" or w.clock - a.start > T.LEAN_SECS:
			continue
		var from: Vector2 = a.pos + Vector2(a.side * randf_range(0.0, 190.0), randf_range(-330.0, -150.0)) * w.map.decor.tree_scale(a.pos)
		bits.append({"pos": from, "vel": Vector2(a.side * randf_range(4, 30), randf_range(30, 60)), "fall": 8.0,
			"rect": Trees.LEAVES[randi() % Trees.LEAVES.size()], "until": w.clock + 2.4, "floor": a.pos.y + randf_range(-30, 40)})


func on_fx(f: Dictionary) -> void:
	var key := Vector2i(f.pos)
	match f.kind:
		"mine":   # stone chips off the rock; a blunt pickaxe only gets one
			_stone_chips(f.pos, 1 if f.n == 1 else 6, 90.0)
		"rockfall":
			_stone_chips(f.pos, 10 + int(f.n), 150.0)
		"chop", "bounce":
			shaken[key] = w.clock
			shaken_at[key] = w.clock
			if f.kind == "chop":
				_burst_of(f.pos + Vector2(0, -26), Trees.CHIPS, 9, 90.0, f.pos.y + 14.0)
		"splash":
			for i in 10:
				bits.append({"pos": f.pos, "vel": Vector2(randf_range(-60, 60), randf_range(-110, -30)), "fall": 420.0,
					"color": Color("cfe4e0"), "until": w.clock + randf_range(0.35, 0.55), "floor": f.pos.y + randf_range(-4, 6)})
		"crash":
			_burst_of(f.pos + Vector2(0, -20), Trees.LEAVES, 30, 190.0, f.pos.y + 30.0)


func _burst_of(at: Vector2, rects: Array, n: int, speed: float, floor_y: float) -> void:
	for i in n:
		bits.append({"pos": at + Vector2(randf_range(-10, 10), randf_range(-8, 8)),
			"vel": Vector2(randf_range(-speed, speed), randf_range(-speed * 1.3, -10.0)), "fall": 420.0,
			"rect": rects[randi() % rects.size()], "until": w.clock + randf_range(0.6, 1.1), "floor": floor_y + randf_range(-10, 10)})


func _stone_chips(at: Vector2, n: int, speed: float) -> void:
	var chips := [Rect2(0, 112, 4, 4), Rect2(4, 112, 4, 4), Rect2(8, 112, 4, 4)]   # art/rocks.png
	var had := bits.size()
	_burst_of(at, chips, n, speed, at.y + 14.0)
	for i in range(had, bits.size()):
		bits[i]["tex"] = ROCK_PICS


## Standing by a part-cut big tree, the circle opens so the cuts in the trunk can be seen.
func cutting(pos: Vector2) -> bool:
	var chips: Dictionary = w.S.get("chips", {})
	return chips.values().any(func(c): return c.size == "big" and c.pos.distance_to(pos) < 100.0)


## Is a giant coming down near `pos`? The see-through circle opens wide so it can be watched.
func watching(pos: Vector2) -> bool:
	return anims.values().any(func(a): return a.size == "big" and w.clock - a.start < T.LEAN_SECS + T.FALL_SECS + 0.1 and a.pos.distance_to(pos) < 500.0)


func _draw() -> void:
	for key in anims:
		var a: Dictionary = anims[key]
		var t: float = w.clock - a.start
		if w.map.decor.is_burnt(a.pos) and not a.size.ends_with("_palm"):
			# the charred picture tips over about its foot (no frames of its own yet)
			var art = w.map.decor.burnt_art
			var whole: float = T.LEAN_SECS + T.FALL_SECS if a.size == "big" else 0.45
			if t < whole:
				draw_set_transform(a.pos, a.side * PI * 0.5 * pow(clampf(t / whole, 0.0, 1.0), 2.0))
				art.draw_tree(self, Vector2.ZERO, a.size, false, Vector2.INF)
				draw_set_transform(Vector2.ZERO)
			continue
		var t_rec: Array = w.map.decor.tree_at(key) if a.size == "small" else []
		if not t_rec.is_empty() and t_rec[1] == "snapped_tree":   # the broken picture tips over, like a charred one
			if t < 0.45:
				var pic: Rect2 = w.map.decor.snapped_rect(Vector2.ZERO, t_rec[2])
				draw_set_transform(a.pos, a.side * PI * 0.5 * pow(clampf(t / 0.45, 0.0, 1.0), 2.0))
				draw_texture_rect(w.map.decor.SNAPPED[t_rec[2]], pic, false)
				draw_set_transform(Vector2.ZERO)
			continue
		var palm: bool = a.size.ends_with("_palm")
		var tree: Dictionary = PalmArt.PALMS[PalmArt.picture(a.kind, a.pos)] if palm else Trees.TREES[a.size][a.kind]
		var s: float = 1.0 if palm else w.map.decor.tree_scale(a.pos)
		if a.size != "big":   # a short fall: a jolt, three steps over, the landing
			var step := 0 if t < 0.06 else (2 if t < 0.21 else (3 if t < 0.33 else (5 if t < 0.42 else 6)))
			if palm:   # its own five pictures, on the palms' own sheet
				_pose(tree, tree.poses[[0, 0, 1, 2, 0, 3, 4][step]], a.pos, a.side, Color.WHITE, PalmArt.ATLAS)
			else:
				_pose(tree, tree.poses[step], a.pos, a.side, Color.WHITE, Trees.ATLAS, s)
			_falling_vines(a, t)
			continue
		var down: float = T.LEAN_SECS + T.FALL_SECS
		if t < down + LAND_SECS:
			# the warning: a soft shadow slides out over where it will land
			var slide := Vector2(-a.side * 100.0 * (1.0 - clampf(t / T.LEAN_SECS, 0.0, 1.0)), 0)
			_pose(tree, tree.shadow, a.pos + slide * s, a.side, Color(1, 1, 1, 0.34 * clampf(t, 0.0, 1.0)), Trees.ATLAS, s)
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
			_pose(tree, tree.poses[frame], a.pos, a.side, Color.WHITE, Trees.ATLAS, s)
		else:
			var n := clampi(int((t - down - LAND_SECS) / BURST_SECS), 0, 2)
			if n == 0:
				_pose(tree, tree.poses[6], a.pos, a.side, Color(1, 1, 1, 0.55), Trees.ATLAS, s)
			_pose(tree, tree.burst[n], a.pos, a.side, Color.WHITE, Trees.ATLAS, s)
		_falling_vines(a, t)
	for b in bits:
		if b.has("color"):
			draw_rect(Rect2((b.pos / U).floor() * U, Vector2(U, U)), b.color)
			continue
		var r: Rect2 = b.rect
		draw_texture_rect_region(b.get("tex", Trees.ATLAS), Rect2((b.pos - r.size * U * 0.5).round(), r.size * U), r)


## A lean, fall, burst or shadow picture with its foot on `at`. Drawn falling right; mirrored for left.
func _pose(tree: Dictionary, r: Rect2, at: Vector2, side: float, tint := Color.WHITE, atlas: Texture2D = Trees.ATLAS, s := 1.0) -> void:
	var foot: Vector2 = tree.pose_foot
	if side < 0.0:
		foot.x = r.size.x - foot.x
	var dst := Rect2((at - foot * U * s).round(), r.size * U * s)
	if side < 0.0:
		dst.size.x = -dst.size.x
	draw_texture_rect_region(atlas, dst, r, tint)
