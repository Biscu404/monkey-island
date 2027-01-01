extends RefCounted
## Every tuning dial in one place. Change a number, restart, play.

const SAVE_VERSION := 2             # 2: the full-size island (positions in old saves make no sense there)
# The always-on island server every copy of the game connects to.
# A server.txt file next to the game (one line: address or address:port) overrides it.
const SERVER_ADDRESS := "92.6.143.21"
# Bump when client and server must be updated together (old clients get a "please update" message).
const PROTOCOL := 58                # 58: snapped pines and bigger Old Forest trees, 57: phone test build with thick forest (55 on its own branch), 56: the experimental building system (frames, stone walls), 55: heavy charge time follows the Fighting level, 54: coconuts break under a stone, water along rivers, 53: lizards, 52: swimming, strength in the water, currents, 51: berry bushes all over the island, each with its own handfuls, 50: the sea: wading, drifting ashore, seawater, 49: three hills and a small bank, 48: the eleven areas on the ground (trees, forests, materials and animals moved), 47: three tree families by area, more trees on the small island, 46: axe sounds, 45: XP drops after three levels gained in a day, 44: 60% fewer palms, logs and rocks block their whole foot, some tall grass patches are large, 43: every palm can be cut and most hold coconuts, 41: logs, boulders and big bushes keep off trunks, throws reach 180; 40: overnight 0.10, all draft builds together; 37: seven skills, the Survival level and sneaking; 35: heavies charge slower and can be parried, longer staggers, swings turn slowly, wider build reach; campfires you look after (embers, logs, charcoal, fire that hurts), 34: slow parts of the island are sent when they change, flint weapons and throwing; 33: boulders block, faster walking, more food, admins made in the game, 32: parrots, head bands, more animals, 31: the joined build, 30: collapsing from hunger or thirst and calling for help, 29: tall grass, flat rocks and sector 1's scenery, 28: animals (chickens, crabs, snares) or sounds you can see, 27: trees cut down by swinging an axe, giants too, 26: drag onto blueprints, admin switches and sliders, 25: stone axe at the table, quicker heavy release, bigger map, 24: the wheel, ground blueprints again and the table menu, 22: map ink and colour, 21: one crafting system (blueprints, notebook, table), 20: tying up, rattle alarms and bridges added, 19: sector 1 added, 18: player and admin mode plus drawing together, 17: either one of those alone, 16: coconuts, fire, torches and clay, 15: the playtest changes, 14: debug menu, 13: tools, crafting and small trees, 12: stick is now branch and rock is now stone, 11: food and water spots, 10: materials and building, 9: select an item slot, then use it (8: the host may be on the small test island 7: action points)
const PORT := 24565
const MAX_PLAYERS := 8
const SNAPSHOT_HZ := 20.0
const SAVE_EVERY := 20.0            # real seconds
const PART_FUEL_STEP := 5.0         # players hear about a fire's wood again when this many real seconds have burned off
const PART_BURN_STEP := 5.0         # ...and about something burning up, or a torch on the ground, every this many seconds
const LAND_AHEAD := 700.0           # land this far around everyone is worked out in the background (5 s of walking)
const LAND_CHECK := 0.5             # seconds between looks at who needs new land

# --- Bots (scripts/bots/) -------------------------------------------------------
# Computer-controlled survivors run by the server. Off by default: the F1 menu (host of the small test island)
# or `--bots N` on the command line turns them on. What they do is in docs/bots.md.
const BOT_CHOICES := [0, 4, 10, 20, 30, 50]   # the F1 buttons
const BOT_ISLANDS := ["small", "sector1"]   # where bots may run
const BOT_LAZY_CELLS := 200000        # a route grid bigger than this is filled in as it is walked
const BOT_WIDE_DISTANCE := 8000.0     # on a wide island a place this far counts half (BOT_DISTANCE on the test island)
const BOT_DISTANCE := 1500.0
const BOT_SERVER_MAX := 4                     # an online server started with --bots allows no more than this
const BOT_NAMES := ["Pip", "Mango", "Coco", "Tiko", "Bibi", "Zuri", "Kiki", "Momo", "Nono", "Lulu", "Fig", "Taro",
	"Yuki", "Nia", "Ollie", "Pepe", "Rafa", "Sunny", "Dodo", "Kai", "Juno", "Otto", "Luma", "Pia", "Bruno", "Cleo",
	"Ravi", "Tess", "Enzo", "Wren", "Ami", "Bo", "Dex", "Ivy", "Jax", "Lio", "Mina", "Ned", "Ona", "Quin",
	"Rue", "Sol", "Uma", "Vic", "Wim", "Xan", "Yara", "Zeb", "Aya", "Gus"]
const BOT_SEED := 20261224          # personalities come from this and each bot's number
const BOT_SIGHT := 600.0            # how far a bot sees
const BOT_NEAR := 1500.0            # a player this close: the bot thinks THINK_NEAR times a second
const BOT_THINK_NEAR := 3.0
const BOT_THINK_FAR := 1.0
const BOT_BUDGET_MS := 1.0          # thinking time all bots together may take in one step
const BOT_CELL := 32.0              # the route grid
const BOT_REACT := Vector2(0.8, 0.25)   # seconds to react, from the least to the most skilled
const BOT_MISTAKE := 0.35           # an unskilled bot's chance to fumble a choice (0 for a perfect one)
const BOT_AIM_ERROR := 0.5          # radians an unskilled bot's aim can be off
const BOT_STUCK_SECS := 2.0         # not getting anywhere this long: find a new route
const BOT_STUCK_MOVE := 24.0        # "getting somewhere" means being at least this far from where it last did
const BOT_GIVE_UP := 20.0           # seconds a goal that failed is left alone
const BOT_GOAL_BONUS := 0.08        # the goal being done now gets this much more
const BOT_NEAR_BEST := 0.05         # choose at random among goals within this share of the best
const BOT_SPEECH_GAP := 20.0        # seconds between a bot's lines, at least
# fading, in world hours to fall by half (a new island runs x10: 1 hour = 6 real minutes)
const BOT_TRUST_HALF := 48.0
const BOT_FEAR_HALF := 6.0
const BOT_GRUDGE_HALF := 24.0       # scaled up by how much the bot holds grudges
const BOT_PLACE_HALF := 12.0        # a remembered place (water, food, stones, danger) goes stale
const BOT_GIFT_TRUST := 25.0        # the first gift; repeats count less and less
const BOT_HIT_TRUST := -25.0
const BOT_HIT_FEAR := 20.0
const BOT_HIT_GRUDGE := 22.0
const BOT_ROB_TRUST := -30.0
const BOT_ROB_GRUDGE := 30.0
const BOT_REVIVE_TRUST := 40.0

# --- World time --------------------------------------------------------
const DAY := 86400.0                # world seconds in one day
const START_HOUR := 8.0
const DEFAULT_SPEED := 10.0         # new islands start at this time speed
const SPEEDS := [1.0, 10.0, 60.0, 600.0]

# --- Debug menu (F1, the host and admins only) -------------------------------
# The game starts in player mode: zoom, teleport and testing keys need admin mode, switched on in this menu.
const ADMIN_LABEL_SIZE := 16        # the "ADMIN" label on your own screen
const ADMIN_LABEL_COLOR := Color("ffd166")
const DEBUG_SPEEDS := [1.0, 1.5, 10.0, 60.0, 600.0]
const DEBUG_WALK_MAX := 10.0        # the walking speed slider goes from x1 to this
const DEBUG_SLOTS := 10             # the most item slots the slider gives (keys 1..9 and 0)
const DEBUG_HOURS := [["Morning", 8], ["Noon", 12], ["Evening", 18], ["Night", 23]]
const DUMMY_MODES := {"still": "Still", "guard": "Guard", "quick": "Quick", "heavy": "Heavy", "chop": "Chop", "save": "Save"}   # the test survivor
const DUMMY_STRIKE_EVERY := 1.6     # seconds between the test survivor's swings
const DEBUG_REMOVE_RANGE := 160.0   # "remove closest build" looks this far
const DEBUG_INFO_RANGE := 500.0     # the info switch lists spots this close

# --- Needs (points per world day, bars go 0..100) -------------------------
const HUNGER_PER_DAY := 100.0
const THIRST_PER_DAY := 200.0
const STARVE_HP_PER_DAY := 200.0    # per empty bar
const REGEN_HP_PER_DAY := 100.0
const REGEN_ABOVE := 30.0           # both bars above this -> heal
const START_FOOD := 70.0
const START_WATER := 70.0
const CORPSE_DAYS := 2.0            # a body stays this many world days (its items stay until picked up or rotten)

# --- Food: plenty of it (Biscu, 2026-12-24: no more scarcity) --------------
const FOOD_PLENTY := 3.0            # THE number: every coconut grove, berry patch and fishing place holds this times its planned amount
const FOOD_REFILL_HOURS := 6.0      # game hours for an empty food spot to fill again
# berry bushes grow in clumps all over (island_decor.gd). All first guesses.
const BUSH_CLUMPS := {       # where the clump's middle is: [one try per this square, chance, fewest, most bushes]
	"meadow": [500.0, 0.9, 2, 4], "forest": [800.0, 0.7, 1, 3], "grass": [700.0, 0.8, 2, 4]}
const BUSH_AREA := {"Boulder Fields": 0.25, "Gold Plains": 0.4, "White Sands": 0.0, "Crab Rocks": 0.0}   # times the chance
const BUSH_LOOSE := {"Gold Plains": 1.8}   # no crowded plants there: two at most, this much further apart
const BUSH_HANDFULS := [2, 4]       # fewest and most on a bush, by its place
const BUSH_OLD := 4                 # handfuls on each of the four bushes where a berry spot was
const BUSH_ROOM := 18.0             # this much clear of trunks, logs and rocks
const BUSH_SHORE := 60.0            # this far up from the sea's edge
const BUSH_HIDE := 30.0             # a build, stash or plant this near hides the bush
const BUSH_EMPTY_LAST := 40.0       # for E, a bare bush counts as this much further off than it is
const PORTIONS := {"coconut": 2, "berries": 3, "fish": 1, "water": 1}   # per planned palm, bush, fish and sip
# Extra food beside every beach start: [kind, turned this far from "straight inland" (radians), distance, name, planned size]
const NEAR_START := [["palm", -0.6, 600.0, "Beach palm", "3"], ["berry_bush", 0.6, 900.0, "Beach berries", "3"],
	["berry_bush", -0.1, 1700.0, "Inland berries", "4"]]
# --- Water spots --------------------------------------------------------------
const WATER_REFILL_HOURS := 6.0     # game hours for an empty spot to fill again
const SPRING_SIP := 25.0            # thirst points per sip
# --- While offline (asleep) --------------------------------------------------
const OFFLINE_RATE := 1.0 / 3.0     # hunger and thirst drop at this share of the normal speed
const OFFLINE_FLOOR := 10.0         # and stop here
const WRECK_LOOT := {"can": 8, "bottle": 8, "steel": 3}   # steel: a piece of the plane, to strike flint on

