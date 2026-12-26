extends RefCounted
## What the scenery is made of (scenery.gd places it). A piece is a PNG name in art/plants, wood, rocks, debris,
## shore or ground. Only looks: nothing here blocks, can be used or is sent to anyone.

## A group is one large piece, two or three medium ones and five to twelve small ones around it.
const GROUPS := {
	"rocks": {"large": "rock_group_1", "mids": ["fern_1", "bush_large_1", "fern_2"], "smalls": ["grass_low_2", "flowers_white", "pebbles", "ground_leaf_1", "grass_low_1", "pebbles", "grass_low_2"]},
	"leaves": {"large": "big_leaf_1", "mids": ["fern_2", "big_leaf_2"], "smalls": ["flowers_violet", "ground_leaf_2", "grass_low_3", "pebbles", "grass_low_1", "ground_leaf_1"]},
	"bush": {"large": "bush_large_2", "mids": ["rock_group_2", "big_leaf_2"], "smalls": ["flowers_yellow", "grass_low_4", "grass_low_2", "ground_leaf_1", "flowers_yellow", "pebbles"]},
	"round_bush": {"large": "bush_large_1", "mids": ["bush_large_2", "fern_1"], "smalls": ["flowers_white", "flowers_yellow", "flowers_violet", "grass_low_2", "ground_leaf_1", "flowers_white", "grass_low_1"]},
	"dry": {"large": "rock_group_2", "mids": ["tall_grass_edge_1", "tall_grass_edge_1"], "smalls": ["grass_low_4", "pebbles", "grass_low_4", "grass_low_1", "pebbles", "grass_low_4"]},
	"logs": {"large": "big_leaf_1", "mids": ["fern_1", "fern_2"], "smalls": ["leaf_litter_1", "ground_leaf_2", "leaf_litter_2", "grass_low_3", "ground_leaf_1", "leaf_litter_1"]},
	"grove": {"large": "big_leaf_2", "mids": ["fern_2", "fern_1"], "smalls": ["leaf_litter_2", "ground_leaf_2", "leaf_litter_1", "grass_low_3", "ground_leaf_2"]},
	"shore": {"large": "driftwood_2", "mids": ["rock_group_2", "beach_shrub_1"], "smalls": ["pebbles", "shells", "seaweed_1", "pebbles", "beach_vine_1", "shells"]},
	"beach_rocks": {"large": "rock_group_1", "mids": ["rock_group_2", "rock_group_2"], "smalls": ["pebbles", "seaweed_1", "pebbles", "shells", "seaweed_1", "pebbles"]},
	"beach_green": {"large": "beach_shrub_2", "mids": ["beach_shrub_1", "beach_vine_2"], "smalls": ["beach_vine_1", "shells", "pebbles", "beach_vine_2", "pebbles"]},
}

## An area's own mix: `groups` by the ground they stand on, the low plants of its grass (repeats make a piece
## common), and how much of its ground patches are dry or bare (the rest is dark grass).
const _LOW := ["grass_low_1", "grass_low_1", "grass_low_1", "grass_low_2", "grass_low_2", "grass_low_2", "grass_low_3", "grass_low_3", "ground_leaf_1", "ground_leaf_2", "pebbles"]
const _FLOWERS := ["flowers_white", "flowers_yellow", "flowers_violet"]
const FOREST_LOW := ["ground_leaf_1", "ground_leaf_2", "ground_leaf_2", "leaf_litter_1", "leaf_litter_2", "grass_low_3", "fern_1", "fern_2"]
const SAND_LOW := ["pebbles", "pebbles", "shells", "beach_vine_1", "beach_vine_2", "sand_ripples"]

static var MIXES := {
	"general": {"grass": ["rocks", "leaves", "bush"], "low": _LOW + _FLOWERS, "dry": 0.25, "bare": 0.2},
	"crash_beach": {"grass": ["rocks", "dry"], "low": _LOW + ["grass_low_4", "grass_low_4"], "dry": 0.3, "bare": 0.5},
	"wreck_trail": {"grass": ["rocks", "bush", "dry"], "low": _LOW + ["grass_low_4"], "dry": 0.3, "bare": 0.4},
	"south_meadows": {"grass": ["dry", "dry", "rocks"], "low": ["grass_low_4", "grass_low_4", "grass_low_4", "grass_low_2", "grass_low_1", "pebbles", "flowers_yellow"], "dry": 0.55, "bare": 0.3},
	"berry_meadow": {"grass": ["round_bush", "round_bush", "leaves"], "low": _LOW + _FLOWERS + _FLOWERS + _FLOWERS, "dry": 0.2, "bare": 0.05},
	"small_grove": {"grass": ["grove", "logs", "leaves"], "low": ["ground_leaf_1", "ground_leaf_2", "ground_leaf_2", "grass_low_3", "grass_low_1", "fern_1", "fern_2", "leaf_litter_1", "leaf_litter_2"], "dry": 0.0, "bare": 0.15},
	"lake_shore": {"grass": ["leaves", "leaves", "rocks"], "low": _LOW + ["ground_leaf_1", "pebbles", "pebbles", "flowers_white"], "dry": 0.05, "bare": 0.15},
	"west_bay": {"grass": ["rocks", "dry"], "low": _LOW + ["grass_low_4", "pebbles"], "dry": 0.35, "bare": 0.35},
	"southwest_hook": {"grass": ["dry", "rocks"], "low": ["grass_low_4", "grass_low_4", "grass_low_1", "pebbles", "pebbles", "shells"], "dry": 0.35, "bare": 0.55},
}
