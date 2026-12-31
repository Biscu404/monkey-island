extends RefCounted
## Drawing helpers. Every function takes the CanvasItem to draw on, so the world
## and the HUD can share them. The island itself (ground, trees, palms) is pixel art
## in art/, painted by tools/gen_island_art.py; one art pixel = 2 world units.

const T = preload("res://scripts/tune.gd")
const Forest = preload("res://scripts/forest.gd")
const GROUND = preload("res://art/ground.png")
const TRUNKS = preload("res://art/trunks.png")
const CANOPY = preload("res://art/canopy.png")
const PALM = preload("res://art/palm.png")
const BAG := preload("res://art/things/bag.png")
const BAG_OPEN := preload("res://art/things/bag_open.png")
const CRATE := preload("res://art/things/crate.png")
const HOLE := preload("res://art/things/hole.png")
const EARTH := preload("res://art/things/fresh_earth.png")
const COCONUT_HANG := preload("res://art/things/coconut_hang.png")
const SEA := Color8(42, 74, 86)
const MAP_SIZE := Vector2(1600, 1600)

static var _canopy_img: Image

# One image file per thing, so new art only means replacing the file (docs/art-list.md). 1 art pixel = 2 world units.
const ITEM_ART := {
	"lizard": preload("res://art/items/item_lizard_grey.png"),
	"lizard_tail": preload("res://art/items/item_lizard_tail_grey.png"),
	"lizard_grey": preload("res://art/items/item_lizard_grey.png"),
	"lizard_sand": preload("res://art/items/item_lizard_sand.png"),
	"lizard_blue": preload("res://art/items/item_lizard_blue.png"),
	"lizard_slate": preload("res://art/items/item_lizard_slate.png"),
	"lizard_tail_grey": preload("res://art/items/item_lizard_tail_grey.png"),
	"lizard_tail_sand": preload("res://art/items/item_lizard_tail_sand.png"),
	"lizard_tail_blue": preload("res://art/items/item_lizard_tail_blue.png"),
	"lizard_tail_slate": preload("res://art/items/item_lizard_tail_slate.png"),
	"sweet_potato": preload("res://art/items/sweet_potato.png"),
	"cooked_sweet_potato": preload("res://art/items/cooked_sweet_potato.png"),
	"carrot": preload("res://art/items/carrot.png"),
	"pumpkin": preload("res://art/items/pumpkin.png"),
	"cooked_pumpkin": preload("res://art/items/cooked_pumpkin.png"),
	"pumpkin_seed": preload("res://art/items/pumpkin_seed.png"),
	"taro": preload("res://art/items/taro.png"),
	"cooked_taro": preload("res://art/items/cooked_taro.png"),
	"rope_cutting": preload("res://art/items/rope_cutting.png"),
	"strange_seed": preload("res://art/items/strange_seed.png"),
	"branch": preload("res://art/materials/branch.png"), "stone": preload("res://art/materials/stone.png"),
	"palm_leaf": preload("res://art/materials/palm_leaf.png"), "vine": preload("res://art/materials/vine.png"),
	"moss": preload("res://art/materials/moss.png"), "dry_grass": preload("res://art/materials/dry_grass.png"),
	"berries": preload("res://art/items/berries.png"),
	"digging_stick": preload("res://art/items/digging_stick.png"),
	"egg": preload("res://art/items/egg.png"), "cooked_egg": preload("res://art/items/cooked_egg.png"),
	"cooked_fish": preload("res://art/items/cooked_fish.png"), "cooked_big_fish": preload("res://art/items/cooked_big_fish.png"),
	"flint": preload("res://art/materials/flint.png"), "log": preload("res://art/materials/log.png"),
	"resin": preload("res://art/materials/resin.png"), "fibre": preload("res://art/materials/fibre.png"),
	"rope": preload("res://art/materials/rope.png"), "plank": preload("res://art/materials/plank.png"),
	"stone_axe": preload("res://art/items/stone_axe.png"), "flint_axe": preload("res://art/items/flint_axe.png"),
	"flint_pickaxe": preload("res://art/items/flint_pickaxe.png"), "stone_pickaxe": preload("res://art/items/stone_pickaxe.png"),
	"fishing_rod": preload("res://art/items/fishing_rod.png"),
	"half_coconut": preload("res://art/items/half_coconut.png"), "shell": preload("res://art/items/shell.png"),
	"shell_water": preload("res://art/items/shell_water.png"), "husk": preload("res://art/materials/husk.png"),
	"tinder": preload("res://art/materials/tinder.png"), "fire_bow": preload("res://art/items/fire_bow.png"),
	"steel": preload("res://art/materials/steel.png"), "clay": preload("res://art/materials/clay.png"),
	"torch": preload("res://art/items/torch.png"), "torch_lit": preload("res://art/items/torch_lit.png"),
	"charcoal": preload("res://art/materials/charcoal.png"), "pen": preload("res://art/items/pen.png"),
	"pen_charcoal": preload("res://art/items/pen_charcoal.png"),
	"coconut": preload("res://art/items/coconut.png"), "can": preload("res://art/items/can.png"),
	"bottle": preload("res://art/items/bottle.png"), "fish": preload("res://art/items/fish.png"),
	"big_fish": preload("res://art/items/big_fish.png"),
	"empty_can": preload("res://art/items/empty_can.png"), "empty_bottle": preload("res://art/items/empty_bottle.png"), "cutlass": preload("res://art/items/fire_axe.png"),
	"flint_knife": preload("res://art/items/flint_knife.png"), "flint_spear": preload("res://art/items/flint_spear.png"),
	"meat": preload("res://art/items/meat.png"), "cooked_meat": preload("res://art/items/cooked_meat.png"), "crab": preload("res://art/items/crab.png"), "cooked_crab": preload("res://art/items/cooked_crab.png"), "feather_white": preload("res://art/materials/feather_white.png"), "feather_red": preload("res://art/materials/feather_red.png"), "feather_blue": preload("res://art/materials/feather_blue.png"), "cloth": preload("res://art/materials/cloth.png"), "head_band": preload("res://art/items/head_band.png"), "red_claw": preload("res://art/materials/red_claw.png"), "snips": preload("res://art/items/snips.png"), "hook_rod": preload("res://art/items/hook_rod.png"), "pen_quill": preload("res://art/items/pen_quill.png"), "pen_red": preload("res://art/items/pen_red.png"),
}
const DEBRIS := {"scraps": preload("res://art/debris/scraps.png"), "seats": preload("res://art/debris/seats.png"),
	"suitcase_open": preload("res://art/debris/suitcase_open.png"), "suitcase_shut": preload("res://art/debris/suitcase_shut.png"),
	"wing_sheet": preload("res://art/debris/wing_sheet.png")}
