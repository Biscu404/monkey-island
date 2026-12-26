BUILD PROMPT 1: ELEVEN AREAS YOU CAN RECOGNIZE (FINAL, 26 December 2026, 20:15)
PART A APPROVED by Biscu, 26 December, 18:01 UTC: "the first areas build should start once the trees are done". Sonnet builds it, on Biscu's PC.
PART B waits for his own yes, after he has played part A.
ORDER: new trees, then the small build survival-level/build-prompt-keep-more-xp-at-death.md, then PART A, then the three hills, then PART B.
Paper with the reasons: https://claude.ai/artifact/LMcKrkdC7emrdSXQT3QPj7. You don't need to read it.
Biscu likes as they are: Lakeside (best of all), Berry Meadow with its landmarks, Gold Plains, Old Forest. Don't redesign those.

HOW TO BUILD IT: TWO CHATS, ONE AFTER THE OTHER. Each is one draft pull request with its own full check and its own exe.
  PART A (first): steps 1, 2, 2b, 3, 4, 4b, 4d, 4e, 5, 6, 6b, 7 and the trunk spacing of 4c. After it no tree ever moves again.
  PART B (after the three hills, fresh chat, on the newest branch): the leaf roofs, light and seeing distance of 4c, and step 3b (sand tones, grass with sand).
  Part A stands alone: it can be played and released without part B.
START PART A FROM the newest branch, which the coordinator names: the finished new trees (forest-plan prompt 2a) plus the small XP build. Its two test steps go into
your test list, because your exe is the first one that has it.

