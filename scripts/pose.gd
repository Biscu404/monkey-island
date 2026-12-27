extends RefCounted
const T = preload("res://scripts/tune.gd")
## How a survivor is posed while doing things. Drawing only: it reads the state every screen already gets
## (cs, cs_t, act, act_t, swing) and nothing in the game reads it back, so timing and reach never change.
##
## The figure is art.gd's: 12 cells wide, facing right (mirrored for left). The head, shirt and legs are today's;
## only the arms are drawn here, as short paths from the shoulder to the hand. The last cell of a path is the hand.

# head and body with the arms taken off
const HEAD := [
	"....OOOO....",
	"...OHHHHO...",
	"..OHHHHHHO..",
	"..OHSSSSHO..",
	"..OSeSSeSO..",
	"..OSSSSSsO..",
	"...OBbBBO...",
]
const TORSO := [
	"..OTTTTTtO..",
	"..OTTTtTTtO.",
	"..OTTTTTTtO.",
	"...OTTTTtO..",
	"....PPPPpO..",
]
const LEGS_LOW := ["...OPPpPPO..", "..OPPOOOPpO.", "..OFFO.OFFO."]   # crouched or kneeling

# sprint strides (legs 4-7): longer than the walk's, one foot far back. 8 = the dash's flat leap.
const RUN_LEGS := [
	["...OPPpPPO..", "..OPPOOPPpO.", ".OPPO..OPpPO", ".OFFO...OFFO", ".OO.......OO"],
	["...OPPpPPO..", "...OPPPpPO..", "..OFFOPpO...", "...OOOPpO...", "......OFFO.."],
	["...OPPpPPO..", "..OPPOOPPpO.", ".OpPO..OPPPO", ".OFFO...OFFO", ".OO.......OO"],
	["...OPPpPPO..", "...OPpPPPO..", "...OPpOFFO..", "...OPpOOO...", "..OFFO......"],
	["..OPPPPpPO..", "OPPPOOOPPpO.", "OFFO....OPpO", "OOO......OFO", "..........O."],
]

# four slow sneaking steps, knees bent (legs 9-12)
const SNEAK_LEGS := [
	["...OPPpPPO..", "..OPPOOOPpO.", "..OFFO.OFFO."],
	["...OPPpPPO..", "..OPPOOPPPpO", ".OFFO...OFFO"],
	["...OPPpPPO..", "...OPpPPpO..", "...OFFOFFO.."],
	["...OPPpPPO..", "..OPpOOPPPO.", ".OpFFO..OFFO"],
]

# arms: "back" is the one behind (left, facing right), "front" the one on the side you face
const BACK := [Vector2i(2, 8), Vector2i(2, 9), Vector2i(2, 10)]
const FRONT := [Vector2i(10, 8), Vector2i(10, 9), Vector2i(10, 10)]
const CARRY := [Vector2i(10, 8), Vector2i(10, 9), Vector2i(11, 9), Vector2i(12, 9)]

# the two resting arms exactly as art.gd's BODY draws them, so standing still looks as it always has
const BACK_REST := {Vector2i(1, 8): "O", Vector2i(2, 8): "S", Vector2i(1, 9): "O", Vector2i(2, 9): "S",
	Vector2i(1, 10): "O", Vector2i(2, 10): "s", Vector2i(2, 11): "O"}
const FRONT_REST := {Vector2i(10, 7): "O", Vector2i(10, 8): "S", Vector2i(11, 8): "O", Vector2i(10, 9): "s",
	Vector2i(11, 9): "O", Vector2i(10, 10): "s", Vector2i(11, 10): "O"}

# things done at your feet
const LOW_ACTS := ["take", "ground", "gather", "berries", "bag", "wreck", "rob", "store", "fill", "catch", "lizard_catch", "snare_take", "snare_bait",
	"plant", "water_plant", "pick_plant", "pull", "uproot"]