const LANDMARK_ART := {
	"whale_bones": preload("res://art/landmarks/whale_skeleton.png"),
	"lone_tree": preload("res://art/landmarks/lone_tree.png"), "old_camp": preload("res://art/landmarks/old_camp.png"),
}
const LANDMARK_FOOT := {"whale_bones": 16.0, "lone_tree": 20.0, "old_camp": 38.0}   # how far below the spot each picture ends
const SPRING := preload("res://art/spots/spring.png")
const SPRING_EMPTY := preload("res://art/spots/spring_empty.png")
const FISH_SPOT := preload("res://art/spots/fish.png")   # four frames side by side
const ICON_WATER := preload("res://art/icons/water.png")
const ICON_HEART := preload("res://art/icons/heart.png")
# laid squares (bridge.gd) and the pieces of a rattle alarm (traps.gd)
const DECK_ART := {
	"plank_floor": preload("res://art/builds/plank_tile.png"), "plank_bridge": preload("res://art/builds/plank_tile.png"),
	"bridge_support": preload("res://art/builds/bridge_support.png"),
}
const ALARM_ART := {
	"alarm_post": preload("res://art/builds/alarm_post.png"), "alarm_shell": preload("res://art/builds/alarm_shell.png"),
	"alarm_can": preload("res://art/builds/alarm_can.png"), "alarm_moss": preload("res://art/builds/alarm_moss.png"),
}
# tied up: body and shirt apart like the knocked-down pair, ropes included
const TIED := preload("res://art/survivor/tied.png")
const TIED_SHIRT := preload("res://art/survivor/tied_shirt.png")
const ROPE := Color8(176, 146, 92)
# flames, smoke and what is smeared on a wall
const FLAME := preload("res://art/builds/flame.png")
const SMOKE := preload("res://art/builds/smoke.png")
const COATING := {"clay": preload("res://art/builds/wall_clay.png"), "resin": preload("res://art/builds/wall_resin.png")}
const PLACE_ART := {
	"berry_bush": preload("res://art/spots/berry_bush.png"), "berry_bush_empty": preload("res://art/spots/berry_bush_empty.png"),
	"water_pool": preload("res://art/spots/water_pool.png"), "water_pool_empty": preload("res://art/spots/water_pool_empty.png"),
	"fish_empty": preload("res://art/spots/fish_empty.png"),
}
# planted things, drawn standing on their spot (plants.gd); all made by tools/plant_art.lua
const PLANT_ART := {
	"sprout": preload("res://art/plants/sprout.png"),
	# only the preview while planting (world.gd plant_look): tall, drooping, lying flat
	"sprout_good": preload("res://art/plants/sprout_good.png"),
	"sprout_poor": preload("res://art/plants/sprout_poor.png"),
	"sprout_flat": preload("res://art/plants/sprout_flat.png"),
	"berry_young": preload("res://art/plants/berry_young.png"),
	"berry_young_sad": preload("res://art/plants/berry_young_sad.png"),
	"berry_full": preload("res://art/plants/berry_full.png"),
	"berry_full_sad": preload("res://art/plants/berry_full_sad.png"),
	"berry_ripe": preload("res://art/plants/berry_ripe.png"),
	"berry_ripe_sad": preload("res://art/plants/berry_ripe_sad.png"),
	"palm_young": preload("res://art/plants/palm_young.png"),
	"palm_young_sad": preload("res://art/plants/palm_young_sad.png"),
	"palm_full": preload("res://art/plants/palm_full.png"),
	"palm_full_sad": preload("res://art/plants/palm_full_sad.png"),
	"palm_ripe": preload("res://art/plants/palm_ripe.png"),
	"palm_ripe_sad": preload("res://art/plants/palm_ripe_sad.png"),
	"sweet_potato_young": preload("res://art/plants/sweet_potato_young.png"),
	"sweet_potato_young_sad": preload("res://art/plants/sweet_potato_young_sad.png"),
	"sweet_potato_full": preload("res://art/plants/sweet_potato_full.png"),
	"sweet_potato_full_sad": preload("res://art/plants/sweet_potato_full_sad.png"),
	"sweet_potato_ripe": preload("res://art/plants/sweet_potato_ripe.png"),
	"sweet_potato_ripe_sad": preload("res://art/plants/sweet_potato_ripe_sad.png"),
	"carrot_young": preload("res://art/plants/carrot_young.png"),
	"carrot_young_sad": preload("res://art/plants/carrot_young_sad.png"),
	"carrot_full": preload("res://art/plants/carrot_full.png"),
	"carrot_full_sad": preload("res://art/plants/carrot_full_sad.png"),
	"carrot_ripe": preload("res://art/plants/carrot_ripe.png"),
	"carrot_ripe_sad": preload("res://art/plants/carrot_ripe_sad.png"),
	"pumpkin_young": preload("res://art/plants/pumpkin_young.png"),
	"pumpkin_young_sad": preload("res://art/plants/pumpkin_young_sad.png"),
	"pumpkin_full": preload("res://art/plants/pumpkin_full.png"),
	"pumpkin_full_sad": preload("res://art/plants/pumpkin_full_sad.png"),
	"pumpkin_ripe": preload("res://art/plants/pumpkin_ripe.png"),
	"pumpkin_ripe_sad": preload("res://art/plants/pumpkin_ripe_sad.png"),
	"taro_young": preload("res://art/plants/taro_young.png"),
	"taro_young_sad": preload("res://art/plants/taro_young_sad.png"),
	"taro_full": preload("res://art/plants/taro_full.png"),
	"taro_full_sad": preload("res://art/plants/taro_full_sad.png"),
	"taro_ripe": preload("res://art/plants/taro_ripe.png"),
	"taro_ripe_sad": preload("res://art/plants/taro_ripe_sad.png"),
	"rope_bush_young": preload("res://art/plants/rope_bush_young.png"),
	"rope_bush_young_sad": preload("res://art/plants/rope_bush_young_sad.png"),
	"rope_bush_full": preload("res://art/plants/rope_bush_full.png"),
	"rope_bush_full_sad": preload("res://art/plants/rope_bush_full_sad.png"),
	"rope_bush_ripe": preload("res://art/plants/rope_bush_ripe.png"),
	"rope_bush_ripe_sad": preload("res://art/plants/rope_bush_ripe_sad.png"),
}
# what a material looks like where it grows, when that is not the thing you carry
const SPOT_ART := {"carrot": preload("res://art/spots/wild_carrot.png"), "pumpkin": preload("res://art/spots/wild_pumpkin.png")}
const BUILD_ART := {
	"chicken_pen": preload("res://art/builds/chicken_pen.png"),
	"leaf_shade": preload("res://art/builds/leaf_shade.png"),
	"campfire": preload("res://art/builds/campfire_lit.png"), "campfire_out": preload("res://art/builds/campfire_out.png"),
	"leaf_stash": preload("res://art/builds/leaf_stash.png"), "leaf_wall": preload("res://art/builds/leaf_wall.png"),
	"crafting_table": preload("res://art/builds/crafting_table.png"), "log_wall": preload("res://art/builds/log_wall.png"),
	"chest": preload("res://art/builds/chest.png"), "sign": preload("res://art/builds/sign.png"), "flag": preload("res://art/builds/flag.png"),
	"grave_marker": preload("res://art/builds/grave_marker.png"),
	# stand-ins (build() draws these out of other pictures): the texture here only gives their size
	"frame": preload("res://art/builds/leaf_wall.png"), "stone_wall": preload("res://art/builds/leaf_wall.png"),
	"stockpile": preload("res://art/builds/leaf_stash.png"),
	"gate": preload("res://art/builds/leaf_wall.png"),
	"hut_roof": preload("res://art/builds/leaf_shade.png"),
	# item recipes: the blueprint ghost is the item itself
	"fibre": preload("res://art/materials/fibre.png"), "rope": preload("res://art/materials/rope.png"),
	"plank": preload("res://art/materials/plank.png"), "stone_axe": preload("res://art/items/stone_axe.png"),
	"flint_pickaxe": preload("res://art/items/flint_pickaxe.png"), "stone_pickaxe": preload("res://art/items/stone_pickaxe.png"),
	"flint_axe": preload("res://art/items/flint_axe.png"), "fishing_rod": preload("res://art/items/fishing_rod.png"),
	"torch": preload("res://art/items/torch.png"), "digging_stick": preload("res://art/items/digging_stick.png"), "fire_bow": preload("res://art/items/fire_bow.png"),
	"half_coconut": preload("res://art/items/half_coconut.png"), "tinder_husk": preload("res://art/materials/tinder.png"),
	"tinder_grass": preload("res://art/materials/tinder.png"), "tinder_branch": preload("res://art/materials/tinder.png"),
	"pen": preload("res://art/items/pen.png"), "pen_charcoal": preload("res://art/items/pen_charcoal.png"),
	"plank_tile": preload("res://art/builds/plank_tile.png"), "bridge_support": preload("res://art/builds/bridge_support.png"),
	"shell_alarm": preload("res://art/builds/rattle_shells.png"), "can_alarm": preload("res://art/builds/rattle_cans.png"),
	"snare": preload("res://art/builds/snare.png"), "snare_sprung": preload("res://art/builds/snare_sprung.png"), "band_white": preload("res://art/builds/band_white.png"), "band_red": preload("res://art/builds/band_red.png"), "band_blue": preload("res://art/builds/band_blue.png"), "quill_pen": preload("res://art/items/pen_quill.png"), "rod_lure": preload("res://art/items/fishing_rod.png"), "rod_lure_tail": preload("res://art/items/fishing_rod.png"), "snips": preload("res://art/items/snips.png"), "hook_rod": preload("res://art/items/hook_rod.png"), "pen_red": preload("res://art/items/pen_red.png"),
	"flint_knife": preload("res://art/items/flint_knife.png"), "flint_spear": preload("res://art/items/flint_spear.png"),
}
# An unfinished build: a faint outline, plus one picture per material that has been put in. [material, which one],
# listed back to front. Files: art/builds/<kind>_part_<material>_<n>.png and <kind>_outline.png.
const BUILD_PARTS := {
	"chicken_pen": [["branch", 1], ["branch", 2], ["branch", 3], ["branch", 4], ["branch", 5], ["branch", 6], ["rope", 1], ["palm_leaf", 1], ["palm_leaf", 2]],
	"campfire": [["stone", 1], ["stone", 2], ["branch", 1], ["branch", 2]],
	"leaf_stash": [["palm_leaf", 1], ["palm_leaf", 2]],
	"leaf_wall": [["palm_leaf", 1], ["branch", 1], ["branch", 2], ["vine", 1], ["moss", 1]],
	"crafting_table": [["log", 1], ["log", 2], ["fibre", 1]],
	"log_wall": [["log", 1], ["log", 2], ["log", 3], ["rope", 1]],
	"chest": [["plank", 1], ["plank", 2], ["plank", 3], ["plank", 4], ["rope", 1], ["resin", 1]],
	"sign": [["plank", 1], ["plank", 2]],
	"grave_marker": [["plank", 1], ["branch", 1]],
	"flag": [["log", 1], ["palm_leaf", 1], ["palm_leaf", 2], ["fibre", 1]],
	"leaf_shade": [["palm_leaf", 1], ["palm_leaf", 2], ["branch", 1], ["branch", 2]],
	"fibre": [["vine", 1], ["palm_leaf", 1]],
	"rope": [["fibre", 1], ["fibre", 2], ["fibre", 3]],
	"plank": [["log", 1]],
	"stone_axe": [["branch", 1], ["stone", 1], ["rope", 1]],
	"flint_pickaxe": [["branch", 1], ["flint", 1], ["fibre", 1]],
	"stone_pickaxe": [["branch", 1], ["stone", 1], ["rope", 1]],
	"flint_axe": [["branch", 1], ["flint", 1], ["fibre", 1]],
	"fishing_rod": [["branch", 1], ["fibre", 1]],
	"digging_stick": [["branch", 1], ["stone", 1], ["fibre", 1]],
	"torch": [["branch", 1], ["resin", 1], ["dry_grass", 1], ["fibre", 1]],
	"fire_bow": [["branch", 1], ["fibre", 1]],
	"tinder_husk": [["husk", 1], ["stone", 1]],
	"tinder_grass": [["dry_grass", 1], ["stone", 1]],
	"tinder_branch": [["branch", 1], ["stone", 1]],
	"pen": [["branch", 1], ["flint", 1]],
	"pen_charcoal": [["pen", 1], ["charcoal", 1]],
	"plank_tile": [["plank", 1], ["plank", 2], ["rope", 1]],
	"bridge_support": [["stone", 1], ["stone", 2], ["stone", 3], ["stone", 4], ["log", 1], ["log", 2], ["log", 3], ["log", 4], ["rope", 1], ["rope", 2]],
	"shell_alarm": [["rope", 1], ["shell", 1], ["shell", 2]],
	"can_alarm": [["rope", 1], ["empty_can", 1], ["empty_can", 2]],
	"snare": [["rope", 1], ["branch", 1]],
	"quill_pen": [["feather_white", 1], ["charcoal", 1]],
	"rod_lure": [["fishing_rod", 1], ["feather_white", 1]],
	"rod_lure_tail": [["fishing_rod", 1], ["lizard_tail", 1]],
	"snips": [["red_claw", 1], ["fibre", 1]],
	"hook_rod": [["fishing_rod", 1], ["red_claw", 1]],
	"pen_red": [["pen", 1], ["red_claw", 1]],
	"band_white": [["fibre", 1], ["feather_white", 1]],
	"band_red": [["fibre", 1], ["feather_red", 1]],
	"band_blue": [["fibre", 1], ["feather_blue", 1]],
	"flint_knife": [["flint", 1], ["fibre", 1]],
	"flint_spear": [["branch", 1], ["branch", 2], ["flint", 1], ["fibre", 1]],
}
# how far below its spot the image ends
const BUILD_FOOT := {"chicken_pen": 34.0, "leaf_shade": 8.0, "campfire": 10.0, "campfire_out": 10.0, "leaf_stash": 6.0, "leaf_wall": 17.0,
	"crafting_table": 10.0, "log_wall": 17.0, "frame": 17.0, "stone_wall": 17.0, "gate": 17.0, "stockpile": 12.0, "hut_roof": 32.0, "chest": 8.0, "sign": 8.0, "flag": 6.0, "grave_marker": 9.0,
	"fibre": 16.0, "rope": 16.0, "plank": 16.0, "stone_axe": 16.0, "flint_axe": 16.0, "fishing_rod": 16.0, "torch": 16.0, "digging_stick": 16.0,
	"fire_bow": 16.0, "half_coconut": 16.0, "tinder_husk": 16.0, "tinder_grass": 16.0, "tinder_branch": 16.0, "pen": 16.0, "pen_charcoal": 16.0,
	"plank_tile": 16.0, "bridge_support": 16.0, "shell_alarm": 8.0, "can_alarm": 8.0,
	"snare": 6.0, "snare_sprung": 6.0, "quill_pen": 16.0, "rod_lure": 16.0, "rod_lure_tail": 16.0, "snips": 16.0, "hook_rod": 16.0, "pen_red": 16.0,
	"band_white": 16.0, "band_red": 16.0, "band_blue": 16.0, "flint_knife": 16.0, "flint_spear": 16.0,
	"flint_pickaxe": 16.0, "stone_pickaxe": 16.0}

