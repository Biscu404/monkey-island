extends RefCounted
## Every tuning dial in one place. Change a number, restart, play.

const SAVE_VERSION := 1
# The always-on island server every copy of the game connects to.
# A server.txt file next to the game (one line: address or address:port) overrides it.
const SERVER_ADDRESS := "92.6.143.21"
# Bump when client and server must be updated together (old clients get a "please update" message).
const PROTOCOL := 5
const PORT := 24565
const MAX_PLAYERS := 8
const SNAPSHOT_HZ := 20.0
const SAVE_EVERY := 20.0            # real seconds

# --- World time --------------------------------------------------------
const DAY := 86400.0                # world seconds in one day
const START_HOUR := 8.0
const DEFAULT_SPEED := 60.0         # new islands start in test mode
const SPEEDS := [1.0, 10.0, 60.0, 600.0]

# --- Needs (points per world day, bars go 0..100) -------------------------
const HUNGER_PER_DAY := 100.0
const THIRST_PER_DAY := 200.0
const STARVE_HP_PER_DAY := 200.0    # per empty bar
const REGEN_HP_PER_DAY := 100.0
const REGEN_ABOVE := 30.0           # both bars above this -> heal
const START_FOOD := 70.0
const START_WATER := 70.0
const CORPSE_DAYS := 2.0            # a body stays this many world days (its items stay until picked up or rotten)

# --- Supply formula: spawned per day = awake players * daily need * season --
const SEASON_MULT := 0.85
const PALM_MAX := 3
const PALM_START := 2
const SPRING_MAX := 8
const SPRING_START := 5
const SPRING_SIP := 25.0            # thirst points per sip
const WRECK_LOOT := {"can": 8, "bottle": 8}

