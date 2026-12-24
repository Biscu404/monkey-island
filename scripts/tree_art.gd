extends RefCounted
## Made by tools/big_trees.lua. Do not edit by hand: change the script and run it again.

const ATLAS := preload("res://art/trees/trees.png")
const TRUNK_FOOT := Vector2(24, 66)     # where the foot is inside a trunk, cut or stump picture
const POSE_FOOT := Vector2(66, 138)     # the same inside a lean, fall, burst or shadow picture
# the three giant trees, in the order objects.gd and the island use: kapok, strangler fig, sea almond
const TREES := [
	{"name": "Kapok", "leaves": [Rect2(0, 0, 134, 122), Rect2(135, 0, 134, 122), Rect2(270, 0, 134, 122)],
		"trunk": Rect2(405, 0, 48, 70), "cuts": [Rect2(454, 0, 48, 70), Rect2(503, 0, 48, 70), Rect2(552, 0, 48, 70)], "stump": Rect2(601, 0, 48, 70),
		"poses": [Rect2(650, 0, 214, 188), Rect2(865, 0, 214, 188), Rect2(0, 189, 214, 188), Rect2(215, 189, 214, 188), Rect2(430, 189, 214, 188), Rect2(645, 189, 214, 188), Rect2(860, 189, 214, 188)],
		"burst": [Rect2(1075, 189, 214, 188), Rect2(0, 378, 214, 188), Rect2(215, 378, 214, 188)], "shadow": Rect2(430, 378, 214, 188),
		"colors": [Color("2c442c"), Color("526a3e"), Color("6c7e4a")]},
	{"name": "Strangler fig", "leaves": [Rect2(645, 378, 134, 122), Rect2(780, 378, 134, 122), Rect2(915, 378, 134, 122)],
		"trunk": Rect2(1050, 378, 48, 70), "cuts": [Rect2(1099, 378, 48, 70), Rect2(1148, 378, 48, 70), Rect2(1197, 378, 48, 70)], "stump": Rect2(0, 567, 48, 70),
		"poses": [Rect2(49, 567, 214, 188), Rect2(264, 567, 214, 188), Rect2(479, 567, 214, 188), Rect2(694, 567, 214, 188), Rect2(909, 567, 214, 188), Rect2(0, 756, 214, 188), Rect2(215, 756, 214, 188)],
		"burst": [Rect2(430, 756, 214, 188), Rect2(645, 756, 214, 188), Rect2(860, 756, 214, 188)], "shadow": Rect2(1075, 756, 214, 188),
		"colors": [Color("203426"), Color("385238"), Color("4c6442")]},
	{"name": "Sea almond", "leaves": [Rect2(0, 945, 134, 122), Rect2(135, 945, 134, 122), Rect2(270, 945, 134, 122)],
		"trunk": Rect2(405, 945, 48, 70), "cuts": [Rect2(454, 945, 48, 70), Rect2(503, 945, 48, 70), Rect2(552, 945, 48, 70)], "stump": Rect2(601, 945, 48, 70),
		"poses": [Rect2(650, 945, 214, 188), Rect2(865, 945, 214, 188), Rect2(0, 1134, 214, 188), Rect2(215, 1134, 214, 188), Rect2(430, 1134, 214, 188), Rect2(645, 1134, 214, 188), Rect2(860, 1134, 214, 188)],
		"burst": [Rect2(1075, 1134, 214, 188), Rect2(0, 1323, 214, 188), Rect2(215, 1323, 214, 188)], "shadow": Rect2(430, 1323, 214, 188),
		"colors": [Color("3c5634"), Color("6c7e4a"), Color("7e8e52")]},
]
const SUN := Rect2(645, 1323, 112, 84)
const CHIPS := [Rect2(758, 1323, 6, 6), Rect2(765, 1323, 6, 6), Rect2(772, 1323, 6, 6), Rect2(779, 1323, 6, 6)]
const LEAVES := [Rect2(786, 1323, 6, 6), Rect2(793, 1323, 6, 6), Rect2(800, 1323, 6, 6)]
const SMALL := [Rect2(807, 1323, 104, 56), Rect2(912, 1323, 104, 56), Rect2(1017, 1323, 104, 56), Rect2(1122, 1323, 104, 56), Rect2(0, 1512, 104, 56)]      # shake, three of the fall, landing
const SMALL_FOOT := Vector2(36, 48)