ART: USE WHAT IS THERE, WAIT FOR NOTHING. Every piece is looked up by name, so new pictures drop in later without moving anything.
- Trees: the three families from the tree build. Palms: today's fixed palms, only moved, same number. The new palms (2c) replace the pictures later.
- Burnt trees and crash pieces: D:\Monkey Island\art-lab\burnt\ (seen in https://claude.ai/artifact/GHPxFxFDSsVHCo8CaRkYVF, list in areas-plan/burnt-pieces.md). Biscu, 26 December:
  they "look incredible", so don't change them. Leave out every plant piece in there (tufts, sprouts, moss). For a missing one:
  charred or snapped tree -> a normal small or medium trunk without its crown, darkened in code; burnt ground, tufts, logs, wreck parts -> the
  existing burn_mark, bare_earth, fallen_log, wing_sheet, seats, scraps. Missing big wreck parts and the crash scar: leave out.
- Plants per area: use today's plants in the mix of the table below. The new plant drawings are being redone from zero, so use none of them.
  Don't wait and don't draw. A small later build adds them; so keep each area's plant list as data.
- List every placeholder and everything left out in the pull request and in your report.

GOAL
From any one screen in sector 1 a player can tell which area they are in. Today they can't: the grass is one
colour, the three medium trees and the three small trees are each picked at random everywhere, and half of the
sector has no plant mix of its own. Pictures: areas-plan/1-today-nine-places.png (the problem),
paper/9-sector-1-smaller-broken-wood.png (the newest map), 2-planned-eleven-areas.png (the target mood; ground colours and mixes there are first tries, tree pictures are
today's), 3-area-map.png (where each area is), 4-one-patch-with-a-reason.png (the patch rule).

STANDING RULES
- Read docs/working-rules.md, then docs/decisions.md. Own git worktree, one branch, one draft pull request into the branch you started from, never
  merged by you. Test windows on --screen 0 or without a window.
- Export for WINDOWS AND LINUX (Biscu, 26 December: every new version is made for both). Windows: update ONLY the experimental exe in
  D:\Monkey Island\experimental\ and its WHAT-TO-TEST.txt, never a new exe name. Linux: the way the thread "Make the Linux version" set it up.
  Leave build\, the server and the zip alone.
- Food is plentiful: never limit it. Water stays as it is. Actions stay quick.
- No strong dark outlines; everything looks like one set. Use art that exists; draw nothing new in this build.
- Run only the affected test while fixing, python tools/check.py once at the end. Update docs/ in the same pull
  request, also old lines this makes wrong.

BUILD
1. THE AREA MAP. areas-plan/area-map.png + area-map.json: one pixel = 40 plan units, first pixel at plan (900, 7900),
   one exact colour per area, black = outside or water. Copy both into the repo as data. Import the picture so its
   colours stay exact (or bake it to a small data file). Add area_at(p) on the server and the clients, the same answer
   on both, safe on any thread, O(1). Every seven starts lie in seven different areas; keep that.
   Where the picture is black but there is land, take the nearest area. Outside sector 1 nothing changes.
2. ONE TABLE PER AREA in scripts/islands/ (next to groups.gd): ground colour, tree family shares, tree chances by size,
   plant mix, groups, tall grass chance, patch kind. Everything below reads this table, so Biscu can tune it.

   area            ground     trees                                        plants and things
   Broken Wood     #7a7c56    a leafy forest, burnt in the middle          one big crash site: scar, wreck parts, ash. NO plants in the burnt part (step 2c)
   The Pines       #5d7556    pines, close together                        needles (leaf litter), ferns, roots, no flowers
   Gold Plains     #c2b468    a lone leafy tree now and then               large fields of tall dry grass, no flowers
   Berry Meadow    #86a850    small round leafy trees, far apart           flowers in all colours, round bushes
   Old Forest      #4c6640    big leafy trees, closed roof                 big leaves, ferns, logs, vines most common
   Pale Wood       #a3b272    the pale family                              white flowers only, ferns
   Lakeside        #6f9a5c    leafy, open                                  big leaves, ferns, violet flowers (reeds and willows: prompt 4)
   Boulder Fields  #8f9892    almost none                                  rock groups, pebbles, minable rocks most common
   Palm Coast      sand       palms in groves                              beach shrubs and vines, shells
   White Sands     #eadfb4    none (the starts keep their palm)            ripples, driftwood, wide and empty on purpose
   Crab Rocks      #bba772    none (the starts keep their palm)            dark rock groups, seaweed, shells, no driftwood

   Gold Plains and Pale Wood are lighter than before, because for a red-green colour-blind player the old Gold Plains and Berry Meadow were the
   same. Lightness must differ between neighbours, not only colour. Also follow the plan of the thread "Help colorblind players see everything".
   These colours are the drawn colour before the daylight tint. Trees: 90% own family, 10% others.
   The beach by the water stays sand in every area, but takes the area's plants.
2b. PARTS INSIDE EACH AREA. One area must not look the same everywhere. Cut each area into three or four parts, each about
   10 to 20 seconds of walking across (1,700 to 3,500 world units) and never smaller than two screens. A part keeps the
   area's tree family and stays close to its ground colour (at most about 8% lighter or darker); it changes how thick, open or broken
   the place is. Store it like the area map: a second small picture or a value per pixel, the same answer on the server
   and the clients, borders as soft as the area borders. Picture: areas-plan/paper/4-parts-of-the-pines.png.
   The Pines: dense heart (4c) / clearing with tall grass and the pink orchid / young pines close together / pines between rocks
   Old Forest: giant trees / mushroom hollow / vine tangle / clearing.  Pale Wood: tight trunks / flower floor / clearing with an old burnt spot
   Gold Plains: tall gold grass / short grass / lone trees / dry red-brown earth around Table Rock's place.  Berry Meadow: berry thickets / flower field / bushes
   Broken Wood (about 33 s across): crash scar with the wreck / burnt trees / normal unburnt forest around them (2c).  Lakeside: leafy shore / stony shore (reeds: prompt 4)
   Boulder Fields: stone rows / gravel flat
   Palm Coast: palm grove / open beach / green edge.  White Sands: dunes / driftwood line / bare point
   Crab Rocks: rock teeth / seaweed beach / pools.  Where a part needs art that doesn't exist, leave that part out and list it.
   Boulder Fields and Crab Rocks looked too alike in the test: Boulder Fields = pale, cool grey-green ground with round
   mossy rocks and gravel; Crab Rocks = warm yellow-brown sand with dark wet rocks, seaweed and pools. Both have stones.
2c. BROKEN WOOD IS A REAL FOREST THAT BURNT (Biscu, 26 December). The plane just crashed, so nothing grows back yet.
   - First lay out one normal leafy forest over the area, by the same rules as every other forest. Then swap every tree inside the burnt shape for a charred or
     snapped one of the same size, in the same place. So you see that only a part of a forest burnt.
   - Burnt shape: one uneven patch round the wreck and its scar, at most about two thirds of the area. The normal forest closes around it on the land side.
     At its rim, about 200 units wide, burnt and living trees mix. No straight or round edge.
   - Inside it: only burnt trees, lying burnt trunks, crash pieces, ash and scorched ground. NO plants at all: no grass tufts, flowers, ferns, bushes, moss, tall grass or sprouts.
   - The normal forest around it has the usual leafy plants. It and the beach hold the fibre, vines, food and water that every area must have (step 6), so start 1
     can still find everything close by. Check the walk from start 1 to each basic material: not longer than today by more than 10 s.
   - Scorched ground is a light grey-brown ash, not nearly black, because a survivor was hard to see on the dark ground in the drawings.
   - Plants come back in later updates, so the world changes with the players. So keep the burnt shape as data with one number, how far it has grown back, 0 now. Build nothing more for it.
3. THE GROUND COLOUR. Each area's colour replaces the single grass colour (and the meadow colour). Borders are soft:
   about half a screen (400 units) where the two colours mix in the same dithered pixel style the ground patches use,
   with a wavy line, never a straight one and never strips of grass laid side by side. Tree families and plants mix over
   the same width. ground_colour(p) must return the new colour, because tree feet and palm feet read it.
   No measurable frame cost: work it out once per square, or in one small texture.
3b. SAND AND MIXED GROUND (PART B). Sand is not one flat colour (Biscu). Use three or four close tones in large soft shapes, never small ovals: pale dry
   sand high up, slightly warmer sand behind it, darker damp sand along the water, wind ripples in White Sands, broken shell grit in lines where
   the last wave ended. Neighbouring tones differ by at most 6% lightness, so it stays calm.
   Where grass meets sand there is a third ground, grass with sand in it: grass colour with sand grains and small bare spots, more sand
   towards the beach, about 400 to 900 units wide, with short dry tufts. It replaces the hard grass edge on Palm Coast, White Sands and Boulder
   Fields' beach side, and the sandy patches on grass are made of it too.
4. FORESTS. Use the outlines in forest-plan/forest-patches.json with the changes in areas-plan/regions.json
   ("forests": new family, how much to grow, how far to shift; "removed_forests": 8, 9, 10, 14). Small Grove stays.
   This replaces the family rule and forest count in forest-plan/build-prompt-2; its rules for soft rims, clearings,
   starts, food spots and saved buildings still count, so read it. Families: leafy 6, 7, 16 and Small Grove; pale 1, 4,
   15; pine 2, 3, 11, 12; palm groves 13, 17; "broken" 5 = the leafy forest of Broken Wood that burnt in the middle (2c). No forest may
   cover a start point. Palms: keep today's total number, move most of them into 13, 17 and Palm Coast.
   Trees move once in this build and not again in prompts 2 to 5.
4c. DENSE HEARTS, spacing in PART A, roofs and light in PART B (Biscu: The Pines has "no real forest"; the same for Pale Wood). In The Pines forests 3 and 2, in Pale Wood forests 4 and 1
   (regions.json "dense_hearts") get a heart, a clearly closer forest, starting about 200 units inside the outline:
   - trunks about 25% closer than in the rest of that forest, but always at least 60 units free between two trunks so you can walk;
   - all sizes and shapes of the family mixed, in Pale Wood also the ones with two trunks;
   - a leaf roof with its own leaves (_fill_roof with the family), and you step under it the same way as in Old Forest: light changes,
     the leaves over you open in a circle, others under the roof are hidden unless they are near you.
   Three different roofs, so each forest feels different (values in tune.gd, first guesses):
     Old Forest  closed roof, dark green shade, circle as today
     The Pines   about 70% closed, cool blue-green shade a third weaker, circle 1.4 times as wide, thin slanted light shafts
     Pale Wood   about 45% closed, light green-gold shade two thirds weaker, circle 1.8 times as wide, soft sun spots that move slowly
   canopy.gdshader has one radius for everyone today: set radius and inside_alpha from the roof the survivor stands under and slide between
   them over half a second. HOW FAR YOU SEE PEOPLE must grow by the same factor, on the server too, so the picture and the rule agree.
   Sun spots and shafts are drawn under the roof only, at day only, and are off with Calm effects. The rest of The Pines and Pale Wood
   stays open, without a roof, so each has both kinds of place.
4d. A FOREST OF ALL AGES (Biscu: "a mosaic of young, old and damaged stages next to each other, because that would make it feel alive").
   Every forest and every wooded area (The Pines, Old Forest, Pale Wood, the leafy part of Lakeside, the bushy trees of Berry Meadow, the palm groves) is
   made of patches of one age, each 400 to 1,000 units across, that sit next to each other and blend over about 100 units:
     young     about 25%   small trees close together, one or two medium
     grown     about 40%   the area's normal mix
     old       about 20%   big trees, further apart, logs and stumps with moss
     clearing  about 15%   see below
   The burnt part of Broken Wood has no ages, clearings or young trees; the normal forest around it does.
   Dense hearts (4c) use mostly old and grown. Shares are first guesses, in tune.gd.
   CLEARINGS are open places of about one screen or a little less (500 to 900 units), in every wooded area, at least two per forest. Two reasons:
     1 or 2 old trees fell (lying trunk, stump, young trees growing at the rim), or simply open ground (rock, damp spot, grass, flowers).
     Mix both kinds. At most 3 lying trunks, so nobody thinks of it as "the fallen trees area". It is a clearing, and what grows there belongs to its area.
   Clearings are good places for a base, so keep the middle free of trunks and rocks.
4e. EVERY TREE CAN BE CUT (Biscu, a rule for the whole game). Living, charred, snapped, lying, palm, pine: every tree and trunk this build adds uses the
   normal cutting code and gives logs by its size. A tree that is only decoration is not allowed. Charred ones: same logs. Test it.
4b. KEEP ROOM FOR WHAT COMES LATER (Biscu, 26 December). No tree, forest, landmark or minable rock in these places; low plants are fine.
   They are in regions.json under "reserved" (plan units, middle and half sizes): Table Rock in Gold Plains, three low hills, two big ponds
   five small ones and one earth bank. Keep trees 100 world units away in front of
   Table Rock's cliffs. The hills are built right after PART A (elevation/build-prompt-1-three-hills.md) and must not have to move a tree. Trees MAY stand on the two forest hills, "forest_hills": Pine Hill in The Pines under
   forest 3 and the lower Pale Ridge in Pale Wood under forest 4. Their dense heart stands on top. Keep only the rim free (about 80 units wide, an oval of
   the given half sizes), so the hill can be added later without moving a tree. Gold Plains stays flat apart from Table Rock: only soft waves in the ground.
   Draw nothing there yet: hills and ponds are their own builds. Landmarks that stood there move as listed.
5. PATCHES NEED A REASON (Biscu, 25 December: small green patches spread evenly look like a cow). Take out the evenly
   spread ground patches. A patch exists only under something: a tree or group (greener, damp), a rock group (bare),
   a wreck piece (burnt), tall grass. One connected shape of one screen quarter to half a screen, never several ovals,
   about one per two screens, with its own plants growing in it. Leave calm ground between: low plants stand in
   clumps with gaps, not one per grid square.
6. NOTHING BASIC IS LOCKED (Biscu, said twice). Every basic material (wood, stone, flint, vines, fibre, resin, food, water) is found in EVERY area,
   at today's amount. An area only has more of its own thing, so it is where you go for a big run. Compared with today:
   logs 3x Broken Wood and The Pines; stone 3x Boulder Fields, 1.5x Crab Rocks; flint 3x Boulder Fields, 1.5x Crab Rocks; vines 3x Old Forest;
   coconuts most on Palm Coast; tall dry grass 3x Gold Plains.
   Crabs: single crabs now and then along the whole coast except Broken Wood (about one per 6 screens of beach), and about 5 times as many in Crab Rocks.
   Gold Plains keeps its chickens and the tall grass to hide in: open ground there, ambushes in the grass. White Sands is the opposite, nowhere to hide.
6b. ANIMALS BY AREA (moves only, no new animals).
   Broken Wood has NONE: the crash scared them away. No chickens, crabs, parrots, monkeys, and no small animals for looks either. It is silent there, which is
   also how you recognize it. Fish in the sea stay. The parrot home "East palms" moves to The Pines, the crab place at (11300, 14950) goes.
   Chickens live only in Gold Plains and Berry Meadow: 5 flocks each, still 10 flocks of 6 (regions.json "chicken_homes"). Nearest flock from a start is
   now 2 to 86 s away (before 2 to 48 s); the 86 s one is Hook Bay in Crab Rocks, which has the crabs. Never fewer animals in total.
7. ADMIN HELP: the admin's whole-island view shows the area colours and names. The area name that players see on screen STAYS (Biscu, 26 December) and now uses these
   eleven areas and their names. It changes when most of the screen is the new area, never back and forth on a soft border.

DON'T: new art, landmarks, new animals, lake shore plants, new sounds. They are prompts 2 to 5.

CHECK
- Test: area_at is the same on server and client; seven starts in seven areas; every area has every basic material;
  no forest covers a start; the same seed gives the same trees twice.
- Test: in 200 random screens per area, at least 80% of the standing trees are the area's own family (Broken Wood: leafy, charred and snapped together).
- Test: no plant stands inside the burnt shape. Every charred tree stands where the normal forest has a tree.
- Test: every tree and lying trunk in every area can be cut and gives logs. No animal lives in Broken Wood. Ten flocks, all in two areas.
- Test: every forest has at least two clearings and all four ages.
- Take the sheet of eleven screenshots once more through a red-green colour-blind filter. Neighbouring areas must still differ.
- PART B: frame time in Old Forest, in the hearts of The Pines and Pale Wood, and in one border, before and after.
- PART B test: how far you see someone under each roof is the same on server and client.
- Take one screenshot in the middle of each area and put all eleven on one sheet, without names, for Biscu.
  If two look alike to you, change the table first.

GIVE BISCU A LIST TO TEST, starting with: open the sheet without names and say which area each one is. Goal: 9 of 11.
Then: walk from Crash Beach to the lake and say when you enter a new area; look at three borders; look for cow
patches; look at two areas at night.
PART B: step into the heart of The Pines, then Pale Wood, then Old Forest. Does each feel different? Can you see further in the first two?
TELL BISCU before he installs PART A: trees and ground move, so a base from an older version can end up in a forest. He knows and is fine with it
as long as nobody has a real base yet, so it should go in before the first real players.
