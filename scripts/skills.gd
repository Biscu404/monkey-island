extends RefCounted
## The 8 skills and what every level gives. Pure data plus the XP maths.
## Design: DESIGN.md "Skills" and the skills doc. Numbers here are test dials.
##
## Every level has a kind:
##   "step"       one number gets better (most levels)
##   "perk"       a new small trick (levels 3, 7, 12, 17)
##   "milestone"  a new power; 10 gives a badge, 20 a title (levels 5, 10, 15, 20)

const MAX_LEVEL := 20
const XP_BASE := 50          # level L -> L+1 costs XP_BASE + XP_STEP * L
const XP_STEP := 25
const XP_CAP := 11500        # total XP across all skills (about two masteries)

# How many levels of each skill actually work in the game so far. The rest is the plan.
const BUILT := {"fishing": 4}

const ORDER := ["fishing", "gathering", "scavenging", "hunting", "fighting", "medicine", "sneaking", "endurance"]

const SKILLS := {
	"fishing": {
		"name": "Fishing", "color": Color("6f97ab"), "badge": "Fisher", "title": "Old Salt",
		"blurb": "A spot can be fished empty for a while, and raw fish rots in about a day.",
		"start": "Stand at the shore and press E. About 10 s a cast, half come up empty.",
		"levels": [
			["step", "Quicker casts", "Casts 10% faster."],
			["step", "Steady line", "Fewer empty casts (50% to 60% catch)."],
			["perk", "Big fish", "A large fish worth 2 meals, 10% of catches."],
			["step", "Clean handling", "Fish you catch stay fresh 25% longer."],
			["milestone", "Gutting", "3 s action: the fish then spoils at half speed. Gutted fish look different."],
			["step", "The rocks", "A second fishing spot on the rocks opens for you."],
			["perk", "Fish trap", "Place 1 trap at the shore. Catches a fish every 2 world hours, holds 3. Anyone can empty it."],
			["step", "Bigger bites", "Big fish chance 10% to 20%."],
			["step", "Bait", "Guts become bait. A baited cast is 30% faster."],
			["milestone", "Deep water", "Fish from the rocky point for deep fish: food and some thirst. Badge: Fisher."],
			["step", "Roomy trap", "Your trap holds 5 fish."],
			["perk", "Double catch", "15% of casts land 2 fish (needs both hands free)."],
			["step", "Trap alarm", "A ping and a name when someone empties your trap."],
			["step", "Practised arm", "Casts 10% faster, deep fish more often."],
			["milestone", "Two traps", "Two traps at once, and both catch 50% faster."],
			["step", "Quick knife", "Gutting takes 1 s instead of 3."],
			["perk", "Hidden trap", "Your traps look like rocks to anyone below Fishing 10."],
			["step", "Salted", "Gutted fish spoil at a quarter speed."],
			["step", "Never empty", "95% catch, big fish 30%."],
			["milestone", "Old Salt", "3% of casts pull up a water bottle or a sealed plane crate. Title: Old Salt."],
		],
	},
	"gathering": {
		"name": "Gathering", "color": Color("8c9a55"), "badge": "Gatherer", "title": "Islander",
		"blurb": "Never adds food to the island. You get faster and reach food others can't.",
		"start": "Pick from a palm, about 8 s a coconut.",
		"levels": [
			["step", "Quick hands", "Picking 8% faster."],
			["step", "Sharp eyes", "Trees with food left show a marker from further away."],
			["perk", "Careful hands", "Fruit you pick spoils 25% slower."],
			["step", "Quicker hands", "Picking another 8% faster."],
			["milestone", "Forager", "You can pick berry bushes. Only gatherers 5+ can, so the island needs you."],
			["step", "Count the fruit", "See exactly how much food is left on a tree."],
			["perk", "Shake the tree", "Once per tree per day, drop 2 coconuts in one action."],
			["step", "Climber", "Picking another 8% faster."],
			["step", "Grove sense", "Your map shows every fruit tree and when it refills."],
			["milestone", "Coconut water", "Crack a coconut for food and thirst together. Badge: Gatherer."],
			["step", "Berry hands", "Berry bushes pick 25% faster."],
			["perk", "Herbs", "You find medicinal herbs while picking. Medics need them."],
			["step", "Fresh basket", "Fruit you pick spoils at half speed."],
			["step", "Early bird", "First pick after a tree refills is instant."],
			["milestone", "Tend a grove", "One tree is yours: it refills 50% faster. Anyone can still pick it."],
			["step", "Quickest hands", "Picking another 8% faster."],
			["perk", "Secret patch", "One berry bush that only you can see."],
			["step", "Herb lore", "Herbs come twice as often."],
			["step", "Double shake", "Shake the tree works twice per tree per day."],
			["milestone", "Islander", "Once a week, plant a new tree anywhere. You decide where food grows. Title: Islander."],
		],
	},
	"scavenging": {
		"name": "Scavenging", "color": Color("a88a62"), "badge": "Scavenger", "title": "Salvager",
		"blurb": "The wreck and the beach hold finite leftovers. Find them first.",
		"start": "Search a wreck pile, about 10 s, often empty.",
		"levels": [
			["step", "Rummage", "Searching 10% faster."],
			["step", "Glint", "Piles that still hold something sparkle."],
			["perk", "Beachcomber", "After each high tide, items wash up that only you can pick up."],
			["step", "Quick search", "Searching another 10% faster."],
			["milestone", "Cargo hold", "Force open the sealed hold with plane food. It stays open 1 minute for anyone."],
			["step", "Know the pile", "See what a pile holds before you search it."],
			["perk", "Pry open", "Open locked suitcases for a random item."],
			["step", "Quicker search", "Searching another 10% faster."],
			["step", "Tide sense", "A timer to the next high tide."],
			["milestone", "Salvage parts", "Rope, metal and cloth start dropping, for crafting later. Badge: Scavenger."],
			["step", "Good tides", "Beachcomber finds more per tide."],
			["perk", "Nose for loot", "An arrow points to the nearest pile you haven't searched."],
			["step", "Canned food", "Some wreck food comes as cans that never spoil."],
			["step", "Fast search", "Searching another 10% faster."],
			["milestone", "The tail section", "A second, hidden wreck appears on your map, only for you."],
			["step", "Crowbar hands", "Prying suitcases takes half the time."],
			["perk", "Flare gun", "Rare find. Fire it and everyone sees a flare above you."],
			["step", "Last look", "10% chance an emptied pile gives one last item."],
			["step", "Fastest search", "Searching another 10% faster."],
			["milestone", "Salvager", "Know where the next supply drop lands 1 hour early. Title: Salvager."],
		],
	},
	"hunting": {
		"name": "Hunting", "color": Color("9c7356"), "badge": "Hunter", "title": "Apex",
		"blurb": "Read animals, then read people.",
		"start": "Grab crabs on the beach, about 6 s, and they often escape.",
		"levels": [
			["step", "Firm grip", "Crabs escape less often."],
			["step", "Crab holes", "Crab holes show on the sand."],
			["perk", "Stone throw", "Knock down birds near the palms for a small meal."],
			["step", "Good aim", "Throws hit more often."],
			["milestone", "Tracking", "See fresh footprints in sand and mud, animal and human, for 30 s."],
			["step", "Clean kill", "Meat you take spoils 25% slower."],
			["perk", "Snare", "A snare catches crabs over time. A player who steps in it is stuck 3 s."],
			["step", "Quick hunter", "Crabs and birds 15% faster."],
			["step", "Whose prints", "Footprints last 2 minutes, and up close you see whose they are."],
			["milestone", "Boar", "Hunt the wild boar for 4 meals. It fights back. Badge: Hunter."],
			["step", "Better snare", "Snares catch 50% faster."],
			["perk", "Read tracks", "See how old a footprint is and whether they carried something."],
			["step", "Two snares", "Two snares at once."],
			["step", "Boar sense", "The boar hits you less hard."],
			["milestone", "Stalker", "Look at any stash and see the last 3 people who touched it."],
			["step", "Smoked meat", "Meat spoils at half speed."],
			["perk", "Lure", "Draw a boar to a spot. It charges whoever is nearest."],
			["step", "Long trail", "Footprints last 5 minutes."],
			["step", "Boar killer", "Boar takes half as long to bring down."],
			["milestone", "Apex", "Mark one player a day and see their trail anywhere for 1 hour. Title: Apex."],
		],
	},
	"fighting": {
		"name": "Fighting", "color": Color("a85f52"), "badge": "Fighter", "title": "Warlord",
		"blurb": "Decides who can take and who can keep. Weapons cost a hand slot.",
		"start": "A weak punch that interrupts what the other person is doing.",
		"levels": [
			["step", "Quick fists", "Swing 8% faster."],
			["step", "Heavy hands", "Hits do 10% more damage."],
			["perk", "Shove", "Push someone 2 tiles back, off a tree or a fishing spot."],
			["step", "Quicker fists", "Swing another 8% faster."],
			["milestone", "Weapons", "Pick up a branch or pipe from the wreck: double damage, but it fills a hand."],
			["step", "Block", "Hold a key to take half damage from the front."],
			["perk", "Bodyguard", "Mark one ally. Near them, you take half the hits meant for them."],
			["step", "Harder hits", "Hits do another 10% more damage."],
			["step", "Knockback", "Your hits push people further."],
			["milestone", "Disarm", "A charged hit knocks the item out of their hand. Badge: Fighter."],
			["step", "Fast swing", "Swing another 8% faster."],
			["perk", "Stun", "A charged hit stuns for 1.5 s."],
			["step", "Solid block", "Block stops 70% of damage."],
			["step", "Brutal", "Hits do another 10% more damage."],
			["milestone", "Throw", "Throw your weapon to hit at range and break an action. Go pick it up."],
			["step", "Quick charge", "Charged hits charge twice as fast."],
			["perk", "Second wind", "Below 20% health, your next 3 hits do 50% more. Once per fight."],
			["step", "Crushing", "Hits do another 10% more damage."],
			["step", "Side guard", "You can block from the sides too."],
			["milestone", "Warlord", "Allies within 5 tiles do 15% more damage and see your target. Title: Warlord."],
		],
	},
	"medicine": {
		"name": "Medicine", "color": Color("6e9e86"), "badge": "Medic", "title": "Healer",
		"blurb": "Works on other people. Medics get protected, and hit first.",
		"start": "Patch up another survivor: 8 s, both stand still, heals a little.",
		"levels": [
			["step", "Quick patch", "Patching 10% faster."],
			["step", "Better patch", "Patching heals 15% more."],
			["perk", "Diagnose", "See the health, hunger and thirst of anyone near you."],
			["step", "Quicker patch", "Patching another 10% faster."],
			["milestone", "Revive", "Help a fainted player up where they fell. They keep their items."],
			["step", "Good patch", "Patching heals another 15% more."],
			["perk", "Herbs", "Pick herbs yourself. A herb remedy heals over a few minutes."],
			["step", "Fast revive", "Revive is 25% faster."],
			["step", "Self care", "Patch yourself, at half strength."],
			["milestone", "Cure sickness", "Spoiled food makes people sick. Only you can cure it. Badge: Medic."],
			["step", "Swift patch", "Patching another 10% faster."],
			["perk", "Quick fix", "A 2 s small heal you can do between hits."],
			["step", "Strong remedy", "Remedies heal 50% more."],
			["step", "Great patch", "Patching heals another 15% more."],
			["milestone", "Triage", "Heal everyone within 3 tiles at once."],
			["step", "Fast cure", "Curing is twice as fast."],
			["perk", "Poison", "Mix a herb into food. Whoever eats it gets sick."],
			["step", "Back on feet", "Revived players wake with half health."],
			["step", "Full self care", "Self patching at full strength."],
			["milestone", "Healer", "Once a day, revive a fainted player to full health instantly. Title: Healer."],
		],
	},
	"sneaking": {
		"name": "Sneaking", "color": Color("77708f"), "badge": "", "title": "Phantom",
		"blurb": "Hold Ctrl to sneak: dark, see-through, slow and silent. Hidden under trees unless people come close.",
		"start": "Sneak mode for everyone. In the open you are still seen.",
		"levels": [
			["step", "Soft steps", "Sneaking movement 10% faster."],
			["step", "Low profile", "Your action bars only show within 8 tiles."],
			["perk", "Still as stone", "Sneaking and standing still under trees or grass, only people within 3 tiles see you."],
			["step", "Light fingers", "Taking from a stash 15% faster."],
			["milestone", "Pickpocket", "From behind, take the item from a busy player's hand. 3 s; if they turn, they see you."],
			["step", "Lower profile", "Action bars only show within 5 tiles."],
			["perk", "Light feet", "No footprints while sneaking."],
			["step", "Lighter fingers", "Taking from a stash another 15% faster."],
			["step", "Swift sneak", "Sneaking movement another 10% faster."],
			["milestone", "Nameless", "Your name tag hides beyond 4 tiles and shows ??? up close. No badge, of course."],
			["step", "Quick pocket", "Pickpocket takes 2 s."],
			["perk", "Decoy stash", "Set up a fake stash. You learn who opens it."],
			["step", "Stiller", "Still as stone works down to 2 tiles."],
			["step", "Lowest profile", "Action bars only show within 3 tiles."],
			["milestone", "Ghost", "No footprints at all, and you never show on a Stalker's list."],
			["step", "Lightest fingers", "Taking from a stash another 15% faster."],
			["perk", "Distraction", "Throw a stone to make a noise marker somewhere else."],
			["step", "Quickest pocket", "Pickpocket takes 1.5 s."],
			["step", "Shadow walk", "Sneaking is as fast as walking."],
			["milestone", "Phantom", "Once a day, turn fully invisible for 10 s. Title: Phantom (only you see it)."],
		],
	},
	"endurance": {
		"name": "Endurance", "color": Color("b0925a"), "badge": "Survivor", "title": "Unbreakable",
		"blurb": "Keeps you standing when things go wrong. Trained by hunger, hits and running.",
		"start": "A 3 s sprint, and starving costs health at the normal rate.",
		"levels": [
			["step", "Longer sprint", "Sprint lasts 0.5 s longer."],
			["step", "Hardy", "Starving or thirst costs 5% less health."],
			["perk", "Tough wake-up", "After fainting you wake with 40% health instead of 20%."],
			["step", "Quick breath", "Sprint recharges 15% faster."],
			["milestone", "Iron stomach", "Eat spoiled food without getting sick, at half its value."],
			["step", "Long legs", "Sprint lasts another 0.5 s."],
			["perk", "Sea water", "In an emergency, drink sea water for a little thirst at a small health cost."],
			["step", "Hardier", "Starving costs another 5% less health."],
			["step", "Planted", "You get knocked back half as far."],
			["milestone", "Last stand", "When you would faint, stay up 10 s more. Badge: Survivor."],
			["step", "Quicker breath", "Sprint recharges another 15% faster."],
			["perk", "Wading", "Cross shallow water as a shortcut."],
			["step", "Hardiest", "Starving costs another 5% less health."],
			["step", "Runner", "Sprint lasts another 0.5 s."],
			["milestone", "Hard to kill", "Take 20% less damage. Nobody can disarm you above half health."],
			["step", "Quick healer", "Health comes back 25% faster when fed and watered."],
			["perk", "Shrug it off", "Poison and sickness last half as long."],
			["step", "Iron body", "Starving costs another 5% less health."],
			["step", "Endless breath", "Sprint recharges another 15% faster."],
			["milestone", "Unbreakable", "Once a day, stand back up instead of fainting. Title: Unbreakable."],
		],
	},
}


