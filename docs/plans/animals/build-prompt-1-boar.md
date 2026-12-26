BUILD PROMPT: THE BOAR (version 2, 26 December 2026: shorter path, two more homes, new charge animation, after Biscu tried the sketch)
APPROVED by Biscu 26 December 2026. Sonnet builds it in one fresh chat, one build at a time, AFTER the danger builds (dangers/build-prompt-1 to 3).
Plan with a playable sketch: https://claude.ai/artifact/6gMQ2PExkCmRyLGmrnSK4G
This replaces "PART 2: BOAR AND ITS DROPS" of the animals plan of 24 December. Where they differ, this prompt wins.

GOAL
The first animal you can really fight. It warns you, red pixels on the ground show its charge, you step aside, it hits a tree and is dazed,
you strike. Hard alone, fair for two. It gives meat, hide (leather, the bag) and a tusk (a spear).

DECIDED BY BISCU
- A boar CAN kill you when you are alone. Red pixels on the ground show its charge.
- All of sector 1 is a gentle starting area. Danger comes from ignoring a warning. Later sectors burn hotter.
- Food is plentiful. Never limit or protect meat. Actions are quick. Fighting costs no action points. Every item needs a use.
- Leather bag = the item for the last slot. Rope comes only from fibre.
HOW BOTH FIT (decided by Biscu, 26 December): in sector 1 a boar that nobody hit never takes anyone below 10 health. Once someone hits it, it is a
real fight and it can knock down everybody who takes part. One switch in tune.gd: BOAR_MERCY := true.

STANDING RULES
- Read docs/working-rules.md, docs/decisions.md, docs/combat.md, then scripts/animals.gd and the "Animals" block of scripts/tune.gd. Start from the
  newest experimental branch (ask the coordinator; PR 94 when this was written). Own git worktree, one branch, one draft pull request into that
  branch, never merged by you. Test windows on --screen 0.
- Update ONLY the experimental exe in D:\Monkey Island\experimental\ and its WHAT-TO-TEST.txt. Leave build\, server and zip alone.
- The server decides everything. Raise PROTOCOL. SAVE_VERSION stays 2: init_homes already fills in homes an old save doesn't have.
- Boar rules go in a new scripts/boar.gd (animals.gd is near 900 lines), called from animals.gd. All numbers in one block in tune.gd: first guesses.
- While fixing run only the affected test; python tools/check.py once at the end. Update docs/ in the same pull request.
- If the code has changed since this was written, keep the goal of a rule and say what you adapted.