static func _v(cells: Array) -> Array:
	var out: Array = []
	for i in range(0, cells.size(), 2):
		out.append(Vector2i(cells[i], cells[i + 1]))
	return out


## `frame` = walking frame 0-3, `t` = the screen's clock, `holding` = something is in the hand,
## `fall` = 0..1 while being knocked down (-1 otherwise).
## Returns {upper, head: cell offsets, legs: walking frame, low: crouched, back, front: arm paths, wet: the hand is at the mouth}.
static func of(p: Dictionary, moving: bool, frame: int, t: float, holding: bool, fall := -1.0) -> Dictionary:
	var o := _standing(p, moving, frame, t, holding, fall)
	if fall < 0.0 and p.get("sneaking", false):   # crouched: the same arms on bent knees, the back low
		o["crouch"] = true
		o.low = false
		o.legs = 9 + (frame if moving else 0)
		o.upper = Vector2i(maxi(o.upper.x, 1), 3 if moving and frame % 2 == 1 else 4)
		o.head = Vector2i(maxi(o.head.x, 1), o.head.y)
	var hen: Dictionary = p.get("hen", {})
	if fall < 0.0 and not hen.is_empty():   # both arms round a chicken at the chest
		o.back = _v([2, 8, 4, 10, 6, 10, 8, 10])
		o.front = _v([10, 8, 11, 9, 12, 10, 12, 10])
		if float(hen.upset) >= T.HEN_HARD:
			o.upper += Vector2i(int(t * 16.0) % 2, 0)
		elif p.get("rocking", false):
			o.upper += Vector2i(int(round(sin(t * 7.0))), 0)
	return o


