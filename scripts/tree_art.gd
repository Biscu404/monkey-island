extends RefCounted
## Made by tools/big_trees.lua. Do not edit by hand: change the script and run it again.
## Sizes are in art pixels. `half` = half the stem's width, `up` = foot to the middle of the crown.

const ATLAS := preload("res://art/trees/trees.png")
# big: kapok, strangler fig. medium: sea almond, island pine, trumpet tree. small: three looks.
const TREES := {
	"big": [
		{"name": "Kapok", "half": 17, "up": 112, "crown": Vector2(152, 132), "foot": Vector2(46, 119), "pose_foot": Vector2(88, 192),
			"crowns": [[Rect2(0, 0, 166, 146), Rect2(167, 0, 166, 146), Rect2(334, 0, 166, 146)], [Rect2(501, 0, 166, 146), Rect2(668, 0, 166, 146), Rect2(835, 0, 166, 146)], [Rect2(1002, 0, 166, 146), Rect2(1169, 0, 166, 146), Rect2(1336, 0, 166, 146)]],
			"trunk": Rect2(1503, 0, 92, 132), "cuts": [Rect2(1596, 0, 92, 132), Rect2(1689, 0, 92, 132), Rect2(0, 147, 92, 132)], "stump": Rect2(93, 147, 92, 132),
			"poses": [Rect2(186, 147, 357, 216), Rect2(544, 147, 357, 216), Rect2(902, 147, 357, 216), Rect2(1260, 147, 357, 216), Rect2(0, 364, 357, 216), Rect2(358, 364, 357, 216), Rect2(716, 364, 357, 216)],
			"burst": [Rect2(1074, 364, 357, 216), Rect2(1432, 364, 357, 216), Rect2(0, 581, 357, 216)], "shadow": Rect2(358, 581, 357, 216),
			"colors": [Color("2c442c"), Color("526a3e"), Color("6c7e4a")]},
		{"name": "Strangler fig", "half": 16, "up": 110, "crown": Vector2(146, 126), "foot": Vector2(46, 117), "pose_foot": Vector2(85, 187),
			"crowns": [[Rect2(716, 581, 160, 140), Rect2(877, 581, 160, 140), Rect2(1038, 581, 160, 140)], [Rect2(1199, 581, 160, 140), Rect2(1360, 581, 160, 140), Rect2(1521, 581, 160, 140)], [Rect2(0, 798, 160, 140), Rect2(161, 798, 160, 140), Rect2(322, 798, 160, 140)]],
			"trunk": Rect2(483, 798, 92, 130), "cuts": [Rect2(576, 798, 92, 130), Rect2(669, 798, 92, 130), Rect2(762, 798, 92, 130)], "stump": Rect2(855, 798, 92, 130),
			"poses": [Rect2(948, 798, 347, 211), Rect2(1296, 798, 347, 211), Rect2(0, 1010, 347, 211), Rect2(348, 1010, 347, 211), Rect2(696, 1010, 347, 211), Rect2(1044, 1010, 347, 211), Rect2(1392, 1010, 347, 211)],
			"burst": [Rect2(0, 1222, 347, 211), Rect2(348, 1222, 347, 211), Rect2(696, 1222, 347, 211)], "shadow": Rect2(1044, 1222, 347, 211),
			"colors": [Color("203426"), Color("385238"), Color("4c6442")]},
	],
	"medium": [
		{"name": "Sea almond", "half": 8, "up": 96, "crown": Vector2(98, 84), "foot": Vector2(22, 103), "pose_foot": Vector2(61, 152),
			"crowns": [[Rect2(1392, 1222, 112, 98), Rect2(1505, 1222, 112, 98), Rect2(1618, 1222, 112, 98)], [Rect2(0, 1434, 112, 98), Rect2(113, 1434, 112, 98), Rect2(226, 1434, 112, 98)], [Rect2(339, 1434, 112, 98), Rect2(452, 1434, 112, 98), Rect2(565, 1434, 112, 98)]],
			"trunk": Rect2(678, 1434, 44, 116), "cuts": [Rect2(723, 1434, 44, 116), Rect2(768, 1434, 44, 116), Rect2(813, 1434, 44, 116)], "stump": Rect2(858, 1434, 44, 116),
			"poses": [Rect2(903, 1434, 275, 176), Rect2(1179, 1434, 275, 176), Rect2(1455, 1434, 275, 176), Rect2(0, 1611, 275, 176), Rect2(276, 1611, 275, 176), Rect2(552, 1611, 275, 176), Rect2(828, 1611, 275, 176)],
			"burst": [], "shadow": Rect2(),
			"colors": [Color("3c5634"), Color("6c7e4a"), Color("7e8e52")]},
		{"name": "Island pine", "half": 7, "up": 76, "crown": Vector2(48, 108), "foot": Vector2(22, 83), "pose_foot": Vector2(36, 144),
			"crowns": [[Rect2(1104, 1611, 62, 122), Rect2(1167, 1611, 62, 122), Rect2(1230, 1611, 62, 122)], [Rect2(1293, 1611, 62, 122), Rect2(1356, 1611, 62, 122), Rect2(1419, 1611, 62, 122)], [Rect2(1482, 1611, 62, 122), Rect2(1545, 1611, 62, 122), Rect2(1608, 1611, 62, 122)]],
			"trunk": Rect2(1671, 1611, 44, 96), "cuts": [Rect2(1716, 1611, 44, 96), Rect2(0, 1788, 44, 96), Rect2(45, 1788, 44, 96)], "stump": Rect2(90, 1788, 44, 96),
			"poses": [Rect2(135, 1788, 192, 168), Rect2(328, 1788, 192, 168), Rect2(521, 1788, 192, 168), Rect2(714, 1788, 192, 168), Rect2(907, 1788, 192, 168), Rect2(1100, 1788, 192, 168), Rect2(1293, 1788, 192, 168)],
			"burst": [], "shadow": Rect2(),
			"colors": [Color("1f4542"), Color("37685a"), Color("487a66")]},
		{"name": "Trumpet tree", "half": 6, "up": 87, "crown": Vector2(72, 56), "foot": Vector2(22, 94), "pose_foot": Vector2(48, 129),
			"crowns": [[Rect2(1486, 1788, 86, 70), Rect2(1573, 1788, 86, 70), Rect2(1660, 1788, 86, 70)], [Rect2(0, 1957, 86, 70), Rect2(87, 1957, 86, 70), Rect2(174, 1957, 86, 70)], [Rect2(261, 1957, 86, 70), Rect2(348, 1957, 86, 70), Rect2(435, 1957, 86, 70)]],
			"trunk": Rect2(522, 1957, 44, 107), "cuts": [Rect2(567, 1957, 44, 107), Rect2(612, 1957, 44, 107), Rect2(657, 1957, 44, 107)], "stump": Rect2(702, 1957, 44, 107),
			"poses": [Rect2(747, 1957, 234, 153), Rect2(982, 1957, 234, 153), Rect2(1217, 1957, 234, 153), Rect2(1452, 1957, 234, 153), Rect2(0, 2111, 234, 153), Rect2(235, 2111, 234, 153), Rect2(470, 2111, 234, 153)],
			"burst": [], "shadow": Rect2(),
			"colors": [Color("2e5234"), Color("50794a"), Color("648c56")]},
	],
	"small": [
		{"name": "Twin stem", "half": 3, "up": 41, "crown": Vector2(58, 38), "foot": Vector2(18, 48), "pose_foot": Vector2(41, 74),
			"crowns": [[Rect2(705, 2111, 72, 52), Rect2(778, 2111, 72, 52), Rect2(851, 2111, 72, 52)], [Rect2(924, 2111, 72, 52), Rect2(997, 2111, 72, 52), Rect2(1070, 2111, 72, 52)], [Rect2(1143, 2111, 72, 52), Rect2(1216, 2111, 72, 52), Rect2(1289, 2111, 72, 52)]],
			"trunk": Rect2(1362, 2111, 36, 61), "cuts": [Rect2(1399, 2111, 36, 61), Rect2(1436, 2111, 36, 61), Rect2(1473, 2111, 36, 61)], "stump": Rect2(1510, 2111, 36, 61),
			"poses": [Rect2(1547, 2111, 148, 98), Rect2(0, 2265, 148, 98), Rect2(149, 2265, 148, 98), Rect2(298, 2265, 148, 98), Rect2(447, 2265, 148, 98), Rect2(596, 2265, 148, 98), Rect2(745, 2265, 148, 98)],
			"burst": [], "shadow": Rect2(),
			"colors": [Color("42683e"), Color("709552"), Color("8aab60")]},
		{"name": "Young round", "half": 3, "up": 51, "crown": Vector2(46, 38), "foot": Vector2(18, 58), "pose_foot": Vector2(35, 84),
			"crowns": [[Rect2(894, 2265, 60, 52), Rect2(955, 2265, 60, 52), Rect2(1016, 2265, 60, 52)], [Rect2(1077, 2265, 60, 52), Rect2(1138, 2265, 60, 52), Rect2(1199, 2265, 60, 52)], [Rect2(1260, 2265, 60, 52), Rect2(1321, 2265, 60, 52), Rect2(1382, 2265, 60, 52)]],
			"trunk": Rect2(1443, 2265, 36, 71), "cuts": [Rect2(1480, 2265, 36, 71), Rect2(1517, 2265, 36, 71), Rect2(1554, 2265, 36, 71)], "stump": Rect2(1591, 2265, 36, 71),
			"poses": [Rect2(1628, 2265, 151, 108), Rect2(0, 2374, 151, 108), Rect2(152, 2374, 151, 108), Rect2(304, 2374, 151, 108), Rect2(456, 2374, 151, 108), Rect2(608, 2374, 151, 108), Rect2(760, 2374, 151, 108)],
			"burst": [], "shadow": Rect2(),
			"colors": [Color("3c5634"), Color("6c7e4a"), Color("7e8e52")]},
		{"name": "Tall narrow", "half": 3, "up": 52, "crown": Vector2(30, 52), "foot": Vector2(18, 59), "pose_foot": Vector2(27, 92),
			"crowns": [[Rect2(912, 2374, 44, 66), Rect2(957, 2374, 44, 66), Rect2(1002, 2374, 44, 66)], [Rect2(1047, 2374, 44, 66), Rect2(1092, 2374, 44, 66), Rect2(1137, 2374, 44, 66)], [Rect2(1182, 2374, 44, 66), Rect2(1227, 2374, 44, 66), Rect2(1272, 2374, 44, 66)]],
			"trunk": Rect2(1317, 2374, 36, 72), "cuts": [Rect2(1354, 2374, 36, 72), Rect2(1391, 2374, 36, 72), Rect2(1428, 2374, 36, 72)], "stump": Rect2(1465, 2374, 36, 72),
			"poses": [Rect2(1502, 2374, 136, 116), Rect2(1639, 2374, 136, 116), Rect2(0, 2491, 136, 116), Rect2(137, 2491, 136, 116), Rect2(274, 2491, 136, 116), Rect2(411, 2491, 136, 116), Rect2(548, 2491, 136, 116)],
			"burst": [], "shadow": Rect2(),
			"colors": [Color("42683e"), Color("709552"), Color("8aab60")]},
	],
}
# fallen dry trees: the pictures are whole, notched, notched deeper, cut through
const FALLEN := [
	{"thick": 13, "foot": Vector2(56, 28), "a": Vector2(-35.9, -4.0), "b": Vector2(35.9, -9.0),
		"dry": [Rect2(685, 2491, 112, 45), Rect2(798, 2491, 112, 45), Rect2(911, 2491, 112, 45), Rect2(1024, 2491, 112, 45)],
		"moss": [Rect2(1137, 2491, 112, 45), Rect2(1250, 2491, 112, 45), Rect2(1363, 2491, 112, 45), Rect2(1476, 2491, 112, 45)]},
	{"thick": 11, "foot": Vector2(43, 35), "a": Vector2(-25.8, -18.7), "b": Vector2(25.8, 7.7),
		"dry": [Rect2(1589, 2491, 87, 61), Rect2(1677, 2491, 87, 61), Rect2(0, 2608, 87, 61), Rect2(88, 2608, 87, 61)],
		"moss": [Rect2(176, 2608, 87, 61), Rect2(264, 2608, 87, 61), Rect2(352, 2608, 87, 61), Rect2(440, 2608, 87, 61)]},
	{"thick": 15, "foot": Vector2(51, 45), "a": Vector2(-28.9, 8.5), "b": Vector2(28.9, -23.5),
		"dry": [Rect2(528, 2608, 102, 76), Rect2(631, 2608, 102, 76), Rect2(734, 2608, 102, 76), Rect2(837, 2608, 102, 76)],
		"moss": [Rect2(940, 2608, 102, 76), Rect2(1043, 2608, 102, 76), Rect2(1146, 2608, 102, 76), Rect2(1249, 2608, 102, 76)]},
	{"thick": 12, "foot": Vector2(36, 46), "a": Vector2(-17.2, -28.1), "b": Vector2(17.2, 16.1),
		"dry": [Rect2(1352, 2608, 72, 81), Rect2(1425, 2608, 72, 81), Rect2(1498, 2608, 72, 81), Rect2(1571, 2608, 72, 81)],
		"moss": [Rect2(1644, 2608, 72, 81), Rect2(1717, 2608, 72, 81), Rect2(0, 2690, 72, 81), Rect2(73, 2690, 72, 81)]},
]
const SUN := Rect2(146, 2690, 140, 104)
const CHIPS := [Rect2(287, 2690, 6, 6), Rect2(294, 2690, 6, 6), Rect2(301, 2690, 6, 6), Rect2(308, 2690, 6, 6)]
const LEAVES := [Rect2(315, 2690, 6, 6), Rect2(322, 2690, 6, 6), Rect2(329, 2690, 6, 6)]
