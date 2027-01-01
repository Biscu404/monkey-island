extends RefCounted
## Every kind of object on an island, defined ONCE: how it looks, what it blocks and what you can do with it.
## Both islands use these. To add a new kind: add it here, then name it in an area rule (islands/rules.gd) or place
## it in an island's object list (islands/*.gd). Every kind must also be on the small test island (self-test), except
## the ones marked sector_only.
##
##   look       how it is drawn: tree, palm, roof, flat, young (a small or medium tree) | fallen (a dry log) | spring, fishing,
##              wreck, item, stash (things with a state) | material (a spot to pick up from) |
##              build (made by survivors) | marker (a planned spot) | bag | landmark | none
##   block      radius around its foot that stops you walking (0 = walk through)
##   clear      no trunk or leaves grow this close to a placed one
##   use        what E does there (the world.gd action); reach = extra reach for big things
##   res        what it holds: coconut, berries, fish or water (the stock is shared by every spot of one `group`)
##   build_gap  no stash may be built this close

const A = preload("res://scripts/decor_art.gd")
const T = preload("res://scripts/tune.gd")

const KINDS := {
	# --- scenery ------------------------------------------------------------
	"giant_tree": {"look": "tree", "block": 32.0, "clear": 120.0},   # the big ones: which (tree_art.gd) comes from where it stands
	# sizes: [share up to, [sprites in art/decor.png]] - small, middle, large
	"palm": {"look": "palm", "sizes": [[0.2, [0, 1]], [0.62, [2, 3]], [1.0, [4, 5]]], "block": 12.0, "clear": 100.0},
	"leaf_roof": {"look": "roof"},
	"bush": {"look": "flat", "sprites": A.BUSHES},
	"rock": {"look": "flat", "sprites": A.ROCKS},
	"grass_tuft": {"look": "flat", "sprites": A.TUFTS},
	"medium_tree": {"look": "young", "block": 14.0, "clear": 60.0},
	"small_tree": {"look": "young", "block": 8.0, "clear": 40.0},   # an axe fells it, the stump grows back
	"snapped_tree": {"look": "young", "block": 10.0, "clear": 40.0},   # a snapped pine: cut like a small tree
	"fallen_tree": {"look": "fallen", "block": 13.0, "clear": 150.0},   # a dry log on the ground: free to cut

	# --- things you can use --------------------------------------------------
	"spring": {"look": "spring", "use": "water", "res": "water", "reach": 30.0, "clear": 190.0, "build_gap": T.STASH_GAP + 30.0},
	"fishing_spot": {"look": "fishing", "use": "fish", "res": "fish", "clear": 190.0},
	"fishing_mark": {"look": "fishing", "use": "fish", "res": "fish", "clear": 90.0},     # the other planned fishing spots
	"water_mark": {"look": "water", "use": "water", "res": "water", "clear": 90.0},       # the other planned drinking spots
	"berry_bush": {"look": "berries", "clear": 90.0},   # a clump of four bushes stands here (island_decor.gd)
	"wreck": {"look": "wreck", "use": "wreck", "reach": 40.0, "clear": 280.0, "build_gap": T.STASH_GAP + 50.0},
	"loose_branch": {"look": "item", "item": "branch"},
	"loose_stone": {"look": "item", "item": "stone"},
	"loose_knife": {"look": "item", "item": "flint_knife"},
	"loose_spear": {"look": "item", "item": "flint_spear"},
	"bag": {"look": "bag", "sector_only": true, "use": "bag", "clear": 90.0, "build_gap": T.STASH_GAP},   # one thing inside, once
	# places to find (sector 1)
	"whale_bones": {"look": "landmark", "sector_only": true, "clear": 260.0, "build_gap": 160.0},
	"lone_tree": {"look": "landmark", "sector_only": true, "clear": 260.0, "block": T.LONE_TREE_BLOCK, "build_gap": 120.0},
	"old_camp": {"look": "landmark", "sector_only": true, "clear": 110.0, "build_gap": 120.0},
	"stash": {"look": "stash", "use": "stash", "built": true},   # built by survivors, never placed
	"campfire": {"look": "build", "built": true},
	"leaf_wall": {"look": "build", "built": true},
	"frame": {"look": "build", "built": true},
	"stone_wall": {"look": "build", "built": true},
	"stockpile": {"look": "build", "built": true},
	"hut_roof": {"look": "build", "built": true},
	"gate": {"look": "build", "built": true},
	"leaf_shade": {"look": "build", "built": true},
	"crafting_table": {"look": "build", "built": true},
	"log_wall": {"look": "build", "built": true},
	"chest": {"look": "stash", "use": "stash", "built": true},
	"snare": {"look": "build", "built": true},

	# --- material spots: where they are is in tune.gd (MAT_RULES) -------------
	"branch_spot": {"look": "material", "item": "branch"},
	"stone_spot": {"look": "material", "item": "stone"},
	"palm_leaf_spot": {"look": "material", "item": "palm_leaf"},
	"vine_spot": {"look": "material", "item": "vine"},
	"moss_spot": {"look": "material", "item": "moss"},
	"dry_grass_spot": {"look": "material", "item": "dry_grass"},
	"flint_spot": {"look": "material", "item": "flint"},
	"carrot_spot": {"look": "material", "item": "carrot"},
	"pumpkin_spot": {"look": "material", "item": "pumpkin"},

	# --- planned spots: a mark and a name, nothing happens there yet ---------
	"crab_rocks": {"look": "marker", "shape": "crabs", "clear": 90.0},
	"aircraft_part": {"look": "marker", "shape": "plane", "clear": 90.0},
	"luggage": {"look": "marker", "shape": "case", "clear": 90.0},
	"ruins": {"look": "marker", "shape": "ruin", "clear": 90.0},
	"wreck_piece": {"look": "marker", "shape": "hull", "clear": 90.0},
	"cover_rock": {"look": "marker", "shape": "", "clear": 90.0},     # these five show only their name
	"debris": {"look": "marker", "shape": "", "clear": 90.0},
	"palm_mark": {"look": "marker", "shape": "", "clear": 90.0},
	"islet_mark": {"look": "marker", "shape": "", "clear": 90.0},
	"pass_mark": {"look": "marker", "shape": "", "clear": 90.0},
	"coconut_mark": {"look": "none", "clear": 90.0},                  # planning notes, never drawn
	"area_mark": {"look": "none", "clear": 90.0},
}

const SCENERY := ["tree", "palm", "roof", "flat", "young", "fallen"]   # looks that island_decor.gd grows and draws