## XP needed to go from `level` to `level + 1`.
static func xp_to_next(level: int) -> int:
	return XP_BASE + XP_STEP * level


## Total XP needed to reach `level` from 0.
static func xp_for_level(level: int) -> int:
	var total := 0
	for l in clampi(level, 0, MAX_LEVEL):
		total += xp_to_next(l)
	return total


static func level_of(xp: int) -> int:
	var lv := 0
	while lv < MAX_LEVEL and xp >= xp_for_level(lv + 1):
		lv += 1
	return lv


static func total_xp(xp_by_skill: Dictionary) -> int:
	var t := 0
	for id in xp_by_skill:
		t += int(xp_by_skill[id])
	return t


## Is this level of this skill in the game yet (or only planned)?
static func is_built(id: String, level: int) -> bool:
	return level <= int(BUILT.get(id, 0))


## Add XP to one skill, within the per-skill max and the total cap.
## Returns [levels before, levels after]. `xp_by_skill` is changed in place.
static func add_xp(xp_by_skill: Dictionary, id: String, amount: int) -> Array:
	var cur := int(xp_by_skill.get(id, 0))
	var room := XP_CAP - total_xp(xp_by_skill)
	var add := maxi(0, mini(amount, mini(room, xp_for_level(MAX_LEVEL) - cur)))
	xp_by_skill[id] = cur + add
	return [level_of(cur), level_of(cur + add)]


# --- Fishing: what each level changes (levels 1-4 are built) --------------------
# The base numbers live in tune.gd; these are the level perks from the skills doc.

## Seconds per cast. Level 1 "Quicker casts": 10% faster.
static func fish_time(base: float, level: int) -> float:
	return base * (0.9 if level >= 1 else 1.0)


## Chance a cast lands something. Level 2 "Steady line": 50% to 60%.
static func fish_chance(base: float, level: int) -> float:
	return base + (0.1 if level >= 2 else 0.0)


## Chance a catch is a big fish. Level 3 "Big fish" perk: 10%.
static func big_fish_chance(level: int) -> float:
	return 0.1 if level >= 3 else 0.0


## How much longer your fish stays fresh. Level 4 "Clean handling": 25% longer.
static func fish_keep(level: int) -> float:
	return 1.25 if level >= 4 else 1.0
