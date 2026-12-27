extends RefCounted
## Broken Wood's burnt part as pictures (art/burnt, drafts from art-lab): charred trees, lying burnt trunks, stumps,
## ash patches, the crash scar and pieces of the wreck. Only looks: every tree stays the tree it was to the rules.

const U := 2.0
const DIR := "res://art/burnt/"
const TREES := {"small": ["charred_tree_small_1", "charred_tree_small_2"], "medium": ["charred_tree_medium_1", "charred_tree_medium_2", "snapped_trunk_1"],
	"big": ["charred_tree_big_1", "charred_tree_big_b", "charred_tree_big_c"]}
## [picture, plan x, plan y] : the scar runs down the end of the crash path to the cockpit, pieces beside it.
const SCAR := [["crash_scar_start", 10940, 14420], ["crash_scar_mid", 10985, 14460], ["crash_scar_mid", 11030, 14500], ["crash_scar_end", 11070, 14540]]
const WRECKAGE := [["wreck_wing_torn_1", 10880, 14640], ["wreck_engine_buried_1", 11250, 14440], ["wreck_prop_bent_1", 11170, 14700],
	["wreck_cables_1", 11000, 14610], ["wreck_cables_2", 11200, 14520]]
const GROUND_GRID := 230.0

var decor
var _tex := {}
var _ground: Array = []   # [picture, foot], worked out once


func _init(d) -> void:
	decor = d
	for o in d.zones.ovals:
		var from: Vector2 = o[0] - o[1] * 1.2
		var to: Vector2 = o[0] + o[1] * 1.2
		for y in range(floori(from.y / GROUND_GRID), ceili(to.y / GROUND_GRID)):
			for x in range(floori(from.x / GROUND_GRID), ceili(to.x / GROUND_GRID)):
				var p := (Vector2(x, y) + Vector2(d._rand(x, y, 420), d._rand(x, y, 421))) * GROUND_GRID
				if d._rand(x, y, 422) < 0.45 and d.zones.burnt(p) and d.ground_at(p) != "":
					_ground.append(["burnt_ground_%d" % (1 + int(d._rand(x, y, 423) * 3.0) % 3), p.round()])
	_ground.sort_custom(func(a, b): return a[1].y < b[1].y)
	if d.zones.sector:
		for e in SCAR + WRECKAGE:
			_ground.append([e[0], Vector2(e[1], e[2]) * d.map.scale])


func _picture(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = load(DIR + name + ".png")
	return _tex[name]


## A picture standing on the middle of its bottom edge.
func _stand(ci: CanvasItem, name: String, foot: Vector2, tint := Color.WHITE) -> void:
	var t := _picture(name)
	var size := t.get_size() * U
	ci.draw_texture_rect(t, Rect2((foot - Vector2(size.x * 0.5, size.y)).round(), size), false, tint)


func draw_ground(ci: CanvasItem, view: Rect2) -> void:
	var wide := view.grow(400.0)
	for e in _ground:
		if wide.has_point(e[1]):
			_stand(ci, e[0], e[1])


func tree_picture(foot: Vector2, size: String) -> String:
	var list: Array = TREES[size]
	return list[int(decor._rand(int(foot.x), int(foot.y), 424) * list.size()) % list.size()]


func draw_tree(ci: CanvasItem, foot: Vector2, size: String, down: bool, me: Vector2) -> void:
	if down:
		_stand(ci, "burnt_stump_2" if size == "big" else "burnt_stump_1", foot + Vector2(0, 6))
		return
	var name := tree_picture(foot, size)
	var t := _picture(name)
	var behind := me.y < foot.y and absf(me.x - foot.x) < t.get_width() * U * 0.25 and me.y > foot.y - t.get_height() * U
	_stand(ci, name, foot + Vector2(0, 4), Color(1, 1, 1, 0.45 if behind else 1.0))


func draw_log(ci: CanvasItem, foot: Vector2) -> void:
	_stand(ci, "burnt_log_%d" % (1 + int(decor._rand(int(foot.x), int(foot.y), 425) * 2.0) % 2), foot + Vector2(0, 8))
