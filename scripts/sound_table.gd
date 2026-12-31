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

const DIR := "res://art/sounds/"
const CHOP := "res://art/sounds/chop/"

const SOUNDS := {
	"chop_small": {"files": [CHOP + "small.wav"], "db": 0.0, "range": T.CHOP_NOISE_RANGE, "prio": 3, "group": "chop"},
	"chop_medium": {"files": [CHOP + "medium.wav"], "db": 0.0, "range": T.CHOP_NOISE_RANGE, "prio": 3, "group": "chop"},
	"chop_big": {"files": [CHOP + "big.wav"], "db": 0.0, "range": T.CHOP_NOISE_RANGE, "prio": 3, "group": "chop"},
	"chop_fallen": {"files": [CHOP + "fallen.wav"], "db": 0.0, "range": T.CHOP_NOISE_RANGE, "prio": 3, "group": "chop"},
	"hen_cluck": {"files": [DIR + "animals/hen_cluck.wav"], "db": -6.0, "range": 500.0, "prio": 4},
	"hen_squawk": {"files": [DIR + "animals/hen_squawk_1.wav", DIR + "animals/hen_squawk_2.wav"], "db": -1.0, "range": 900.0, "prio": 4},
	"hen_wings": {"files": [DIR + "animals/hen_wings.wav"], "db": -6.0, "range": 500.0, "prio": 4},
	"chick": {"files": [DIR + "animals/chick_1.wav", DIR + "animals/chick_2.wav", DIR + "animals/chick_3.wav"], "db": -8.0, "range": 250.0, "prio": 4},
	"parrot_screech": {"files": [DIR + "animals/parrot_screech_1.wav", DIR + "animals/parrot_screech_2.wav"], "db": -3.0, "range": T.SCREECH_RANGE, "prio": 4},
	"parrot_wings": {"files": [DIR + "animals/parrot_wings.wav"], "db": -7.0, "range": T.SCREECH_RANGE, "prio": 4},
	"parrot_chatter": {"files": [DIR + "animals/parrot_chatter_1.wav", DIR + "animals/parrot_chatter_2.wav"], "db": -6.0, "range": 450.0, "prio": 4},
	"crab_scuttle": {"files": [DIR + "animals/crab_scuttle.wav"], "db": -10.0, "range": 300.0, "prio": 4, "group": "small"},
	"crab_snap": {"files": [DIR + "animals/crab_snap.wav"], "db": 0.0, "range": 400.0, "prio": 1},
	"lizard_scurry": {"files": [DIR + "animals/lizard_scurry.wav"], "db": -6.0, "range": 350.0, "prio": 4, "group": "small"},
	"gull": {"files": [DIR + "animals/gull_1.wav", DIR + "animals/gull_2.wav"], "db": -6.0, "range": 3000.0, "prio": 4},
	"step_sand": {"files": [DIR + "step/sand_0.wav", DIR + "step/sand_1.wav", DIR + "step/sand_2.wav", DIR + "step/sand_3.wav"], "db": -9.0, "range": 450.0, "prio": 3, "group": "steps"},
	"step_grass": {"files": [DIR + "step/grass_0.wav", DIR + "step/grass_1.wav", DIR + "step/grass_2.wav"], "db": -9.0, "range": 450.0, "prio": 3, "group": "steps"},
	"step_forest": {"files": [DIR + "step/forest_0.wav", DIR + "step/forest_1.wav", DIR + "step/forest_2.wav"], "db": -9.0, "range": 450.0, "prio": 3, "group": "steps"},
	"step_rock": {"files": [DIR + "step/rock_0.wav", DIR + "step/rock_1.wav", DIR + "step/rock_2.wav", DIR + "step/rock_3.wav"], "db": -9.0, "range": 450.0, "prio": 3, "group": "steps"},
	"step_wood": {"files": [DIR + "step/wood_1.wav", DIR + "step/wood_2.wav", DIR + "step/wood_3.wav", DIR + "step/wood_4.wav"], "db": -7.0, "range": 450.0, "prio": 3, "group": "steps"},
	"step_water": {"files": [DIR + "step/water_1.wav", DIR + "step/water_2.wav", DIR + "step/water_3.wav"], "db": -8.0, "range": 450.0, "prio": 3, "group": "steps"},
	"swim": {"files": [DIR + "step/swim_0.wav", DIR + "step/swim_1.wav", DIR + "step/swim_2.wav"], "db": -9.0, "range": 450.0, "prio": 3, "group": "steps"},
	"mine": {"files": [DIR + "work/mine_1.wav", DIR + "work/mine_2.wav", DIR + "work/mine_3.wav"], "db": -2.0, "range": T.CHOP_NOISE_RANGE, "prio": 3, "group": "work"},
	"dig": {"files": [DIR + "work/dig_1.wav", DIR + "work/dig_2.wav", DIR + "work/dig_3.wav"], "db": -4.0, "range": T.HOLE_NOISE, "prio": 3, "group": "work"},
	"pull": {"files": [DIR + "work/pull_1.wav", DIR + "work/pull_2.wav", DIR + "work/pull_3.wav"], "db": -6.0, "range": 700.0, "prio": 3, "group": "work"},
	"plank": {"files": [DIR + "work/plank_1.wav", DIR + "work/plank_2.wav", DIR + "work/plank_3.wav"], "db": 0.0, "range": T.BREAK_NOISE_RANGE, "prio": 2, "group": "work"},
	"shell": {"files": [DIR + "work/shell_1.wav", DIR + "work/shell_2.wav", DIR + "work/shell_3.wav"], "db": -3.0, "range": T.COCONUT_HEARD, "prio": 3, "group": "work"},
	"bounce": {"files": [DIR + "work/bounce_1.wav", DIR + "work/bounce_2.wav"], "db": -5.0, "range": 500.0, "prio": 3, "group": "work"},
	"rockfall": {"files": [DIR + "work/rockfall.wav"], "db": 0.0, "range": T.CHOP_NOISE_RANGE, "prio": 2},
	"creak": {"files": [DIR + "work/creak.wav"], "db": 0.0, "range": T.FALL_HEARD, "prio": 1},
	"crash": {"files": [DIR + "work/crash.wav"], "db": 2.0, "range": T.FALL_HEARD, "prio": 1},
	"splash": {"files": [DIR + "work/splash_big.wav"], "db": 0.0, "range": 900.0, "prio": 2},
	"snare": {"files": [DIR + "work/snare.wav"], "db": 0.0, "range": T.SNARE_SOUND, "prio": 1},
	"can": {"files": [DIR + "work/can_1.wav", DIR + "work/can_2.wav"], "db": 0.0, "range": 1100.0, "prio": 1},
	"fire_catch": {"files": [DIR + "fire/catch.wav"], "db": -5.0, "range": 400.0, "prio": 4},
	"steam": {"files": [DIR + "fire/steam.wav"], "db": -6.0, "range": 400.0, "prio": 4},
	"hit": {"files": [DIR + "fight/hit_0.wav", DIR + "fight/hit_1.wav", DIR + "fight/hit_2.wav"], "db": 0.0, "range": 700.0, "prio": 1, "group": "fight"},
	"heavy": {"files": [DIR + "fight/heavy_0.wav", DIR + "fight/heavy_1.wav", DIR + "fight/heavy_2.wav"], "db": 1.0, "range": 700.0, "prio": 1, "group": "fight"},
	"swing": {"files": [DIR + "fight/swing_0.wav", DIR + "fight/swing_1.wav", DIR + "fight/swing_2.wav"], "db": -4.0, "range": 450.0, "prio": 2, "group": "fight"},
	"block": {"files": [DIR + "fight/block_0.wav", DIR + "fight/block_1.wav", DIR + "fight/block_2.wav"], "db": 0.0, "range": 700.0, "prio": 1, "group": "fight"},
	"parry": {"files": [DIR + "fight/parry.wav"], "db": 0.0, "range": 700.0, "prio": 1, "group": "fight"},
	"guardbreak": {"files": [DIR + "fight/guardbreak.wav"], "db": 1.0, "range": 700.0, "prio": 1, "group": "fight"},
	"dodge": {"files": [DIR + "fight/dodge.wav"], "db": -4.0, "range": 400.0, "prio": 2, "group": "fight"},
	"immune": {"files": [DIR + "fight/immune.wav"], "db": -4.0, "range": 400.0, "prio": 2, "group": "fight"},
	"charge": {"files": [DIR + "fight/charge.wav"], "db": -3.0, "range": 500.0, "prio": 1, "group": "fight"},
	"down": {"files": [DIR + "fight/down.wav"], "db": 1.0, "range": 900.0, "prio": 1},
	"yelp": {"files": [DIR + "voice/yelp_0.wav", DIR + "voice/yelp_1.wav", DIR + "voice/yelp_2.wav", DIR + "voice/yelp_3.wav"], "db": -3.0, "range": T.YELP_RANGE, "prio": 2, "group": "voice"},
	"help": {"files": [DIR + "voice/help_0.wav", DIR + "voice/help_1.wav", DIR + "voice/help_2.wav"], "db": 1.0, "range": 2000.0, "prio": 1, "group": "voice"},
	"talk": {"files": [DIR + "voice/talk_0.wav", DIR + "voice/talk_1.wav", DIR + "voice/talk_2.wav"], "db": -6.0, "range": 600.0, "prio": 3, "group": "voice"},
	"eat": {"files": [DIR + "item/eat_1.wav", DIR + "item/eat_2.wav", DIR + "item/eat_3.wav"], "db": -4.0, "range": 200.0, "prio": 2},
	"drink": {"files": [DIR + "item/drink.wav"], "db": -4.0, "range": 200.0, "prio": 2},
	"pickup": {"files": [DIR + "item/pickup_1.wav", DIR + "item/pickup_2.wav", DIR + "item/pickup_3.wav"], "db": -5.0, "range": 200.0, "prio": 2},
	"drop": {"files": [DIR + "item/drop_1.wav", DIR + "item/drop_2.wav", DIR + "item/drop_3.wav"], "db": -5.0, "range": 200.0, "prio": 2},
	"craft": {"files": [DIR + "item/craft.wav"], "db": -4.0, "range": 300.0, "prio": 2},
	"click": {"files": [DIR + "item/click.wav"], "db": -4.0, "range": 100.0, "prio": 2},
}