ALREADY DRAWN, USE IT
art/animals/boar.png + .json (34x24) and boar_fat (38x24): idle, walk, graze, mud_roll, warn (exactly 1 second), charge, stunned, dead.
art/spots/mud_wallow.png, art/spots/charge_path.png (8x8 tile), art/materials/hide, leather, tusk, art/items/meat.
NEW CHARGE ANIMATION (Biscu: the charge must look different; today's row looks like walking). Redraw the "charge" row of boar and boar_fat: 4 frames of 80 ms,
head down, body stretched, a real gallop (long leap, landing, legs gathered, push-off), dust behind. It needs a wider frame, about 46x26: put it in its own
sheet. Rough sketch: animals/charge-sketch.png in the project files (4 frames of 46x26, foot at 25,25). Also show him the row beside the old one before you export.
MISSING, simple placeholders unless they lie in D:\Monkey Island\art-lab\ by then: tusk_spear and tusk_spear_held, leather_bag, hoof_prints, dug_ground.
Same pixel size as their neighbours, soft natural outlines, no strong dark ones.

A. WHERE
- EIGHT boars, one each at these plan points (times MAP_SCALE, settled with near_walkable):
  The Pines (12900,13700) and (12100,11350), Old Forest (6750,12950), (7900,13120) below its pond and (8900,11960) below the big pond of Berry Meadow, Pale Wood (6050,9950) and (8500,8950), Lakeside (12050,10050).
  All are at least 4,400 world units from every start. If the areas build moved a forest, move the home into it and keep at least 4,000.
- Each home: the mud wallow in the middle, 3 to 5 patches of dug ground and hoof prints within 350 units. Looks only, they block nothing.
- It uses the normal home code: awake under 1500, asleep over 1800. A dead boar is back after 1 island day, thin. After 1 more day it is fat
  (boar_fat). Work that out from the time that passed, don't simulate it.

B. CALM
- Drinks: every few minutes a boar whose home is within 1,000 units of a pond or the lake walks to the shore, drinks 4 s and walks back (Biscu: "it would
  go there for water"). It takes nothing from the drinking spot. While away it keeps its warnings and rules. If the ponds aren't built yet, skip the walk, keep the homes.
- By day it grazes, walks at 30 within 120 of home, rolls in the mud now and then. At night it does the same: no sleeping in this build.
- Notices awake, standing, untied survivors with notice_range(): sprint 330, walk 220, still or crouched 70. Then it stops, turns to you and
  snorts: a "snort" sound mark (add it to NOISE). No text explains it.
- Bait: meat, berries, fish and dug vegetables on the ground draw it and it eats them.
- Unprovoked it walks away from burning fires and from someone holding a lit torch, and does not charge them.

C. THE CHARGE
- Someone within 110 (70 if crouched or still), or it is angry: WARN for 1.0 s, playing "warn". On the server the direction is fixed at the FIRST moment.
  Clients get the angle and draw charge_path tiles over a strip 306 long and 44 wide, with a faint red ground under it.
- The strip must be readable in the dark (_draw_signs_above in world.gd was made for this), in tall grass and under tree crowns: draw it above crowns
  at about half strength, and only within the normal sight range.
- Then it runs straight along the strip at 320 units a second (Biscu tried it: "it feels about right", keep it). It hits everyone awake, standing and untied within 28 units of it, once per charge,
  friend or enemy. So you can lead it into someone. That is wanted.
- Hit: 15 health times DANGER_HEAT of the sector (sector 1 = 1.0; use the dial of the danger builds), a push of about 48 to the side, the usual hit stun. The
  first part of a side step dodges it (STEP_IFRAMES). A raised guard facing it: 8 health instead of 15, and the guard breaks.
  A hit counts as an animal, never as a player: no attacker name, no fight log for another survivor.
- Trunk, rock, wall or finished build in the way: STUNNED for 2.5 s, stars, a thud sound mark. Builds take no damage. Water or the end of the strip:
  it stands and pants for 0.8 s. It never swims. It breaks a snare it crosses.
- Not angry: after one charge it trots home at 90, rests 4 s there, and only then can it warn again. With BOAR_MERCY it never takes anyone below 10
  health while not angry.

D. ANGRY (someone hit it, by hand or with a throw)
- 120 health. Any hit on a stunned boar does x1.5. No back-hit bonus. Weapon damage, reach and skill bars work as against people.
- NOTE: animals.strike() knows only one-hit animals and thrown things (shots.gd) fly through animals today. Both must reach the boar. A thrown spear or stone
  hits it and falls to the ground there. Don't change throws for chickens, crabs and parrots.
- Its target is whoever hit it last. Rhythm: 0.7 s to turn (it walks up at 110 if the target is over 230 away), warn 1.0 s, charge, pant or stunned, repeat.
  Fires and torches no longer hold it back, but it never runs into flames.
- It calms down when: every fighter is over 700 from it, it is over 1000 from home, the target is knocked down and nobody else who hit it is near, or it
  cannot reach anyone for 10 s. Then it trots home and is back to full health after 60 quiet seconds. Leaving always works.
- At 0 health the survivor goes DOWN by the normal rules (bleed out 90 s, rob, revive, permanent death). _down() without an attacker says "collapsed in
  the flames": give it a cause and write "was knocked down by a boar". The boar never touches someone who is down, asleep or tied.
- A small health bar over the boar, only while it is hurt and only for people close by. Everyone who hit it in the last 60 s gets 15 Fighting XP when it dies.
- Bots: stay 150 away from a boar and leave the strip. They don't hunt.

E. THE BODY
- The dead boar lies there for 1 island day. Hold E for 3 s, 1 action point, any hands, can be stopped: it falls apart into loose things on the ground:
  3 meat (6 if fat), 2 hide, 1 tusk. Anyone can take them.
- NO fat and NO bones in this build: they come later together with their uses.

F. WHAT THE DROPS ARE FOR
- meat: exists already.
- hide (material, spoils after 2 island days): held over a burning campfire, 3 s, becomes leather. Used on a campfire it can also put it out and is used up.
- leather (material, keeps for ever): 2 leather + 1 fibre = LEATHER BAG, ground recipe, 1 point. Using it puts it on: one more item slot, one bag per survivor, never
  more than 5 slots in total. It takes no slot while worn. Robbers can take it last, 3 s. Taken or taken off: what lies in the last slot drops to the ground.
  On death it drops with everything else. Save it with the survivor. If scripts/worn.gd (armour build) exists, it goes in its "back" place.
  If it does not, keep it to one small field, so the armour build can move it.
- The vest, leather cap and leather leggings belong to the armour build (combat-prompt-2-armour-v2.md), which switches them on once "leather" exists.
- tusk (material): 1 branch + 1 tusk + 1 rope = TUSK SPEAR, ground recipe, 1 point. Like the flint spear (reach 74, arc 35, same swing times), damage quick 9 to 12, heavy
  16 to 22, thrown 14 to 18, 35 uses. It fishes like the flint spear.
- Recipes appear once one of their parts was held, like all others. Every new item: ITEMS, ITEM_USE (one short sentence), F1 give menu, test island, lang/.

DON'T: taming, young boars, pairs or herds, winter clothes, fat, bones, waterskin, smoke drying, hide cloak, damage to builds, new menus, tutorial text.
F1 menu: make a boar here (thin or fat), make it angry, reset boar homes, show its circles.

CHECK
- Tests: the strip never changes after the warning starts; walking out of it for the last 0.5 s is enough; a boar nobody hit never takes anyone below 10; an angry
  one can knock down; sleeping, tied and downed survivors are never hit; a trunk stuns it for 2.5 s; stunned hits do x1.5; a thrown spear hits it; it gives up at
  700 and at 1000; the drops are 3 or 6 meat, 2 hide, 1 tusk; the bag gives exactly one slot, never over 5, and never loses or doubles an item when it is robbed,
  taken off or dropped on death; far players get no boar data; an old save loads.
- Two test windows show the boar and the strip in the same place at the same time. Repeat with 150 ms of delay: can you still get out? If not, 1.2 s.
- Frame time with a boar charging in the dense heart of The Pines, before and after.
- Rough target from a calculation with careful computer players: 35 s alone with a flint spear, 50 s with a branch, 20 s for two with spears.

GIVE BISCU A LIST TO TEST
1. Find a boar without the debug menu. What did you notice first? 2. Stand too close without hitting it. Did you see the red pixels in time? 3. Creep up on it.
4. Fight it alone with a flint spear, then with a branch. 5. Make it hit a tree. 6. Run away in the middle of a fight. 7. Fight it with a friend, let one of you go down.
8. Lead it into a friend. 9. Cut it up, make leather, the bag and the tusk spear. 10. Do it at night in The Pines. Are the red pixels clear?
