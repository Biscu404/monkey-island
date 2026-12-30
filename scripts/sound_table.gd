extends RefCounted
## Every sound in the game, one entry each. Adding a sound is files in art/sounds/ and an entry here (and its
## line in docs/sound-credits.md); sound.gd needs no new code.
##
##   files  one or more versions; one is picked each time, never the same twice running
##   db     loudness of this sound against the others
##   range  how far off it is heard, in world units (noise.gd's distances, so ears and eyes agree)
##   prio   who wins when it is busy: 1 danger to you, 2 what you do, 3 other players,
##          4 animals, fires and traps, 5 wind, waves and leaves
##   group  optional: sounds that share one cap on how many sound at once (GROUPS)

const T = preload("res://scripts/tune.gd")

const CHOP := "res://art/sounds/chop/"

const SOUNDS := {
	"chop_small": {"files": [CHOP + "small.wav"], "db": 0.0, "range": T.CHOP_NOISE_RANGE, "prio": 3, "group": "chop"},
	"chop_medium": {"files": [CHOP + "medium.wav"], "db": 0.0, "range": T.CHOP_NOISE_RANGE, "prio": 3, "group": "chop"},
	"chop_big": {"files": [CHOP + "big.wav"], "db": 0.0, "range": T.CHOP_NOISE_RANGE, "prio": 3, "group": "chop"},
	"chop_fallen": {"files": [CHOP + "fallen.wav"], "db": 0.0, "range": T.CHOP_NOISE_RANGE, "prio": 3, "group": "chop"},
}

const GROUPS := {"chop": 6}

## tree size (T.TREE_SIZES) -> its chop. Palms sound like the tree of their thickness.
const CHOP_BY_SIZE := {"fallen": "chop_fallen", "small": "chop_small", "medium": "chop_medium", "big": "chop_big",
	"thin_palm": "chop_small", "thick_palm": "chop_medium"}

## The quiet background loop of each area: area name (island_map.area_at) -> {"file": path, "db": loudness}.
## "" is used where an area has none of its own.
const LOOPS := {}