const GROUPS := {"chop": 6, "steps": 5, "small": 2, "work": 5, "fight": 6, "voice": 3}

## world.gd's markers (its _fx kinds) -> what each sounds like. "chop" has its own, by the size of the tree.
const FX := {
	"charge": ["charge"], "hit": ["hit"], "heavy": ["heavy"], "back": ["heavy"], "miss": ["swing"], "block": ["block"],
	"parry": ["parry"], "guardbreak": ["guardbreak"], "dodge": ["dodge"], "immune": ["immune"], "down": ["down"],
	"crack": ["shell"], "fall": ["creak"], "crash": ["crash"], "bounce": ["bounce"], "mine": ["mine"], "rockfall": ["rockfall"],
	"rattle": ["shell", "snare"], "clank": ["can"], "cluck": ["hen_squawk", "hen_wings"], "pinch": ["crab_snap", "yelp"],
	"snap": ["snare"], "splash": ["splash"], "steam": ["steam"], "charred": ["fire_catch"], "scorch": ["fire_catch"],
}

## noise marks (T.NOISE kinds) -> what each sounds like. Chopping, fighting and falls are heard from elsewhere,
## and footsteps only for those you can't see (soundscape.gd plays the ones you can).
const NOISE := {
	"cluck": ["hen_cluck"], "squawk": ["hen_squawk", "hen_wings"], "peep": ["chick"], "screech": ["parrot_screech", "parrot_wings"],
	"yelp": ["yelp"], "help": ["help"], "talk": ["talk"], "dig": ["dig"], "pull": ["pull"], "break": ["plank"],
	"bridge": ["plank"], "mine": ["mine"], "crack": ["shell"], "snap": ["snare"], "can": ["can"], "shell": ["shell"],
	"step": ["step_forest"],
}

