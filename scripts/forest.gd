extends RefCounted
## Made by tools/gen_island_art.py. Do not edit by hand: change the script and run it again.

const UNIT := 2.0          # world units per art pixel
const ORIGIN := Vector2(-800, -800)   # world position of art pixel (0, 0)
const PALM_ANCHOR := Vector2(32, 58)
# [world position of the trunk base, trunk region in art/trunks.png]
const TREES := [
	[Vector2(62, -188), Rect2(412, 259, 38, 53)],
	[Vector2(-3, -122), Rect2(381, 296, 36, 49)],
	[Vector2(-87, -82), Rect2(339, 316, 36, 49)],
	[Vector2(-206, -64), Rect2(278, 322, 38, 52)],
	[Vector2(-79, 16), Rect2(342, 362, 38, 52)],
	[Vector2(-191, 52), Rect2(286, 378, 38, 54)],
	[Vector2(-101, 122), Rect2(331, 414, 38, 53)],
	[Vector2(30, 146), Rect2(395, 417, 40, 62)],
	[Vector2(234, 164), Rect2(500, 437, 36, 51)],
	[Vector2(128, 208), Rect2(445, 451, 40, 59)],
	[Vector2(-24, 198), Rect2(370, 456, 36, 49)],
	[Vector2(203, 256), Rect2(483, 482, 38, 52)],
	[Vector2(287, 322), Rect2(525, 508, 38, 59)],
]
