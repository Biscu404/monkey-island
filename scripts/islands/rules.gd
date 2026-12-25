extends RefCounted
## What grows where, as data. island_decor.gd follows these on every island. The kinds are in objects.gd.
## Ground is "forest", "grass", "sand" or "ridge". `salt` picks the random numbers: give a new rule its own
## (not 30-31, 40-44, 90-93), and existing things stay exactly where they are.
## A list of [above, value] reads: the first line whose `above` the local noise beats. -INF = anywhere.

const RULES := {
	# Trees in four sizes, biggest first: a smaller one keeps away from the bigger (T.TREE_APART), across square
	# edges too. `margin`: how far past a square this size is worked out, so the next sizes see it.
	"trees": [
		{"kind": "giant_tree", "grid": 100.0, "gap": 210.0, "salt": 10, "noise": "mood", "margin": 340.0,
			"chance": {"forest": [[-INF, 0.55]], "grass": [[0.28, 0.14], [-0.12, 0.008]]}},
		{"kind": "medium_tree", "grid": 90.0, "gap": 110.0, "salt": 16, "noise": "mood", "margin": 220.0,
			"chance": {"forest": [[-INF, 0.55]], "grass": [[0.28, 0.36], [-0.12, 0.035], [-INF, 0.006]]}},
		{"kind": "small_tree", "grid": 80.0, "gap": 100.0, "salt": 110, "noise": "mood", "margin": 130.0,
			"chance": {"forest": [[-INF, 0.55]], "grass": [[0.28, 0.3], [-0.12, 0.04], [-INF, 0.012]]}},
		{"kind": "fallen_tree", "grid": 260.0, "gap": 300.0, "salt": 120, "noise": "mood", "margin": 0.0,
			"chance": {"forest": [[-INF, 0.4]], "grass": [[0.28, 0.45], [-0.12, 0.2], [-INF, 0.1]], "sand": [[-INF, 0.12]]}},
	],
	# Other solid things: at most one per `grid` square, never closer than `gap` to another of the same rule.
	"spread": [
		{"kind": "palm", "grid": 72.0, "gap": 68.0, "salt": 20, "noise": "group",        # groups on the beach, the odd one alone
			"chance": {"sand": [[0.22, 0.75], [-INF, 0.012]]}, "avoid": {"big": 90.0, "medium": 60.0, "small": 50.0, "fallen": 110.0}},
	],
	# Extra leaves with no trunk, so a forest's roof is closed.
	"roof": [{"kind": "leaf_roof", "grid": 150.0, "salt": 30, "ground": "forest"}],
	# Small things that never block. One try per `grid` square; [kind, up to] shares of a 0..1 roll.
	"scatter": {"grid": 56.0, "salt": 50, "ground": {
		"forest": {"noise": "mood", "zoom": 1.7, "mix": [[-INF, [["bush", 0.07], ["grass_tuft", 0.16]]]]},
		"grass": {"noise": "mood", "zoom": 1.7, "mix": [
			[0.15, [["bush", 0.09], ["grass_tuft", 0.44], ["rock", 0.45]]],
			[-0.2, [["grass_tuft", 0.2], ["bush", 0.225], ["rock", 0.235]]],
			[-INF, [["grass_tuft", 0.07]]]]},
		"sand": {"noise": "group", "zoom": 1.0, "mix": [
			[0.2, [["rock", 0.008], ["grass_tuft", 0.02]]],
			[-INF, [["rock", 0.008]]]]},
		"ridge": {"noise": "mood", "zoom": 1.7, "mix": [[-INF, [["rock", 0.3]]]]},
	}},
	# Something to look at beside the island's main route, about every `every` units.
	"features": {"every": 1000.0, "rocky": "rock", "front": "bush", "back": "grass_tuft", "tree": "medium_tree", "beach_tree": "palm"},
}
