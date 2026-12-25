extends RefCounted
## Made by tools/palm_art.py. Do not edit by hand: change the script and run it again.
## One record to each palm picture, in art pixels. `frame` is the first of five wind frames side by side;
## cuts and the stump lie on it; `poses` fall to the right with the foot on `pose_foot`; `nuts` (their middles)
## are from the foot; `sway` is how far they swing in each wind frame.

const ATLAS := preload("res://art/palm_cut.png")
const NUT := Rect2(0, 0, 9, 8)
const LITTLE_NUT := Rect2(10, 0, 4, 5)
# which pictures a palm of each look (young 0 1, middle 2 3, big 4 5) may wear; its place picks one
const WEARS := [[0], [1], [2, 2, 3, 4, 6], [2, 2, 3, 4, 6], [5, 5, 7], [5, 5, 7]]
const PALMS := [
	{"frame": Rect2(0, 9, 58, 49), "foot": Vector2(27, 44), "small": true,
		"cuts": [Rect2(0, 59, 58, 49), Rect2(59, 59, 58, 49), Rect2(118, 59, 58, 49)], "stump": Rect2(177, 59, 58, 49),
		"cuts_left": [Rect2(236, 59, 58, 49), Rect2(295, 59, 58, 49), Rect2(354, 59, 58, 49)],
		"poses": [Rect2(0, 109, 122, 83), Rect2(123, 109, 122, 83), Rect2(246, 109, 122, 83), Rect2(369, 109, 122, 83), Rect2(492, 109, 122, 83)], "pose_foot": Vector2(35, 48),
		"nuts": [Vector2(-2, -26), Vector2(4, -25), Vector2(1, -21), Vector2(7, -21), Vector2(-6, -21), Vector2(-2, -17)], "sway": [-3, -1, 0, 1, 3]},
	{"frame": Rect2(0, 193, 58, 49), "foot": Vector2(30, 44), "small": true,
		"cuts": [Rect2(0, 243, 58, 49), Rect2(59, 243, 58, 49), Rect2(118, 243, 58, 49)], "stump": Rect2(177, 243, 58, 49),
		"cuts_left": [Rect2(236, 243, 58, 49), Rect2(295, 243, 58, 49), Rect2(354, 243, 58, 49)],
		"poses": [Rect2(0, 293, 120, 82), Rect2(121, 293, 120, 82), Rect2(242, 293, 120, 82), Rect2(363, 293, 120, 82), Rect2(484, 293, 120, 82)], "pose_foot": Vector2(34, 48),
		"nuts": [Vector2(-5, -26), Vector2(1, -25), Vector2(-2, -21), Vector2(4, -21), Vector2(-9, -21), Vector2(-5, -17)], "sway": [-3, -1, 0, 1, 3]},
	{"frame": Rect2(0, 376, 78, 87), "foot": Vector2(24, 84), "small": false,
		"cuts": [Rect2(0, 464, 78, 87), Rect2(79, 464, 78, 87), Rect2(158, 464, 78, 87)], "stump": Rect2(237, 464, 78, 87),
		"cuts_left": [Rect2(316, 464, 78, 87), Rect2(395, 464, 78, 87), Rect2(474, 464, 78, 87)],
		"poses": [Rect2(0, 552, 208, 146), Rect2(209, 552, 208, 146), Rect2(418, 552, 208, 146), Rect2(627, 552, 208, 146), Rect2(836, 552, 208, 146)], "pose_foot": Vector2(58, 88),
		"nuts": [Vector2(12, -64), Vector2(19, -63), Vector2(16, -60), Vector2(9, -60), Vector2(23, -60), Vector2(13, -56)], "sway": [0, 0, 0, 0, 1]},
	{"frame": Rect2(0, 699, 92, 79), "foot": Vector2(12, 76), "small": false,
		"cuts": [Rect2(0, 779, 92, 79), Rect2(93, 779, 92, 79), Rect2(186, 779, 92, 79)], "stump": Rect2(279, 779, 92, 79),
		"cuts_left": [Rect2(372, 779, 92, 79), Rect2(465, 779, 92, 79), Rect2(558, 779, 92, 79)],
		"poses": [Rect2(0, 859, 252, 164), Rect2(253, 859, 252, 164), Rect2(506, 859, 252, 164), Rect2(759, 859, 252, 164), Rect2(1012, 859, 252, 164)], "pose_foot": Vector2(84, 80),
		"nuts": [Vector2(33, -56), Vector2(39, -57), Vector2(33, -51), Vector2(40, -51), Vector2(36, -61), Vector2(26, -51)], "sway": [0, 0, 0, 0, 1]},
	{"frame": Rect2(0, 1024, 56, 91), "foot": Vector2(27, 88), "small": false,
		"cuts": [Rect2(0, 1116, 56, 91), Rect2(57, 1116, 56, 91), Rect2(114, 1116, 56, 91)], "stump": Rect2(171, 1116, 56, 91),
		"cuts_left": [Rect2(228, 1116, 56, 91), Rect2(285, 1116, 56, 91), Rect2(342, 1116, 56, 91)],
		"poses": [Rect2(0, 1208, 162, 125), Rect2(163, 1208, 162, 125), Rect2(326, 1208, 162, 125), Rect2(489, 1208, 162, 125), Rect2(652, 1208, 162, 125)], "pose_foot": Vector2(33, 92),
		"nuts": [Vector2(-1, -72), Vector2(4, -71), Vector2(-6, -69), Vector2(-2, -65), Vector2(6, -65), Vector2(2, -77)], "sway": [0, 0, 0, 0, 1]},
	{"frame": Rect2(0, 1334, 88, 70), "foot": Vector2(41, 67), "small": false,
		"cuts": [Rect2(0, 1405, 88, 70), Rect2(89, 1405, 88, 70), Rect2(178, 1405, 88, 70)], "stump": Rect2(267, 1405, 88, 70),
		"cuts_left": [Rect2(356, 1405, 88, 70), Rect2(445, 1405, 88, 70), Rect2(534, 1405, 88, 70)],
		"poses": [Rect2(0, 1476, 177, 122), Rect2(178, 1476, 177, 122), Rect2(356, 1476, 177, 122), Rect2(534, 1476, 177, 122), Rect2(712, 1476, 177, 122)], "pose_foot": Vector2(51, 71),
		"nuts": [Vector2(-4, -43), Vector2(3, -41), Vector2(10, -44), Vector2(-1, -37), Vector2(7, -36), Vector2(14, -38)], "sway": [0, 0, 0, 0, 1]},
	{"frame": Rect2(0, 1599, 68, 85), "foot": Vector2(34, 82), "small": false,
		"cuts": [Rect2(0, 1685, 68, 85), Rect2(69, 1685, 68, 85), Rect2(138, 1685, 68, 85)], "stump": Rect2(207, 1685, 68, 85),
		"cuts_left": [Rect2(276, 1685, 68, 85), Rect2(345, 1685, 68, 85), Rect2(414, 1685, 68, 85)],
		"poses": [Rect2(0, 1771, 166, 124), Rect2(167, 1771, 166, 124), Rect2(334, 1771, 166, 124), Rect2(501, 1771, 166, 124), Rect2(668, 1771, 166, 124)], "pose_foot": Vector2(38, 86),
		"nuts": [Vector2(2, -60), Vector2(-5, -58), Vector2(9, -58), Vector2(-1, -54), Vector2(6, -54), Vector2(2, -65)], "sway": [0, 0, 0, 0, 1]},
	{"frame": Rect2(0, 1896, 89, 91), "foot": Vector2(44, 88), "small": false,
		"cuts": [Rect2(0, 1988, 89, 91), Rect2(90, 1988, 89, 91), Rect2(180, 1988, 89, 91)], "stump": Rect2(270, 1988, 89, 91),
		"cuts_left": [Rect2(360, 1988, 89, 91), Rect2(450, 1988, 89, 91), Rect2(540, 1988, 89, 91)],
		"poses": [Rect2(0, 2080, 194, 141), Rect2(195, 2080, 194, 141), Rect2(390, 2080, 194, 141), Rect2(585, 2080, 194, 141), Rect2(780, 2080, 194, 141)], "pose_foot": Vector2(49, 92),
		"nuts": [Vector2(13, -72), Vector2(19, -71), Vector2(-21, -47), Vector2(-16, -48), Vector2(-1, -59), Vector2(-8, -57)], "sway": [0, 0, 0, 0, 1]},
]


static func picture(look: int, at: Vector2) -> int:
	var wears: Array = WEARS[look]
	return wears[posmod(hash(Vector2i(at)), wears.size())]