## Noise kinds that are markers too.
const NOISE_AS_FX := ["break", "bridge", "mine", "crack", "snap", "can", "shell", "cluck"]

## Commands of this screen's survivor (world.gd _send_cmd, "table_" + what) -> its sound.
const DID := {"drop": "drop", "finish": "craft", "add_to": "craft", "table_put": "drop", "table_takeback": "pickup",
	"table_pickup": "craft"}

## tree size (T.TREE_SIZES) -> its chop. Palms sound like the tree of their thickness.
const CHOP_BY_SIZE := {"fallen": "chop_fallen", "small": "chop_small", "medium": "chop_medium", "big": "chop_big",
	"thin_palm": "chop_small", "thick_palm": "chop_medium"}

## The quiet background loop of each area: area name (island_map.area_at) -> {"file": path, "db": loudness}.
## "" is used where an area has none of its own.
const LOOPS := {}

## Loops that run side by side, each as loud as the place asks (soundscape.gd).
const BEDS := {
	"waves": {"file": DIR + "loop/waves.ogg", "db": -3.0},
	"wind": {"file": DIR + "loop/wind.ogg", "db": -6.0},
	"forest": {"file": DIR + "loop/forest.ogg", "db": -4.0},
	"night": {"file": DIR + "loop/night.ogg", "db": -6.0},
	"river": {"file": DIR + "loop/river.ogg", "db": -4.0},
	"campfire": {"file": DIR + "loop/campfire.ogg", "db": -2.0},
	"grassfire": {"file": DIR + "loop/grassfire.ogg", "db": 2.0},
}
