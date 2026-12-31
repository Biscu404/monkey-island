extends RefCounted
## Biscu's Aseprite drawings of the new building system (art/builds/new): walls that join their neighbours, the gate
## the roof panels and what goes onto them (improvements and damage). Frames, stone walls, gates and roofs always use them. Leaf and log walls, which the old system
## has too, use them only with the building switch on.

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")
const Gate = preload("res://scripts/gate.gd")

const DIR := "res://art/builds/new/"
const WALLS := ["frame", "leaf_wall", "log_wall", "stone_wall", "gate"]
# what goes into each, back to front: [material, which picture]
const PARTS := {
	"frame": [["branch", 1], ["branch", 2]],
	"leaf_wall": [["palm_leaf", 1], ["branch", 1], ["branch", 2], ["vine", 1], ["moss", 1]],
	"log_wall": [["log", 1], ["log", 2], ["rope", 1]],   # a third log is drawn: it goes in with the second
	"stone_wall": [["clay", 1], ["stone", 1], ["stone", 2], ["stone", 3]],
	"gate": [["branch", 1], ["branch", 2], ["plank", 1], ["plank", 2], ["rope", 1]],
}

static var _tex := {}   # file -> texture, or null if it was not drawn


static func tex(file: String) -> Texture2D:
	if not _tex.has(file):
		var path := DIR + file + ".png"
		_tex[file] = load(path) if ResourceLoader.exists(path) else null
	return _tex[file]


static func uses(w, kind: String) -> bool:
	return kind in WALLS and (kind not in ["leaf_wall", "log_wall"] or w.S.get("building", "old") == "new")


## The squares with a finished frame, wall or gate (open or shut) on them. Worked out only when a build changes.
static func _cells(w) -> Dictionary:
	if w.wall_cells.is_empty():
		var at := {}
		for b in w.S.get("builds", []):
			if b.done and (b.kind == "frame" or w._is_wall(b.kind)):
				at[Vector2i((b.pos / T.WALL_SIZE).floor())] = true
		w.wall_cells = {"at": at}
	return w.wall_cells.at


## Which picture of a wall standing at `at` joins it to its neighbours: "" is the front.
static func shape(w, at: Vector2) -> String:
	var cells := _cells(w)
	var c := Vector2i((at / T.WALL_SIZE).floor())
	return shape_of(cells.has(c + Vector2i.UP), cells.has(c + Vector2i.DOWN), cells.has(c + Vector2i.LEFT), cells.has(c + Vector2i.RIGHT))


static func shape_of(up: bool, down: bool, left: bool, right: bool) -> String:
	if left and right:
		return "_tee_down" if down else ("_tee_up" if up else "")
	if up and down:
		return "_tee_right" if right else ("_tee_left" if left else "_side")
	if down:
		return "_corner_back_left" if right else ("_corner_back_right" if left else "_side")
	if up:
		return "_corner_front_left" if right else ("_corner_front_right" if left else "_end")
	return ""


## A picture 16 art pixels wide whose bottom is the bottom of the square around `p`.
static func put(ci: CanvasItem, p: Vector2, file: String, tint := Color.WHITE) -> void:
	var t := tex(file)
	if t == null:
		return
	var size := t.get_size() * 2.0
	ci.draw_texture_rect(t, Rect2((p + Vector2(-size.x / 2.0, T.WALL_SIZE / 2.0 - size.y)).round(), size), false, tint)


static func wall(ci: CanvasItem, w, b: Dictionary, p: Vector2, tint := Color.WHITE) -> void:
	put(ci, p, str(b.kind) + shape(w, b.pos), tint)


## Is a wall in this shape seen from the side?
static func side_on(how: String) -> bool:
	return how in ["_side", "_end", "_tee_left", "_tee_right"]


## The picture of the finished gate. A cut one has no whole picture: what goes over it follows the closed one.
static func gate_file(w, b: Dictionary, open: bool, tied: bool, cut: bool) -> String:
	var how := shape(w, b.pos)
	if open:
		return "gate_side_open" if side_on(how) else "gate_open"
	if not cut and not tied:
		return "gate_side_untied" if side_on(how) else "gate_untied"
	return "gate" + how


static func gate(ci: CanvasItem, w, b: Dictionary, p: Vector2, open: bool, tied: bool, cut: bool) -> void:
	if cut and not open:   # the gate's parts without the rope
		for row in PARTS.gate:
			if row[0] != "rope":
				put(ci, p, "gate%s_part_%s_%d" % [shape(w, b.pos), row[0], row[1]])
	else:
		put(ci, p, gate_file(w, b, open, tied, cut))


