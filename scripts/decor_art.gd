extends RefCounted
## Made by tools/gen_decor_art.py. Do not edit by hand: change the script and run it again.

const ATLAS := preload("res://art/decor.png")
const GRAIN := preload("res://art/grain.png")
const WATER := preload("res://art/water.png")

const FRAMES := 5        # wind frames per palm, side by side; frame 2 is at rest
# [first frame, trunk base inside it]: small a, small b, middle a, middle b, large a, large b
const PALMS := [
	[Rect2(0, 0, 58, 49), Vector2(27, 44)],
	[Rect2(292, 0, 58, 49), Vector2(30, 44)],
	[Rect2(0, 51, 96, 80), Vector2(44, 75)],
	[Rect2(482, 51, 96, 80), Vector2(51, 75)],
	[Rect2(0, 133, 144, 120), Vector2(67, 115)],
	[Rect2(0, 255, 144, 120), Vector2(76, 115)],
]
const BLOBS := [Rect2(722, 255, 122, 110), Rect2(846, 255, 96, 92), Rect2(0, 377, 122, 110), Rect2(124, 377, 96, 92)]
const TRUNKS := [Rect2(222, 377, 40, 62), Rect2(264, 377, 36, 49), Rect2(302, 377, 38, 52)]
const BUSHES := [Rect2(342, 377, 22, 20), Rect2(366, 377, 21, 15), Rect2(389, 377, 26, 18), Rect2(417, 377, 15, 13)]
const ROCKS := [Rect2(434, 377, 18, 14), Rect2(454, 377, 26, 20), Rect2(482, 377, 36, 26), Rect2(520, 377, 14, 12)]
const TUFTS := [Rect2(536, 377, 14, 10), Rect2(552, 377, 14, 10), Rect2(568, 377, 14, 10), Rect2(584, 377, 14, 10)]
