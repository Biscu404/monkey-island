# Island resources and areas

A proposal to react to. Version 6, 18 December 2026: the level-design schematic is the base map, with my review, proposed fixes and Biscu's newest changes. Nothing is built. Every number is a test dial.

**Decided so far:** every resource in several patches of different sizes; plane sections along a crash trail with the cockpit on Crash Beach, no cargo; springs that keep flowing and pools refilled by rain; containers by uses; a crafting table plus a blueprint wheel for building; an island at least 40× today's area; the schematic below as the layout; natural bridges; fishing spots as bubbling water by the shore, no piers.

### Still open for you

1. [Map scale](#scale): this map is about 215× today, not 40×. I recommend **keeping the layout and starting at about 64×**.
2. [Proposed map fixes](#fixes): say yes, no or change to each.
3. [Taking materials out of someone's build](#craft): I recommend **anyone can add, nobody can take**.
4. [Supply engine](#engine): I recommend **C, the hybrid**.
5. [Raw against cooked](#cook): I recommend **raw 70%, cooked 100%**.
6. [Spawn rule](#spawn): I recommend **far from where you died**.
7. [Purifying water](#purify): I recommend **lake and river only, later**.

[![Level-design schematic of the island on a 16 by 11 grid: Northern Ridge and East Ridge, volcano, Great Forest, Central Lake with islet, East Wood, Reef Gulf with coral reef and sharks, Big Berry Meadow, Small Grove, Crash Beach with the cockpit, 8 beach spawns, fords, bridges, piers, pirate camp ruins and sunken pirate ship](map-schematic.jpg)](map-schematic.jpg)

Biscu's level-design schematic (made with ChatGPT), now the base map. 16 × 11 grid, 1,500 units a square. Tap to open full size. Every site's coordinates are in the site list, ready for the build.

[New changes](#requested) [Map review](#review) [Scale](#scale) [Fixes](#fixes) [Patches](#patches) [Supply engine](#engine) [Food](#food) [Water](#water) [Purifying](#purify) [Materials and tools](#mat) [Rare finds](#rare) [Crafting](#craft) [Areas](#areas) [Size](#size) [Spawns](#spawn) [First playable](#basic) [Sources](#src)

## Your newest changes Confirmed

[![The schematic with my reading of the requested changes drawn on top: a new north region above the Northern Ridge from column H to N, a north archipelago of six islets in the north-east, and a bigger round lake spanning rows 3 to 6](map-requested.jpg)](map-requested.jpg)

My reading drawn in red on the schematic. Not to scale; tap to open.

- **New north region.** A whole new area beyond the Northern Ridge, from column H to N, reached through the North Pass. It runs east to meet the East Ridge.
- **North archipelago.** The two north islets become a chain of about 6 islands to explore.
- **Bigger, rounder lake**, moved north: from about row 6 up to row 3, around columns H and I. The waterfall would then pour straight into it.
- **A bigger middle.** More open land around the lake, which pushes the forests, meadow and coasts outward.
- **Water in the south** (Biscu asked; places are my proposal): a spring in the Small Grove (E9, 4 sips, steady), a rock pool behind Crash Beach (H10, 6 sips, refilled by rain) and a spring on the south shore of the Reef Gulf (K9, 4 sips, steady). This also fixes "no water near the southern spawns".
- **Wide beaches in places.** Most beaches stay a thin strip, but the south-west hook and the land south of the Reef Gulf become wide, open beach.

**What it does to size:** the drawn map was already about 215× today. These changes add roughly a quarter more land (my estimate), so about 265×. East to west stays about 2 min 20 s; north to south grows by about half a minute. Making size one number lets it match however many people play at once.

**Confirmed by Biscu** on 18 December.

## Review of the schematic: build from it, after a scale check and a few fixes New

Checked against everything we've decided, the playbook and the sources. Coordinates are from the site list (island-sites.csv); distances are at today's walking speed of 150 units a second, the same speed the schematic assumes.

### Keep: what's right

- It carries every agreed number: 8 beach spawns, 5 palm groves, 5 crab rocks, 4 berry patches, 5 fishing places, 3 fords, 2 springs, the waterfall pool and lake at 20 sips.
- Fishing stock is shared per place, not per spot. That's exactly how the supply engine should count it.
- The East Ridge now runs down to the middle of the east side, as you asked.
- The crossings feel spread out enough (your call). The bridges become natural: fallen trees and stepping stones, not pirate-built.
- Fishing spots are patches of bubbling water just off the shore, with no piers or jetties. The two gulf piers go. Fish that move around the map come later.
- The crash path from the tail on the ridge to the cockpit on the beach tells the story without words.
- Sharks beyond the gulf mouth give the south-east a natural edge.
- The grid and the site list mean the build thread can place everything from the data instead of guessing from a picture.

### Change: what's wrong or weak

- **It's about 5 times bigger than you asked.** The island covers about 213 million square units, about 215 times today's island, not 40. East to west is about 21,000 units: 2 min 20 s of walking. Details below.
- **The north-east is empty** between the volcano, the East Ridge and the coast: only cover and loose palms.
- **No water near the southern spawns.** From S7 at Crash Beach the nearest drink is the lake, about 43 s away. Biscu has since asked for water spots in the south.
- **The pirate camp has no job yet.** It's drawn, but nothing makes you go there.
- **Trails everywhere.** The trail net covers almost the whole island, so trails stop meaning "the route" and wandering off them means nothing.

## Scale: keep the layout, make the size one number

Every coordinate in the site list can be multiplied by one scale number when the island is built. So the layout is decided, and the size stays a dial we can test.

**Today** 7.5 s

**40×** about 45 s across

**64×** about 57 s across

**100×** about 70 s across

**As drawn, 215×** about 2 min 20 s across

### A. As drawn, about 215×

Huge, varied, room for every later area.

Needs many players online at once, or people rarely meet. At x60 test speed, one crossing burns about 2.5 world hours, a tenth of a day's food.

### B. Start at about 64×, grow if it feels empty or crowded

My recommendation

Multiply every coordinate by 0.55. About 1 minute across, above your "at least 40×". Turn it up as more people play at once.

One playtest tells us whether to go bigger; nothing gets redrawn.

May still feel small to you; then we turn the dial up.

### C. Exactly 40×

What you first said.

You already said 30 s felt small; 45 s is close to that.

A build note: today the ground art is painted as one picture. At 100× or more it must be cut into tiles, which is extra work for the build thread but a normal step.

## Proposed map fixes: your yes or no on each

None of these is decided. Each one answers a problem from the review.

| Fix | What changes | Why |
| --- | --- | --- |
| North-east debris cove | A small beach cove on the north-east coast where debris washes up, with 2 palms and a crab rock | Gives the empty corner a reason to visit; a quiet place for loners |
| 3 debris beaches | Debris washes up only at Crash Beach, the east coast and the north-east cove, never inland | Players learn where to look; beaches get checked regularly |
| Cockpit holds water first | The cockpit and fuselage are mostly bottles; the tail and engine mostly cans | Southern spawns have early water; the new southern springs cover the rest |
| What each plane section holds | Cockpit 6 cans + 6 bottles; fuselage 4 + 4; tail 2 + 2; engine 1 + 1; each wing 1 + 1; each of the 8 bags 1 random item | About 15 of each in total: roughly a day of food and water for 5 players, the Bounty start. Numbers are dials |
| Pirate camp workbench | An old pirate workbench at the camp: the island's only ready-made crafting table until players build their own | Uses your crafting-table decision; makes the camp a place people meet and fight over |
| Trails are faster | Walking on a trail is 15% faster; trails only link the main places, not every corner | Trails become routes worth taking, and routes worth ambushing |
| Swimming | Swim slowly in shallow (light) water, holding at most 1 item; deep water is not allowed | The lake islet and the reef islet are reachable; carrying loot across is a risk |
| Map edge | Deep sea is the edge: currents push you back, and sharks wait beyond the gulf mouth | No invisible walls; the edge has a reason |
| River split at the lake | Keep it as drawn: the river comes down the waterfall into the lake and splits there, west to West Bay and east to the gulf | You asked for a split from the mountains; this splits a little lower. Say if you want it higher up |

### How players will probably react (guesses to test)

- **The first minutes work.** Every spawn has palms or crabs within sight, so the old "nothing to do after 2 minutes" problem should go away.
- **Day one is a race down the crash path.** The cockpit and fuselage get stripped first, and the first fights happen there. That's the Bounty start doing its job.
- **The lake becomes the town square.** Most meetings, trades and fights will happen at its shore and bridges.
- **Bridges will get camped.** Expect a complaint about being ambushed at a bridge. The fords give a second way over, so nobody is forced through one spot.
- **Wide beaches** on the south-west hook and south of the Reef Gulf become open ground: easy to see people coming, nowhere to hide.
- **Loners move north-east or to the islets.** That's fine, as long as they still have to come to the lake or a spring to drink.
- **If few people are online at once, "where is everyone?"** is the most likely complaint at this size. Watch the server stats for how often players meet, and set the size to match how many play at once.

## Every resource comes in patches: near and small, or far and rich New

Biscu's rule: no resource sits in one spot. Each comes in 3 to 6 patches of different sizes, so "which berries are closest, and is the bigger patch worth the walk?" is a real choice. Ecologists call this the marginal value theorem: a forager leaves a patch once it yields less than the island's average, and the farther apart patches are, the longer it pays to stay. Longer stays in fewer good patches mean more meetings. Bar length is the patch's capacity.

### Berries

4 patches; the big one is open ground, the small ones are quiet.

Big meadow, south (12)

Lakeside (5)

West arm (3)

Under north cliffs (2)

### Coconuts

5 palm groves along the beaches; the biggest is out on the south-west hook, far from everything.

South-west hook (7)

Gulf shore (5)

Crash beach (4)

East coast (3)

West notch (2)

### Fish

5 places, each with its own stock. The lake is the big, busy middle; the reef has the best fish but costs coral cuts.

Lake, 4 spots (24)

Reef gulf, 3 spots (18, big fish)

West river mouth (8)

Bay by the hook (5)

River ford (3)

### Water

Springs trickle on their own. The waterfall pool, lake and fords drain when many drink and refill when it rains. The river is only drinkable at the 3 fords (my call).

Waterfall pool (20 sips)

Lake (20 sips)

3 river fords (6 each)

Great forest spring (5)

East wood spring (4)

### Wood

3 forests: one great, one medium, one small near the crash beach.

Great forest, north-west

East wood, under the mountains

Small grove, south

### Crabs

5 rock piles on different beaches, 2 to 4 crabs each.

Gulf shore (4)

South beach (3)

South-west hook (3)

East coast (2)

West notch (2)

### Plane sections

One-time loot spread along the crash path: the plane clipped the mountains, broke up over the island and the cockpit skidded onto the south beach. Debris and luggage keep washing up later.

Cockpit, crash beach

Fuselage, by the meadow

Tail, mountain slope

Engine, lake shallows

2 wings, forest and west

4 luggage scraps

Every patch here is placed on the schematic, with coordinates in the site list. Numbers in brackets are capacities, my calls for the simulation to tune. Patches share the daily budget through the supply engine below, so a stripped patch comes back slowly and pushes people to the next one.

## The supply engine: the formula sets how much, patches decide where

Already decided: daily food = players × need × season, water separate, spots deplete with overuse. What's open is how those two rules fit together. Today the game drops each day's food on a random palm with room, so no single place can be overused.

### A. One budget, random spots

What the game does now.

Simplest; the formula holds exactly.

Overuse doesn't exist: stripping one grove costs nothing.

### B. Each patch regrows on its own

Every bush, palm and fishing spot follows nature's regrowth curve, nothing else.

Overuse is real and visible.

Total food stops following players × need × season, which breaks a decided rule.

### C. Hybrid

My recommendation

The formula still sets each day's total. That total is shared between patches by their regrowth curve: half-full patches get the most, full ones none, stripped ones almost none.

Keeps the formula and makes overuse hurt; pushes people to other patches, where they meet.

Harder to explain in-game; needs the economy simulation to tune.

Fisheries call this logistic growth: a stock grows fastest at half its capacity, and taking more than that peak sends it toward collapse.

### How it plays

- Fishing gets worse as a spot empties: catch chance falls with the stock, so overfishing shows up as empty casts. This also fixes "fish never run out".
- Plants stripped to zero get a tiny seed share and come back slowly. Animals hunted to zero stay gone for days, until new ones wander in.
- Washed-up debris takes a small share (my guess: 10%) of the same budget, so it counts in the formula.
- Materials such as wood are not food, so they regrow on their own curve (option B) with no formula.

### Raw against cooked

Cooking can't add food on top of the formula without breaking it. So I propose the opposite: **raw fish, crab and meat give 70%; cooked gives 100%**. Smoked or dried food keeps about 5 days at 80% (already decided). The fire becomes worth its wood without inflating supply. The other option, cooking adds 30% food, would need the formula to count cooked value instead.

## Food: all of it counts in one formula

Spoil times are world time (1 world day = 24 real minutes at x60). Need is 100 food a day. Food values are proposals.

| Resource | Goal in the game | How you get it | Runs out and regrows | Keeps | Used for | When |
| --- | --- | --- | --- | --- | --- | --- |
| Coconut | Reliable everyday snack, a little water too | Pick, 3 s, Gathering | 5 groves of 2 to 7 palms, 3 each. Medium regrowth | 3 days | 20 food + 5 water; shell becomes a container (2 uses); husk is tinder | Basic |
| Berries | Fast food that rewards being first | Pick, 3 s, Gathering | 4 patches, 2 to 12 bushes of 4 handfuls. Fast when half picked, slow when stripped | 1 day | 15 food each; fish bait (better catch chance) | Basic |
| Fish | The biggest food source, best at the lake and reef | Cast, 10 s, Fishing (built) | 5 places with their own stocks; catch chance falls as a stock empties | Raw 1 day | 25 food, big fish 50 (cooked values) | Basic |
| Beach crab | Small food anyone can catch; the Hunting level-0 action | Grab under rocks, 6 s; may pinch (−3 HP) | 5 rock piles of 2 to 4; refill from wandering crabs | Raw 1 day | 15 food cooked; bait | Basic |
| Canned beans | Early supply that makes the plane sections worth searching | Search a plane section, 4 s, Scavenging | One-time; a few wash up later as debris | Never | 35 food; the empty can is a container (4 uses) | Basic |
| Jungle fruit | Rich food behind slow, dangerous ground | Pick, 4 s, Gathering | Tree holds 5. Medium | 2 days | 25 food | Later |
| Shellfish | Easy low-tide food with a risk | Pry from tide pools, 4 s | Pool holds 4. Slow | 1 day | 10 food; some make you sick | Later |
| Seabird eggs | Seasonal prize for climbing | Climb cliffs or an islet, 8 s; fall risk | Nesting season only | 3 days | 20 food | Later |
| Boar | Big meal you can't carry alone: you share it or it rots | Hunt, Hunting; it fights back | Herd refills slowly by wandering in | Raw ½ day | 4 portions of 30; hide, bone | Later |
| Bear | Two-person hunt, the strongest reason to team up | Two hunters at once | Very rare; one at a time on the island | Raw ½ day | 8 portions; hide for warmth | Later |
| Parrot | Small game and feathers; maybe repeats chat it overheard | Catch or snare | Flock refills fast | Raw ½ day | 10 food; feathers | Later |
| Coconut crab | Rare night prize that teaches overhunting | Night only, Hunting 5+ | Very slow; hunted out, it's gone for weeks | Raw 1 day | 40 food | Later |

Sharks are a danger far out, not food.

## Water: springs trickle, pools wait for rain Updated

From Biscu's notes: springs keep flowing on their own; the waterfall pool empties when too many drink and refills when it rains. I've treated the lake and the river fords like the pool (my call). Under the hood, the formula still sets each day's water: springs get a steady share, and the rest arrives as rain showers, fewer of them in harsh seasons.

| Source | Goal in the game | How you get it | Runs out and refills | Keeps | Used for | When |
| --- | --- | --- | --- | --- | --- | --- |
| Springs | Small, reliable, hidden water inside the two big forests | Drink, 3 s | 4 to 5 sips; refills slowly and steadily, rain or not | Drink there | 25 water a sip | Basic |
| Waterfall pool | Big water far uphill under the mountains | Drink, 3 s | Holds 20 sips; empties if many drink; refills when it rains | Drink there | 25 water a sip | Basic |
| Lake | Big water and big fish in the open middle: the busiest place | Drink, 3 s | Holds 20 sips; same as the pool (my call) | Drink there | 25 water a sip | Basic |
| River fords | Water along the way, in small amounts | Drink, 3 s, only at the 3 fords | 6 sips each; same as the pool (my call) | Drink there | 25 water a sip | Basic |
| Rain Now basic | The weather that refills pools and placed containers; whoever prepared wins | Showers come and go; the sky darkens first | More in Bounty, fewer in Harsh | - | Refills pool, lake and fords; fills containers left on the ground | Basic |
| Water bottle | Portable early water from the plane | Search a plane section | One-time, some debris later; can run out | Never | 35 water; gone when drunk (decided) | Basic |
| Seawater | The trap | Drink at sea | Endless | - | Not drinkable: hurts, then faster thirst (decided) | Basic |
| Well | Your own water, at a high price | Build it from many materials | To discuss | - | To discuss | Later |

### Containers: carry water, catch rain, boil, make soup New

One idea from Biscu, three containers that differ in how many uses they last. A use is one fill. Put a container down and it catches rain; anyone passing can take it.

| Container | How you get it | Uses before it breaks | Extra | When |
| --- | --- | --- | --- | --- |
| Coconut shell | Keep the shell when you eat a coconut | 2 | Cheap and everywhere | Basic |
| Tin can | The empty can after eating canned beans | 4 | Limited: only as many as the plane held | Basic |
| Turtle shell | Kill a turtle on the beach and use its back as a bowl | Many (my guess: 20) | Make soup at a campfire: food and water in one bowl | Later, with animals |

Each container holds 1 sip (25 water) and takes one hand. The survival game Green Hell does something close: coconut shells left out catch rain, and a turtle shell or coconut shell boils water at a fire.

### Should water need purifying? Your question

Real advice is simple: water you suspect is unsafe is made safe by a rolling boil for 1 minute (CDC). Two survival games use it: in Green Hell, rivers and ponds can give you parasites and you boil water in a coconut or turtle shell at a fire; in The Long Dark, unsafe water costs fire fuel to boil, or a rare tablet.

### A. No purifying

All fresh water is safe.

Simplest; water is only about amount and distance.

Every fresh source is worth the same per sip.

### B. Only the lake and river are murky

My recommendation, in a later update

Springs, rain and coconut water are always clean. Drinking raw from the lake or a ford has a chance (my guess: 1 in 4) of parasites: hunger drains faster until cured. Boil a container at a fire to make it clean.

Small clean springs become precious next to the big murky lake; fire, wood and containers matter more.

Needs a sickness system, so it waits for the Medicine update.

### C. All water must be boiled

Every source, springs too.

Most realistic.

Every drink becomes a fire chore; clean and murky sources stop being a choice.

Why B and not now: it only works once there's a sickness to fear, and the first playable should stay small. A first playable with clean water loses nothing that B adds later.

## Materials and tools: few items, many uses each

| Item | Goal in the game | How you get it | Runs out and regrows | Used for | When |
| --- | --- | --- | --- | --- | --- |
| Wood | Fuel that makes fire cost something | Pick up branches in the 3 forests, 2 s; later chop a tree (loud fall, stump, regrows) | Branches: fast. Trees: days | Fire fuel; a club in your hand; later torch, raft, chest, flag pole | Basic |
| Campfire | A shared place that cooks and gives you away | Place wood, 4 s | Burns 1 wood per 6 world hours; anyone can feed it | Cook, smoke or dry food, light at night; its smoke and glow are seen from afar; later warmth, scares animals | Basic |
| Palm fronds | Cover and shelter | Pull from palms, 3 s | Medium | Hide a stash as a leaf pile, roof, rain catcher, sleeping mat, write a sign | Later |
| Stone | The first tool material | Mountains, riverbed, beach | Plenty | Knap a sharp stone, throw, hammer, fire ring | Later |
| Sharp stone | The do-everything tool | Crafting table: stone + stone | Wears out | Gut fish (keeps longer), open coconuts fast, skin, cut vines, weak weapon | Later |
| Vines and rope | Binding things together | Forests, Gathering | Medium | Raft, snares, climb cliffs, tie a stash shut (slower to open) | Later |
| Spear | Reach | Crafting table: wood + sharp stone | Wears out | Spearfish in the shallows, hunt boar, weapon with reach | Later |
| Torch | Carry fire into the dark | Crafting table: wood + fronds, lit at a fire | Burns out | Light, start a fire elsewhere, scare animals, signal | Later |
| Scrap metal | Reward for searching plane sections hard | Plane sections, Scavenging | One-time, some debris | Knife, cooking pot (boil water), signal mirror | Later |
| Cloth | Soft goods from the seats and luggage | Plane sections and luggage | One-time, some debris | Bandage, claim flag, sail, rain catcher | Later |
| Obsidian | Best blade, only at the volcano | Volcano slopes; heat damage | Slow | Sharpest knife and spear tip | Later |
| Hide, bone, feathers | Spoils of the hunt | From animals | With the animals | Warmth, needles, fish hooks, arrow fletching | Later |

## Rare finds: reasons to explore and to trade

| Find | Goal in the game | Where and how | Used for | When |
| --- | --- | --- | --- | --- |
| Pearl | A trade good with no survival use, so its value is whatever people agree | Reef gulf only; dive for oysters, 10 s, hold your breath | Trade, gifts, showing off; keeps forever | Later |
| Gold coin | Same as pearls, tied to the pirate ship | Pirate ship, Scavenging | Trade, gifts | Later |
| Map scrap or message in a bottle | Leads to hidden caches and Easter eggs | Debris, pirate ship | Find a cache, sell the secret, lore | Later |
| Rum | Fun item with many uses | Pirate ship | Clean a wound (Medicine), fire burst, drink for a laugh, trade | Later |
| Flare gun | One shot, many uses | Rare, in the cockpit or luggage | Signal, light an area, scare a bear, emergency weapon | Later |
| Knife or machete | A strong found tool | Luggage, rare | Cut faster, gut fish, clear brush, weapon | Later |
| First-aid kit | Makes a medic valuable | Cockpit, rare | Heal others, later revive | Later |

## Crafting and building: a crafting table, and blueprints you fill Decided

Biscu's decision: tools are made at a dedicated crafting table or space. Structures are built in four steps:

### 1. Open the wheel

A small crafting wheel of blueprints.

### 2. Pick a blueprint

For example a campfire, a crafting table or a shelter.

### 3. Place the outline

A see-through outline goes on the ground and shows what it still needs.

### 4. Bring materials

Add them to the outline until it's built.

Why this fits so well: with only 2 hands, a big build takes many trips, or friends carrying with you. That is a built-in reason to need others. The Forest builds the same way: pick a building from its survival book, mark where it goes, and the frame shows the resources it still needs.

### One open rule: who can touch someone else's build?

### A. Anyone can add, nobody can take

My recommendation

Helping is easy; half-built things aren't free loot.

Strangers can "help" in ways you didn't want.

### B. Anyone can add or take

Fits "nothing is safe", like stashes.

Nobody leaves a build half done; big builds may never happen.

### C. Only the owner adds

Simple.

Loses the best part: friends helping.

First playable: the wheel holds just the campfire (outline, then add wood). The crafting table and its recipes come with the materials talk.

## Areas: each has a reason to go and a cost

●●● common, ●● some, ● rare. Later areas are only placed on the map for now; we'll discuss them separately.

| Area | Reason to go | Risk or cost | Holds | When |
| --- | --- | --- | --- | --- |
| Crash beach (south) | The cockpit: the richest plane section. Where it all starts | Everyone comes here first; open sand, seen from afar | Cockpit loot ●●● (one-time), palms ●● | Basic |
| Plane sections along the crash path | Tail, engine, fuselage, 2 wings, luggage: smaller one-time loot spread over the island New | You have to cross the island to find them all | Cans, bottles, scrap, cloth ●● (one-time) | Basic |
| Beaches all round | Palm groves, crab rocks, debris washing up, spawn points | Open and visible; no fresh water | Coconuts ●●●, crabs ●●, debris ●● | Basic |
| Great forest (north-west) | Giant trees: cover for sneaking and hiding stashes; a spring | You can't see who's near: ambushes | Wood ●●●, spring water ● | Basic |
| East wood and small grove | Second and third forest: wood and cover nearer other areas New | East wood sits under the mountains, far from the crash | Wood ●● / ●, spring water ● | Basic |
| Berry patches | One big meadow plus three small patches | The big meadow is open and contested; small ones run out fast | Berries ●●● / ● | Basic |
| Lake (middle) | The most fish and big water in one place New | Open ground in the middle of the island: everyone passes, everyone sees you | Fish ●●●, water ●●● | Basic |
| River that splits | Fords to drink and fish on the way; the river guides people across the island New | Crossing only at fords; small amounts | Water ●, fish ● | Basic |
| Waterfall pool | Big water where the river starts | Far uphill under the mountains; empties when crowded, waits for rain; the natural meeting and ambush point | Water ●●● | Basic |
| Reef gulf (south-east) | The best fishing, with big fish, in a sheltered gulf New | Wading is slow; coral cuts (−2 HP a trip); sharks past the gulf mouth | Fish ●●●, crabs ●●, later pearls ● | Basic |
| Mountains and cliffs | Along the north and down to the middle of the east: lookout, stone, cliff eggs | Climbing takes time; falls hurt; no food or water up top | Stone ●●●, eggs ● (seasonal) | Basic as scenery Later to climb |
| Volcano | Inland, inside the bend of the mountains | To discuss | To discuss | Later |
| Pirate ship | Wrecked on the north-west cliffs, west of the mountains | To discuss | To discuss | Later |
| Jungle, islets, mangrove, hidden grotto | Not placed yet, except the islets | To discuss | To discuss | Later |

## Spawns

The schematic places 8 beach spawns, S1 to S8, all round the coast. Island size is covered under [Scale](#scale).

### Spawn points

Already decided: random preset spawn points spread over the island. I propose they sit on beaches only, never inside risky areas (8 on the map). The open choice is which one you get:

### A. Random, far from where you died

My recommendation

Stops the person who killed you from catching you again at once; repeat killing is the griefing players hate most.

You may land far from your stash and friends.

### B. Fully random

Simplest.

Sometimes drops you next to your killer.

### C. Near awake players

Quick contact for newcomers.

Easy prey for anyone hostile.

## The first playable island

### In

- The schematic at the chosen scale (I recommend about 64×): Crash Beach, beaches all round, Great Forest, East Wood, Small Grove, Big Berry Meadow plus 3 small patches, Central Lake, river that splits at the lake with 3 fords, waterfall, Reef Gulf, Northern and East Ridge as scenery, natural bridges (fallen trees, stepping stones), fishing spots as bubbling water off the shore
- Supply engine C: formula budget shared by each patch's regrowth curve
- Coconuts, berries, fish with stocks, beach crabs, cans, bottles
- Springs that trickle; pool, lake and fords that refill with rain showers; coconut shell (2 uses) and tin can (4 uses) containers that catch rain; seawater harm
- Wood from branches; a blueprint wheel with one blueprint, the campfire: cook (raw 70%, cooked 100%), smoke, light
- Plane sections along the crash path: cockpit at the crash beach, tail, engine, fuselage, 2 wings, luggage; then debris washes up. No cargo
- 8 beach spawn points (S1 to S8), far from where you died

### Later, to discuss

- Animals: boars, parrots, bear, coconut crab, sharks
- Fish that move: fishing spots that shift around the map
- Volcano, pirate ship, jungle, islets, mangrove, grotto, climbable mountains
- Crafting table and its recipes, more blueprints, sharp stone, spear, torch, rope, raft, boat crossing
- Fronds, stone, scrap, cloth, obsidian, hide
- Pearls, coins, rum, flare gun, map scraps, first-aid kit
- Turtles, turtle-shell soup, water purifying (option B), wells, tides, shellfish sickness

Next step once you decide: simulate the economy for 5, 10, 15, 20 and 30 players (already agreed as a must) before any of it is built.

## Sources behind the proposals

- [Marginal value theorem (Wikipedia)](https://en.wikipedia.org/wiki/Marginal_value_theorem): a forager should leave a patch when its yield falls to the habitat's average, and stays longer when patches are far apart or poor. Basis for patches of different sizes and distances.
- [Maximum sustainable yield (Wikipedia)](https://en.wikipedia.org/wiki/Maximum_sustainable_yield): growth is "maximum at an intermediate population or half the carrying capacity"; harvesting more than that sends the stock toward extinction. Basis for engine C and fish stocks.
- [Frank R. Thomas, on Pacific atoll food](https://repository.usp.ac.fj/id/eprint/8825/1/Frank-R.-Thomas%2810%29.pdf): coconut, breadfruit, pandanus, lagoon fish, seabirds, turtles; wells dug to the fresh water layer; dried and fermented food kept for years; areas near people declined, so smaller islets were used. Basis for the food list, beach wells and islets.
- [Natural History Museum, coconut crabs](https://nhm.ac.uk/discover/coconut-crabs-bird-eating-giants-on-tropical-islands.html): live up to 60 years, slow population growth, threatened by overharvesting, hunt at night. Basis for the coconut crab.
- [US aviation survival manual, sustenance](https://archive.org/download/MManuals/AviationSurvivalPart3Sustenance.pdf): safest fish are from beyond the reef; avoid shellfish not covered at high tide; preserve fish by sun-drying or smoking. Basis for shellfish risk and smoking.
- [PC Gamer, Valheim biome guide](https://www.pcgamer.com/games/survival-crafting/valheim-biome-order/): each biome holds something found only there (Ancient Seeds only in the Black Forest) and its own danger (cold damage in the mountains). Basis for "every area has a reason and a cost".
- [DayZ spawn locations guide](https://xgamingserver.com/blog/?p=23085): fresh players spawn on the coast; "the shoreline is the most contested ground". Basis for beach spawns.
- [Rust map sizes explained](https://berrybyte.net/blog/rust-map-sizes-explained-which-one-is-right-for-your-server): smallest maps for 10 to 40 players give "short walks, constant contact". Basis for not going past 25×.
- [CDC, making water safe in an emergency](https://cdc.gov/water-emergency/about): "Bring clear water to a rolling boil for 1 minute." Basis for boiling as the purifying step.
- [Green Hell water guide](https://progameguides.com/green-hell/green-hell-how-to-boil-get-water-guide/): streams, rivers and ponds can give parasites; coconuts are safe; shells left out catch rain; boil in a coconut or turtle shell at a fire. Precedent for option B and containers.
- [The Long Dark wiki, water purification tablets](https://thelongdark.fandom.com/wiki/Water_Purification_Tablets): unsafe water is made potable by boiling at a fire, which costs fuel, or by rare tablets. Precedent for boiling as a cost.
- [The Forest, introduction to constructing](https://www.gamepressure.com/forest/fire/z1651e): pick a building from the survival book, mark where it goes, and the frame shows the resources it still needs. Precedent for blueprint outlines you fill.
- Our playbook: Koster and Ludgate on faucets and drains, LeBlanc on feedback loops, Ostrom on shared resources, Nick Yee on griefing (repeat killing). Basis for debris in the budget, patches that deplete, and the spawn rule.

Food values, spoil times, capacities, the ford rule, container sizes, the parasite chance and the 10% debris share are my calls, to be tuned by the simulation and playtests.