## The name of the picture a finished wall or gate shows now: daub and damage are named after it.
static func face(w, b: Dictionary) -> String:
	if b.kind == Gate.KIND:
		return gate_file(w, b, Gate.is_open(b), Gate.tied(b), Gate.cut(b))
	return str(b.kind) + (shape(w, b.pos) if uses(w, b.kind) else "")


## Which shape a thing on a wall takes: none where the wall still has its old front picture.
static func on_shape(w, b: Dictionary) -> String:
	return shape(w, b.pos) if uses(w, b.kind) else ""


## The files of the parts that are in so far, for a wall of `kind` in the picture `how`.
static func part_files(kind: String, how: String, cost: Dictionary, need: Dictionary) -> Array:
	var out: Array = []
	var shown := cost.duplicate()
	var missing := need.duplicate()
	if shown.has("fibre"):   # no picture of its own: it ties like a vine
		shown["vine"] = shown.fibre
		missing["vine"] = missing.get("fibre", 0)
	for file in Art.part_files(kind, shown, missing, PARTS[kind]):
		out.append(file.replace(kind + "_part_", kind + how + "_part_"))
		if file == "log_wall_part_log_2":
			out.append("log_wall%s_part_log_3" % how)
	return out


## A wall on its way at `b`'s spot: the faint outline, then what is in.
static func started(ci: CanvasItem, w, b: Dictionary, p: Vector2, kind: String, cost: Dictionary, need: Dictionary) -> void:
	var how := shape(w, b.pos)
	put(ci, p, kind + how + "_outline", Color(1, 1, 1, 0.6))
	for file in part_files(kind, how, cost, need):
		put(ci, p, file)


## A picture of a build that is not on a wall, placed exactly like its finished one (Art.BUILD_FOOT).
static func put_at(ci: CanvasItem, kind: String, file: String, tint := Color.WHITE) -> void:
	var t := tex(file)
	if t != null:
		var size := t.get_size() * 2.0
		ci.draw_texture_rect(t, Rect2(Vector2(-size.x / 2.0, Art.BUILD_FOOT[kind] - size.y).round(), size), false, tint)


## What fills a bed's two layers, from the soft things that went in (a bed may be mixed).
static func fillings(b: Dictionary) -> Array:
	var out: Array = []
	for k in ["dry_grass", "moss", "husk"]:
		for i in int(b.cost.get(k, 0)) - int(b.get("need", {}).get(k, 0)):
			out.append(k)
	return out


## The files of the parts of a seat, mat, bed or stockpile that are in, back to front.
static func home_parts(b: Dictionary) -> Array:
	var out: Array = []
	var got := func(k: String) -> int: return int(b.cost.get(k, 0)) - int(b.get("need", {}).get(k, 0))
	if b.kind == "bed":
		var soft := fillings(b)
		for i in soft.size():
			out.append("bed_%s_part_%s_%d" % [soft[i], soft[i], i + 1])
		var frame: String = "bed_" + (soft[0] if not soft.is_empty() else "dry_grass")
		for k in ["log", "branch"]:
			if got.call(k) > 0:
				out.append("%s_part_%s_1" % [frame, k])
		return out
	for k in {"seat": ["log"], "mat": ["palm_leaf", "fibre"], "stockpile": ["branch"]}[b.kind]:
		for i in got.call(k):
			out.append("%s_part_%s_%d" % [b.kind, k, i + 1])
	return out


## A finished bed, filled with what it was made of.
static func bed(ci: CanvasItem, b: Dictionary) -> void:
	var soft := fillings(b)
	if soft.size() < 2 or soft[0] == soft[1]:
		put_at(ci, "bed", "bed_" + (soft[0] if not soft.is_empty() else "dry_grass"))
		return
	for file in home_parts(b):
		put_at(ci, "bed", file)


static func home_started(ci: CanvasItem, b: Dictionary) -> void:
	var soft := fillings(b)
	var outline: String = str(b.kind) + ("_" + (soft[0] if not soft.is_empty() else "dry_grass") if b.kind == "bed" else "")
	put_at(ci, b.kind, outline + "_outline", Color(1, 1, 1, 0.6))
	for file in home_parts(b):
		put_at(ci, b.kind, file)