static func _standing(p: Dictionary, moving: bool, frame: int, t: float, holding: bool, fall: float) -> Dictionary:
	var o := {"upper": Vector2i.ZERO, "head": Vector2i.ZERO, "legs": 0, "low": false, "back": BACK, "front": FRONT}
	if fall >= 0.0:   # reel back, drop to the knees, then the lying picture takes over
		o.back = _v([2, 8, 1, 8, 0, 7])
		o.front = _v([10, 8, 11, 8, 12, 7])
		if fall < 0.45:
			o.upper = Vector2i(-2, 0)
			o.head = Vector2i(-1, 0)
			o.legs = 1
		else:
			o.low = true
			o.upper = Vector2i(-2, 3)
			o.head = Vector2i(-1, 1)
		return o
	var dashing: bool = p.get("dash", false)
	var run: bool = p.get("run", false) and moving
	if run:   # leaning well forward, long strides, arms pumping
		o["run"] = true
		o.legs = 4 + frame
		o.upper = Vector2i(2, 1 - (frame % 2))
		o.head = Vector2i(1, 0)
		var swing: Array = [[[2, 8, 1, 8, 0, 8, 0, 7], [10, 8, 11, 9, 12, 9, 13, 8]], [[2, 8, 2, 9, 3, 10], [10, 8, 10, 9, 11, 10]],
			[[2, 8, 3, 9, 4, 9, 5, 8], [10, 8, 9, 9, 8, 9, 8, 8]], [[2, 8, 2, 9, 1, 10], [10, 8, 11, 9, 11, 10]]][frame]
		o.back = _v(swing[0])
		o.front = _v(swing[1])
	elif moving:
		o.legs = frame
		if frame % 2 == 1:
			o.upper = Vector2i(0, -1)
		if frame == 1:
			o.back = _v([2, 8, 1, 9, 1, 10])
			o.front = _v([10, 8, 10, 9])
		elif frame == 3:
			o.back = _v([2, 8, 2, 9])
			o.front = _v([10, 8, 11, 9, 11, 10])
	elif fposmod(t, 2.4) > 1.7:
		o.upper = Vector2i(0, 1)   # breathing
	if holding:
		o.front = CARRY

	match String(p.get("cs", "")):
		"throw":   # the arm goes back and up
			o.upper = Vector2i(-1, 0)
			o.front = _v([10, 8, 11, 7, 11, 6, 11, 5])
			return o
		"wind":
			var k := clampf(float(p.cs_t) / maxf(float(p.cs_len), 0.01), 0.0, 1.0)
			if p.get("heavy", false):   # both arms high, trembling until let go
				o.upper = Vector2i(-1 + (int(t * 16.0) % 2), 0)
				o.back = _v([2, 8, 1, 7, 1, 6, 1, 5, 2, 4])
				o.front = _v([10, 8, 11, 7, 11, 6, 11, 5, 11, 4])
				o.legs = 1
			elif k < 0.4:
				o.front = _v([10, 8, 11, 8, 11, 7])
			else:
				o.upper = Vector2i(-1, 0)
				o.front = _v([10, 8, 11, 7, 11, 6, 11, 5, 11, 4])
			return o
		"guard":
			o.upper = Vector2i(0, 1)
			o.legs = 1 if not moving else frame
			o.back = _v([2, 8, 3, 9, 4, 9, 4, 8])
			o.front = _v([10, 8, 10, 9, 9, 9, 8, 8, 8, 7])
			return o
		"step" when dashing:   # push off low, one long flat leap with the arms swept back, down into the next stride
			var k := float(p.cs_t) / maxf(float(p.cs_len), 0.01)
			var side := 1 if Vector2(p.get("step_dir", Vector2.RIGHT)).x * float(p.face) >= 0.0 else -1
			o["run"] = true
			o.back = _v([2, 8, 1, 8, 0, 8, -1, 7])
			o.front = CARRY if holding else _v([10, 8, 9, 9, 8, 9, 7, 9])
			if k < 0.25:
				o.upper = Vector2i(side, 3)
				o.head = Vector2i(1, 0)
				o.legs = 5
			elif k < 0.8:
				o.upper = Vector2i(3 * side, 2)
				o.head = Vector2i(1, 1)
				o.legs = 8
			else:
				o.upper = Vector2i(2 * side, 1)
				o.head = Vector2i(1, 0)
				o.legs = 4
			return o
		"step":
			var side := 1 if Vector2(p.get("step_dir", Vector2.RIGHT)).x * float(p.face) >= 0.0 else -1
			o.upper = Vector2i(2 * side, 1)
			o.legs = 3
			o.back = _v([2, 8, 1, 8, 0, 9])
			o.front = _v([10, 8, 11, 9, 12, 9])
			return o
		"stagger":
			var w := int(t * 7.0) % 2
			o.upper = Vector2i(-2 + w, 0)
			o.head = Vector2i(-1 + w, 0)
			o.back = _v([2, 8, 1, 8, 0, 7])
			o.front = _v([10, 8, 11, 8, 12, 7])
			o.legs = 1
			return o
		"recover" when dashing:
			return o   # straight into the sprint (or the walk): no standing-up frame
		"recover":
			var k := float(p.cs_t) / maxf(float(p.cs_len), 0.01)
			if p.get("swing", 0.0) > 0.0 or k < 0.35:
				_through(o)
			elif k < 0.75:
				o.front = _v([10, 8, 11, 9, 12, 10])
			return o
	if p.get("swing", 0.0) > 0.0:
		_through(o)
		return o

	var act := String(p.get("act", ""))
	if act == "" or moving and act != "fish":
		return o
	var beat := int(t * 4.0) % 2
	match act:
		"pen_pet":   # leaning over the fence, a hand on its head
			o.upper = Vector2i(2, 1)
			o.head = Vector2i(1, 1)
			o.front = _v([10, 8, 11, 9, 12, 9, 13, 10 + beat])
		"eat":
			var drink: bool = String(p.get("act_label", "")) == "Drinking"
			if drink:   # head back, one long pull
				o.head = Vector2i(-1, 0)
				o.front = _v([10, 8, 10, 9, 9, 9, 8, 8, 8, 7])
			elif beat == 0:
				o.front = _v([10, 8, 10, 9, 9, 10, 8, 10])
			else:       # a bite
				o.head = Vector2i(0, 1)
				o.front = _v([10, 8, 10, 9, 9, 9, 8, 8, 7, 7])
		"palm":
			o.back = _v([2, 8, 1, 7, 1, 6, 1, 5, 1, 4 - beat])
			o.front = _v([10, 8, 11, 7, 11, 6, 11, 5, 11, 3 + beat])
		"give":
			o.upper = Vector2i(1, 0)
			o.front = _v([10, 8, 11, 8, 12, 8, 13, 8])
		"fish":
			o.back = _v([2, 8, 3, 9, 4, 10, 5, 10, 6, 10])
			o.front = _v([10, 8, 10, 9, 11, 9, 12, 9])
			if fposmod(t, 1.8) > 1.55:   # a little tug
				o.upper = Vector2i(-1, 0)
		"break":
			if beat == 0:
				o.upper = Vector2i(-1, 0)
				o.front = _v([10, 8, 11, 7, 11, 6, 11, 5])
			else:
				_through(o)
		_:
			o.low = true
			o.upper = Vector2i(0, 3)
			if act in LOW_ACTS:   # reaching to the ground
				o.upper = Vector2i(1, 3)
				o.back = _v([2, 8, 2, 9, 2, 10])
				o.front = _v([10, 8, 11, 9, 12, 10, 12, 11 + beat])
			else:                 # working on it: crafting, building, tying, reviving
				o.back = _v([2, 8, 2, 9, 3, 10, 4, 10 + beat])
				o.front = _v([10, 8, 11, 9, 10, 10, 9, 11 - beat])
	return o