const SHADOW := Color(0, 0, 0, 0.16)
const INK := Color("3b2f2f")


static func ellipse(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color) -> void:
	var key := [rx, ry, col]
	var mesh: ArrayMesh = _ellipses.get(key)
	if mesh == null:   # the shape and its triangles are worked out once, then only placed
		var pts := PackedVector2Array()
		for i in 24:
			var a := TAU * i / 24.0
			pts.append(Vector2(cos(a) * rx, sin(a) * ry))
		mesh = _flat_mesh(pts, Geometry2D.triangulate_polygon(pts), col)
		if _ellipses.size() < MESHES_MOST:
			_ellipses[key] = mesh
	ci.draw_mesh(mesh, null, Transform2D(0.0, c))


static var _ellipses := {}
const MESHES_MOST := 500   # past this many shapes of a kind, new ones are made afresh each time


static func _flat_mesh(pts: PackedVector2Array, idx: PackedInt32Array, col: Color) -> ArrayMesh:
	var cols := PackedColorArray()
	cols.resize(pts.size())
	cols.fill(col)
	return _colour_mesh(pts, cols, idx)


static func _colour_mesh(pts: PackedVector2Array, cols: PackedColorArray, idx: PackedInt32Array) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pts
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


static func text(ci: CanvasItem, pos: Vector2, s: String, size: int, col := Color.WHITE, outline := Color(0, 0, 0, 0.55)) -> void:
	size = maxi(size, 12)   # nothing smaller than 12 at 1280x720
	var f := ThemeDB.fallback_font
	var w := 1200.0
	var at := pos - Vector2(w / 2.0, 0)
	if outline.a > 0:
		ci.draw_string_outline(f, at, s, HORIZONTAL_ALIGNMENT_CENTER, w, size, 4, outline)
	ci.draw_string(f, at, s, HORIZONTAL_ALIGNMENT_CENTER, w, size, col)