const ITEMS := {
	"coconut": {"label": "Coconut", "food": 20.0, "water": 5.0, "spoil_days": 3.0},
	"can": {"label": "Canned beans", "food": 35.0, "water": 0.0, "spoil_days": 0.0},
	"bottle": {"label": "Water bottle", "food": 0.0, "water": 35.0, "spoil_days": 0.0},
	"fish": {"label": "Raw fish", "food": 25.0, "water": 0.0, "spoil_days": 1.0},
	"big_fish": {"label": "Big fish", "food": 50.0, "water": 0.0, "spoil_days": 1.0},
	# Test weapons: not food. Any other held item fights like a fist (see WEAPONS / FIST).
	"stick": {"label": "Stick", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
	"rock": {"label": "Rock", "food": 0.0, "water": 0.0, "spoil_days": 0.0},
}
# Loose weapons lying near the starting beach in a fresh (or old) island, once.
const WEAPON_SPAWNS := [["stick", Vector2(-170, 275)], ["stick", Vector2(-235, 232)], ["rock", Vector2(-212, 292)], ["rock", Vector2(-148, 238)]]

# --- Actions (real seconds) ------------------------------------------------
const TIME_PICK := 3.0
const TIME_SEARCH := 4.0
const TIME_SPRING := 3.0
const TIME_EAT := 2.0
const TIME_TAKE := 1.0
const TIME_STORE := 1.0
const TIME_GROUND := 0.6
const TIME_BUILD := 3.0
const TIME_GIVE := 1.5

# --- Fishing (level perks are in scripts/skills.gd) -----------------------------
const FISH_TIME := 10.0             # real seconds per cast at Fishing 0
const FISH_CHANCE := 0.5            # chance a cast lands a fish at Fishing 0
const FISH_XP := 10                 # Fishing XP per fish landed

# --- Movement ------------------------------------------------------------------
const MOVE_SPEED := 150.0
const INTERACT_RANGE := 60.0
const GIVE_RANGE := 60.0
const CHAT_RANGE := 380.0
const STASH_SLOTS := 6
const STASH_GAP := 70.0             # min distance from other props

# --- Combat (strike / guard / step) ---------------------------------------------------
# Strike beats a player who stands still, guard beats strike, heavy beats guard, step beats heavy
# (and the player who stepped gets a long free hit on a missed heavy). All times in real seconds.
# A weapon is the first held item listed in WEAPONS, else the fists. reach = world units from
# your feet, arc = degrees of the swing (centred on where you aim), wind = visible wind-up before
# the hit lands, recover = time after the hit before you can act again, damage = HP (bars go 0..100).
const FIST := {"label": "Fists", "reach": 46.0, "arc": 100.0, "wind": 0.45, "recover": 0.35, "damage": 20.0}
const WEAPONS := {
	"stick": {"label": "Stick", "reach": 78.0, "arc": 70.0, "wind": 0.55, "recover": 0.40, "damage": 26.0},
	"rock": {"label": "Rock", "reach": 40.0, "arc": 90.0, "wind": 0.80, "recover": 0.60, "damage": 42.0},
}
# Strike button: tap = light (lands after the weapon's wind-up, or when you let go if you held a bit longer).
# Hold it HEAVY_HOLD seconds and the strike charges into a heavy (red, "HEAVY!" pop). Let go to swing it
# (HEAVY_RELEASE_WIND later), or it swings by itself after HEAVY_MAX_HOLD.
const HEAVY_HOLD := 0.60
const HEAVY_RELEASE_WIND := 0.30
const HEAVY_MAX_HOLD := 1.60
const HEAVY_RECOVER_MULT := 1.5
const HEAVY_DAMAGE_MULT := 1.5
const BACK_MULT := 1.5              # hit from behind (more than ~110 degrees off their aim)
const BACK_DOT := -0.35
const KNOCKBACK := 36.0
const HEAVY_KNOCK_MULT := 1.8
const HURT_FLASH := 0.5            # seconds a hit survivor stays red
const BLOCK_PUSH := 10.0
const HIT_STUN := 0.30              # a hit interrupts a wind-up and staggers this long
const HEAVY_HIT_STUN := 0.5
const GUARD_ARC := 140.0            # guard covers this many degrees in front; hits from the sides/back ignore it
const PARRY_WINDOW := 0.25          # guard raised less than this long ago when a light hit lands = parry
const GUARD_RELOWER := 0.4          # after lowering the guard you can't raise it again for this long (no parry spam)
const PARRY_STAGGER := 1.0          # the parried attacker can't act this long
const GUARD_BREAK_STAGGER := 1.1    # a guard broken by a heavy hit
const MOVE_GUARD := 0.4             # walking speed multipliers
const MOVE_WIND := 0.6
const MOVE_RECOVER := 0.7
const MOVE_STAGGER := 0.3
const STEP_DIST := 80.0
const STEP_TIME := 0.25
const STEP_IFRAMES := 0.20          # nothing can hurt you during the first part of a step
const STEP_RECOVER := 0.30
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
const BLEED_OUT := 90.0             # real seconds until a downed survivor dies if nobody acts
const REVIVE_TIME := 4.0
const FINISH_TIME := 3.0
const TIME_ROB := 1.0
const REVIVE_HP := 30.0
const REVIVE_STAM_FRAC := 0.5
const REVIVE_IMMUNITY := 600.0      # real seconds the revived survivor can't be hurt by whoever downed them
const FX_TTL := 0.8                 # how long a hit/miss/block/parry marker stays in snapshots

# --- Map ------------------------------------------------------------------------
const ISLAND_RADIUS := 560.0
const WRECK_POS := Vector2(-290, 190)
const SPAWN_POS := Vector2(-200, 250)
# After dying you wait, then start a new survivor at one of these beaches (angles around the island).
const RESPAWN_COOLDOWN := 120.0     # real seconds
const RESPAWN_ANGLES := [0.3, 1.9, 3.4, 5.0]
const RESPAWN_EDGE := 45.0          # how far inside the shore
const KEEP_XP := 0.25               # share of each skill's XP a new survivor keeps
const SPRING_POS := Vector2(180, -150)
const FISH_SPOT := Vector2(377, 377)     # where you stand on the jetty (south-east beach)
const FISH_WATER := Vector2(430, 430)    # where the float lands
const PALMS := [Vector2(-90, -330), Vector2(250, -320), Vector2(390, 80), Vector2(70, 310), Vector2(-390, -120)]

const COLORS := [Color("ff8fa3"), Color("7ec8ff"), Color("ffd166"), Color("9be38c"), Color("c3a6ff"), Color("ffab76"), Color("6ee7d8"), Color("f7a8e0")]