## The arm carried through at the end of a blow.
static func _through(o: Dictionary) -> void:
	o.upper = Vector2i(1, 1)
	o.legs = 1
	o.front = _v([10, 8, 11, 8, 12, 9, 13, 9])
	o.back = _v([2, 8, 1, 9, 0, 9])


## The figure as cells, {Vector2i: letter of art.gd's palette}, before mirroring.
static func cells(o: Dictionary, legs: Array) -> Dictionary:
	var out := {}
	var up: Vector2i = o.upper
	var low: bool = o.low or o.legs >= 9
	var rows: Array = LEGS_LOW if o.low else (SNEAK_LEGS[o.legs - 9] if o.legs >= 9 else (RUN_LEGS[o.legs - 4] if o.legs >= 4 else legs[o.legs]))
	_stamp(out, rows, Vector2i(0, 14 if low else 12 + mini(up.y, 0)))   # a step's bob lifts the legs too
	_stamp(out, TORSO, Vector2i(0, 7) + up)
	_stamp(out, HEAD, up + o.head)
	_arm(out, o.back, up)
	_arm(out, o.front, up)
	return out


## Where the hand holding something is, in cells.
static func hand(o: Dictionary) -> Vector2i:
	return o.front[o.front.size() - 1] + o.upper


static func _stamp(out: Dictionary, rows: Array, at: Vector2i) -> void:
	for j in rows.size():
		for i in rows[j].length():
			if rows[j][i] != ".":
				out[at + Vector2i(i, j)] = rows[j][i]


static func _arm(out: Dictionary, path: Array, up: Vector2i) -> void:
	if path == BACK or path == FRONT:
		var rest: Dictionary = BACK_REST if path == BACK else FRONT_REST
		for c in rest:
			out[c + up] = rest[c]
		return
	var mine := {}
	for i in path.size():
		mine[path[i] + up] = "s" if i == path.size() - 1 else "S"
	for c in mine:
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = c + d
			# a rim against the air, the shirt and the face, so an arm in front still reads
			if not mine.has(n) and out.get(n, ".") in [".", "T", "t"]:
				out[n] = "O"
	for c in mine:
		out[c] = mine[c]
