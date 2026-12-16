extends RefCounted
## Every tuning dial in one place. Change a number, restart, play.

const SAVE_VERSION := 1
# The always-on island server every copy of the game connects to.
# A server.txt file next to the game (one line: address or address:port) overrides it.
const SERVER_ADDRESS := "92.6.143.21"
# Bump when client and server must be updated together (old clients get a "please update" message).
const PROTOCOL := 4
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
}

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

# --- Movement & fighting ------------------------------------------------------
const MOVE_SPEED := 150.0
const INTERACT_RANGE := 60.0
const ATTACK_RANGE := 50.0
const ATTACK_DAMAGE := 12.0
const ATTACK_COOLDOWN := 0.8
const KNOCKBACK := 30.0
const GIVE_RANGE := 60.0
const CHAT_RANGE := 380.0
const STASH_SLOTS := 6
const STASH_GAP := 70.0             # min distance from other props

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