static func text_width(s: String, size: int) -> float:
	size = maxi(size, 12)
	return ThemeDB.fallback_font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


static var _box := StyleBoxFlat.new()


static func round_rect(ci: CanvasItem, r: Rect2, col: Color, radius := 6, border := Color(0, 0, 0, 0), bw := 0) -> void:
	var sb := _box   # one box, set up again each time: draw() copies what it needs
	sb.bg_color = col
	sb.set_corner_radius_all(radius)
	sb.border_color = border
	sb.set_border_width_all(maxi(bw, 0))
	sb.draw(ci.get_canvas_item(), r)


# --- Island --------------------------------------------------------------------

static func island_r(a: float) -> float:
	return T.ISLAND_RADIUS + 18.0 * sin(3.0 * a) + 12.0 * sin(5.0 * a + 1.0) + 8.0 * sin(7.0 * a + 2.0)


static func _ring(scale: float, add: float, wob: float, phase: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 96:
		var a := TAU * i / 96.0
		pts.append(Vector2.from_angle(a) * (island_r(a) * scale + add + wob * sin(4.0 * a + phase)))
	return pts


static func island(ci: CanvasItem, t: float, decor: Array) -> void:
	ci.draw_rect(Rect2(-4000, -4000, 8000, 8000), SEA)
	ci.draw_texture_rect(GROUND, Rect2(Forest.ORIGIN, MAP_SIZE), false)
	# slow glints drifting on the water
	for d in decor:
		if d[0] == "wave":
			var p: Vector2 = d[1] + Vector2(sin(t * 0.5 + d[2]) * 6.0, 0)
			var a := 0.10 + 0.10 * sin(t * 1.3 + d[2])
			if a > 0.08:
				ci.draw_rect(Rect2(p.snapped(Vector2(2, 2)), Vector2(8, 2)), Color(0.75, 0.82, 0.76, a))


## The leaf roof, drawn on its own node above everyone (see world.gd).
static func canopy(ci: CanvasItem) -> void:
	ci.draw_texture_rect(CANOPY, Rect2(Forest.ORIGIN, MAP_SIZE), false)


## True when this world position is under the tree leaves.
static func under_canopy(pos: Vector2) -> bool:
	if _canopy_img == null:
		_canopy_img = CANOPY.get_image()
		if _canopy_img == null:
			return false
		if _canopy_img.is_compressed():
			_canopy_img.decompress()
	var px := Vector2i(((pos - Forest.ORIGIN) / Forest.UNIT).floor())
	if px.x < 0 or px.y < 0 or px.x >= _canopy_img.get_width() or px.y >= _canopy_img.get_height():
		return false
	return _canopy_img.get_pixelv(px).a > 0.5


static func trunk_rect(i: int) -> Rect2:
	var r: Rect2 = Forest.TREES[i][1]
	return Rect2(Forest.ORIGIN + r.position * Forest.UNIT, r.size * Forest.UNIT)


## see_through: you're standing behind this trunk, so draw it faint.
static func tree_trunk(ci: CanvasItem, i: int, see_through := false) -> void:
	var r: Rect2 = Forest.TREES[i][1]
	ci.draw_texture_rect_region(TRUNKS, trunk_rect(i), r, Color(1, 1, 1, 0.4 if see_through else 1.0))


static func make_decor() -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var out := []
	for i in 160:
		var a := rng.randf() * TAU
		out.append(["wave", Vector2.from_angle(a) * rng.randf_range(T.ISLAND_RADIUS + 70, 1400), rng.randf() * 10.0])
	return out


# --- Props --------------------------------------------------------------------

static func palm(ci: CanvasItem, p: Vector2, coconuts: int, t: float) -> void:
	var size := Vector2(PALM.get_width(), PALM.get_height()) * Forest.UNIT
	ci.draw_texture_rect(PALM, Rect2(p - Forest.PALM_ANCHOR * Forest.UNIT, size), false)
	var top := p + Vector2(12, -56)
	for i in coconuts:
		var c := top + Vector2(-6 + i * 5, 2 + (i % 2) * 3)
		ci.draw_rect(Rect2(c.snapped(Vector2(2, 2)), Vector2(4, 4)), Color8(72, 54, 36))
		ci.draw_rect(Rect2(c.snapped(Vector2(2, 2)), Vector2(2, 2)), Color8(104, 80, 54))


# The crashed plane lies in separate pieces (art/wreck, scripts/plane_layout.gd). Its pixels are
# finer than the rest of the world's: a survivor is 26 of them tall.
const PLANE_UNIT := 4.0 / 3.0
const PLANE_DIR := "res://art/wreck/A_island_hopper/"
const PLANE_SMOKE := {"cockpit": Vector2(-150, 2), "engine": Vector2(-146, -62), "body": Vector2(-48, -48)}   # where it smokes on day 1

static var _plane_art := {}


## One piece of the plane (or its "shadow") around the wreck spot `p`. On the first day it is
## sooty and smoulders.
static func plane_piece(ci: CanvasItem, p: Vector2, piece: Array, fresh: bool, t: float) -> void:
	var name: String = piece[0]
	var file: String = name + ("_smoulder" if fresh and name != "shadow" else "")
	if not _plane_art.has(file):
		_plane_art[file] = load(PLANE_DIR + file + ".png")
	var tex: Texture2D = _plane_art[file]
	var size := Vector2(tex.get_size())
	ci.draw_texture_rect(tex, Rect2(p + (Vector2(piece[1], piece[2]) - Vector2(floorf(size.x / 2.0), size.y)) * PLANE_UNIT, size * PLANE_UNIT), false)
	if fresh and PLANE_SMOKE.has(name):
		for i in 3:
			var k := fmod(t * 0.35 + i / 3.0, 1.0)
			ci.draw_circle(p + PLANE_SMOKE[name] + Vector2(sin(k * 6.0 + i) * 6.0, -k * 60.0), 7 + k * 13, Color(0.33, 0.32, 0.35, 0.6 * (1.0 - k)))


## The broken-off piece that washed ashore, its bottom a little below `p`, lying its own way.
static func washed_piece(ci: CanvasItem, p: Vector2, name: String, flip: bool, angle: float) -> void:
	if not _plane_art.has(name):
		_plane_art[name] = load(PLANE_DIR + name + ".png")
	var tex: Texture2D = _plane_art[name]
	var size := Vector2(tex.get_size()) * PLANE_UNIT
	ci.draw_set_transform(p, angle, Vector2(-1.0 if flip else 1.0, 1.0))
	ci.draw_texture_rect(tex, Rect2(Vector2(-size.x / 2.0, -size.y + 16.0), size), false)
	ci.draw_set_transform(Vector2.ZERO)


## Crates spilled out of the plane = loot left.
static func wreck_crates(ci: CanvasItem, p: Vector2, remaining: int) -> void:
	for i in mini(remaining, 5):
		var c := p + Vector2(-46 + i * 20, 74 + (i % 2) * 6)
		ci.draw_texture_rect(CRATE, Rect2(c - Vector2(10, 12), Vector2(20, 22)), false)


static func spring(ci: CanvasItem, p: Vector2, charges: int, full: int, t: float) -> void:
	var tex: Texture2D = SPRING if charges > 0 else SPRING_EMPTY
	var size := tex.get_size() * 2.0
	ci.draw_texture_rect(tex, Rect2((p - size / 2.0).round(), size), false)
	for i in charges:   # one sparkle for each drink left
		var a := TAU * i / maxf(1, charges) + t * 0.5
		var s := p + Vector2(cos(a) * 26, sin(a) * 13)
		var tw := 2.0 + 1.5 * sin(t * 4.0 + i)
		ci.draw_line(s - Vector2(tw, 0), s + Vector2(tw, 0), Color(0.77, 0.9, 0.84, 0.8), 2.0)
		ci.draw_line(s - Vector2(0, tw), s + Vector2(0, tw), Color(0.77, 0.9, 0.84, 0.8), 2.0)


## The fishing jetty: weathered planks from the beach out over the water, with
## rings on the water where the fish are.
static func jetty(ci: CanvasItem, spot: Vector2, water: Vector2, t: float) -> void:
	var d := (water - spot).normalized()
	var n := Vector2(-d.y, d.x)
	var a := spot - d * 22.0
	var b := spot + d * 64.0
	var hw := 14.0
	# posts under the far end
	for k in [0.55, 1.0]:
		var c := a.lerp(b, k)
		for side in [-1.0, 1.0]:
			ellipse(ci, c + n * hw * side + Vector2(0, 5), 4, 2, Color(0, 0, 0, 0.25))
			ci.draw_rect(Rect2(c + n * hw * side + Vector2(-2.5, -2), Vector2(5, 9)), Color8(58, 46, 36))
	ci.draw_colored_polygon(PackedVector2Array([a + n * hw + Vector2(0, 4), b + n * hw + Vector2(0, 4), b - n * hw + Vector2(0, 4), a - n * hw + Vector2(0, 4)]), Color(0, 0, 0, 0.22))
	ci.draw_colored_polygon(PackedVector2Array([a + n * hw, b + n * hw, b - n * hw, a - n * hw]), Color8(112, 92, 68))
	var planks := 11
	for i in planks + 1:
		var c := a.lerp(b, float(i) / planks)
		ci.draw_line(c + n * hw, c - n * hw, Color8(80, 64, 48), 1.5)
	ci.draw_line(a + n * hw, b + n * hw, Color8(140, 118, 88), 1.0)
	# rings where the fish are
	for i in 3:
		var k := fmod(t * 0.4 + i / 3.0, 1.0)
		var r := 6.0 + k * 26.0
		ci.draw_arc(water + Vector2(10, 6), r, 0, TAU, 28, Color(0.8, 0.86, 0.8, 0.28 * (1.0 - k)), 1.0)
	text(ci, b + Vector2(0, 26), "Fishing spot", 9, Color("e9eadf"))


## A rod and line from a fishing survivor to the float. `k` is how far the cast is (0..1):
## near the end the float bobs under as something bites (or doesn't).
static func fishing_line(ci: CanvasItem, p: Vector2, water: Vector2, k: float, t: float) -> void:
	var d := (water - p).normalized()
	var hand := p + Vector2(d.x * 7.0, -18)
	var tip := hand + d * 26.0 + Vector2(0, -16)
	ci.draw_line(hand, tip, Color8(92, 70, 46), 2.0)
	var bob := sin(t * 3.0) * 1.2
	if k > 0.85:
		bob = 3.0 + sin(t * 18.0) * 2.0
	var float_at := water + Vector2(0, bob)
	var mid := (tip + float_at) / 2.0 + Vector2(0, 10)
	ci.draw_polyline(PackedVector2Array([tip, tip.lerp(mid, 0.5) + Vector2(0, 3), mid, mid.lerp(float_at, 0.5) + Vector2(0, 2), float_at]), Color(0.9, 0.9, 0.85, 0.7), 1.0)
	ci.draw_circle(float_at, 2.5, Color8(196, 86, 64))
	ci.draw_circle(float_at + Vector2(0, -1), 1.2, Color8(230, 226, 210))
	ci.draw_arc(float_at + Vector2(0, 2), 5 + sin(t * 2.0), 0, TAU, 16, Color(0.8, 0.86, 0.8, 0.35), 1.0)


## A build standing on `p`. `tint` fades an outline that is still being filled.
static func build(ci: CanvasItem, p: Vector2, art: String, tint := Color.WHITE) -> void:
	if art == "frame":   # two of the leaf wall's branches
		for n in [1, 2]:
			build_layer(ci, p, "leaf_wall", "leaf_wall_part_branch_%d" % n, tint)
		return
	if art == "stone_wall":
		stone_wall(ci, p, tint)
		return
	if art == "gate":
		gate(ci, p, tint)
		return
	if art == "hut_roof":
		load("res://scripts/roof.gd").draw(ci, p, tint)
		return
	if art == "stockpile":
		rails(ci, p, tint)
		return
	if HOME_STANDINS.has(art):
		for row in HOME_STANDINS[art]:
			var tex: Texture2D = ITEM_ART[row[0]]
			var size: Vector2 = tex.get_size() * float(row[2])
			ci.draw_texture_rect(tex, Rect2((p + row[1] - size / 2.0).round(), size), false, tint)
		return
	ci.draw_texture_rect(BUILD_ART[art], build_rect(p, art), false, tint)


## Stand-ins for the home's three builds until they are drawn: the pictures of what goes in. [item, offset, size]
const HOME_STANDINS := {
	"seat": [["log", Vector2(0, -6), 2.0]],
	"mat": [["palm_leaf", Vector2(-9, 0), 1.6], ["palm_leaf", Vector2(9, 0), 1.6], ["palm_leaf", Vector2(0, 3), 1.6]],
	"bed": [["log", Vector2(0, -2), 2.4], ["palm_leaf", Vector2(6, -8), 1.7], ["dry_grass", Vector2(-10, -10), 1.2]],
}


## Stand-in for a gate: the frame's two posts and boards from the sign. Closed, the boards lie across and the rope
## holds them (untied it hangs low, cut it is gone); open, they stand swung back against the left post.
static func gate(ci: CanvasItem, p: Vector2, tint := Color.WHITE, open := false, tied := true, cut := false) -> void:
	build(ci, p, "frame", tint)
	if open:
		for i in 2:
			ci.draw_texture_rect_region(GATE_BOARD, Rect2((p + Vector2(-20 + i * 8, -18 - i * 4)).round(), Vector2(36, 14)), GATE_BOARD_AT, tint, true)
		return
	gate_parts(ci, p, tint, 2, 0)
	if not cut:
		var at := p + (Vector2(10, -6) if tied else Vector2(12, 8))
		ci.draw_texture_rect(ITEM_ART["rope"], Rect2((at - Vector2(8, 8)).round(), Vector2(16, 16)), false, tint)


## The boards and rope that are in so far.
static func gate_parts(ci: CanvasItem, p: Vector2, tint: Color, planks: int, ropes: int) -> void:
	for i in planks:
		ci.draw_texture_rect_region(GATE_BOARD, Rect2((p + Vector2(-18, -18 + i * 16)).round(), Vector2(36, 14)), GATE_BOARD_AT, tint)
	if ropes > 0:
		ci.draw_texture_rect(ITEM_ART["rope"], Rect2((p + Vector2(2, -14)).round(), Vector2(16, 16)), false, tint)


const GATE_BOARD := preload("res://art/builds/sign_part_plank_2.png")
const GATE_BOARD_AT := Rect2(1, 7, 18, 7)


## Stand-in for the stockpile: a branch picture at each end (`n` of the two), the pieces go between them.
static func rails(ci: CanvasItem, p: Vector2, tint := Color.WHITE, n := 2) -> void:
	var tex: Texture2D = ITEM_ART["branch"]
	var size := tex.get_size() * 1.5
	for i in n:
		ci.draw_texture_rect(tex, Rect2((p + Vector2(-30 + 60 * i, 0) - size / 2.0).round(), size), false, tint)


## Every piece lying in a stockpile, in three rows of four.
static func stocked(ci: CanvasItem, items: Array) -> void:
	for i in items.size():
		@warning_ignore("integer_division")
		item(ci, Vector2((i % 4 - 1.5) * 12.0, -10.0 + (i / 4) * 10.0), pic(items[i]), 0.65)


## Stand-in for a stone wall: the stone and clay item pictures piled up. `stones` and `clay` are how many are in.
static func stone_wall(ci: CanvasItem, p: Vector2, tint := Color.WHITE, stones := 3, clay := 1) -> void:
	var spots := [["stone", Vector2(-8, 6)], ["stone", Vector2(8, 6)], ["clay", Vector2(0, 0)], ["stone", Vector2(0, -9)]]
	var left := {"stone": stones, "clay": clay}
	for s in spots:
		if left[s[0]] <= 0:
			continue
		left[s[0]] -= 1
		var tex: Texture2D = ITEM_ART[s[0]]
		var size := tex.get_size() * 2.0
		ci.draw_texture_rect(tex, Rect2((p + s[1] - size / 2.0).round(), size), false, tint)


## The space that picture takes up.
static func build_rect(p: Vector2, art: String) -> Rect2:
	var size: Vector2 = BUILD_ART[art].get_size() * 2.0
	return Rect2((p + Vector2(-size.x / 2.0, BUILD_FOOT[art] - size.y)).round(), size)


## A food or water place, centred on its spot.
static func place(ci: CanvasItem, p: Vector2, art: String) -> void:
	var tex: Texture2D = PLACE_ART[art]
	var size := tex.get_size() * 2.0
	ci.draw_texture_rect(tex, Rect2((p - size / 2.0).round(), size), false)


## A material lying (or growing) at its spot.
static func spot(ci: CanvasItem, p: Vector2, kind: String) -> void:
	var tex: Texture2D = SPOT_ART.get(kind, ITEM_ART[kind])
	var size := tex.get_size() * 2.0
	if kind == "branch":
		size = Vector2.ONE * T.BRANCH_GROUND_SIZE
	ci.draw_texture_rect(tex, Rect2((p - size / 2.0).round(), size), false)


static func stash(ci: CanvasItem, p: Vector2, kind := "leaf_stash") -> void:
	ellipse(ci, p + Vector2(0, 4), 22, 7, SHADOW)
	build(ci, p, kind)


## One piece of a rattle alarm, centred on `p` with its foot a little below.
static func alarm_part(ci: CanvasItem, p: Vector2, art: String) -> void:
	var tex: Texture2D = ALARM_ART[art]
	var size := tex.get_size() * 2.0
	ci.draw_texture_rect(tex, Rect2((p + Vector2(-size.x / 2.0, 4.0 - size.y)).round(), size), false)


## Clay or resin smeared on the wall standing on the origin.
static func coating(ci: CanvasItem, kind: String, what: String) -> void:
	var r := build_rect(Vector2.ZERO, kind)
	var tex: Texture2D = COATING[what]
	var size := tex.get_size() * 2.0
	ci.draw_texture_rect(tex, Rect2((r.get_center() - size / 2.0).round(), size), false)


static func flames(ci: CanvasItem, t: float) -> void:
	for i in 3:
		var size := FLAME.get_size() * (1.7 + 0.35 * sin(t * 11.0 + i * 2.1))
		ci.draw_texture_rect(FLAME, Rect2(Vector2(-18.0 + i * 16.0, -6.0 - (i % 2) * 8.0) - Vector2(size.x / 2.0, size.y), size), false)


## A column of smoke rising from `p`.
static func smoke(ci: CanvasItem, p: Vector2, t: float) -> void:
	for i in 4:
		var k := fmod(t * 0.3 + i / 4.0, 1.0)
		var size := SMOKE.get_size() * (1.6 + 2.2 * k)
		ci.draw_texture_rect(SMOKE, Rect2(p + Vector2(sin(k * 6.0 + i) * 9.0, -k * 110.0) - size / 2.0, size), false, Color(1, 1, 1, 0.75 * (1.0 - k)))


static var _layers := {}   # file -> texture, for unfinished builds


static func _layer(file: String) -> Texture2D:
	if not _layers.has(file):   # kept here: a texture nothing holds is freed before it is drawn (white square)
		_layers[file] = load("res://art/builds/%s.png" % file)
	return _layers[file]


## A part or the outline of an unfinished build, placed exactly like the finished picture of that kind.
static func build_layer(ci: CanvasItem, p: Vector2, kind: String, file: String, tint := Color.WHITE) -> void:
	var tex := _layer(file)
	var size := tex.get_size() * 2.0
	ci.draw_texture_rect(tex, Rect2((p + Vector2(-size.x / 2.0, BUILD_FOOT[kind] - size.y)).round(), size), false, tint)


const BLUEPRINT := Color(1.6, 1.35, 0.25, 0.3)     # what is still missing: a faint yellow ghost
const BLUEPRINT_IN := Color(1.5, 1.25, 0.35, 0.8)  # what is in: yellow and still see-through, so it never looks finished


## A small thing being made, as a yellow ghost filled in part by part. `id` is its recipe.
static func half_made(ci: CanvasItem, p: Vector2, id: String, cost: Dictionary, need: Dictionary, s := 1.0) -> void:
	var tex: Texture2D = BUILD_ART[id]
	var size := tex.get_size() * 1.15 * s
	var box := Rect2(p - size / 2.0, size)
	ci.draw_texture_rect(tex, box, false, BLUEPRINT)
	for file in part_files(id, cost, need):
		ci.draw_texture_rect(_layer(file), box, false, BLUEPRINT_IN)
	if BUILD_PARTS.has(id):
		ci.draw_texture_rect(_layer(id + "_outline"), box, false, Color(1.2, 1.0, 0.4))


## The part pictures of `id` that are filled in, back to front. `need` is what is still missing of `cost`.
static func part_files(id: String, cost: Dictionary, need: Dictionary) -> Array:
	var out: Array = []
	var pictures: Array = BUILD_PARTS.get(id, [])
	for part in pictures:
		var k: String = part[0]
		var count := pictures.filter(func(x): return x[0] == k).size()   # pictures of this material
		var put_in: int = cost.get(k, 0) - need.get(k, 0)
		if put_in > 0 and part[1] <= ceili(put_in * count / float(cost[k])):
			out.append("%s_part_%s_%d" % [id, k, part[1]])
	return out


const CHARCOAL_PILE := preload("res://art/builds/charcoal_pile.png")


## The black pile left in a campfire that burned out, standing on the origin.
static func charcoal_pile(ci: CanvasItem) -> void:
	var size := CHARCOAL_PILE.get_size() * 2.0
	ci.draw_texture_rect(CHARCOAL_PILE, Rect2((Vector2(-size.x / 2.0, 10.0 - size.y)).round(), size), false)


## A picture on the ground, centred: 1 art pixel = 2 world units.
static func thing(ci: CanvasItem, p: Vector2, tex: Texture2D) -> void:
	var size := tex.get_size() * 2.0
	ci.draw_texture_rect(tex, Rect2(p - size / 2.0, size), false)


## Which picture an item has: a lizard and its tail have one per colour.
static func pic(it: Dictionary) -> String:
	return "%s_%s" % [it.type, it.look] if it.has("look") and it.type in ["lizard", "lizard_tail"] else it.type


static func item(ci: CanvasItem, p: Vector2, kind: String, s := 1.0) -> void:
	if ITEM_ART.has(kind):
		var tex: Texture2D = ITEM_ART[kind]
		var size := tex.get_size() * 1.15 * s
		ci.draw_texture_rect(tex, Rect2(p - size / 2.0, size), false)
		return


## The same picture in somebody's hand: the knife is small and held by its grip, the spear is a
## longer drawing of its own, and both point the way you face. Only looks, not how far they hit.
const SPEAR_HELD := preload("res://art/items/flint_spear_held.png")


static func held(ci: CanvasItem, hand: Vector2, kind: String, face: int, s := 1.0, grip := true) -> void:
	var tex: Texture2D = SPEAR_HELD if kind == "flint_spear" else (ITEM_ART.get(kind) if kind == "flint_knife" else null)
	if tex == null:
		item(ci, hand, kind, s)
		return
	var size := tex.get_size() * 1.15 * s * (0.7 if kind == "flint_knife" else 1.0)
	var at := hand
	if grip:   # the hand sits toward the butt, so the blade reaches out from it
		at += Vector2(face, -1) * size.x * (0.25 if kind == "flint_knife" else 0.15)
	ci.draw_texture_rect(tex, Rect2(at - size / 2.0, Vector2(size.x * face, size.y)), false)


# --- Survivors -------------------------------------------------------------------

# Knocked out: body and shirt apart, so the shirt still takes the player's colour.
const DOWN := preload("res://art/survivor/down.png")
const DOWN_SHIRT := preload("res://art/survivor/down_shirt.png")

const Pose = preload("res://scripts/pose.gd")

# 12 x 17 art pixels, one art pixel = 2 world units. Letters map to colors below;
# T/t (shirt) take the player's color, muted.
const BODY := [
	"....OOOO....",
	"...OHHHHO...",
	"..OHHHHHHO..",
	"..OHSSSSHO..",
	"..OSeSSeSO..",
	"..OSSSSSsO..",
	"...OBbBBO...",
	"..OTTTTTtOO.",
	".OSTTTtTTtSO",
	".OSTTTTTTtsO",
	".OsOTTTTtOsO",
	"..O.PPPPpO..",
]
const LEGS := [
	["...OPPpPPO..", "...OPPOPpO..", "...OPPOPpO..", "...OFFOFFO..", "....OO.OO..."],
	["...OPPpPPO..", "...OPPOPpO..", "..OPPO.OPpO.", "..OFFO.OFFO.", "...OO...OO.."],
	["...OPPpPPO..", "...OPPOPpO..", "...OPPOPpO..", "...OFFOFFO..", "....OO.OO..."],
	["...OPPpPPO..", "..OPPO.OPpO.", "..OPPO.OPpO.", "..OFFO..OFO.", "..OO.....O.."],
]
const SKIN := {"O": Color8(28, 24, 22), "H": Color8(52, 40, 32), "S": Color8(170, 128, 98), "s": Color8(140, 102, 78),
	"e": Color8(36, 30, 28), "B": Color8(70, 54, 42), "b": Color8(90, 70, 54), "P": Color8(82, 86, 92), "p": Color8(62, 66, 72),
	"F": Color8(44, 36, 30)}


## `lie` = lay the figure on its side around that point (`top_left` is then measured from it).
static func _sprite_rows(rows: Array, ci: CanvasItem, top_left: Vector2, pal: Dictionary, flip: bool, tint: Color, lie := Vector2.INF) -> void:
	if tint.a > 0:   # hurt or dead: the colours change from frame to frame, so it is drawn square by square
		for run in _runs_of(rows, flip):
			var col: Color = (pal[run[3]] as Color).lerp(Color(tint.r, tint.g, tint.b), tint.a)
			var box := _run_rect(run, top_left, lie)
			ci.draw_rect(box, col)
		return
	# the usual case: the whole picture as one mesh, made the first time someone looks like this
	var from := Vector2.ZERO if lie == Vector2.INF else lie
	var key := [rows, flip, pal["T"], top_left if lie != Vector2.INF else Vector2.ZERO, lie != Vector2.INF]
	var mesh: ArrayMesh = _people.get(key)
	if mesh == null:
		var pts := PackedVector2Array()
		var cols := PackedColorArray()
		var idx := PackedInt32Array()
		for run in _runs_of(rows, flip):
			var box := _run_rect(run, top_left if lie != Vector2.INF else Vector2.ZERO, Vector2.ZERO if lie != Vector2.INF else Vector2.INF)
			var n := pts.size()
			pts.append_array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)])
			var col: Color = pal[run[3]]
			cols.append_array([col, col, col, col])
			idx.append_array([n, n + 1, n + 2, n, n + 2, n + 3])
		mesh = _colour_mesh(pts, cols, idx)
		if _people.size() < MESHES_MOST:
			_people[key] = mesh
	ci.draw_mesh(mesh, null, Transform2D(0.0, top_left if lie == Vector2.INF else from))


