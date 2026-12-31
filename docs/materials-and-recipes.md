# Materials, items and recipes

Checked 2026-12-25 against the code of the experimental version (draft [PR 84](https://github.com/Biscu404/monkey-island/pull/84), protocol 41). The numbers live in `scripts/tune.gd`; if this page and that file disagree, the file is right. All numbers are test dials.

## How things are made

- **Ground blueprint:** press **B**, pick on the wheel, click the ground. Stand by the yellow blueprint and press **E** to add each part you carry, or drag the item from its slot onto it. A finished small thing goes into your hands. A finished build stays where it is.
- **Crafting table:** planks, rope and the stone axe are made only here, through the menu (**E** at the table).
- Nothing is made straight in the hands, and items are never dragged onto each other.
- **X** removes your unfinished blueprint: the parts drop and the points come back. A blueprint nobody ever put anything into vanishes after 1 game day.
- **What the wheel shows:** a new survivor sees nothing: every place is a "?" and the paper label says to pick something up. A recipe appears once you have held one of its parts, with its full list of parts. Recipes are lost on death. Admin "free" mode shows everything.

## Materials on the island

Picked up with **E**, free of action points, one per slot.

| Material | Where | Seconds to pick up | Grows back (game days) |
|---|---|---|---|
| Branch | under trees, forest floor | 2 | 0.5 |
| Stone | beaches, by the mountains and volcano | 3 | 0.5 |
| Flint | one third of the beach stone spots; 3 spots by every spawn that never stay empty | 3 | 0.5 |
| Leaf | beside palms, from felled trees, and from cut palms (thin 3-4, thick 4-6 palm leaves) | 3 | 0.25 |
| Vine | foot of forest trees | 4 | 0.25 |
| Moss | forest trees, near water, on rocks | 2.5 | 0.5 |
| Dry grass | top of beaches, near the volcano | 2 | 0.5 |
| Clay | banks of rivers and lakes | 4 | 0.5 |

60% of spots have something with one survivor awake, 8% more for each other one.

| Other material | Where it comes from |
|---|---|
| Log | felled and fallen trees |
| Resin | sometimes from a felled small or medium tree (1 in 3) |
| Charcoal | from logs burning on a campfire; each log gives 2 pieces (see Fire) |
| Plane steel | the wreck (3 pieces) |
| Coconut shell, husk | shell: eating a coconut half, or a split coconut from a fallen palm. Husk: hitting a shell with a stone |
| Empty can | eating canned beans (drops at your feet) |
| Empty bottle | drinking a water bottle |
| White feather | a killed or snared chicken (2) |
| Red claw | eating a cooked crab, or a guard crab that died |

## Recipes: small things

| Thing | Parts | Where | Points | Notes |
|---|---|---|---|---|
| Fibre | vine + leaf | ground | 0 | |
| Flint axe | branch + flint + fibre | ground | 1 | 30 uses, 8 swings for a small tree, 14 for a medium one |
| Fishing rod | branch + fibre | ground | 1 | 30 casts |
| Flint knife | flint + fibre | ground | 1 | weapon; 40 jobs or throws, see [combat.md](combat.md) |
| Flint spear | 2 branches + flint + fibre | ground | 1 | weapon; 25 throws or casts |
| Torch | branch + resin + dry grass + fibre | ground | 1 | burns 4 minutes once lit |
| Fire bow | branch + fibre | ground | 0 | lights 5 fires |
| Two coconut halves | hit a coconut lying on the ground with a stone in hand (not on the wheel) | ground | 0 | |
| Tinder | husk, dry grass or branch + stone or flint knife (the stone or knife comes back, the knife with its wear unchanged) | ground | 0 | |
| Pen (dry) | branch + flint (flint comes back) | ground | 0 | |
| Charcoal pen | pen + charcoal, or dip a pen in the pile on a cold campfire | ground or at the fire | 0 | draws 5000 pixels |
| Quill pen | white feather + charcoal | ground | 0 | black, lasts twice as long |
| Red pen | pen + red claw | ground | 0 | |
| Rod lure | fishing rod + white feather | ground | 0 | next 10 casts catch 65% instead of 50% |
| Tail lure | fishing rod + lizard tail | ground | 0 | the same lure as the feather: next 10 casts catch 65% |
| Hook rod | fishing rod + red claw | ground | 0 | 60 casts |
| Snips | red claw + fibre | ground | 0 | cut ties and take down traps fast and silently |
| Plank (2) | log | table | 0 | |
| Rope | 2 fibre | table | 0 | |
| Stone axe | branch + 2 stones + rope | table | 1 | 60 uses, 6 swings for a small tree, 10 for a medium one |
| Flint pickaxe | branch + flint + fibre | ground | 1 | breaks small rocks only; breaks itself after 8 rocks |
| Stone pickaxe | branch + 2 stones + rope | table | 1 | breaks every rock; 40 rocks |

## Recipes: builds

All are ground blueprints.

| Build | Parts | Points | What it does |
|---|---|---|---|
| Campfire | 2 branches, 2 stones | 2 | light and cooking |
| Leaf stash | 2 leaves | 1 | holds 3 items, one per survivor |
| Leaf wall | 2 branches, vine, moss, leaf | 1 | weak wall |
| Crafting table | 2 logs, fibre | 2 | planks, rope, stone axe |
| Log wall | 3 logs, rope | 2 | strong wall |
| Chest | 4 planks, rope, resin | 3 | holds 12 items, one per survivor |
| Sign | 2 planks | 1 | draw on it with a dipped pen |
| Grave marker | 1 plank, 1 branch | 0 | goes on a grave mound; draw on it with a dipped pen, seal it with resin |
| Digging stick | 1 branch, 1 stone, 1 fibre | see game | small holes, and burying the dead |
| Flag | 1 log, 2 palm leaves, 1 fibre | 1 | draw on it with a dipped pen, cut it with snips, seal it with resin; 3 per survivor |
| Plank tile | 2 planks, rope | 1 | floor on land, bridge over water |
| Bridge support | 4 logs, 4 stones, 2 rope | 2 | holds a bridge; up to 6 water tiles between supports |
| Shell alarm | rope, 2 shells | 1 | rattles once (heard 600 units) |
| Can alarm | rope, 2 empty cans | 1 | clanks 4 times (heard 1100 units) |
| Snare | rope, branch | 1 | catches chickens and feet, 2 per survivor |
| Leaf shade | 2 branches, 2 leaves | 1 | shade for plants; you walk under it; burns like a leaf wall |
| Chicken pen | 6 branches, 1 rope, 2 palm leaves | 2 action points | Animals group. 3x2 wall squares; needs open, dry ground in sun; holds 3 chickens, 3 eggs, 6 berries, 6 drinks of water; 1 per survivor; breaks like a leaf wall |

The wheel's groups are Tools, Fire, Camp, Building, Animals and Fight.

**Expensive prices (B),** switched for the whole island in the F1 menu: rope 3 fibre; flint axe 2 branches, 2 flint, fibre; stone axe 2 branches, 2 stones, 2 rope; crafting table 4 logs, 2 fibre; log wall 5 logs, 2 rope; chest 8 planks, 2 rope, 2 resin.

**Breaking by hand (X):** half of what went in drops. Campfire, leaf wall, sign, flag, table, alarms and snare 8 s; plank tile 20 s; log wall 32 s; bridge support 40 s. Stashes and chests cannot be broken this way. It is loud.

## The new building system (experimental, steps 1 to 8)

- Switched for the whole island in F1, World tab, row "Building": "Today's" (default) or "Experimental". Admins only. Off means building is exactly as before.
- On: the wheel's Building group has Frame, Plank tile, Bridge support; Leaf wall and Log wall leave the wheel. Outlines and things already there can still be finished, used and broken either way.
- Frame: 2 branches, 1 point, on the wall squares, does not block walking.
- What is put on a finished frame decides what it becomes (starting it takes the selected item; after that any slot counts):
  - Leaf wall: 1 leaves-or-moss + 1 vine-or-fibre, 0 points, 8 s to break, burns.
  - Log wall: 2 logs + 1 rope, 1 point, 32 s, burns only with resin.
  - Stone wall: 3 stones + 1 clay, 2 points, 60 s, never burns.
- The owner can upgrade a leaf wall to logs or stones where it stands; it stays a wall until the last part is in, then the old leaves/moss and vine/fibre drop.
- X on a started wall first takes off what was started (parts drop, points back).
- The wall's last part never goes in while someone stands there.
- Pictures for frame and stone wall are stand-ins until Aseprite drawings.

### The stockpile (step 2)
- 2 branches, 1 point, at most 3 per survivor. 8 s to break. Only offered with the new system on; a built one keeps working when it is switched off.
- Holds 12 pieces of one kind: branch, log, plank, stone, palm leaf, clay or dry grass. The first piece decides which, until it is empty.
- E with a fitting piece in any slot puts in all you carry of that kind. E with nothing that fits takes one. Anybody may.
- Outlines and started walls within 200 units draw from your own stockpiles and the outline owner's: E with nothing that fits puts a piece in straight from the pile (0.8 s). A pile never starts anything.
- Breaking it drops everything in it, plus half of its own branches.
- The picture is a stand-in (two branch pictures and the pieces) until the Aseprite drawings.

### The gate (step 3)
- Put 2 planks and 1 rope on a finished frame (start it with a plank selected), 1 point. It becomes a gate: one wall square, 16 s to break, burns like a leaf wall, takes clay.
- Closed and tied, closed and untied, or open. Closed blocks people and animals. It never closes on somebody.
- The owner and people the owner has shown: E opens or closes at once, and closing ties it.
- A stranger at a tied gate holds E for 6 s, which makes a quiet noise (heard about 350 away) every 2 s. Moving, being hit or letting go stops it. A stranger can close a gate, but it stays untied: anyone opens it.
- With a flint knife in hand it takes 2 s, and the rope is cut: the gate can't be tied until someone it knows selects a rope and presses E.
- Showing: the owner stands at the gate with one other awake survivor within 60 units and holds E for 1 s. A death takes that name off every gate. The list is never sent to players.
- A standing gate keeps working with the switch off.
- The picture is a stand-in (the frame's posts, two sign boards and the rope) until the Aseprite drawings.

### The leaf roof (step 4)
- 2 branches and 2 palm leaves, 1 point, with the switch on (the wheel's Building group). One panel covers 2 x 2 wall squares and snaps to the corner between them. Panels never overlap; panels that touch are one roof.
- It needs a finished frame, wall or gate in one of its squares or sharing a side with one, else "Needs a frame or a wall beside it." When the last support goes it creaks for 3 s and falls, and half its parts drop. A support back in time holds it.
- Under it: plants have shade (so no chicken pen), and food in stashes, chests and on the ground rots a third slower. A lizard in the stash gives more, and the two don't add up.
- From outside nobody sees who is under it. You see them from under the same roof or from within 48 units. Your own roof turns see-through for you while you stand under it.
- A fire with flames or embers can't get a roof over it, and lighting one under a roof is refused: "The roof would catch fire."
- A torch or burning grass sets it alight (60 s). 8 s to break; X picks what stands under it first.
- The picture is a stand-in (the leaf shade's leaves and two branches) until the Aseprite drawings.

### Damage, repair, tools and taking down (step 5)
All of this is only with the switch on. With it off, breaking is all or nothing and gives half back, as before; damage already there is kept but not used.
- Breaking keeps its progress in eighths. From a third the thing looks damaged, from two thirds worse (stand-in: pieces of its material at its foot). Two people breaking add up.
- Repair: select one piece and press E to make half of it good again. Frame: branch. Leaf wall: palm leaf or moss. Log wall: log. Stone wall: stone. Gate: plank (only someone the gate knows). Leaf roof: palm leaf. No points, no XP. A wall upgraded to logs or stones is whole again.
- An axe breaks the frame, leaf wall, log wall, gate and roof 1.4 times as fast, a pickaxe the stone wall. A whole break takes 2 uses off the tool.
- Your own finished build gives back everything in it, and no points. Somebody else's gives half. A campfire gives back only the branches that have not burned.

### Improvements on walls and gates (step 6)
A finished thing has three places (foot, hook, coat), one improvement in each. A new one replaces the old one in that place (owner only) and the old parts drop. Start one with its first part selected; after that any slot counts.

| Improvement | Goes on | Parts | Points | What it does |
|---|---|---|---|---|
| Stone foot | log wall | 2 stones | 1 | takes half as long again to break |
| Spikes | any wall | flint, resin | 1 | breaking by hand costs 4 health every 6 s, never below 10; not the owner, not with an axe or pickaxe |
| Shelf | any wall | plank, vine or fibre | 1 | holds 3 things anybody can take; 4 shelves per survivor |
| Lamp | frame, wall, gate | empty bottle, vine or fibre | 1 | one resin burns 20 minutes; light it with a burning torch or fire bow; light 120 |
| Bell | gate | 2 shells or cans, vine or fibre | 1 | rings when a stranger unties or opens the gate (shells 600, with a can 1100); moss silences the next ring |
| Daub | leaf wall, log wall, gate, roof | clay, dry grass | 0 | never burns; the clay alone works for 3 days |

### Fire and table (step 7)

| Improvement | Goes on | Parts | Points | What it does |
|---|---|---|---|---|
| Hearth | campfire | 3 stones, 1 clay | 1 | fuel lasts a third longer; the fire may burn under a leaf roof |
| Spit | campfire | vine or fibre, 1 branch | 1 | E cooks everything raw you carry at once (a lizard only if it is the one selected) |
| Whetstone | crafting table | 1 stone, 1 clay | 1 | the table mends tools |
| Saw edge | crafting table | 1 flint, 1 rope | 1 | a log gives 3 planks |

- At a campfire, start the hearth with a stone selected and the spit with a vine or fibre selected. A branch still feeds the fire until a spit is started.
- Whetstone and saw edge are cards in the table's menu, filled on the tabletop.
- **Mending** (a card once there is a whetstone): a worn tool and one piece. Flint for flint tools, stone for stone tools and the digging stick, fibre for rods, a branch for the fire bow. No points. The tool is full again, but each mending takes a fifth of its first maximum off the top (80, 60, 40%), and after three it can't be mended. A tool that would come back with less than it has is refused.
- Stand-ins until Aseprite drawings: the parts' item pictures on the fire and table, and a small fibre on a mended tool's slot.

### A home (step 8)

| Build | Parts | Points |
|---|---|---|
| Seat | 1 log | 1 |
| Mat (lies flat) | 3 palm leaves, 1 fibre | 1 |
| Bed | 1 log, 1 branch, 2 dry grass, moss or husk | 2 |

- On the wheel's Home group. None blocks walking. Breakable by hand in 8 s.
- **Home:** the different kinds within 256 units of a burning (or ember) campfire. Each counts once, unfinished and burning things don't: seat, mat, bed, crafting table, chest, sign with a drawing, flag with a drawing, 8 walls (any mix, gate too), 4 roof panels, 6 floor tiles on land, a burning lamp, a shelf with something on it.

| Kinds | Level | At home | After you leave |
|---|---|---|---|
| 2 | Camp | health comes back 2x as fast | nothing |
| 4 | Cosy | + hunger 30% slower | hunger for 3 game hours |
| 6 | Home | + thirst 30% slower | both for 4.5 game hours |
| 8 | Dream home | health 3x | both for 6 game hours |

- 10 seconds at home fill the time. It stands still while you are offline and ends when you die. A weaker home doesn't replace a stronger bonus still running.
- Faster healing needs 60 s without hitting or being hit. It doesn't add to the Survival level's: the larger counts. Hunger and thirst multiply with Survival, never below half.
- Bed: asleep (offline) within 48 units of one under a roof, you heal at the normal speed, also when hungry.
- Shown by a house icon beside the bars (it empties while you are away), and over the fire: what counts, and an empty place for each kind the next level needs.
- F1, Items tab: "Build a home here" (2, 4, 6 or 8 kinds) and "Set cosy time to 1 minute".
- Off with the switch off. Stand-ins until Aseprite drawings: item pictures for seat, mat and bed, the leaf shade's picture for the icon.

## Planting

"Plant" is on the wheel (Camp) and uses what is in your selected slot (2 s, 1 point). Seven living plants each.

| Plant | Planted from | Light | Loves | Hates | First harvest, then every (days) | Gives | Harvests |
|---|---|---|---|---|---|---|---|
| Berry bush | berries | any | earth | nothing | 3, 2 | 2 berries | 5 |
| Coconut palm | whole coconut | sun | sand | wet | 8, 2 | 1 coconut | always; cannot be cut |
| Sweet potato | sweet potato | sun | earth | wet | 3 | 3 sweet potatoes | 1 |
| Carrot | carrot | shade | earth | sand | 3 | 3 carrots | 1 |
| Pumpkin | pumpkin seed | sun | wet | sand | 5, 4 | 1 pumpkin | 3 |
| Taro | taro | shade | wet | sand | 4 | 3 taro | 1 |
| Rope bush | rope bush cutting | any | wet | sand | 3, 2 | 2 fibre (and a cutting if left 2 days) | 5 |

- **Wet** soil is within 180 of a river or lake (the sea doesn't count); else sand or earth. **Shade** is under the leaf roof or a leaf shade.
- Wrong light or hated soil: sad, half speed. Right light and loved soil: happy, a quarter faster. Watering once from a shell is half as fast again for one day. Nothing dies.
- E picks a ripe plant (3 s, anyone). E held for 5 s pulls it up (1 point, free for your own, makes a noise).
- Carrots grow wild by forest trees and pumpkins on open grass. Sweet potato, taro and rope bush come from **strange seeds**: 1 in 12 when picking dry grass, moss or wild berries.

## Fire

- A finished campfire is laid but not lit. Put **tinder** on it, then light it with a **fire bow**, or with **flint and plane steel**, or with a **burning torch** (no tinder needed). Lighting costs 1 point.
- Campfires burn in real seconds, so they stop while the island is paused. The island's time speed does not change this.
- Fuel: a branch gives 60 s, a log 300 s. A fire holds at most 2,700 s (45 minutes); a piece goes on only if all of it fits. A new fire starts with 2 branches (120 s). Feeding is free.
- Resin is no longer fuel. It still goes into the torch and is smeared on log walls.
- Every fire starts LOW: small flames, thin smoke, light 160. From 240 s of fuel it turns BIG: flames about twice as tall and wide, thicker smoke, sparks now and then, light 240. Under 120 s it falls back to low. The change takes about half a second. There is no bar, timer or text; read it from the fire.
- Cooks raw fish, big fish, raw meat and live crab (5 s) while flames burn. Eggs cook the same way as fish. Embers do not cook.
- At 0 fuel the fire gives embers for 120 s: orange glow, light 70, thin smoke, and the far-smoke mark stays. Embers do not light torches. A branch or log put on embers makes it burn again at once, free, with no tinder. Then it is cold: lighting it needs tinder or a lit torch, and 1 point.
- Charcoal comes only from logs. Each log has its own 120 s clock, which runs only while there are flames. When it ends, the log turns black and breaks, with a dark cough of smoke and sparks, and a pile with glowing edges rolls out. Each log gives 2 pieces; the pile comes in 3 sizes (2, 4 or 6 pieces). A fire holds at most 6 pieces; more is lost.
- You cannot take charcoal or dip a pen while there are flames or embers.
- Water (a water bottle or a shell of water selected, then E at the fire) puts flames or embers out at once, with white steam. The pile's edges go black, unburnt wood stays, and unfinished log clocks pause and carry on when the fire is lit again. Then charcoal can be taken, one piece each time, free.
- Old saves: charcoal already in fires stays. Old fuel became branches at 6 game hours each, so one branch is 60 s.
- A torch is lit at any fire with flames, or at the smoking plane on day 1.
- A burning torch sets a leaf wall or leaf stash alight (gone in 60 s). A log wall burns only after resin is smeared on it (150 s). Survivors nearby smell smoke. A stash's contents are left on the ground.
- **Clay** on a wall fireproofs it for 3 game days.

## Trees

Select an axe and swing at the trunk (left mouse). No bar: the tree shakes and throws chips.

| Tree | Swings (stone / flint) | Points | Gives | Back after |
|---|---|---|---|---|
| Fallen dry tree | 3 / 4 | 0 | 1 log | 5 game days, out of everyone's sight |
| Small | 6 / 8 | 1 | 2 logs, 2 to 4 leaves, resin 1 in 3 | 3 game days |
| Medium | 10 / 14 | 2 | 5 logs, 2 to 4 leaves, resin 1 in 3 | 5 game days |
| Big (two people) | 12 / 16 each | 3 each | 24 logs, 2 to 4 leaves | 10 game days |

- A giant falls to the side of the first cut. It leans and drops leaves first, then takes 40 health from anyone under it. The trunk breaks above the roots, and the stump stays.
- One survivor can do at most half of a giant.
- No cutting for 5 s after a fight. A cut left for 10 minutes closes up.
- A fallen or small tree wears the axe by 1, a medium one by 2, a big one by 5 for each who cut.

## Animals (chickens, crabs, parrots, the snare)

- **Chickens:** ten flocks of 6, in Gold Plains and Berry Meadow. Faster than you, so crouch up on them (Ctrl) or use a snare. A hit kills one: 2 feathers, and raw meat. They return after 1 game day.
- **Wild flocks now sleep on the ground at night** (before, they roosted out of reach). A sleeping chicken can be picked up with E (0.6 s, no action point) and is held in both hands. Walking, sprinting or dashing upsets it; crouching calms it, and rocking with A and D while crouched calms it faster. At full upset it jumps out.
- **Crabs:** single crabs live along the coast, about one per six screens, about five times as many in Crab Rocks, none in Broken Wood. A caught one is replaced after half a game day. Press E from behind to catch one alive; from the front it pinches.
- **Parrots:** six homes of 3, red inland and blue by the sea. They fly up when somebody comes close and repeat bits of what was said near them.
- **Bait:** berries for chickens; berries, fish or meat for crabs.
- **Snare:** within reach of a flock and with nobody awake nearby, it catches a chicken in 2 game hours (1 with berries). Anyone walking over a set snare is held for 2 s, with a loud snap.
- **Guard crab:** store a live crab in your stash. It pinches the first other person who takes from it, who yelps, and it runs off. It needs food and water every 3 game days.

Boar and monkey are not built. Carrying chickens home, a pen and eggs are being built.

## Lizards
- 16 homes of 3 lizards, all inside sector 1, on rocks (or a fallen log) in the open. Colour (grey, sand, blue, slate) depends on the area.
- Creep up and press E: the whole lizard (0.6 s). Grab it standing: only the tail, which grows back in a game day.
- Walking within 110 or sprinting within 200 makes it run and hide. Standing still, creeping or hiding never does.
- A lizard is never an item on the ground: put down, thrown, washed up or dropped at death, it walks off loose (20 at most).
- In a stash, food rots half as fast (one lizard is enough). Cooked, it is cooked meat. The tail rots in a day and makes the tail lure.

## Food and water

| Item | Food | Water | Keeps (game days) |
|---|---|---|---|
| Coconut (split it first) | 20 | 5 | 3 |
| Coconut half | 10 | 2.5 | 3 |
| Berries | 10 | 0 | 2 |
| Canned beans | 58 | 0 | forever |
| Water bottle | 0 | 58 | forever |
| Raw / cooked fish | 17.5 / 25 | 0 | 1 |
| Raw / cooked big fish | 35 / 50 | 0 | 1 |
| Raw / cooked meat | 17.5 / 25 | 0 | 1 |
| Live / cooked crab | 10.5 / 15 | 0 | 2 / 1 |
| Shell of water (2 drinks) | 0 | 25 each | forever |
| Raw / cooked sweet potato | 8 / 15 | 0 | 10 / 2 |
| Carrot | 10 | 0 | 5 |
| Raw / cooked pumpkin (leaves a seed) | 20 / 40 | 0 | 10 / 2 |
| Raw / cooked taro (raw costs 5 health) | 4 / 20 | 0 | 10 / 2 |
| Egg | 10 | 0 | 6 |
| Cooked egg | 20 | 0 | 2 |

- **Food is plentiful (Biscu, 24 December 2026).** Every fishing place holds three times its planned amount (`FOOD_PLENTY`), and every empty food place, palm and bush is full again after 6 game hours. There is no shared supply: nothing counts what the island eats.
- Coconuts grow on the wild palms themselves; there are no coconut groves or coconut food spots. Young palms: 6 in 10 have 1 coconut. Medium: 9 in 10 have 2-3. Big: all have 4-6. A picked coconut comes back after 6 game hours. Berry bushes grow in clumps over grass and forest, thickest in Berry Meadow: each holds 2 to 4 handfuls, one comes back at a time, and a build, stash or plant on one hides it until the place is free. None grow on sand, burnt ground, rock or hill slopes; few in Boulder Fields, loose ones in Gold Plains. The old berry spots are clumps of 4 full bushes.
- Palms can be cut with an axe. A thin palm takes 24 chops (1 action point, 2 logs, 3-4 palm leaves, 1 axe wear, back in 3 days). A thick palm takes 40 chops (2 action points, 4 logs, 4-6 palm leaves, 2 axe wear, back in 5 days). Palms give no resin, and a falling palm hurts nobody. Its coconuts fall and split: half give a half coconut (food and water), the other half give shell and husk. Planted palms cannot be cut.
- An empty drinking spot fills in 6 game hours, and a sip gives 25.
- Drinking a water bottle leaves an empty bottle item on the ground.
- The wreck holds 8 cans, 8 bottles and 3 pieces of steel, once.
- Egg and cooked egg take one slot each. Their pictures say "A small meal. Better cooked." and "A good small meal."

## Weapons

You fight with the selected item. Anything not listed fights like fists.

| Weapon | Quick / heavy damage (health is 100) |
|---|---|
| Fists | 2-5 / 6-10 |
| Branch | 4-6 / 8-12 |
| Stone | 5-7 / 10-14 |
| Flint knife | 4-6 / 9-13 |
| Flint spear | 7-10 / 13-18 |
| Flint axe | 8-9 / 15-19 |
| Stone axe | 10-14 / 20-28 |
| Flint pickaxe | 4-6 / 8-11 (slower and narrower than an axe) |
| Stone pickaxe | 6-9 / 12-17 (the same) |
| Old fire axe (only one on the island, on the lake islet; the game never mentions it) | 14-18 / 27-35 |

## Rope uses

- **Tying up:** E on a knocked-down survivor with rope selected. They stop bleeding and are free after 90 s; then they cannot be tied again for 2 minutes. Someone can cut them loose with C (3 s, 1 s with snips). A tied survivor cannot be finished off, but can be robbed.
- **Alarms:** two clicks, one for each end (40 to 192 units), up to 4 per survivor. Moss muffles one until it is set again.
- **Bridges:** start from a support on the bank.

## Rocks (2026-12-25, to be playtested)

The grey rocks that grow with the island can be mined with a pickaxe (strike, as with trees). Flat rocks for drawing, rock piles, crab rocks, big boulders and landmarks cannot. Numbers: `scripts/tune.gd` (`MINE_ROCKS`, `ROCK_*`), rules: `scripts/mining.gd`.

| Size | People | Swings | Pickaxe | Gives | Action points |
|---|---|---|---|---|---|
| Small | 1 | 3 | any | 2 stones | 0 |
| Medium | 1 | 6 | stone | 4 stones, 1 in 4 a flint too | 1 |
| Big | 2 | 16, at most 8 each | stone | 10 stones, 1 in 2 a flint too | 1 each |

- A pickaxe loses 1 use for each broken rock. A rock left half mined closes up.
- A broken rock leaves rubble you can walk over. It is back after 3 game days, never while something is on the spot or a survivor who is awake is within 900.
- Mining is heard as far as chopping and has its own sound mark.