const ITEMS := {
	"coconut": {"label": "Coconut", "food": 20.0, "water": 5.0, "spoil_days": 3.0, "crack": true},   # crack it with a stone first
	"half_coconut": {"label": "Coconut half", "food": 10.0, "water": 2.5, "spoil_days": 3.0},   # two make one coconut
	"berries": {"label": "Berries", "food": 10.0, "water": 0.0, "spoil_days": 2.0},
	"can": {"label": "Canned beans", "food": 58.0, "water": 0.0, "spoil_days": 0.0},
	"bottle": {"label": "Water bottle", "food": 0.0, "water": 58.0, "spoil_days": 0.0},
	"empty_bottle": {"label": "Empty bottle", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"fish": {"label": "Raw fish", "food": 17.5, "water": 0.0, "spoil_days": 1.0},
	"big_fish": {"label": "Big fish", "food": 35.0, "water": 0.0, "spoil_days": 1.0},
	# cooked on a campfire. A raw fish feeds 70% of a cooked one.
	"cooked_fish": {"label": "Cooked fish", "food": 25.0, "water": 0.0, "spoil_days": 1.0},
	"cooked_big_fish": {"label": "Cooked big fish", "food": 50.0, "water": 0.0, "spoil_days": 1.0},
	# Building materials (see MATERIALS below). A branch and a stone are weapons too (see WEAPONS).
	"branch": {"label": "Branch", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"stone": {"label": "Stone", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"palm_leaf": {"label": "Leaf", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"vine": {"label": "Vine", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"moss": {"label": "Moss", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"dry_grass": {"label": "Dry grass", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"flint": {"label": "Flint", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"log": {"label": "Log", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"resin": {"label": "Resin", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"fibre": {"label": "Fibre", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"rope": {"label": "Rope", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"plank": {"label": "Plank", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	# coconut leftovers, fire and clay
	"shell": {"label": "Coconut shell", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"empty_can": {"label": "Empty can", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"cutlass": {"label": "Old fire axe", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"shell_water": {"label": "Shell of water", "food": 0.0, "water": 25.0, "spoil_days": 0.0},
	"husk": {"label": "Husk", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"tinder": {"label": "Tinder", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"fire_bow": {"label": "Fire bow", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"steel": {"label": "Plane steel", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"torch": {"label": "Torch", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"torch_lit": {"label": "Burning torch", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"clay": {"label": "Clay", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	# drawing (see "Drawing" below)
	"charcoal": {"label": "Charcoal", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"pen": {"label": "Dry pen", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"pen_charcoal": {"label": "Charcoal pen", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	# tools (see TOOLS)
	"digging_stick": {"label": "Digging stick", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"stone_axe": {"label": "Stone axe", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"flint_axe": {"label": "Flint axe", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"flint_pickaxe": {"label": "Flint pickaxe", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"stone_pickaxe": {"label": "Stone pickaxe", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"fishing_rod": {"label": "Fishing rod", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	# animals (see "Animals" below). Meat is worth what fish is, raw and cooked
	"meat": {"label": "Raw meat", "food": 17.5, "water": 0.0, "spoil_days": 1.0},
	"cooked_meat": {"label": "Cooked meat", "food": 25.0, "water": 0.0, "spoil_days": 1.0},
	"egg": {"label": "Egg", "food": 10.0, "water": 0.0, "spoil_days": 6.0},
	"cooked_egg": {"label": "Cooked egg", "food": 20.0, "water": 0.0, "spoil_days": 2.0},
	"crab": {"label": "Live crab", "food": 10.5, "water": 0.0, "spoil_days": 2.0},
	"lizard": {"label": "Lizard", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"lizard_tail": {"label": "Lizard tail", "food": 0.0, "water": 0.0, "spoil_days": 1.0},
	"cooked_crab": {"label": "Cooked crab", "food": 15.0, "water": 0.0, "spoil_days": 1.0},
	"feather_white": {"label": "White feather", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"red_claw": {"label": "Red claw", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"feather_red": {"label": "Red feather", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"feather_blue": {"label": "Blue feather", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"head_band": {"label": "Head band", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"snips": {"label": "Snips", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"hook_rod": {"label": "Hook rod", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"pen_quill": {"label": "Quill pen", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"pen_red": {"label": "Red pen", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	# weapons (see WEAPONS)
	"flint_knife": {"label": "Flint knife", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"flint_spear": {"label": "Flint spear", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	# planting (see "Planting" below). Cooked ones keep 2 days from the fire
	"sweet_potato": {"label": "Sweet potato", "food": 8.0, "water": 0.0, "spoil_days": 10.0},
	"cooked_sweet_potato": {"label": "Cooked sweet potato", "food": 15.0, "water": 0.0, "spoil_days": 2.0},
	"carrot": {"label": "Carrot", "food": 10.0, "water": 0.0, "spoil_days": 5.0},
	"pumpkin": {"label": "Pumpkin", "food": 20.0, "water": 0.0, "spoil_days": 10.0},
	"cooked_pumpkin": {"label": "Cooked pumpkin", "food": 40.0, "water": 0.0, "spoil_days": 2.0},
	"pumpkin_seed": {"label": "Pumpkin seed", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"taro": {"label": "Taro", "food": 4.0, "water": 0.0, "spoil_days": 10.0},
	"cooked_taro": {"label": "Cooked taro", "food": 20.0, "water": 0.0, "spoil_days": 2.0},
	"rope_cutting": {"label": "Rope bush cutting", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"strange_seed": {"label": "Strange seed", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"cloth": {"label": "Cloth", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
}
# What the card says an item is for, when you point at it.
const ITEM_USE := {
	"empty_can": "Two on a rope make an alarm.", "empty_bottle": "Nothing left in it.", "cutlass": "Still sharp.",
	"coconut": "Put it down and hit it with a stone.", "berries": "A small snack.", "can": "A good meal that never rots.",
	"bottle": "Water you can carry.", "half_coconut": "A bite and a sip. Leaves a shell.",
	"shell": "Fill it with water, or hit it with a stone for husk.", "shell_water": "Two drinks, then it cracks. Puts out fires.",
	"husk": "Makes tinder ({wheel}, Fire).", "tinder": "Put it on a campfire, then light it.",
	"fire_bow": "Lights a campfire that has tinder.", "steel": "With flint, lights tinder for ever.",
	"torch": "Light it at any fire.", "torch_lit": "Lights campfires. Burns leaf builds.",
	"clay": "Fireproofs a wall for a while.", "fish": "Food. Better cooked on a campfire.", "big_fish": "Two meals. Better cooked.",
	"cooked_fish": "A good meal.", "cooked_big_fish": "A feast.",
	"charcoal": "Dips a dry pen.", "pen": "Press {use} at charcoal to dip it before it draws.",
	"pen_charcoal": "Draws on your map ({map}) and on signs.",
	"branch": "Building and fire wood. A weapon. Start of most tools.", "stone": "Campfire and stone axe. A weapon.",
	"palm_leaf": "Stashes, leaf walls and fibre.", "vine": "Leaf walls and fibre.", "moss": "Leaf walls.",
	"dry_grass": "Torches and tinder.", "flint": "The flint axe. Sharpens a branch into a pen.", "log": "Planks (on the crafting table), log walls.",
	"resin": "Chests, torches. Lets a log wall burn.", "fibre": "Tools, the crafting table. Rope, on the table.",
	"rope": "Stone axe, walls, alarms, bridges. Ties up the knocked down.", "plank": "Chests and plank tiles.",
	"stone_axe": "The higher axe, made at the crafting table: fells small trees fast.", "flint_axe": "A simple axe: fells small trees.",
	"flint_pickaxe": "A poor pickaxe: breaks small rocks, and not many.", "stone_pickaxe": "A pickaxe from the crafting table: breaks every rock.",
	"fishing_rod": "Fishing.", "digging_stick": "{use} on soft ground digs. Buries the dead.",
	"meat": "Food. Better cooked.", "cooked_meat": "A good meal.",
	"egg": "A small meal. Better cooked.", "cooked_egg": "A good small meal.",
	"crab": "Food, or a guard for your stash. Cook it on a campfire.", "lizard": "In a stash, keeps food twice as long. Or cook it.", "lizard_tail": "On a fishing rod, it lures fish.", "cooked_crab": "A small meal. Leaves a claw.",
	"feather_white": "A quill pen, a rod lure or a head band.", "feather_red": "A red head band.", "feather_blue": "A blue head band.", "head_band": "Press its number again to wear it.", "red_claw": "Snips, a hook rod or red ink.",
	"snips": "Cuts ties fast, takes traps down silently.", "hook_rod": "Fishing, and it lasts.",
	"pen_quill": "Draws on your map and signs, on half the ink.", "pen_red": "Draws in red on your map and signs.",
	"flint_knife": "A quick blade. Cuts plants and ties in half the time.", "flint_spear": "A long reach. Throws well and spears fish.",
	"sweet_potato": "Food, or plant it ({wheel}, Camp, Plant).", "cooked_sweet_potato": "A small meal.",
	"carrot": "Food, or plant it ({wheel}, Camp, Plant).", "pumpkin": "A big meal. Leaves a seed.", "cooked_pumpkin": "A feast. Leaves a seed.",
	"pumpkin_seed": "Plant it ({wheel}, Camp, Plant).", "taro": "Burns the mouth raw. Cook it, or plant it.", "cooked_taro": "A good meal.",
	"rope_cutting": "Plant it ({wheel}, Camp, Plant).", "strange_seed": "Plant it and see what comes up.",
	"cloth": "Flags, later.",
}
const POINT_RANGE := 16.0           # the mouse this close to an item on the ground points at it
const RENAMED_ITEMS := {"stick": "branch", "rock": "stone"}   # old saves are converted when they load
## Eggs, fish and meat cook over a fire.
const COOKS_INTO := {"egg": "cooked_egg", "fish": "cooked_fish", "big_fish": "cooked_big_fish", "meat": "cooked_meat", "crab": "cooked_crab", "lizard": "cooked_meat",
	"sweet_potato": "cooked_sweet_potato", "pumpkin": "cooked_pumpkin", "taro": "cooked_taro"}

# --- Materials: picked up by hand, free of action points, one per slot ---------
# secs = real seconds to pick one up.
# regrow = game days until a picked spot has something again (MAT_REGROW_DAYS if not given).
const MATERIALS := {
	"branch": {"secs": 2.0}, "stone": {"secs": 3.0}, "palm_leaf": {"secs": 3.0, "regrow": 0.25},
	"vine": {"secs": 4.0, "regrow": 0.25}, "moss": {"secs": 2.5}, "resin": {"secs": 2.0}, "dry_grass": {"secs": 2.0}, "flint": {"secs": 3.0}, "clay": {"secs": 4.0},
	"carrot": {"secs": 2.0, "regrow": 3.0}, "pumpkin": {"secs": 3.0, "regrow": 3.0},   # wild ones, rare
}
const FLINT_SHARE := 1.0 / 3.0      # of the stone spots on beach sand: this share is flint instead
const SPAWN_FLINT := 3              # flint spots on the beach nearest every spawn, which are never left empty
const SPAWN_FLINT_SPREAD := 250.0   # how far along that beach they lie
const GROUND_ITEM_SCALE := 2.0 / 1.15   # a dropped thing is drawn as big as the same thing found lying (32 across)
const AT_FEET := 16.0                  # a coconut this close is hit whichever way you face
const BRANCH_GROUND_SIZE := 26.0    # world units across, for every branch lying on the ground (a survivor is 34 tall)
# More of some materials, grown after everything else so that no other spot or tree moves: twice the leaves and vines.
const MAT_EXTRA_RULES := [
	{"item": "palm_leaf", "salt": 73, "at": "palm", "chance": 0.36, "ring": [30.0, 42.0]},
	{"item": "vine", "salt": 74, "at": "tree", "ground": ["forest"], "chance": 0.36, "ring": [30.0, 40.0]},
	# stones and vines all over, not only by the mountains and in the big forest
	{"item": "stone", "salt": 75, "grid": 230.0, "ground": ["grass", "forest", "sand"], "chance": 0.22},
	{"item": "vine", "salt": 76, "at": "tree", "ground": ["grass", "sand"], "chance": 0.75, "ring": [30.0, 40.0]},
	{"item": "vine", "salt": 77, "at": "tree", "ground": ["forest"], "chance": 0.2, "ring": [30.0, 40.0]},
	# clay at the banks of rivers and lakes
	{"item": "clay", "salt": 90, "grid": 100.0, "ground": ["sand", "grass", "forest"], "near": "water", "within": 90.0, "chance": 0.6},
	# wild food to plant, about 1 of each for every 12 vine spots
	{"item": "carrot", "salt": 91, "at": "tree", "ground": ["forest"], "chance": 0.1, "ring": [34.0, 56.0]},
	{"item": "pumpkin", "salt": 92, "grid": 520.0, "ground": ["grass"], "chance": 0.7},
]

# --- Tools: take a slot, work while it is selected, wear out ---------------------
# uses = trees felled (axe) or casts (rod). cut = what one swing does to a tree.
const TOOLS := {
	"stone_axe": {"uses": 60, "cut": 4},         # the strong one; cut = what one swing does to a tree
	"flint_axe": {"uses": 30, "cut": 3},         # the simple first axe
	# an axe with "fells_alone": true lets one survivor bring down a giant. None has it yet: a very good axe will
	# mine = what one swing does to a rock; grade = which rocks it can break (MINE_ROCKS); uses = rocks broken
	"flint_pickaxe": {"uses": 8, "mine": 1, "grade": 1},
	"stone_pickaxe": {"uses": 40, "mine": 1, "grade": 2},
	"fishing_rod": {"uses": 30},
	"digging_stick": {"uses": 25},        # uses = digs
	"hook_rod": {"uses": 60},
	"pen_quill": {"uses": PEN_PIXELS * 2},   # the same black ink, half as much of it per line
	"pen_red": {"uses": PEN_PIXELS},
	"pen": {"uses": PEN_PIXELS},          # uses = pixels drawn
	"pen_charcoal": {"uses": PEN_PIXELS},
	"fire_bow": {"uses": 5},             # uses = fires lit
	"shell_water": {"uses": 2},          # uses = drinks, then the shell cracks
	"flint_knife": {"uses": 40},         # uses = jobs it halved, and throws
	"flint_spear": {"uses": 25},         # uses = throws and fishing tries
}

# --- Rocks (scripts/mining.gd): the grey rocks that grow with the island ----------
# need = swings to break it, most = one survivor's share of them (a second pickaxe does the rest),
# stones = what falls out, flint = chance of one flint too, grade = the pickaxe it takes,
# ap = the AP_COSTS name each miner pays when it breaks ("" = free), people = how many it takes.
const MINE_ROCKS := {
	"small": {"need": 3, "most": 3, "stones": 2, "flint": 0.0, "grade": 1, "ap": "", "people": 1},
	"medium": {"need": 6, "most": 6, "stones": 4, "flint": 0.25, "grade": 2, "ap": "mine", "people": 1},
	"big": {"need": 16, "most": 8, "stones": 10, "flint": 0.5, "grade": 2, "ap": "mine", "people": 2},
}
const ROCK_DAYS := 3.0          # game days until a mined rock is back
const ROCK_BACK_ROOM := 40.0    # ...not with anyone or anything this close to its edge
const ROCK_UNSEEN := 900.0      # ...nor with a survivor who is awake this close

# --- Drawing: your own map (M) and signs ----------------------------------------
const PEN_PIXELS := 5000            # a pen draws this many pixels, then breaks. Erasing and drawing over black are free
const PEN_SIZES := [1, 2, 4]        # small, medium, big: the brush, in picture pixels
const ERASER_MULT := 3              # the eraser is this much wider than the pen of the same size
const WIPE_HOLD := 0.8              # seconds to hold "wipe all"
const LEGACY_MAP := Vector2i(256, 160)
const MAP_OLD := Vector2i(512, 320)   # the paper before it grew: old drawings go in its middle
const MAP_PIXELS := Vector2i(896, 560)   # 1.75 times as wide and as high
const MAP_INK := 4  # new pixels per old pixel of ink
const MAP_SIZES := [1, 2, 4, 8]  # fine, then the original three widths at twice the resolution
const MAP_ZOOM := [1, 2, 4, 8, 14]   # 14 shows the same 64 x 40 pixels that 8 did on the smaller paper
# Saved IDs 1..8, independent of crafting. Append only.
const MAP_COLOURS := [
	["Charcoal black", Color("221e1a")], ["Red", Color("a32929")],
	["Orange", Color("cf5615")], ["Yellow", Color("ffce23")],
	["Green", Color("236342")], ["Blue", Color("1d528e")],
	["Purple", Color("703887")], ["White", Color("ffffff")]
]
const SIGN_PIXELS := Vector2i(128, 76)
# What a pen can be dipped in. More colours: an ITEMS entry for the dipped pen, a RECIPES line, a line here
# (at the end: saved pictures remember colours by their place in this list).
const DYES := [{"pen": "pen_charcoal", "color": Color("221e1a")}, {"pen": "pen_red", "color": Color("a32929")}]
const PEN_SAME_INK := {"pen_quill": "pen_charcoal"}   # pens that write in another pen's colour
const OLD_CHARCOAL := 2             # pieces in a campfire that burned out before logs made charcoal

# --- Trees: cut by swinging an axe at them (scripts/felling.gd; where they grow: islands/rules.gd) --
# Four sizes of tree and two of palm. need: cutting it takes (a flint axe cuts 3 a swing, a stone axe 4). most: the
# most one survivor can do of it. logs. days: game days until it is back. wear: uses off each axe that cut it. ap:
# its line in AP_COSTS ("" = free). room: it waits while something built is this close. leaves: [fewest, most]
# dropped with the logs. resin: may give one.
const TREE_SIZES := {
	"fallen": {"need": 12, "most": 12, "logs": 1, "days": 5.0, "wear": 1, "ap": "", "room": 40.0, "leaves": [0, 0], "resin": false},
	"small": {"need": 24, "most": 24, "logs": 2, "days": 3.0, "wear": 1, "ap": "chop", "room": 40.0, "leaves": [2, 4], "resin": true},
	"medium": {"need": 40, "most": 40, "logs": 5, "days": 5.0, "wear": 2, "ap": "chop_medium", "room": 45.0, "leaves": [2, 4], "resin": true},
	"big": {"need": 96, "most": 48, "logs": 24, "days": 10.0, "wear": 5, "ap": "chop_giant", "room": 70.0, "leaves": [2, 4], "resin": false},
	"thin_palm": {"need": 24, "most": 24, "logs": 2, "days": 3.0, "wear": 1, "ap": "chop", "room": 40.0, "leaves": [3, 4], "resin": false},
	"thick_palm": {"need": 40, "most": 40, "logs": 4, "days": 5.0, "wear": 2, "ap": "chop_medium", "room": 45.0, "leaves": [4, 6], "resin": false},
}
# How close to each size the foot of a tree may stand (the rules in islands/rules.gd grow the biggest first).
const TREE_OWN_FAMILY := 0.9   # share of trees of their area's family; the rest are one of the other two (to test)
const FOREST_RIM := 120.0          # a forest's outer strip: no big trees and no loose crowns
const HEART_GAP := 0.75            # trunks this much closer deep inside four forest patches
const GROVE_PALMS := 0.55          # chance of a palm per square in a palm grove
const PALM_ELSEWHERE := 0.6        # palms outside the groves, against before (Palm Coast makes up for it)
const TREE_APART := {
	"big": {},
	"medium": {"big": 110.0},
	"small": {"big": 70.0, "medium": 70.0},
	"fallen": {"big": 130.0, "medium": 110.0, "small": 100.0},   # a log is long: it never closes a way through
}
const OLD_FOREST_TREE_SIZE := 1.25  # standing trees in the Old Forest: drawn, blocking, cut and falling this much bigger
# Snapped pines in The Pines: a broken tree, cut like a small one (TREE_SIZES.small). 0.0 chance: none stand.
const SNAPPED_GRID := 500.0
const SNAPPED_CHANCE := 0.8
const SNAPPED_ROOM := 70.0         # no trunk, bush, material spot or other thing this close
const TREE_LAYOUT := 3              # raise when trees move: an older island then has all its trees stand again
const SPAWN_LOGS := 3               # fallen dry trees by every start point...
const SPAWN_LOG_RING := [320.0, 1100.0]   # ...this far from it
const FALLEN_UNSEEN := 1000.0       # a fallen tree comes back only with every awake survivor at least this far
const BIG_ALONE := 300.0            # no other survivor this near: you are told a big tree takes two
const CUT_HEAL_SECS := 600.0        # real seconds after which an unfinished cut closes up
const FOUGHT_SECS := 5.0            # no cutting for this long after a fight
const LEAN_AT := 0.75               # this far cut, a big tree already leans a little
const LEAN_SECS := 2.0              # the warning, once it is cut through
const FALL_SECS := 0.9
const SMALL_FALL_SECS := 0.5        # small and medium trees
const TREE_HURT := 40.0             # health a falling big tree takes from whoever stands there. 0 = it hurts nobody
const FALL_LENGTH := 340.0          # where a big one lands: this long, on the side it falls to...
const FALL_WIDTH := 120.0           # ...and this wide
const MEDIUM_FALL_LENGTH := 150.0
const SMALL_FALL_LENGTH := 80.0
const THIN_PALM_FALL_LENGTH := 100.0   # logs and leaves of a felled palm land this far along...
const THICK_PALM_FALL_LENGTH := 170.0

# --- Coconuts: they grow on the palms of every island, and fill again like the other food places ---------
# Young, middle and big palms: [how many in ten have any, fewest, most]. Which palm has how many is fixed by where
# it stands.
const PALM_COCONUTS := [[0.6, 1, 1], [0.9, 2, 3], [1.0, 4, 6]]
const COCONUT_HEARD := 350.0         # a coconut cracking open is heard this near
const COCONUT_SPILL := 0.5          # a coconut that falls with its palm splits, and this often the water is lost
const COCONUT_JIGGLE_SECS := 0.3    # they swing this long after each chop
const PALM_TOUCH := 30.0            # this near a trunk, E climbs it rather than taking a leaf that lies closer
const FALL_HEARD := 2500.0          # survivors this near read which way it was
const ROOF_HOLE := 150.0            # radius of the hole a felled big tree leaves in the leaf roof
const TREE_RESIN_CHANCE := 1.0 / 3.0
const TREE_ROOM := 40.0             # a new base clears no nearer than this; dropped wood lands past it
const CHOP_NOISE_EVERY := 1.5       # a chop everyone nearby hears
const CHOP_NOISE_RANGE := 900.0
const MAT_REGROW_DAYS := 0.5        # a picked spot grows back after this much game time
# Share of the spots that have something on them: BASE with one survivor awake, +PER for each other one.
const MAT_SHARE_BASE := 0.6
const MAT_SHARE_PER_PLAYER := 0.08
const MAT_CLEAR := 70.0             # no spot this close to where you use something else (spring, wreck, palm...)
# Where spots are. Each rule tries either every tree of a kind ("at": "tree" / "palm", `ring` units from its foot)
# or one place per `grid` square. `ground` limits the ground, `near` asks for something within `within` units:
# "inland" (grass or forest: the top of a beach), "mountain", "volcano", "water" (lake or river).
const MAT_RULES := [
	{"item": "branch", "salt": 60, "at": "tree", "ground": ["forest"], "chance": 0.25, "ring": [32.0, 62.0]},
	{"item": "branch", "salt": 72, "at": "tree", "ground": ["grass", "sand"], "chance": 0.9, "ring": [32.0, 62.0]},   # lone trees and groves
	{"item": "branch", "salt": 61, "grid": 200.0, "ground": ["forest"], "chance": 0.22},
	{"item": "stone", "salt": 62, "grid": 190.0, "ground": ["sand"], "chance": 0.1},
	{"item": "stone", "salt": 63, "grid": 160.0, "ground": ["grass", "sand", "forest"], "near": "mountain", "within": 260.0, "chance": 0.5},
	{"item": "stone", "salt": 64, "grid": 180.0, "ground": ["grass", "sand", "forest"], "near": "volcano", "within": 260.0, "chance": 0.4},
	{"item": "palm_leaf", "salt": 65, "at": "palm", "chance": 0.3, "ring": [30.0, 42.0]},
	{"item": "vine", "salt": 66, "at": "tree", "ground": ["forest"], "chance": 0.3, "ring": [30.0, 40.0]},
	{"item": "moss", "salt": 67, "at": "tree", "ground": ["forest"], "chance": 0.26, "ring": [30.0, 40.0]},
	{"item": "moss", "salt": 68, "grid": 150.0, "ground": ["grass", "forest", "sand"], "near": "water", "within": 180.0, "chance": 0.18},
	{"item": "moss", "salt": 71, "at": "rock", "near": "water", "within": 320.0, "chance": 0.6},
	{"item": "dry_grass", "salt": 69, "grid": 160.0, "ground": ["sand"], "near": "inland", "within": 150.0, "chance": 0.4},
	{"item": "dry_grass", "salt": 70, "grid": 180.0, "ground": ["grass", "sand"], "near": "volcano", "within": 500.0, "chance": 0.4},
	# sector 1: a thin scatter of what an area would otherwise not have at all
	{"item": "branch", "salt": 500, "grid": 420.0, "ground": ["grass", "sand"], "areas": ["White Sands", "Crab Rocks"], "chance": 0.3},
	{"item": "vine", "salt": 505, "grid": 420.0, "ground": ["grass", "sand"], "areas": ["White Sands", "Crab Rocks"], "chance": 0.25},
	{"item": "resin", "salt": 510, "grid": 420.0, "ground": ["grass", "sand"], "areas": ["White Sands", "Crab Rocks"], "chance": 0.15},
	{"item": "flint", "salt": 515, "grid": 420.0, "ground": ["grass", "forest", "sand"], "areas": ["Berry Meadow", "Old Forest", "Gold Plains", "Lakeside"], "chance": 0.2},
	{"item": "dry_grass", "salt": 520, "grid": 420.0, "ground": ["grass", "forest", "sand"], "areas": ["Old Forest", "Berry Meadow", "Lakeside", "Boulder Fields", "White Sands"], "chance": 0.25},
	{"item": "dry_grass", "salt": 525, "grid": 250.0, "ground": ["grass"], "areas": ["Gold Plains"], "chance": 0.5},
]

# --- Planting (scripts/plants.gd). Every number is a first guess to test -----------
# seed = the item you plant. light: "any", "sun" or "shade". loves / hates = a soil: "sand", "earth" or "wet".
# first / every = game days to the first harvest and between harvests, for a plant that is "okay" (0 = no more).
# count = how many of `gives` a harvest is. harvests = harvests before it withers (0 = it never does).
const PLANTS := {
	"berry": {"label": "Berry bush", "seed": "berries", "light": "any", "loves": "earth", "hates": "", "first": 3.0, "every": 2.0, "gives": "berries", "count": 2, "harvests": 5},
	"palm": {"label": "Coconut palm", "seed": "coconut", "light": "sun", "loves": "sand", "hates": "wet", "first": 8.0, "every": 2.0, "gives": "coconut", "count": 1, "harvests": 0},
	"sweet_potato": {"label": "Sweet potato", "seed": "sweet_potato", "light": "sun", "loves": "earth", "hates": "wet", "first": 3.0, "every": 0.0, "gives": "sweet_potato", "count": 3, "harvests": 1},
	"carrot": {"label": "Carrot", "seed": "carrot", "light": "shade", "loves": "earth", "hates": "sand", "first": 3.0, "every": 0.0, "gives": "carrot", "count": 3, "harvests": 1},
	"pumpkin": {"label": "Pumpkin", "seed": "pumpkin_seed", "light": "sun", "loves": "wet", "hates": "sand", "first": 5.0, "every": 4.0, "gives": "pumpkin", "count": 1, "harvests": 3},
	"taro": {"label": "Taro", "seed": "taro", "light": "shade", "loves": "wet", "hates": "sand", "first": 4.0, "every": 0.0, "gives": "taro", "count": 3, "harvests": 1},
	"rope_bush": {"label": "Rope bush", "seed": "rope_cutting", "light": "any", "loves": "wet", "hates": "sand", "first": 3.0, "every": 2.0, "gives": "fibre", "count": 2, "harvests": 5},
}
const PLANT_SPEED := [0.5, 1.0, 1.25]   # sad, okay, happy
const PLANT_WET := 180.0            # this close to a river or lake is wet soil (the same as moss). The sea doesn't count
const SHADE_REACH := 60.0           # a leaf shade shades this far round itself
const PLANT_MOST := 7               # living plants one survivor can have
const PLANT_GAP := 40.0             # no plant this close to another...
const PALM_THINNED := 0.6            # this share of the palms the island would grow is left out
const PALM_GAP := 100.0             # ...and this far from a palm
const PLANT_ON := 30.0              # nothing is built or grows back this close to a plant
const PLANT_ROCK := 40.0            # nor planted this close to a flat rock
const TIME_PLANT := 2.0
const TIME_WATER_PLANT := 1.0
const TIME_PICK_PLANT := 3.0
const PLANT_PULL_SECS := 5.0        # holding E this long pulls a plant up...
const PLANT_HOLD := 0.5             # ...and shorter than this is a tap: pick or water
const WATER_GROW := 1.5             # a watered plant grows this much as fast...
const WATER_DAYS := 1.0             # ...for this many game days
const ROPE_CUTTING_DAYS := 2.0      # a rope bush left ripe this long gives a cutting too
const TARO_BURN := 5.0      # health a raw taro takes
const STRANGE_ONE_IN := 12.0        # picking dry grass, moss or wild berries: 1 in this many gives a strange seed
const STRANGE_KINDS := ["sweet_potato", "taro", "rope_bush"]
const STRANGE_SEEN := 600.0         # its owner is told what it is once this close to it

# --- Boulders and rock groups: you can't walk through them ----------------------
const ROCK_BLOCK_WIDTH := 0.46      # half the width that blocks, as a share of the picture's width
const ROCK_BLOCK_HEIGHT := 0.42     # half the height that blocks, measured up from the rock's foot
const ROCK_ROOM := 40.0             # a rock this close to a trunk (from its edge) stays walk-through
const ROCK_REACH := 40.0            # no rock blocks further from its middle than this

# --- Tying up (rope on a knocked-down survivor) ---------------------------------
const TIE_SECS := 90.0              # real seconds until the knots give by themselves
const TIE_AGAIN := 120.0            # once free, nobody can tie you again for this long
const TIME_TIE := 2.0
const TIME_CUT := 3.0               # cutting somebody loose
# --- Rattle alarms: rope between two points -------------------------------------
const ALARMS := {
	"shell": {"rattles": 1, "fx": "rattle"},
	"can": {"rattles": 4, "fx": "clank"},
}
const ALARM_MIN := 40.0             # shortest and longest rope (world units)
const ALARM_MAX := 192.0
const ALARM_AGAIN := 1.5            # seconds before the same rope can rattle again
const ALARM_PER_PLAYER := 4
const TIME_ALARM := 3.0             # setting it again
# --- Plank tiles and bridges (a tile is one WALL_SIZE square) -------------------
const BRIDGE_SPAN := 6              # water tiles in a row without a support
const DECK_FOOT := 6.0              # a tile is "under your feet" this far past its edge
const TIME_BREAK_PLANK := 20.0      # slow and loud
const TIME_BREAK_SUPPORT := 40.0
const BRIDGE_NOISE_RANGE := 1200.0

# --- Animals (scripts/animals.gd). Every number here is a first guess ------------
# Where flocks live, in the plan's units (times MAP_SCALE). Crabs live at the crab rocks listed below and at
# more beaches (CRAB_BEACHES). Animals are outside the food supply.
## Carrying and keeping chickens (chickens.gd). Times are real seconds, distances world units.
const CHICKEN_BED := 50.0          # how close to home the flock sleeps
const CHICKEN_WAKE_WALK := 110.0   # walking this close wakes a sleeping one
const CHICKEN_WAKE_SPRINT := 200.0
const CHICKEN_CALM_SECS := 10.0    # quiet this long and the flock goes back to sleep
const CHICKEN_CALM_DIST := 220.0
const HEN_PICK_SECS := 0.6
const HEN_PICK_REACH := 34.0
const HEN_WALK := 12.5             # upset a second (0..100)
const HEN_SPRINT := 33.0
const HEN_DASH := 25.0             # each dash
const HEN_CALM := 12.5             # calmed a second while crouched
const HEN_ROCK := 25.0             # ...and while rocking it with A and D
const HEN_CROUCH_WAIT := 0.4
const HEN_ROCK_FLIPS := 3
const HEN_ROCK_SECS := 1.5
const HEN_DAY_MULT := 2.0          # a pen chicken by day
const HEN_DAY_FLOOR := 25.0
const HEN_STIR := 25.0
const HEN_PANIC := 50.0
const HEN_HARD := 80.0             # flapping twice as fast
const HEN_CLUCK_EVERY := 1.5
const HEN_SIT_SECS := 6.0          # a loose one left alone at night sits down
const HEN_GONE_DIST := 900.0
const HEN_GONE_SECS := 60.0
const PEN_COLS := 3                # wall squares
const PEN_ROWS := 2
const PEN_REACH := 34.0            # E from this far off the fence
const PEN_HOLDS := 3
const PEN_BERRIES := 6
const PEN_DRINKS := 6
const PEN_EGGS := 3
const PEN_OWNER_SECS := 600.0      # the owner has been in the game this long before a bad morning counts
const PEN_ACT_SECS := 0.6
const PEN_PET_SECS := 1.2
const PEN_FEATHER_CHANCE := 1.0 / 3.0
const PEN_FEATHERS := 2
const PEN_ICON_DIST := 200.0
const PEN_ALARM_SECS := 6.0
# chickens live on Gold Plains and in Berry Meadow only, five flocks each; no animal lives in Broken Wood
const CHICKEN_HOMES := [["Gold north", 10700, 12850], ["Gold south", 10300, 14100], ["Gold top", 10450, 10900], ["Gold west", 9350, 12450],
	["Gold east", 11550, 11900], ["Big Berry Meadow", 8400, 11000], ["Berry north", 7600, 9700], ["Berry west", 7100, 11550],
	["Berry east", 9500, 11400], ["Berry far north", 7450, 10650]]
const FLOCK_SIZE := 6
const CRAB_HOMES := ["Southwest hook", "South beach"]   # names of the "Crab rocks" places
const CRAB_BEACHES := [Vector2(8450, 14500), Vector2(9350, 14800), Vector2(6200, 15400),
	Vector2(3350, 13900), Vector2(13250, 14350), Vector2(4100, 11050), Vector2(5750, 13750)]
const CRABS_AT_HOME := 5
const SHORE_CRAB_EVERY := 6000.0    # world units of coast per single crab (about six screens)
const CRAB_ROCKS_MORE := 5.0       # times as many of them in Crab Rocks
const CRAB_BACK_DAYS := 0.5         # game days until a caught crab is replaced

# --- Lizards (lizards.gd): sunny stones, three to a home -----------------------
const LIZARD_AT_HOME := 3
# [area, x, y] in plan points; only those inside the sector get a home
const LIZARD_HOMES := [["Boulder Fields", 5400, 11600], ["Boulder Fields", 6100, 11100], ["Boulder Fields", 5400, 12400], ["Boulder Fields", 5250, 12050],
	["Gold Plains", 10100, 12700], ["Gold Plains", 9900, 13300], ["Crab Rocks", 2900, 14300], ["Crab Rocks", 4300, 14100],
	["White Sands", 2600, 11800], ["White Sands", 4100, 11700], ["Palm Coast", 7600, 14400], ["Lakeside", 11300, 10000],
	["Berry Meadow", 7700, 10700], ["Old Forest", 6700, 12700], ["Pale Wood", 6700, 9100], ["The Pines", 11700, 13500]]
const LIZARD_COLOURS := ["grey", "sand", "blue", "slate"]
const LIZARD_SHARES := {"Boulder Fields": [60, 0, 5, 35], "Gold Plains": [15, 75, 0, 10], "Crab Rocks": [0, 30, 40, 30],
	"White Sands": [0, 70, 30, 0], "Palm Coast": [0, 45, 55, 0], "Lakeside": [30, 0, 60, 10], "Berry Meadow": [50, 20, 30, 0],
	"Old Forest": [20, 0, 0, 80], "Pale Wood": [70, 0, 0, 30], "The Pines": [30, 0, 0, 70]}
const LIZARD_BACK_DAYS := 0.5       # game days until a caught or killed one is replaced
const LIZARD_STONES := 3
const LIZARD_STONE_REACH := 300.0
const LIZARD_STONE_FAR := 2400.0    # a home with no stone near moves this far at most
const LIZARD_WALK := 40.0
const LIZARD_WALK_MIN := 40.0
const LIZARD_WALK_MAX := 80.0
const LIZARD_WALK_PERCENT := 35     # after a rest it walks and snaps a fly this often
const LIZARD_REST := [4.0, 10.0]
const LIZARD_EAT_SECS := 1.4
const LIZARD_RUN := 260.0
const LIZARD_FLEE_AWAY := 220.0     # with no stone, this far from whoever frightened it
const LIZARD_HIDE_SECS := 6.0       # quiet seconds before it comes out
const LIZARD_NOTICE_WALK := 110.0
const LIZARD_NOTICE_SPRINT := 200.0
const LIZARD_NOTICE_HIDDEN := 40.0  # for somebody in tall grass or under leaves
const LIZARD_GRAB := 40.0
const LIZARD_CATCH_SECS := 0.6
const LIZARD_SHED_SECS := 0.66
const LIZARD_TAIL_DAYS := 1.0       # until the tail is back
const LIZARD_DEAD_SECS := 20.0
const LIZARD_LOOSE_STONE := 1500.0
const LIZARD_LOOSE_ALONE := 900.0
const LIZARD_LOOSE_GONE := 60.0
const LIZARD_LOOSE_MAX := 20
const LIZARD_WRIGGLE_SECS := 6.0    # a dropped tail on the ground
const LIZARD_KEEP := 0.5            # in a stash, what rots gets back this share of the time gone by
const LIZARD_DEBUG_REACH := 600.0
# parrots: colour, name, x, y
const PARROT_HOMES := [["red", "Grove spring", 6990, 12390], ["red", "Grove east", 7700, 12800], ["red", "Big Berry Meadow", 8300, 11100],
	["blue", "Crash Beach palms", 9182, 14588], ["blue", "East palms", 11930, 11740], ["blue", "Hook Bay palms", 5600, 14600]]
const PARROTS_AT_HOME := 3
const PARROT_TREE_RANGE := 350.0    # they sit in trees this close to their home
const PARROT_SEATS := [Vector2(-22, 2), Vector2(2, -12), Vector2(24, 4)]   # where each sits in their tree
const PARROT_PERCH_UP := 40.0       # how high in the tree they are drawn
const PARROT_FLUSH := 260.0         # somebody walking this close sends them up
const PARROT_UP_SECS := 4.0
const PARROT_CIRCLE := 60.0
const PARROT_REST_SECS := 60.0      # before they can be startled again
const PARROT_EAR := 150.0           # how close you must be to be overheard, or to hear it back
const PARROT_TALK_SECS := 3.0
const PARROT_MEMORY_DAYS := 1.0
const PARROT_FEATHER_DAYS := 0.5
const PARROT_FEATHERS_WAITING := 2
const SCREECH_RANGE := 1200.0
const ANIMAL_STEP := 0.05          # seconds between an animal's moves
const HOME_WAKE := 1500.0           # a home runs, and its animals are sent, when a waking player is this close
const HOME_SLEEP := 1800.0          # and stops once everyone is this far
const NOTICE_WALK := 220.0          # animals notice somebody walking
const NOTICE_SPRINT := 330.0        # ... and somebody sprinting
const NOTICE_STILL := 70.0          # standing still
const NOTICE_CREEP := 70.0          # crouched
const ANIMAL_BODY := 10.0           # a swing reaches this much past its own reach to hit an animal
const BAIT := {"chicken": ["berries"], "crab": ["berries", "fish", "big_fish", "cooked_fish", "cooked_big_fish", "meat", "cooked_meat"]}
const BAIT_RANGE := 320.0
const BAIT_EAT_SECS := 5.0
const IDLE_EVERY := 4.0             # a calm animal may start an extra idle this often
const IDLE_EXTRA_PERCENT := 45
const IDLE_EXTRAS := {"chicken": ["preen", "shake", "happy_hop"], "crab": ["wave", "dance", "bubbles"], "parrot_red": ["look", "tilt", "preen", "fluff", "dance"], "parrot_blue": ["look", "tilt", "preen", "fluff", "dance"], "lizard": ["pushups", "tail_curl", "yawn"]}   # rows of their sheets
const TIME_WEAR := 1.0              # putting on a head band
const BAND_COLORS := {"white": Color("f0ead8"), "red": Color("c0392b"), "blue": Color("2e6fb5")}
const CHICKEN_WALK := 35.0
const CHICKEN_OVER_SPRINT := 1.15   # a chicken stays this much faster than a sprint: chasing alone does not work
const CHICKEN_RUN := MOVE_SPEED * SPRINT_MULT * CHICKEN_OVER_SPRINT
const CHICKEN_ROAM := 140.0
const CHICKEN_LEASH := 320.0
const CHICKEN_FLEE_SECS := 1.2      # keeps running this long after nobody is close
const CHICKEN_FEATHERS := 2
const CHICKEN_BACK_DAYS := 1.0
const CRAB_WALK := 25.0
const CRAB_ROAM := 90.0
const CRAB_LEASH := 250.0
const CRAB_HIDE_SECS := 8.0
const CRAB_CATCH_RANGE := 45.0
const TIME_CATCH := 1.5
const PINCH_DAMAGE := 3.0
# the live crab in a stash
const CRAB_NEED_DAYS := 3.0         # one food and one drink last this many game days
const CRAB_ASK_DAYS := 1.0          # its owner is told when this much is left
const YELP_RANGE := 900.0
# the snare
const SNARE_MAX := 2
const SNARE_HOURS := 2.0            # game hours to catch a chicken while nobody is near
const SNARE_HOURS_BAITED := 1.0
const SNARE_HOME_RANGE := 900.0     # only this close to a flock
const SNARE_QUIET_RANGE := 400.0    # and nobody awake this close
const SNARE_STEP := 14.0
const SNARE_HOLD := 2.0             # seconds a person is held
const SNARE_SOUND := 1000.0
# things made from drops
const LURE_CHANCE := 0.65           # a lured rod's chance, instead of FISH_CHANCE
const LURE_CASTS := 10
const TIME_SNIP := 1.0              # cutting ties, or taking a trap down, with snips

# --- Building -------------------------------------------------------------------
# Pick one on the wheel (B), place the blueprint, then add the materials with E. Whoever places it pays the points.
# wall = blocks walking and snaps into lines. stash = holds things (that many slots), one per survivor.
# break = seconds to break by hand.
const BUILDS := {
	"campfire": {"label": "Campfire", "use": "Light and cooking.", "points": 2, "cost": {"branch": 2, "stone": 2}, "gap": 44.0, "breakable": true},
	"leaf_stash": {"label": "Leaf stash", "use": "Keeps a few things. One each.", "points": 1, "cost": {"palm_leaf": 2}, "gap": 70.0, "breakable": false, "stash": LEAF_STASH_SLOTS},
	"chicken_pen": {"label": "Chicken pen", "use": "Keeps three chickens. Needs sun, berries and water.", "points": 2, "cost": {"branch": 6, "rope": 1, "palm_leaf": 2}, "gap": 30.0, "breakable": true},
	"leaf_wall": {"label": "Leaf wall", "use": "A weak wall.", "points": 1, "cost": {"branch": 2, "vine": 1, "moss": 1, "palm_leaf": 1}, "gap": 16.0, "breakable": true, "wall": true},
	"crafting_table": {"label": "Crafting table", "use": "Press {use}: planks and rope.", "points": 2, "cost": {"log": 2, "fibre": 1}, "gap": 44.0, "breakable": true},
	"log_wall": {"label": "Log wall", "use": "A strong wall.", "points": 2, "cost": {"log": 3, "rope": 1}, "gap": 16.0, "breakable": true, "wall": true, "break": TIME_BREAK * 4.0},
	"chest": {"label": "Chest", "use": "Keeps many things. One each.", "points": 3, "cost": {"plank": 4, "rope": 1, "resin": 1}, "gap": 70.0, "breakable": false, "stash": CHEST_SLOTS},
	"sign": {"label": "Sign", "use": "Draw on it with a dipped pen.", "points": 1, "cost": {"plank": 2}, "gap": 40.0, "breakable": true},
	"grave_marker": {"label": "Grave marker", "use": "Stands on a grave mound. Draw on it with a dipped pen.", "points": 0, "cost": {"plank": 1, "branch": 1}, "gap": 30.0, "breakable": true},
	# a cloth you cut and draw on (scripts/flag.gd)
	"flag": {"label": "Flag", "use": "Cut it and draw on it.", "points": 1, "cost": {"log": 1, "palm_leaf": 2, "fibre": 1}, "gap": 30.0, "breakable": true},
	# deck = laid on a square (scripts/bridge.gd). line = strung between two points (scripts/traps.gd)
	"plank_tile": {"label": "Plank tile", "use": "A floor on land, a bridge over water.", "points": 1, "cost": {"plank": 2, "rope": 1}, "gap": 0.0, "breakable": true, "deck": 1, "break": TIME_BREAK_PLANK},
	"bridge_support": {"label": "Bridge support", "use": "Holds a bridge: one on each bank, one in the water.", "points": 2, "cost": {"log": 4, "stone": 4, "rope": 2}, "gap": 0.0, "breakable": true, "deck": 2, "break": TIME_BREAK_SUPPORT},
	"shell_alarm": {"label": "Shell alarm", "use": "Rattles once when someone walks through.", "points": 1, "cost": {"rope": 1, "shell": 2}, "gap": 0.0, "breakable": true, "line": "shell"},
	"can_alarm": {"label": "Can alarm", "use": "Clanks four times, loud.", "points": 1, "cost": {"rope": 1, "empty_can": 2}, "gap": 0.0, "breakable": true, "line": "can"},
	"snare": {"label": "Snare", "use": "Catches chickens, and feet. Two each.", "points": 1, "cost": {"rope": 1, "branch": 1}, "gap": 30.0, "breakable": true},
	"leaf_shade": {"label": "Leaf shade", "use": "Shade for plants. Walk under it.", "points": 1, "cost": {"branch": 2, "palm_leaf": 2}, "gap": 30.0, "breakable": true},
}
# --- Making things ---------------------------------------------------------------
# Everything is picked on the wheel (B), put down as a yellow blueprint and filled part by part with E.
# The exception: woodwork, twisting and the higher tools (planks, rope, stone axe) are done on the crafting table, through its menu (E at it).
# parts = what goes in. keep = a tool that comes back when the thing is done. count = how many come out.
# points = action points, paid when the blueprint is placed. at = "ground" (a blueprint) or "table".
const RECIPES := [
	{"id": "fibre", "makes": "fibre", "at": "ground", "parts": {"vine": 1, "palm_leaf": 1}},
	{"id": "flint_axe", "makes": "flint_axe", "at": "ground", "parts": {"branch": 1, "flint": 1, "fibre": 1}, "points": 1},
	{"id": "flint_pickaxe", "makes": "flint_pickaxe", "at": "ground", "parts": {"branch": 1, "flint": 1, "fibre": 1}, "points": 1},
	{"id": "digging_stick", "makes": "digging_stick", "at": "ground", "parts": {"branch": 1, "stone": 1, "fibre": 1}, "points": 1},
	{"id": "fishing_rod", "makes": "fishing_rod", "at": "ground", "parts": {"branch": 1, "fibre": 1}, "points": 1},
	{"id": "flint_knife", "makes": "flint_knife", "at": "ground", "parts": {"flint": 1, "fibre": 1}, "points": 1},
	{"id": "flint_spear", "makes": "flint_spear", "at": "ground", "parts": {"branch": 2, "flint": 1, "fibre": 1}, "points": 1},
	{"id": "torch", "makes": "torch", "at": "ground", "parts": {"branch": 1, "resin": 1, "dry_grass": 1, "fibre": 1}, "points": 1},
	{"id": "fire_bow", "makes": "fire_bow", "at": "ground", "parts": {"branch": 1, "fibre": 1}},
	{"id": "tinder_husk", "makes": "tinder", "at": "ground", "parts": {"husk": 1, "stone": 1}, "keep": "stone", "knife": true},
	{"id": "tinder_grass", "makes": "tinder", "at": "ground", "parts": {"dry_grass": 1, "stone": 1}, "keep": "stone", "knife": true},
	{"id": "tinder_branch", "makes": "tinder", "at": "ground", "parts": {"branch": 1, "stone": 1}, "keep": "stone", "knife": true},
	{"id": "pen", "makes": "pen", "at": "ground", "parts": {"branch": 1, "flint": 1}, "keep": "flint"},   # flint sharpens it
	{"id": "pen_charcoal", "makes": "pen_charcoal", "at": "ground", "parts": {"pen": 1, "charcoal": 1}},
	{"id": "quill_pen", "makes": "pen_quill", "at": "ground", "parts": {"feather_white": 1, "charcoal": 1}},
	# "onto": the rod stays the same rod and gets something tied to it
	{"id": "rod_lure", "makes": "fishing_rod", "onto": "fishing_rod", "label": "Rod lure", "at": "ground", "parts": {"fishing_rod": 1, "feather_white": 1}},
	{"id": "rod_lure_tail", "makes": "fishing_rod", "onto": "fishing_rod", "label": "Tail lure", "at": "ground", "parts": {"fishing_rod": 1, "lizard_tail": 1}},
	{"id": "snips", "makes": "snips", "at": "ground", "parts": {"red_claw": 1, "fibre": 1}},
	{"id": "hook_rod", "makes": "hook_rod", "at": "ground", "parts": {"fishing_rod": 1, "red_claw": 1}},
	{"id": "band_white", "makes": "head_band", "color": "white", "at": "ground", "parts": {"feather_white": 1, "fibre": 1}},
	{"id": "band_red", "makes": "head_band", "color": "red", "at": "ground", "parts": {"feather_red": 1, "fibre": 1}},
	{"id": "band_blue", "makes": "head_band", "color": "blue", "at": "ground", "parts": {"feather_blue": 1, "fibre": 1}},
	{"id": "pen_red", "makes": "pen_red", "at": "ground", "parts": {"pen": 1, "red_claw": 1}},
	{"id": "rope", "makes": "rope", "at": "table", "parts": {"fibre": 2}},
	{"id": "plank", "makes": "plank", "at": "table", "parts": {"log": 1}, "count": 2},
	{"id": "stone_axe", "makes": "stone_axe", "at": "table", "parts": {"branch": 1, "stone": 2, "rope": 1}, "points": 1},
	{"id": "stone_pickaxe", "makes": "stone_pickaxe", "at": "table", "parts": {"branch": 1, "stone": 2, "rope": 1}, "points": 1},
]
const KEEP_NOTEBOOK := false        # true: a new survivor of the same player keeps the old one's discoveries
# The wheel (B): its groups, clockwise from the top. Tinder is one entry: the blueprint takes husk, grass or a branch.
const WHEEL := [
	{"name": "Tools", "ids": ["fibre", "flint_axe", "flint_pickaxe", "fishing_rod", "digging_stick", "pen", "pen_charcoal"]},
	{"name": "Fire", "ids": ["campfire", "fire_bow", "tinder_husk", "torch"]},
	{"name": "Camp", "ids": ["leaf_stash", "crafting_table", "chest", "sign", "flag", "grave_marker", "shell_alarm", "can_alarm", "leaf_shade", "plant"]},
	{"name": "Building", "ids": ["leaf_wall", "log_wall", "plank_tile", "bridge_support"]},
	{"name": "Animals", "ids": ["snare", "chicken_pen", "quill_pen", "rod_lure", "snips", "hook_rod", "pen_red", "band_white"]},
	{"name": "Fight", "ids": ["flint_knife", "flint_spear"]},
]
# What the new building system adds (building.gd, switched in F1). grid = sits on the wall squares without blocking.
# Kept apart from BUILDS while they have only stand-in pictures: Craft.def() and Craft.is_build() know both.
const NEW_BUILDS := {
	"frame": {"label": "Frame", "use": "What you put on it decides what it is.", "points": 1, "cost": {"branch": 2}, "gap": 16.0, "breakable": true, "grid": true, "break": 5.0},
	"stockpile": {"label": "Stockpile", "use": "Holds 12 of one material. Building nearby draws from it.", "points": 1, "cost": {"branch": 2}, "gap": 40.0, "breakable": true, "break": 8.0, "holds": 12, "each": 3},
	"hut_roof": {"label": "Leaf roof", "use": "Shade, dry food and out of sight. Needs a frame or a wall beside it.", "points": 1, "cost": {"branch": 2, "palm_leaf": 2}, "gap": 16.0, "breakable": true, "break": 8.0},
	# a home (home.gd): none of them blocks walking
	"seat": {"label": "Seat", "use": "Makes a camp cosier.", "points": 1, "cost": {"log": 1}, "gap": 16.0, "breakable": true, "break": 8.0},
	"mat": {"label": "Mat", "use": "Makes a camp cosier.", "points": 1, "cost": {"palm_leaf": 3, "fibre": 1}, "gap": 16.0, "breakable": true, "break": 8.0},
	"bed": {"label": "Bed", "use": "Cosier. Under a roof you heal while you sleep beside it.", "points": 2, "cost": {"log": 1, "branch": 1, "soft": 2}, "gap": 16.0, "breakable": true, "break": 8.0},
	# never placed: it grows out of a frame or a leaf wall (FITS)
	"stone_wall": {"label": "Stone wall", "use": "Never burns.", "points": 0, "cost": {"branch": 2, "stone": 3, "clay": 1}, "gap": 16.0, "breakable": true, "wall": true, "break": 60.0},
	"gate": {"label": "Gate", "use": "Opens for you and whoever you show.", "points": 0, "cost": {"branch": 2, "plank": 2, "rope": 1}, "gap": 16.0, "breakable": true, "wall": true, "break": 16.0},
}
# The wheel with the new building system on: the frame makes the walls.
const WHEEL_NEW_BUILDING := ["frame", "hut_roof", "stockpile", "plank_tile", "bridge_support"]
const WHEEL_NEW_HOME := ["seat", "mat", "bed"]
# A home (home.gd): the different things round a burning campfire. Each kind counts once, however many there are.
# n = how many it takes; pic = the item that stands for it over the fire. One more kind is one more line.
const HOME_KINDS := [
	{"builds": ["seat"], "n": 1, "pic": "log"},
	{"builds": ["mat"], "n": 1, "pic": "palm_leaf"},
	{"builds": ["bed"], "n": 1, "pic": "dry_grass"},
	{"builds": ["crafting_table"], "n": 1, "pic": "stone_axe"},
	{"builds": ["chest"], "n": 1, "pic": "rope"},
	{"builds": ["drawn_sign"], "n": 1, "pic": "pen_charcoal"},
	{"builds": ["drawn_flag"], "n": 1, "pic": "pen"},
	{"builds": ["leaf_wall", "log_wall", "stone_wall", "gate"], "n": 8, "pic": "stone"},
	{"builds": ["hut_roof"], "n": 4, "pic": "branch"},
	{"builds": ["floor"], "n": 6, "pic": "plank"},
	{"builds": ["lit_lamp"], "n": 1, "pic": "empty_bottle"},
	{"builds": ["full_shelf"], "n": 1, "pic": "shell"},
]
const HOME_LEVELS := [2, 4, 6, 8]          # kinds for camp, cosy, home, dream home
const HOME_SAID := ["This place feels like a camp.", "This place feels cosy.", "This place feels like home.", "This place feels like a dream home."]
const HOME_TIPS := ["Home: you heal faster.", "Home: you heal faster, and food lasts longer.",
	"Home: you heal faster, and food and water last longer.", "Home: you heal much faster, and food and water last longer."]
const HOME_STAYS := [0.0, 3.0, 4.5, 6.0]   # game hours the bonus lasts after you leave, by level
const HOME_RADIUS := 256.0                 # things and survivors this near the fire are at home
const HOME_SETTLE := 10.0                  # real seconds at home that fill your time
const HOME_HUNGER_FROM := 2                # level from which food lasts longer
const HOME_THIRST_FROM := 3                # ...and water
const HOME_NEED_CUT := 0.3                 # how much slower they drop
const HOME_NEED_FLOOR := 0.5               # with the Survival level never slower than this share of normal
const HOME_HEAL := 2.0                     # health comes back this many times as fast
const HOME_HEAL_TOP := 3.0                 # ...at the top level
const HOME_CALM := 60.0                    # real seconds without a hit before home heals faster
const BED_REACH := 48.0                    # asleep this near a bed under a roof you heal
# A stockpile takes one of these kinds at a time, and outlines this close to it draw from it (stockpile.gd).
const STOCKPILE_KINDS := ["branch", "log", "plank", "stone", "palm_leaf", "clay", "dry_grass"]
const STOCKPILE_REACH := 200.0
# The leaf roof (roof.gd).
const ROOF_SEE := 48.0            # this close you see who is under a roof you are not under
const ROOF_KEEP := 1.0 / 3.0      # what rots under it gets back this share of the time gone by
const ROOF_FALL_SECS := 3.0       # it creaks this long after its last support goes
# What can be put on a finished build (building.gd). into = it becomes that. place = it sits there as an
# improvement. start = the things that begin it, selected. points = paid by whoever starts it.
# Damage and repair (damage.gd). What one piece mends half of, what tool breaks it faster (cut = axe, mine = pickaxe).
const REPAIRS := {"frame": "branch", "leaf_wall": "cover", "log_wall": "log", "stone_wall": "stone", "gate": "plank", "hut_roof": "palm_leaf"}
const BREAK_TOOLS := {"frame": "cut", "leaf_wall": "cut", "log_wall": "cut", "gate": "cut", "hut_roof": "cut", "stone_wall": "mine"}
const TOOL_BREAK := 1.4             # that much faster with the right tool
const BREAK_WEAR_EVERY := 4         # eighths per use off the tool: 2 uses for a whole wall


const FITS := [
	{"id": "skin_leaf", "on": ["frame"], "into": "leaf_wall", "start": ["palm_leaf", "moss", "vine", "fibre"], "parts": {"cover": 1, "tie": 1}, "points": 0},
	{"id": "skin_log", "on": ["frame", "leaf_wall"], "into": "log_wall", "start": ["log"], "parts": {"log": 2, "rope": 1}, "points": 1},
	{"id": "skin_stone", "on": ["frame", "leaf_wall"], "into": "stone_wall", "start": ["stone"], "parts": {"stone": 3, "clay": 1}, "points": 2},
	{"id": "gate", "on": ["frame"], "into": "gate", "start": ["plank"], "parts": {"plank": 2, "rope": 1}, "points": 1},
	{"id": "daub", "on": ["leaf_wall", "log_wall", "gate", "hut_roof"], "place": "coat", "label": "daub", "start": ["clay"], "parts": {"clay": 1, "dry_grass": 1}, "points": 0},
	{"id": "stone_foot", "on": ["log_wall"], "place": "foot", "label": "a stone foot", "start": ["stone"], "parts": {"stone": 2}, "points": 1},
	{"id": "spikes", "on": ["leaf_wall", "log_wall", "stone_wall"], "place": "foot", "label": "spikes", "start": ["flint"], "parts": {"flint": 1, "resin": 1}, "points": 1},
	{"id": "shelf", "on": ["leaf_wall", "log_wall", "stone_wall"], "place": "hook", "label": "a shelf", "start": ["plank"], "parts": {"plank": 1, "tie": 1}, "points": 1},
	{"id": "lamp", "on": ["frame", "leaf_wall", "log_wall", "stone_wall", "gate"], "place": "hook", "label": "a lamp", "start": ["empty_bottle"], "parts": {"empty_bottle": 1, "tie": 1}, "points": 1},
	{"id": "bell", "on": ["gate"], "place": "hook", "label": "a bell", "start": ["shell", "empty_can"], "parts": {"rattle": 2, "tie": 1}, "points": 1},
	# the table's two are filled on its tabletop, from cards in its menu (workshop.gd)
	{"id": "whetstone", "on": ["crafting_table"], "place": "left", "label": "a whetstone", "start": ["stone"], "parts": {"stone": 1, "clay": 1}, "points": 1},
	{"id": "saw_edge", "on": ["crafting_table"], "place": "right", "label": "a saw edge", "start": ["flint"], "parts": {"flint": 1, "rope": 1}, "points": 1},
	{"id": "hearth", "on": ["campfire"], "place": "foot", "label": "a hearth", "start": ["stone"], "parts": {"stone": 3, "clay": 1}, "points": 1},
	{"id": "spit", "on": ["campfire"], "place": "hook", "label": "a spit", "start": ["vine", "fibre"], "parts": {"tie": 1, "branch": 1}, "points": 1},
]
# Fire and table (workshop.gd, fire.gd).
const HEARTH_FUEL := 4.0 / 3.0    # fuel on a hearth lasts this much longer
const SAW_PLANKS := 3             # planks from a log with a saw edge
# What mends which tool at a whetstone: it is full again, but each time the top drops by a fifth of the first one.
const MENDS := {"flint_axe": "flint", "flint_pickaxe": "flint", "flint_knife": "flint", "flint_spear": "flint",
	"stone_axe": "stone", "stone_pickaxe": "stone", "digging_stick": "stone",
	"fishing_rod": "fibre", "hook_rod": "fibre", "fire_bow": "branch"}
const MEND_LOSS := 0.2
const MEND_TIMES := 3
# A need for one of these takes any of its items.
const GROUPS := {
	"tie": {"label": "vine or fibre", "items": ["vine", "fibre"]},
	"cover": {"label": "leaves or moss", "items": ["palm_leaf", "moss"]},
	"soft": {"label": "dry grass, moss or husk", "items": ["dry_grass", "moss", "husk"]},
	"rattle": {"label": "shells or cans", "items": ["shell", "empty_can"]},
}
# The gate (gate.gd). A stranger holds E to untie it, or to cut the rope with a flint knife in hand.
# The improvements on walls and gates (improvements.gd).
const FOOT_TOUGHER := 1.5         # a stone foot: this much longer to break
const SPIKE_HURT := 4.0           # health, every SPIKE_EVERY seconds of breaking by hand, never below SPIKE_FLOOR
const SPIKE_EVERY := 6.0
const SPIKE_FLOOR := 10.0
const SHELF_HOLDS := 3
const SHELF_EACH := 4             # shelves per survivor
const LAMP_SECS := 1200.0         # real seconds one resin burns: a night
const LAMP_LIGHT := 120.0
const GATE_UNTIE_SECS := 6.0
const GATE_CUT_SECS := 2.0
const GATE_SHOW_SECS := 1.0      # the owner holds E to show it to whoever stands within GATE_SHOW_REACH
const GATE_SHOW_REACH := 60.0
const GATE_NOISE_EVERY := 2.0
const STARTERS := []                # a new survivor sees these; the rest appear once one part has been held
const ITEM_BLUEPRINT_GAP := 24.0    # how close a small thing's blueprint may lie to another one
const TABLE_MENU_RANGE := 70.0      # walking this far from the table closes its menu

# Two sets of prices, picked for the whole island in the debug menu. The costs above are A (cheap, the default);
# B replaces these ones. A blueprint keeps the price it was placed with.
const PRICES_B := {
	"rope": {"fibre": 3},
	"flint_axe": {"branch": 2, "flint": 2, "fibre": 1},
	"stone_axe": {"branch": 2, "stone": 2, "rope": 2},
	"crafting_table": {"log": 4, "fibre": 2},
	"log_wall": {"log": 5, "rope": 2},
	"chest": {"plank": 8, "rope": 2, "resin": 2},
}
const PRICE_SETS := {"A": "A: cheap", "B": "B: expensive"}
const OLD_COSTS := {"rope": {"fibre": 3}}   # blueprints saved before the two price sets, where they differ from A
const BLUEPRINT_DAYS := 1.0         # a blueprint nothing was ever put into vanishes after this many game days
const IDLE_BLUEPRINT := 24.0        # E treats a blueprint you have nothing for as this much farther off
const FUEL := {"branch": 60.0, "log": 300.0}   # real seconds of fire each one is
const BUILD_REACH := 236.0          # how far from your feet an outline can be placed (was 135)
const BUILD_COUNT_RANGE := 110.0    # this close to an outline shows what it still needs
const MESSAGE_SECS := Vector2(5.0, 9.0)   # a short and a long message stay this long
const MESSAGES_MAX := 3             # this many on screen at once
const UI_SCALE := 0.87              # the size of the wooden HUD, slots, signs and messages (1.0 = as first drawn)
const WARN_LOW := 25.0              # food or water under this: the row turns red-brown and says so once
const WARN_BAD := 10.0              # under this: the row blinks and says so once more
const WARN_AGAIN := 35.0            # back above this, the two messages may come again
const SWIPE := 60.0       # a finger that slid this far across the wheel turns to the next group
const DRAG_MOVE := 10.0             # the mouse moving this far from a slot makes it a drag, not a click
const FIGHT_LINE_SECS := 4.0        # item hints stay hidden this long after the last strike, block or hit
const WALL_SIZE := 32.0             # walls snap to squares this big, so a line has no gaps
const STASH_HALF := 10.0             # half a stash or chest: this near a wall's face it may stand
const WALL_BLOCK := 18.0            # half the side of what a wall blocks
const TIME_ADD := 0.8               # putting one material into an outline, or a branch on a fire
const TIME_BREAK := 8.0             # breaking a campfire or a wall by hand
const BREAK_NOISE_EVERY := 1.5      # a crack everyone nearby sees
const BREAK_NOISE_RANGE := 700.0
# A campfire burns in real seconds, which stop while the island is paused. All first guesses.
const FIRE_MAX_SECS := 2700.0       # most a fire holds (45 minutes)
const FIRE_BIG_AT := 240.0          # this much fuel makes a low fire big
const FIRE_SMALL_UNDER := 120.0     # and under this it is low again
const FIRE_FLARE_SECS := 0.5        # how long the change takes to see
const EMBER_SECS := 120.0           # embers after the flames, before the fire is cold
const CHAR_CLOCK := 120.0           # seconds of flames that turn a log into charcoal
const CHAR_PER_LOG := 2
const CHAR_MOST := 6                # pieces a fire holds; more is lost
const FIRE_LOW_LIGHT := 160.0       # radius of the glow
const FIRE_BIG_LIGHT := 240.0
const FIRE_EMBER_LIGHT := 70.0
const BURN_LIGHT := 210.0           # a burning wall or stash
const FIRE_LIGHT := 240.0           # the biggest radius there is: what is close enough to draw
const FLAME_HURT := 2.0             # health for standing in flames...
const FLAME_HURT_EVERY := 1.0       # ...again every this many seconds
const FLAME_REACH := 20.0           # your feet this close to the middle of a burning campfire are in it
const FIRE_AVOID := 34.0            # bots and animals stay this far from flames
const TIME_DOUSE := 0.05            # water on a campfire is at once
const TIME_COOK := 5.0

# --- Night (scripts/night.gd). Every number is a first guess to playtest ---------
# The sky has its own clock in real seconds, so the time speed never changes how long a night lasts.
const SKY_LOOKS := [["sunrise", 600.0], ["day", 3600.0], ["sunset", 600.0], ["night", 1200.0]]   # always in this order
const SKY_FADE := 300.0             # getting light at the start of sunrise, getting dark at the end of sunset
const SKY_START := 300.0            # a new island (and an old save) starts here: just light
const SKY_FAST := 20.0              # the F1 "fast sky" switch
const SKY_PICTURE_SECS := 30.0      # how often the sun in the clock moves
const SUNSET_RARE_CHANCE := 0.001     # the title menu at sunset: how often the campfire picture shows instead (1 = always)
# what the world is multiplied with
const SKY_SUNRISE := Color("dcd4ea")
const SKY_SUNSET := Color("e2b49a")
const SKY_DUSK := Color("638893")   # passed through between night and the other looks
const NIGHT_NEAR := Color("6b85b8")
const NIGHT_EDGE := Color("142140")
const NIGHT_NEAR_FULL := 70.0       # the near colour is full up to here from your survivor...
const NIGHT_EDGE_AT := 400.0        # ...and has slid to the edge colour here
const NIGHT_STEPS := 12             # dithered steps between the two
const LEAF_NEAR := Color("455980")  # under the leaf roof you give much less light (lighter: 59709e, 40, 270)
const LEAF_NEAR_FULL := 30.0
const LEAF_EDGE_AT := 190.0
const LEAF_SLIDE := 0.5             # seconds to shrink or grow the light
const HAZE_SUNRISE := Color(0.13, 0.075, 0.10)   # added on top, or green grass looks olive
const HAZE_SUNSET := Color(0.15, 0.05, 0.02)
const LIGHT_COLOR := Color(1.0, 0.88, 0.76)      # what firelight shows the world in
const LIGHT_STEPS := 5
const NIGHT_MAX_LIGHTS := 24        # on screen, nearest first (the shader has room for 24)
const TORCH_NIGHT_LIGHT := 150.0    # how far a torch lights the dark, carried or on the ground
const GLOW_NIGHT := 0.12            # the old additive glow at night (0.16 by day), so fires don't turn yellow
const SIGHT_DUSK := 700.0           # how far you see as it starts to get dark
const SIGHT_NIGHT := 200.0

# --- Fire, torches, burning and clay --------------------------------------------
const TIME_IGNITE := 3.0            # lighting a campfire (1 action point, see AP_COSTS)
const TORCH_SECS := 240.0           # real seconds a lit torch burns
const TORCH_LIGHT := 110.0          # radius of its glow
const BURN_SECS := {"leaf_wall": 60.0, "leaf_stash": 60.0, "leaf_shade": 60.0, "log_wall": 150.0, "gate": 60.0, "hut_roof": 60.0}   # real seconds until it is gone; log walls need resin first
const SMELL_RANGE := 900.0          # survivors this close are told they smell smoke
const CLAY_DAYS := 3.0              # game days until clay washes off a wall
const TORCH_PLANE_DAY := 1          # a torch can be lit at the smouldering plane up to this day

# --- Action points ------------------------------------------------------------
# A host picks "Action points" or "Real time" in the menu. The server keeps every balance.
const AP_DEFAULT_ON := true
const AP_REFILL_CHOICES := [6, 12, 24]   # hours between refills, offered in the menu
const AP_REFILL_HOURS := 6
const AP_START := 70                # a brand new player
const AP_REFILL := 5                # added at every refill, no upper limit
const AP_AFTER_DEATH := 10          # a new survivor keeps the player's points, but never fewer than this
const AP_TEST_GRANT := 10           # the host/admin test key
# What each action costs, by its name in world.gd. An action not listed here is free.
# Building and crafting costs are in BUILDS. Fighting never costs.
const AP_COSTS := {"fish": 1, "chop": 1, "chop_medium": 2, "chop_giant": 3, "mine": 1, "ignite": 1, "plant": 1, "pull": 1}   # chop: once per tree for each who cuts

# --- Actions (real seconds) ------------------------------------------------
const TIME_PICK := 3.0
const TIME_SEARCH := 4.0
const TIME_SPRING := 3.0
const TIME_EAT := 2.0
const TIME_TAKE := 1.0
const TIME_STORE := 1.0
const TIME_GROUND := 0.6
const TIME_GIVE := 1.5

# --- Skills (scripts/skills.gd) ---------------------------------------------------
const XP_BASE := 50                 # skill level L -> L+1 costs XP_BASE + XP_STEP * L
const XP_STEP := 25
const SKILL_MAX := 20
const COMBAT_BAR_MAX := 10          # melee and ranged stop here for now
const SURVIVOR_XP_BASE := 100       # Survival level N -> N+1
const SURVIVOR_XP_STEP := 50
const SURVIVOR_MAX := 40            # the Survival level's highest
const SURVIVOR_AP := 5              # action points for each Survival level, the first time only
# every refill gives one point more for each of these Survival levels reached
const SURVIVOR_REFILL_AT := [1, 3, 7, 9, 12, 16, 20, 21, 23, 25, 27, 28, 29, 31, 32, 34, 35, 37, 39, 40]
# XP variety, for the seven skills (per player, per real day)
# Full XP until this many levels are gained in one XP bar in a real day, then straight down to the lowest share. All guesses.
const XP_DAY_LEVELS := 3.0
const XP_DAY_LOW := 0.65            # never lower...
const XP_DAY_LOW_AT := 6.0          # ...reached at this many levels gained
const XP_DAY_FREE_LEVEL := 5        # up to this level XP is always full and counts nothing
# the hidden record of it (xp_log.gd)
const XP_LOG_BLOCK := 600           # seconds in one line of the record
const XP_LOG_GAP := 120.0           # most seconds counted between two gains
const XP_LOG_DAYS := 30             # older files are deleted
const XP_BONUS_EVERY := 250         # this much in one skill in a day moves the bonus
const XP_BONUS := 0.3               # what another skill then gets on top...
const XP_BONUS_SECS := 1200.0       # ...for this long, while playing
const XP_BONUS_POOL := ["foraging", "fishing", "building", "crafting"]   # never a fighting or stealing skill
const XP_FROM_ONE := 100            # most XP per skill from one other survivor per real day
# what each finished thing gives
const XP_MATERIAL := 2
const XP_FRUIT := 3
const XP_WRECK := 5
const XP_NEW_ITEM := 20             # the first time a survivor ever holds that item
const XP_CATCH := 15
const XP_EMPTY_CAST := 5
const XP_FELL := 10
const XP_BUILD_POINT := 10          # per action point the build costs
const XP_PART := 2                  # a part into somebody else's outline
const XP_BREAK := 10
const XP_CRAFT_POINT := 10          # per action point of the recipe...
const XP_CRAFT_FREE := 2            # ...and for a free one
const XP_QUICK := 3
const XP_HEAVY := 5
const XP_KNOCKDOWN := 20
const XP_PARRY := 10
const XP_BLOCK := 3
const XP_STEAL := 15
const XP_STEAL_CLEAR := 300.0       # only with no other awake survivor this close
const XP_LIGHT := 10
const XP_COOK := 4
const XP_REVIVE := 15
const XP_REFILL := 15               # alive and played since the last refill
# what level 20 gives (level L gives L/20 of it)
const FORAGE_TIME_CUT := 0.4
const FORAGE_KEEP := 0.6
const FORAGE_LUCK := 0.2
# luck: what else may drop at your feet. Never food
const LUCK_DROPS := {"branch": "resin", "vine": "resin", "stone": "flint", "dry_grass": "flint", "clay": "flint",
	"flint": "flint", "palm_leaf": "vine", "moss": "clay"}
const FISH_TIME_CUT := 0.4
const FISH_CHANCE_ADD := 0.4
const FISH_KEEP := 1.0
const FELL_TIME_CUT := 0.4
const BREAK_TIME_CUT := 0.4
const BUILD_STURDY := 0.6
const CRAFT_USES := 0.6
const CRAFT_SAVE_PART := 0.3
const CRAFT_TORCH := 0.6
const FIGHT_ROLL_UP := 0.8          # reached at bar level 20; the bars stop at COMBAT_BAR_MAX
const FIGHT_RECOVER_CUT := 0.2
const FIGHT_WINDUP_CUT := 0.2
const FIGHT_STAM_CUT := 0.3
const DEF_ARC_ADD := 40.0
const DEF_RELOWER_CUT := 0.2
const DEF_TURN := 0.6
const DEF_COST_CUT := 0.3
const CROUCH_MULT := 0.5            # crouched: share of walking speed at Sneaking 0
const CROUCH_TAP := 0.25            # Ctrl held shorter than this is a tap: it switches and stays
const CROUCH_SHOW := 0.08           # each change stands this long, so no dip is lost between snapshots (12.5 a second at most)
const CROUCH_QUEUE := 8             # changes waiting; past this a down-up pair is dropped
const CROUCH_WIGGLE := 4            # down this often ...
const CROUCH_WIGGLE_SECS := 2.0     # ... within this is a "wiggle" (nothing uses it yet)
const SNEAK_SPEED_ADD := 0.2
const SNEAK_SEEN := 160.0           # under a tree or in tall grass you are seen from this far at level 0
const SNEAK_SEEN_CUT := 0.4
const SNEAK_TAKE_CUT := 0.4
const SNEAK_CROWN := 70.0           # this close to a palm's crown counts as under it
# what Survival level 40 gives (level L gives L/40 of it)
const SURV_NEED_CUT := 0.3
const SURV_REGEN := 0.75
const SURV_FUEL := 0.75
const SURV_STAM := 0.5              # of STAM_MAX: 100 -> 150
const SURV_WALK := 0.1              # walking only
const SURV_HANDS := 0.1             # felling, picking up, casting, cooking, building, crafting

# --- Fishing ---------------------------------------------------------------------
const FISH_TIME := 10.0             # real seconds per cast at Fishing 0
const FISH_CHANCE := 0.5            # chance a cast lands a fish at Fishing 0
const FISH_AREA := 110.0            # you can walk around this far from a fishing spot while you fish
const SPEAR_FISH_CHANCE := 0.35     # a flint spear instead of a rod: this instead of FISH_CHANCE

# --- Movement ------------------------------------------------------------------
# 130 units/s = 3.75 survivor heights a second (1 H = 104/3 units at the 1080p view), so the S1 -> S4 walk of
# 93,600 units takes 12 minutes. It was 150. What it touches: only how long a trip takes. Fights are not
# affected (reach, wind-ups, step distance and knock-back are fixed numbers), but stepping is now relatively
# quicker than walking (320 vs 130 units/s, was vs 150) and a chase is slower in real time for everyone.
const MOVE_SPEED := 173.0
const INTERACT_RANGE := 60.0
const GIVE_RANGE := 60.0
const CHAT_RANGE := 380.0
const LEAF_STASH_SLOTS := 3         # items a leaf stash holds (one stored before it got smaller stays in it)
const CHEST_SLOTS := 12
const HAND_SLOTS := 2               # item slots a survivor carries; keys 1..HAND_SLOTS select them
const STASH_GAP := 70.0             # min distance from other props

# --- Combat (strike / guard / step) ---------------------------------------------------
# Strike beats a player who stands still, guard beats strike, heavy beats guard, step beats heavy
# (and the player who stepped gets a long free hit on a missed heavy). All times in real seconds.
# You fight with the selected slot's item if it is listed in WEAPONS, else with your fists. reach = world units from
# your feet, arc = degrees of the swing (centred on where you aim), wind = visible wind-up before
# the hit lands, recover = time after the hit before you can act again.
# quick / heavy = the smallest and biggest damage of that hit: every hit rolls a whole number in between (health is 100).
const FIST := {"label": "Fists", "reach": 28.0, "arc": 100.0, "wind": 0.30, "recover": 0.35, "quick": [2, 5], "heavy": [6, 10]}
const WEAPONS := {
	"branch": {"label": "Branch", "reach": 50.0, "arc": 70.0, "wind": 0.40, "recover": 0.40, "quick": [4, 6], "heavy": [8, 12]},
	"stone": {"label": "Stone", "reach": 34.0, "arc": 90.0, "wind": 0.65, "recover": 0.60, "quick": [5, 7], "heavy": [10, 14]},
	"digging_stick": {"label": "Digging stick", "reach": 50.0, "arc": 70.0, "wind": 0.40, "recover": 0.40, "quick": [4, 6], "heavy": [8, 12]},   # as weak as a branch
	"flint_axe": {"label": "Flint axe", "reach": 54.0, "arc": 80.0, "wind": 0.45, "recover": 0.45, "quick": [8, 9], "heavy": [15, 19]},
	"stone_axe": {"label": "Stone axe", "reach": 54.0, "arc": 80.0, "wind": 0.45, "recover": 0.45, "quick": [10, 14], "heavy": [20, 28]},
	"flint_pickaxe": {"label": "Flint pickaxe", "reach": 60.0, "arc": 60.0, "wind": 0.55, "recover": 0.55, "quick": [4, 6], "heavy": [8, 11]},
	"stone_pickaxe": {"label": "Stone pickaxe", "reach": 60.0, "arc": 60.0, "wind": 0.55, "recover": 0.55, "quick": [6, 9], "heavy": [12, 17]},
	"flint_knife": {"label": "Flint knife", "reach": 34.0, "arc": 90.0, "wind": 0.22, "recover": 0.28, "quick": [4, 6], "heavy": [9, 13], "back": 2.0, "cost": 8.0},
	"flint_spear": {"label": "Flint spear", "reach": 74.0, "arc": 35.0, "wind": 0.50, "recover": 0.50, "quick": [7, 10], "heavy": [13, 18]},
	# one on the whole island, lying on the islet. The game never speaks of it.
	"cutlass": {"label": "Old fire axe", "reach": 60.0, "arc": 100.0, "wind": 0.38, "recover": 0.40, "quick": [14, 18], "heavy": [27, 35]},
}
# Optional on a weapon: "back" = its own back hit multiplier (else BACK_MULT), "cost" = its own stamina a strike.
# Strike button: tap = light (lands after the weapon's wind-up, or when you let go if you held a bit longer).
# Hold it HEAVY_HOLD seconds and the strike charges into a heavy (red, "HEAVY!" pop). Let go and it swings at once
# (HEAVY_RELEASE_WIND is only the flick of the swing), or it swings by itself after HEAVY_MAX_HOLD.
const HEAVY_HOLD := 1.8               # at Fighting level 0; nobody is ever slower
const HEAVY_HOLD_SKILLED := 1.2       # one Fighting level below the top, in even steps from the line above
const HEAVY_HOLD_MASTER := 0.9        # at the top level (COMBAT_BAR_MAX)
const HEAVY_RELEASE_WIND := 0.35
const HEAVY_MAX_HOLD := 3.4
const HEAVY_RECOVER_MULT := 1.5
const BACK_MULT := 1.5              # hit from behind (more than ~110 degrees off their aim)
const BACK_DOT := -0.35
const KNOCKBACK := 36.0
const HEAVY_KNOCK_MULT := 1.8
const HURT_FLASH := 0.5            # seconds a hit survivor stays red
const BLOCK_PUSH := 10.0
const HIT_STUN := 0.60              # a hit interrupts a wind-up and staggers this long
const HEAVY_HIT_STUN := 1.2
# The shield. Both are the base numbers a later Defence skill can improve (world.guard_arc / world.guard_turn).
const GUARD_ARC := 90.0             # guard covers this many degrees in front; hits from the sides/back ignore it
const GUARD_TURN := 150.0           # degrees a second you can turn while guarding (without it you turn at once)
const PARRY_WINDOW := 0.45          # guard raised less than this long ago when a light hit lands = parry, heavy or light (the shield is yellow, then blue)
const GUARD_RELOWER := 0.4          # after lowering the guard you can't raise it again for this long (no parry spam)
const PARRY_STAGGER := 1.6          # the parried attacker can't act this long
const GUARD_BREAK_STAGGER := 1.8    # a guard broken by a heavy hit
const STRIKE_TURN := 120.0          # degrees a second your aim can turn while you wind up and swing
const STRIKE_GUARD_DELAY := 0.35    # after a swing is over you can't raise the guard for this much longer
const MOVE_GUARD := 0.4             # walking speed multipliers
const MOVE_WIND := 0.6
const MOVE_RECOVER := 0.7
const MOVE_STAGGER := 0.3
const STEP_DIST := 80.0
const STEP_TIME := 0.25
const STEP_IFRAMES := 0.20          # nothing can hurt you during the first part of a step
const STEP_RECOVER := 0.30
# Sprint (hold Shift): first guesses. Speed is always MOVE_SPEED x SPRINT_MULT.
const SPRINT_MULT := 1.35
const SPRINT_COST := 10.0           # stamina a second, only while really sprinting; sprint_cost(p) in world.gd
const SPRINT_RESTART := 20.0        # after emptying the bar, this much before you can sprint again
const SPRINT_EASE := 0.25           # a sprint dash that emptied the bar slows to walking over this long
const SPRINT_DASH_MULT := 1.35      # a sprint dash is never slower than this times the sprint speed
const NOISE_SPRINT_STEP := 500.0    # how far a sprinting step carries under the leaves
const INPUT_BUFFER := 0.25          # a strike/step pressed this early before you can act still counts (lag-friendly)
# Stamina (0..STAM_MAX): shared by strike, heavy, guard (blocks) and step.
const STAM_MAX := 100.0
const STRIKE_COST := 10.0
const HEAVY_EXTRA := 14.0
const STEP_COST := 25.0
const BLOCK_COST := 15.0
const GUARD_BREAK_STAM := 20.0      # extra stamina lost when your guard is broken
const PARRY_REFUND := 15.0
const STAM_REGEN := 16.0            # per second, pauses while guarding or winding up
const STAM_REGEN_DELAY := 0.9
const STAM_NEED_FULL := 50.0        # food and water at/above this = full stamina
const STAM_HUNGRY_FLOOR := 0.4      # stamina cap (and regen speed floor of 0.5x) when food or water is at 0
# Knockout: 0 HP in a fight = downed (not dead).
const BLEED_OUT := [90.0, 60.0, 30.0]   # real seconds to be saved: the first time down, the second, the third and later
const BLEED_CALM := 600.0           # real seconds without a fight and it starts over at the first number
const REVIVE_TIME := 4.0
const FINISH_TIME := 3.0
const TIME_ROB := 1.0
const REVIVE_HP := 30.0
const REVIVE_STAM_FRAC := 0.5
# Collapsing from hunger or thirst (friendly play). Saved with food or water in hand, or by eating your own.
const STARVE_DOWN := [180.0, 90.0, 45.0]   # real seconds to be saved: the first collapse, the second, the third and later
const STARVE_DOWN_RESET := DAY             # world seconds after the last collapse before it is 180 again
const STARVE_SAVE_HP := 15.0
const STARVE_SAVE_NEED := 15.0              # both bars are at least this afterwards
# --- The flint knife's work, and throwing (scripts/shots.gd). All first guesses -----
const KNIFE_PICKS := ["vine", "palm_leaf", "dry_grass"]   # picked in KNIFE_WORK of the time with the knife selected
const KNIFE_WORK := 0.5             # ...and somebody is cut loose in this share of the time too
const THROW_RANGE := 180.0
const THROW_WIND := 0.35            # the visible wind-up
const THROW_RECOVER := 0.5
const THROW_COST := 10.0            # stamina
const THROW_SPEED := 399.0          # units a second
const THROW_HIT := 14.0             # it hits whoever stands this close to its path
const THROW_STEP := 8.0             # how finely the path is checked for trees and people
const THROW_ARC := 14.0             # how high it is drawn in mid-flight
const THROW_KNOCK := 1.0 / 3.0      # share of KNOCKBACK (and of the push on a block)
const THROW_SHORE_STEP := 12.0      # what would end in water washes up, looked for in steps this long
const THROW_DOUSE := 40.0           # a thrown shell of water puts out a fire this close
const THROW_DAMAGE := {"flint_spear": [12, 16], "flint_knife": [8, 11], "stone": [5, 7], "branch": [4, 6], "flint": [6, 9]}   # any axe: half its quick
const THROW_WEARS := ["flint_knife", "flint_spear"]   # a throw takes one use off these
const FX_TTL := 0.8                 # how long a hit/miss/block/parry marker stays in snapshots

# --- Map ------------------------------------------------------------------------
# The island is data (scripts/map_data.gd, made by tools/gen_island_map.py). This ONE number turns the plan's
# units into world units: change it and the whole island grows or shrinks. 3.984802 = 93,600 world units
# (12 minutes at the first walking speed, 130; 9 at today's MOVE_SPEED) divided by the S1 -> S4 route length on
# the plan (23,489).
const MAP_SCALE := 3.984802
const WALK_MINUTES := 9.0           # the target for the S1 -> S4 walk
# After dying you wait, then start a new survivor at one of the island's spawns, away from the body.
const RESPAWN_COOLDOWN := 120.0     # real seconds
const RESPAWN_FROM_BODY := 12000.0  # world units in a straight line; with no start that far, the farthest one
# [Survival level of who died, share of each bar and of the Survival XP a new survivor keeps]. A straight line between
# two points, inside a level too (level 12 and a half counts as 12.5), so the XP lost never goes down as the XP goes up
const KEEP_XP_AT := [[0, 0.25], [5, 0.25], [10, 0.35], [20, 0.42], [30, 0.50], [40, 0.55]]

# --- Test build (turn off for a release): area name, S1 -> S4 walk timer, a key that jumps between the spawns ---
const TEST_BUILD := true
const TEST_ZONE := 700.0            # world units: inside this distance of S1 or S4 counts as "at" it

# --- Sector 1: the southwest of the big island (scripts/islands/sector1_island.gd) -----------------
# Points written as Vector2 or numbers in pairs are in the plan's units (times MAP_SCALE = world units).
const SECTOR_SPEED := 10.0          # a new sector 1 island runs at this time speed
# Biscu's red line, from the west coast to the south coast. Nobody can cross it.
const SECTOR_BORDER := [4055, 9671, 4315, 9571, 5418, 8929, 6862, 8468, 7864, 8127, 8265, 8127, 9468, 8468, 11072, 8729,
	12476, 8829, 12616, 8929, 12536, 9431, 12616, 9832, 12977, 10834, 13117, 12438, 13238, 13641, 13378, 14844, 13518, 16047]
const SECTOR_CROSS_CLEAR := 700.0   # no ford or bridge this close to the line
# The starts. Crash Beach stays first: the tests and the bots use it.
const SECTOR_SPAWNS := [
	Vector2(12270.4, 14828.1),   # Crash Beach
	Vector2(8400, 14850),        # South Beach
	Vector2(4350, 14100),        # Hook Bay
	Vector2(4430, 10860),        # West Bay
	Vector2(10300, 10000),       # Lakeside
	Vector2(7600, 9600),         # Berry Meadow
	Vector2(9850, 12750),        # South Meadows
]
# drinking spots moved closer to Hook Bay, West Bay and South Meadows (sector 1 only)
const SECTOR_WATER := {"Grove spring": Vector2(6250, 13000), "Ford 1": Vector2(5400, 9250), "Crash Beach rain pool": Vector2(11150, 13850)}
const SECTOR_RAIN_POOL := {"name": "South Beach rain pool", "pos": Vector2(8250, 14650), "sips": 4}
const SECTOR_SPAWN_SPREAD := 220.0  # world units around it
const SECTOR_SPAWN_APART := 60.0    # and this far from each other where there is room
const SECTOR_WEST_FISH := Vector2(5130, 9500)   # the West Bay fishing spot, moved to a bank inside the line
const SECTOR_LAKE := {"name": "Central Lake", "sips": 20}   # the lake shore gives water from this one stock
const SECTOR_RIVERS := {"name": "Rivers", "sips": 20}       # and every river bank from this one
const LAKE_REACH := 45.0            # world units from the lake's edge
# one thing in each bag from the wreck, once
const SECTOR_BAGS := {"Bag 5": "fishing_rod", "Bag 6": "can", "Bag 7": "rope", "Bag 8": "bottle"}
# places to find: nothing announces them
const SECTOR_LANDMARKS := {"whale_bones": Vector2(3150, 14300), "lone_tree": Vector2(8250, 10950), "old_camp": Vector2(7300, 12900)}
# no building here (fighting is fine): every start, and the water and food spots nobody may wall off
const NO_BUILD_START := 700.0       # world units around a start
const NO_BUILD_SPOT := 220.0
const SECTOR_OPEN_SPOTS := [        # by stock key, so a place that shares a name with another kind isn't caught
	"water:Crash Beach rain pool", "water:South Beach rain pool", "water:Grove spring", "water:Ford 1",
	"fish:West river mouth", "fish:Central Lake",
]
# smoke of a burning campfire that is off your screen, shown at the screen's edge
const SMOKE_RANGE := 14000.0        # world units: it fades out to nothing at this distance
const SMOKE_ALPHA := 0.75
const SMOKE_EDGE := 34.0            # screen pixels in from the edge
const LONE_TREE_BLOCK := 42.0

const ISLAND_RADIUS := 560.0          # legacy: only the old island art (scripts/art.gd, unused now) reads it

const COLORS := [Color("ff8fa3"), Color("7ec8ff"), Color("ffd166"), Color("9be38c"), Color("c3a6ff"), Color("ffab76"), Color("6ee7d8"), Color("f7a8e0")]

# --- scenery (scenery.gd): only looks, nothing is stored or sent ---
const SCENERY_CARPET_GRID := 62.0      # one low plant or more per square this big
const SCENERY_SAND_CHANCE := 0.3       # share of those squares on sand that grow anything
const SCENERY_PATCH_GRID := 200.0
const SCENERY_PATCH_CHANCE := 0.8
const SCENERY_GROUP_GRID := 340.0
const SCENERY_GROUP_CHANCE := 0.88
const SCENERY_CLEAR := 70.0            # no large or medium piece this close to a thing you can use
const SCENERY_EDGE_EVERY := 30.0       # ragged grass pieces along the sand line
const SCENERY_SHORE_EVERY := 90.0      # seaweed and shells along the water
const SCENERY_SCRAPS_EVERY := 700.0
const SWAY_REACH := 24.0
const SWAY_TIME := 0.4
const PRINT_EVERY := 22.0
const PRINT_FADE := 180.0              # real seconds
const PRINT_MOST := 2000
const CLOUD_GRID := 1100.0
const CLOUD_SPEED := 14.0
const CLOUD_DARK := 0.16
const FLYERS_MOST := 40

# --- tall grass (tall_grass.gd) ---
const GRASS_GRID := 700.0              # at most one patch per square this big
const GRASS_CHANCE := 0.85
const GRASS_BIG_CHANCE := 0.35        # this share of patches is a big one to hide in (where it fits)
const GRASS_BIG := 2.2                # ...this many times as wide and deep
const GRASS_FROM_START := 700.0
const GRASS_FROM_FOOD := 150.0         # none this close to food, water or the wreck
const GRASS_HIDE_AFTER := 1.0          # seconds standing still before you are hidden
const GRASS_SEE := 100.0               # closer than this you see who and what is in it
const GRASS_BURN := 20.0               # real seconds a patch burns
const GRASS_SPREAD := 60.0             # gap a fire can jump to the next patch
const GRASS_FIRE_MOST := 6             # patches in one fire
const GRASS_REGROW := 2.0              # game days
const ROCK_AS_STONE := 80.0            # a flat rock this close is the stone for a half coconut or tinder

# --- Sounds you can see (noise.gd) ----------------------------------------------
# range: how far it is heard. prio: who keeps a mark when there are too many. again: seconds before the same
# source sounds again. per: "maker" = one source per survivor, "place" = per spot. loud: you see your own ripple.
# Ranges for help, fight, talk and step are guesses to playtest; the others are what the game already used.
const NOISE := {
	"help": {"range": 2000.0, "prio": 9, "again": 5.0, "per": "maker", "loud": true, "shape": "help", "color": Color("d98470")},
	"fall": {"range": FALL_HEARD, "prio": 8, "again": 0.5, "per": "place", "loud": true, "shape": "fall", "color": Color("7ba862")},
	"can": {"range": 1100.0, "prio": 7, "again": 0.5, "per": "place", "loud": true, "shape": "can", "color": Color("93b3b6")},
	"shell": {"range": 600.0, "prio": 7, "again": 0.5, "per": "place", "loud": true, "shape": "shell", "color": Color("e3c9a8")},
	"bridge": {"range": BRIDGE_NOISE_RANGE, "prio": 6, "again": 1.0, "per": "place", "loud": true, "shape": "plank", "color": Color("b08a5c")},
	"fight": {"range": 700.0, "prio": 6, "again": 0.4, "per": "place", "loud": true, "shape": "fight", "color": Color("d9a066")},
	"break": {"range": BREAK_NOISE_RANGE, "prio": 5, "again": 1.0, "per": "place", "loud": true, "shape": "plank", "color": Color("c9a46b")},
	"snap": {"range": SNARE_SOUND, "prio": 6, "again": 0.5, "per": "place", "loud": true, "shape": "plank", "color": Color("e0d3b0")},
	"yelp": {"range": YELP_RANGE, "prio": 6, "again": 0.5, "per": "maker", "loud": true, "shape": "talk", "color": Color("e0a08c")},
	"screech": {"range": SCREECH_RANGE, "prio": 5, "again": 1.0, "per": "place", "loud": true, "shape": "talk", "color": Color("8fd07a")},
	"talk": {"range": 600.0, "from": CHAT_RANGE, "prio": 4, "again": 0.5, "per": "maker", "loud": false, "shape": "talk", "color": Color("e9e0c6")},
	"knot": {"range": 350.0, "prio": 3, "again": 0.3, "per": "place", "loud": false, "shape": "plank", "color": Color("d8c090")},
	"crack": {"range": COCONUT_HEARD, "prio": 3, "again": 0.3, "per": "place", "loud": false, "shape": "shell", "color": Color("d8c090")},
	"chop": {"range": CHOP_NOISE_RANGE, "prio": 3, "again": 0.3, "per": "place", "loud": true, "shape": "axe", "color": Color("a9bcc4")},
	"mine": {"range": CHOP_NOISE_RANGE, "prio": 3, "again": 0.3, "per": "place", "loud": true, "shape": "pick", "color": Color("c9c6b8")},
	"dig": {"range": HOLE_NOISE, "prio": 2, "again": 1.0, "per": "place", "loud": true, "shape": "step", "color": Color("a08060")},
	"pull": {"range": 700.0, "prio": 4, "again": 0.5, "per": "place", "loud": true, "shape": "plank", "color": Color("9cb06a")},
	"cluck": {"range": 500.0, "prio": 5, "again": 1.4, "per": "place", "loud": true, "shape": "beak", "color": Color("e6d9b8")},
	"squawk": {"range": 900.0, "prio": 6, "again": 1.0, "per": "place", "loud": true, "shape": "beak", "color": Color("e8b070")},
	"peep": {"range": 150.0, "prio": 1, "again": 1.0, "per": "place", "loud": false, "shape": "beak", "color": Color("f0e2a8")},
	"step": {"range": 250.0, "prio": 1, "again": 1.0, "per": "maker", "loud": false, "shape": "step", "color": Color("c6ab8c")},
}
const NOISE_FOOTSTEPS := true       # hidden survivors' steps; false switches them off
const NOISE_QUIET_WORK := ["chop", "mine", "break", "bridge"]   # the Quiet work skill will halve these
const NOISE_VIEW := Vector2(427, 240)   # half a screen at the play zoom: inside it you get the spot, outside only a direction
const NOISE_CROUCH_STEP := 130.0   # how far a crouched step carries under the leaves
const NOISE_RING_NEAR := 30.0      # biggest ring of a mark right beside you ...
const NOISE_RING_FAR := 12.0       # ... and at the edge of NOISE_VIEW
const NOISE_ALPHA_NEAR := 0.8
const NOISE_ALPHA_FAR := 0.45
const NOISE_DISC := [10.0, 12.0, 14.0]   # the disc of an edge mark, by strength 1..3
const NOISE_ALWAYS_STRONG := ["help", "fall"]   # never drawn smaller than the strongest
const NOISE_OWN_FROM := 8.0        # your own ripple
const NOISE_OWN_TO := 20.0
const NOISE_LOW_RING := 8.0        # a crouched step: one thin faint ring
const NOISE_LOW_SECS := 0.4
const ZOOM_OUT := 1.11             # the three views everyone has; NORMAL is what you start with
const ZOOM_NORMAL := 1.5
const ZOOM_IN := 2.0
const ADMIN_ZOOM_FAR := 0.2       # admins only: the furthest view of the land itself
const FX_VIEW := NOISE_VIEW * (ZOOM_NORMAL / ZOOM_OUT)   # chips and short effects: what the OUT view shows
const NOISE_PLACE := 96.0           # noises this close count as one source
const NOISE_MARKS := 5              # most marks at once
const NOISE_RIPPLE_SECS := 0.6
const NOISE_FADE_SECS := 2.5        # an edge mark fades out over this
const NOISE_EDGE := 24.0            # screen pixels in from the edge
const LOCAL_FX := ["chop", "mine", "rockfall", "bounce", "crack", "rattle", "clank"]   # only sent to those who have the spot on screen

# --- Digging stick (scripts/holes.gd) and graves (guesses to playtest) -------------
const DIG_SECS := 3.0          # one dig
const HOLE_PLACES := 3         # items one hole holds
const HOLE_MAX := 3            # holes per survivor
const HOLE_OPEN_SECS := 60.0   # an open hole fills itself in
const HOLE_EARTH_DAYS := 1.0   # fresh earth shows this long
const HOLE_FIND := 30.0        # digging this close to a closed hole opens it
const HOLE_CLEAR := 24.0       # no digging this close to a build or stash
const HOLE_SEE := 700.0        # fresh earth is sent to those this close
const HOLE_MARK := 200.0       # the owner sees a mark on their hole within this
const HOLE_CLOSE_SECS := 0.5   # filling one in
const HOLE_NOISE := 220.0      # how far digging is heard
const HOLD_TAP := 0.35         # E held longer than this is a hold, not a tap

# --- Graves (scripts/graves.gd) -------------------------------------------------------
const GRAVE_PIXELS := Vector2i(32, 30)  # the drawing on a board: one pixel is one world unit
const DRAG_SPEED := 0.5          # walking while dragging a body
const BURY_SECS := 3.0           # one burial
const GRAVE_APART := 40.0        # no two graves closer than this
const GRAVE_BARE_DAYS := 5.0     # a mound without a marker sinks after this
const GRAVE_DAYS := 25.0         # a marked grave stands this long after it was last opened
const GRAVE_OLD_DAYS := 20.0     # from here the board leans and grows moss
const GRAVE_LATE_DAYS := 5.0     # nobody came to see it fall: it goes quietly this long after
const GRAVE_MAX := 80            # marked graves on the island
const GRAVE_SEE := Vector2(600, 340)    # how near an awake survivor counts as having it on screen
const GRAVE_FALL_SECS := 4.0

# --- Flags (scripts/flag.gd) ---------------------------------------------------------
const FLAG_PIXELS := Vector2i(64, 44)   # the cloth: one pixel is one world unit
const FLAG_POLE := 108.0            # how tall the pole stands
const FLAG_MAX := 3                 # standing or blueprinted, for one survivor
const CLOTH_CUT := 255              # a pixel value: cut away, nothing paints or clears it
const CUT_MIN_LEFT := 500           # a cut must leave this many pixels...
const CUT_MIN_POLE := 8             # ...and this many of them on the pole
const CUT_POINTS := 256             # the most points in one cut line
const FLAG_REV_EVERY := 2.0         # while someone works on a cloth, others are told at most this often (seconds)
const FLAG_SEND_PER_SEC := 8        # pictures sent to one player in a second
const FLAG_SEND_RANGE := 2400.0     # a picture is only sent to someone this near its pole
const FLAG_ASK_AGAIN := 5.0         # a screen asks again after this long without an answer
const FLAG_TEXTURES := 128          # cloth pictures one screen keeps
const CLEAR_DRAWING_RANGE := 600.0  # debug: how near a drawing has to be to be cleared
# --- Something washes ashore (washup.gd). Starting guesses, to test -------------------------------------------
const WASH_STAYS_DAYS := 1.0                 # game days a piece lies there
const WASH_GAP_DAYS := Vector2(0.5, 2.0)     # from one gone to the next, at random
const WASH_HELD_BY := 1000.0                 # an awake survivor this close keeps the sea from taking it
const WASH_STEP := 40.0                      # the coast is looked at in stretches this long
const WASH_WALK_GRID := 128.0                # squares used to see which beach can be walked to
const WASH_UP := Vector2(35.0, 100.0)        # how far up the sand it lies
const WASH_FROM_START := 700.0
const WASH_FROM_BORDER := 200.0
const WASH_FROM_BUILDS := 400.0
const WASH_FROM_AWAKE := 1500.0              # nobody sees it appear
const WASH_APART := 5000.0                   # from the last three places
const WASH_TRIES := 200
const WASH_RETRY := 3600.0                   # game seconds, after that many failed tries
const WASH_THINGS := Vector2i(6, 8)          # things inside, cloth included
const WASH_CLOTH := Vector2i(2, 3)
const WASH_LOOT := ["rope", "steel", "plank", "fibre", "can", "bottle"]
const WASH_REACH := 60.0                     # how close counts as at the piece, before INTERACT_RANGE
const WASH_HEAVY_OFF := 110.0                # the heavy part lies this far from the piece
const WASH_HEAVY_REACH := 20.0
const WASH_HEAVY_DROPS := {"steel": 2, "cloth": 2}
const WASH_PULL_COST := 3                    # action points, pulling alone
const WASH_PULL_SECS := 5.0                  # time for a second person to press E
const WASH_JUNK := Vector2i(45, 70)          # bits of junk along the waterline
const WASH_JUNK_REACH := 1500.0              # to each side
const WASH_GULL_RANGE_BEACH := 10000.0      # how far off the gulls are noticed, standing on sand
const WASH_GULL_RANGE_INLAND := 8000.0      # and under the trees or in the grass
const WASH_GULL_RANGE_EASE := 500.0         # units a second between the two, so the mark does not jump at the beach line
const WASH_GULL_FADE := 0.8                  # gulls a second, coming
const WASH_GULL_LEAVE := 3.0                 # and leaving
const WASH_SHADOWS := 700.0

# --- hills (hills.gd) ---
const SLOPE_PACE := 0.6      # walking and sprinting on a slope or bank

# --- The sea (shore.gd, sea.gdshader). Starting guesses, to test ----------------------------------------------
const SHORE_CELL := 32.0        # one texel of the shore picture
const SHORE_MARGIN := 3600.0    # how far past the island's bounds the picture goes
const SHORE_BAYS := [[Vector2(3000, 14400), 1500.0, 1.7], [Vector2(3400, 9900), 1600.0, 1.4]]   # [place, radius, times wider shallows]: Hook Bay, West Bay
const WADE_DEPTH := 350.0       # from the coast: you stand
const SWIM_DEPTH := 1750.0      # beyond it is deep
const BANK_WADE := 80.0         # lake and rivers: wade this far from the bank
const WADE_SLOW_LEAST := 0.25   # speed x (this + the rest * exp(-distance / WADE_SLOW_OVER))
const WADE_SLOW_OVER := 460.0
const SEA_EDGE := 16.0          # the picture's error at the water's edge: nothing slows before this
const WAVE_PERIOD := 5.0        # seconds from wave to wave
const WAVE_REACH := 46.0        # the furthest a wave runs up
const WAVE_SAND_PART := 0.45    # and never over more of the sand than this
const WAVE_NOISE := 1500.0      # size of the slow noise that keeps the waves from coming all at once
const WAVE_FPS := 10.0          # the sea moves this many times a second
const SINK_LEAST := 4.0         # how much of a wader the water hides at the edge, and at wade depth
const SINK_MOST := 17.0
const SINK_SWIM := 18.0         # only head and shoulders show,
const SINK_SWIM_AT := 600.0     # this far from the coast
const SHORE_FAR := 3600.0       # the shore picture tells distances up to here (the swirls end at SEA_SW.from + calmTo)

# --- Swimming and the deep water (currents.gd, swim_view.gd) ------------------
const SWIM_STAM := 2.0          # stamina a second, also when you hold still; none comes back
const SWIM_TIRED := [30.0, 20.0, 10.0]   # the head dips under from here, more and more
const FAINT_HP := 25.0          # going under: health lost,
const FAINT_WATER := 20.0       # water lost,
const FAINT_STAM := 20.0        # and the stamina you stand up with
const UNDER_SECS := 1.5         # you go under this long before the body drifts
const UNDER_DARK := 1.3         # and the screen starts to go black after this
const WASH_BACK_SECS := 60.0    # real seconds until a thing lost at sea lies on the beach
const WASH_ALONG := [300.0, 600.0]   # the item washed off you comes ashore this far along the coast
const SEA_SCREEN := 1200.0      # the new water is drawn this far past the sector's line: one screen at the furthest view
# The currents of the deepest water, numbers as approved (art-lab/swimming/swirls.js). World units and seconds.
const SEA_SW := {"from": 1750.0, "cell": 270.0, "rMin": 130.0, "rMax": 190.0, "lifeMin": 7.0, "lifeMax": 13.0, "grow": 1.6,
	"spin": 360.0, "drift": 38.0, "flat": 0.75, "most": 300.0, "pull": 4.0, "pullMore": 0.045, "calmFrom": 900.0, "calmTo": 1300.0,
	"tile": 170.0, "tileFrom": 1000.0, "tilePush": 35.0, "tileDeep": 145.0, "tileOut": 0.85, "tileMin": 5.0, "tileMax": 9.0, "tileGone": 350.0,
	"smallOne": 0.00022, "smallR": [62.0, 86.0], "smallFrom": 650.0, "smallTo": 1600.0, "smallSpin": 190.0}
const TOSSED_ON := 130.0        # the thrown-about frames while the push is above this,
const TOSSED_OFF := 90.0        # until it is below this
const WATER_HEARD := 2.0        # steps in water carry this many times as far
const DRIFT_SPEED := 160.0      # a body in the water drifts ashore, in DRIFT_LEAST to DRIFT_MOST seconds
const DRIFT_LEAST := 2.0
const DRIFT_MOST := 4.0
const DRIFT_DARK := 0.5         # your screen fades to black this fast
const DRIFT_LIGHT := 2.0        # and the colour comes back this slowly
const SALT_HURT := 10.0         # drinking seawater: health lost,
const SALT_HOURS := 1.0         # and thirst runs SALT_THIRST times as fast for this many game hours
const SALT_THIRST := 2.0
const SLOPE_CLEAR := 40.0    # nothing is built this close to a slope