static var _people := {}


static func _run_rect(run: Array, top_left: Vector2, lie: Vector2) -> Rect2:
	var u := 2.0
	var at := top_left + Vector2(run[0] * u, run[1] * u)
	var size := Vector2(run[2] * u, u)
	if lie != Vector2.INF:   # turned on its side: the run stands up
		at = lie + Vector2(at.y, -at.x - size.x)
		size = Vector2(u, size.x)
	return Rect2(at, size)


static var _runs := {}   # [rows, flipped] -> its runs, read out of the letters once


static func _runs_of(rows: Array, flip: bool) -> Array:
	var key := [rows, flip]
	if _runs.has(key):
		return _runs[key]
	var out: Array = []
	for j in rows.size():
		var row: String = rows[j]
		if flip:
			row = row.reverse()
		var i := 0
		while i < row.length():
			var ch := row[i]
			var from := i
			while i < row.length() and row[i] == ch:
				i += 1
			if ch != ".":
				out.append([from, j, i - from, ch])
	_runs[key] = out
	return out


static func survivor(ci: CanvasItem, p: Vector2, col: Color, face: float, asleep: bool, hurt: float, phase: float, moving: bool, swing: float, t: float, dead := false, downed := false, tied := false, pose := {}) -> void:
	var shirt := Color.from_hsv(col.h, col.s * 0.45, col.v * 0.62)
	var pal := SKIN.duplicate()
	pal["T"] = shirt
	pal["t"] = shirt.darkened(0.22)
	var tint := Color(0.8, 0.15, 0.1, clampf(hurt * 2.4, 0.0, 0.8))
	if dead:
		tint = Color(0.35, 0.37, 0.42, 0.6)
	p = p.snapped(Vector2(2, 2))
	ellipse(ci, p + Vector2(0, 1), 12, 4, Color(0, 0, 0, 0.22))
	if asleep:
		# lying on the ground, rotated onto its side
		var c := p + Vector2(0, -6)
		if downed and not dead:
			var at := Rect2(p + Vector2(-18, -20), DOWN.get_size() * 2.0)
			ci.draw_texture_rect(TIED if tied else DOWN, at, false, Color.WHITE.lerp(Color(tint, 1.0), tint.a))
			ci.draw_texture_rect(TIED_SHIRT if tied else DOWN_SHIRT, at, false, shirt.lerp(Color(tint, 1.0), tint.a))
		else:
			_sprite_rows(BODY + LEGS[0], ci, Vector2(-12, -17 * 2 + 12), pal, false, tint, c)
		if dead:
			return
		if downed:   # knocked out in a fight: a red cross, not a sleeping "z"
			var g := p + Vector2(0, -26)
			ci.draw_line(g + Vector2(-6, 0), g + Vector2(6, 0), Color("ff3b30"), 3.0)
			ci.draw_line(g + Vector2(0, -6), g + Vector2(0, 6), Color("ff3b30"), 3.0)
			return
		var z := fmod(t * 0.6, 1.0)
		text(ci, c + Vector2(16 + z * 8, -12 - z * 14), "z", 10, Color(1, 1, 1, 0.8 - z * 0.8))
		return
	var frame := 0
	if moving:
		frame = int(fmod(phase / 4.0, 4.0))
	var bob := -2.0 if moving and frame % 2 == 1 else 0.0
	var tl := p + Vector2(-12, -34 + bob)
	if not pose.is_empty():
		_posed(pose, ci, p + Vector2(-12, -34), pal, face < 0, tint)
	else:
		_sprite_rows(BODY, ci, tl, pal, face < 0, tint)
		_sprite_rows(LEGS[frame], ci, tl + Vector2(0, BODY.size() * 2), pal, face < 0, tint)
	if swing > 0:
		var c := p + Vector2(0, -18)
		var k := 1.0 - swing / 0.25
		var a0 := -1.2 + k * 1.6
		ci.draw_arc(c + Vector2(face * 6, 2), 24, a0 if face > 0 else PI - a0 - 1.0, (a0 if face > 0 else PI - a0 - 1.0) + 1.0, 10, Color(0.9, 0.88, 0.8, 0.7 * (1.0 - k)), 3.0)


## A hand in the air over someone lying down who is calling for help, waving a little.
static func raised_hand(ci: CanvasItem, p: Vector2, col: Color, t: float) -> void:
	var shirt := Color.from_hsv(col.h, col.s * 0.45, col.v * 0.62)
	var sway := 2.0 if fmod(t * 2.5, 2.0) < 1.0 else 0.0
	var at := p.snapped(Vector2(2, 2)) + Vector2(10, -16)
	ci.draw_rect(Rect2(at + Vector2(-1, -7), Vector2(6, 16)), Color(0.14, 0.1, 0.08, 0.8))
	ci.draw_rect(Rect2(at + Vector2(0, -6), Vector2(4, 14)), shirt)
	ci.draw_rect(Rect2(at + Vector2(sway - 3, -17), Vector2(10, 12)), Color(0.14, 0.1, 0.08, 0.8))
	ci.draw_rect(Rect2(at + Vector2(sway - 2, -12), Vector2(8, 6)), SKIN.S)
	for f in 3:   # fingers
		ci.draw_rect(Rect2(at + Vector2(sway - 2 + f * 3, -16), Vector2(2, 4)), SKIN.S)


## A posed figure: one mesh for each way of standing, made the first time it is seen.
static func _posed(pose: Dictionary, ci: CanvasItem, top_left: Vector2, pal: Dictionary, flip: bool, tint: Color) -> void:
	if tint.a > 0:   # hurt or dead: the colours change from frame to frame
		_cells(Pose.cells(pose, LEGS), ci, top_left, pal, flip, tint)
		return
	var key := [pose.upper, pose.head, pose.legs, pose.low, pose.back, pose.front, flip, pal["T"]]
	var mesh: ArrayMesh = _poses.get(key)
	if mesh == null:
		var cells := Pose.cells(pose, LEGS)
		var pts := PackedVector2Array()
		var cols := PackedColorArray()
		var idx := PackedInt32Array()
		for c in cells:
			var x: int = 11 - c.x if flip else c.x
			var at := Vector2(x, c.y) * 2.0
			var n := pts.size()
			pts.append_array([at, at + Vector2(2, 0), at + Vector2(2, 2), at + Vector2(0, 2)])
			var col: Color = pal[cells[c]]
			cols.append_array([col, col, col, col])
			idx.append_array([n, n + 1, n + 2, n, n + 2, n + 3])
		mesh = _colour_mesh(pts, cols, idx)
		if _poses.size() >= MESHES_MOST * 4:
			_poses.clear()
		_poses[key.duplicate(true)] = mesh
	ci.draw_mesh(mesh, null, Transform2D(0.0, top_left))


static var _poses := {}


static func _cells(cells: Dictionary, ci: CanvasItem, top_left: Vector2, pal: Dictionary, flip: bool, tint: Color) -> void:
	for c in cells:
		var col: Color = pal[cells[c]]
		if tint.a > 0:
			col = col.lerp(Color(tint.r, tint.g, tint.b), tint.a)
		var x: int = 11 - c.x if flip else c.x
		ci.draw_rect(Rect2(top_left + Vector2(x, c.y) * 2.0, Vector2(2, 2)), col)


## A piece of luggage from the wreck, gaping open once it has been searched.
static func bag(ci: CanvasItem, empty: bool) -> void:
	ci.draw_texture_rect(BAG_OPEN if empty else BAG, Rect2(-18, -22, 36, 26), false)


## The places to find (placeholder art), drawn with their foot at the origin.
static func landmark(ci: CanvasItem, kind: String, faint := false) -> void:
	var tex: Texture2D = LANDMARK_ART[kind]
	var size := tex.get_size() * 2.0
	ci.draw_texture_rect(tex, Rect2(Vector2(-size.x / 2.0, LANDMARK_FOOT[kind] - size.y), size), false, Color(1, 1, 1, 0.45 if faint and kind == "lone_tree" else 1.0))


static func bubble(ci: CanvasItem, anchor: Vector2, s: String) -> void:
	var size := 11
	var w := text_width(s, size) + 14
	var r := Rect2(anchor + Vector2(-w / 2.0, -26), Vector2(w, 22))
	ci.draw_colored_polygon(PackedVector2Array([anchor + Vector2(-5, -5), anchor + Vector2(5, -5), anchor + Vector2(0, 2)]), Color.WHITE)
	round_rect(ci, r, Color.WHITE, 8, Color("d9d2c5"), 1)
	text(ci, anchor + Vector2(0, -11), s, size, INK, Color(0, 0, 0, 0))


static func icon_food(ci: CanvasItem, p: Vector2) -> void:
	item(ci, p, "coconut", 1.0)


static func icon_water(ci: CanvasItem, p: Vector2) -> void:
	ci.draw_texture_rect(ICON_WATER, Rect2(p - Vector2(10, 10), Vector2(20, 20)), false)


static func icon_heart(ci: CanvasItem, p: Vector2) -> void:
	ci.draw_texture_rect(ICON_HEART, Rect2(p - Vector2(10, 10), Vector2(20, 20)), false)
