Cheeky monkeys in the forest

GOAL
Small Grove gets four troops of five monkeys. They climb, scratch, nap and stare at you. Leave something lying on the ground and one of them sneaks up on it, but only while nobody is looking: look at it and it sits down and pretends to do nothing. Then it grabs your thing and runs. You can chase it, or put down fruit and swap. Nothing a monkey takes is ever lost. The fun: turning round and catching it in the act.

HOW TO WORK
- Beyond the Reef (repo Biscu404/monkey-island, folder D:\Monkey Island, Godot 4.8, GDScript). Run on Sonnet 5.6, one fresh chat, one branch, one draft pull request, your own git worktree. Read docs/working-rules.md, and only the parts of the code you need.
- BASE: the newest finished experimental branch; ask the coordinator which one. It must hold the chicken build. If it isn't finished and pushed, stop and say so. Aim the pull request at that branch and name it there. Don't merge.
- The host decides everything; clients only draw and ask. Every number here is a first guess and goes in scripts/tune.gd as a named dial.
- "Seconds" are real seconds and stop while the island is paused. "Night" is the sky's (scripts/night.gd).
- Food is NOT scarce in this game (Biscu, 24 December 2026). Don't limit monkeys or fruit because of food.
- Don't change SAVE_VERSION or TREE_LAYOUT. Old saves must load and get their monkeys. Raise PROTOCOL by one.
- Put new code in scripts/monkeys.gd, called from animals.gd; keep changes to world.gd small.
- Write the tests first, in tests/monkey_checks.gd, called by tests/selftest.gd like the others. While working, run only that file and tests/animal_checks.gd. Run python tools/check.py once, at the end, and show PASS. Update old tests that check a replaced rule; never skip one.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- When the check passes, re-export the experimental exe in D:\Monkey Island\experimental\ and add the test list below to its WHAT-TO-TEST.txt. Never make a new, separately named exe. Leave D:\Monkey Island\build\, the online server and the friend's zip alone.
- No recorded sounds. Update docs/materials-and-recipes.md, docs/decisions.md and docs/art-list.md.
- If the code has changed, keep the goal of a rule and say what you adapted. If a rule can't be built as written, ask; don't guess. Build only this prompt.

HOW IT IS NOW (checked on draft PR 84, 25 December 2026)
- No monkey is in the game, but its pictures are: art/animals/monkey.png and monkey.json, 26x21, with sit, walk, run, grab, carry, eat, hit, tongue, scratch and clap. While it plays "carry", the stolen item is drawn with its middle on frame pixel (21, 12), mirrored with the monkey (docs/art-list.md).
- Animals live in S.homes, run only within HOME_WAKE of an awake survivor, and are sent by Animals.view, apart from the snapshot. Several places tell kinds apart as "chicken, else crab" or "parrot, else": KINDS, SHEETS, META, BAIT, IDLE_EXTRAS, tag_of, strike, _tick_home, _new_animal and _place_animals in island_map.gd. Go through all of them. Add the monkey at the END of KINDS and STATES.
- Parrots are drawn on flyer_node, above the leaf roof. Other animals are drawn among the things on the ground.
- S.ground entries are {id, pos, item}, and don't say how the item got there. S.ground is in the snapshot everyone gets.
- map.decor.trees_near(pos, radius) gives the standing trees and their size.
- tune.gd has CROUCH_WIGGLE, the friendly sign made by tapping Ctrl. Nothing used it on PR 84.

1. WHERE THEY LIVE
- MONKEY_HOMES, in the plan's units like PARROT_HOMES: "Grove west" (6180, 12830), "Grove north" (7500, 11980), "Grove east" (8380, 12850), "Grove south" (7250, 13600). Five monkeys each. All four are inside Small Grove, 400 to 600 units from its rim. That is on purpose: under the leaf roof a survivor sees only 100 units (REVEAL_RADIUS), so monkeys deep inside would never be seen.
- The troop's home tree is the nearest standing medium tree within 900 units whose foot is not under the leaf roof (map.decor.under_canopy), else the nearest medium or big tree. Everybody must be able to see it. If it is felled, everything in its hollow (see 5) falls on the ground there and the troop takes the next tree.
- If the bigger forests are already in your base, also give every patch marked "monkeys can live here" one troop at its middle. If they aren't, leave a one-line comment at MONKEY_HOMES saying so. Don't build the forests.
- The small test island gets one troop beside a tree.

2. EACH ONE FOR ITSELF
Biscu's rule: animals act one by one, never as a group. No timer, mood or flight is shared by a troop. The only shared things are the home tree, its hollow, and the pause between thefts.
- Each has a fixed character from its id, never saved or shown: about 2 in 5 are cheeky (they steal, and stick their tongue out), 2 in 5 curious (they come and look), 1 in 5 lazy (they mostly sit up in trees). If a troop has no cheeky one, its first monkey is.
- By day, on its own clock, each does one thing for 4 to 15 seconds, then picks another: sit, scratch, walk somewhere within 500 of the home tree, climb a tree and sit or hang there, eat, or sit down beside another monkey and scratch.
- They are bold, unlike chickens: walking past doesn't scare them. A monkey runs only from somebody within 60 who walks at it, or within 150 who sprints. It runs up the nearest tree and comes down after 6 to 15 seconds.
- A curious one now and then comes to about 100 units from an awake survivor who stands still, sits, watches for a few seconds and leaves.
- If a survivor makes the friendly sign (tapping Ctrl) within 200 of a calm monkey, the nearest one looks at them and claps, after 0.5 to 1 second, at most once per 5 seconds.
- Walls and shut doors stop them, and they walk round fires, like other animals. They set off rattle alarms.

3. IN THE TREES
- They climb any standing small, medium or big tree. Up or down takes 0.8 seconds, along the trunk. Up there they are drawn over the leaf roof like parrots, at a height that fits the tree's size, so you can see them. They can't be hit there.
- At night each goes up at its own moment in the first 20 seconds and sleeps there until morning. No thefts at night. A home nobody is near can simply be put there.
- If its tree is felled, a monkey jumps down and runs.

4. STEALING
What
- Only a thing a survivor put on the ground: dropped or thrown by hand. Mark those entries when they are made, with the time and not the name, because everyone's game gets S.ground. Nothing else is ever taken: not from slots, hands, stashes, tables, blueprints, holes, snares or graves, not what falls from a dead, downed or robbed survivor, not logs or other heavy things, not animals, not things that just lie there by nature.
- Not in the first 5 seconds, not within 150 of a burning fire, not under the leaf roof (nobody would see it happen), not further than 700 from the home tree, not while the hollow is full.
- Meat, fish and cooked food don't interest them. Fruit is eaten, see 6.
- One theft at a time per troop, then 3 minutes of rest for the troop.
How
- One cheeky monkey picks a thing and comes for it, slowly, stopping now and then.
- WATCHED: an awake survivor on their feet, within 300 units, whose aim is within 60 degrees of it to either side, and who can really see it: a monkey under the leaf roof more than 100 units away doesn't count as watched. While watched it doesn't come closer: it sits, scratches or looks away as if nothing was going on. Unwatched again, it waits 0.5 seconds and goes on. After 20 seconds of being watched without a break it sticks its tongue out, gives up and rests 1 minute.
- The grab takes the 0.65 seconds of its picture. If the thing is gone by then, it gets nothing. At the grab, a "chatter" noise mark, so somebody with their back turned knows.
- It runs to the home tree, round the leaf roof where it can, at 185 units a second, with the thing plainly visible in its hand. That is faster than walking (173) and slower than sprinting (about 233), so a sprint catches it. While it runs under the leaf roof it chatters every 1.5 seconds, so you can follow the marks.
- It lets the thing fall and flees up a tree when a survivor sprints to within 30 of it, when it is hit, or when a thrown thing hits it.
- Reaching the tree, it puts the thing in the hollow, sticks its tongue out if somebody is within 300, and climbs up.
- The first time a survivor is within 500 of a theft, once ever, they are told: "A monkey took it! Chase it, or put down fruit to swap."
Never lost
- While a monkey carries a thing, it is saved with that monkey. If the home falls asleep, the island is saved and loaded, or the monkey can't reach its tree in 15 seconds, the thing goes into the hollow; if that is full, on the ground.

5. THE HOLLOW
- At the foot of the home tree, on the side facing the player, is a dark hollow with a nest of leaves. What is in it is visible, up to 3 things, as small item pictures.
- Anyone can take from it: E, "E: take the [thing]", newest first, 0.6 seconds, no action points. Nobody is told who took what. Survivors can't put things in.
- By day, a monkey within 200 who sees you do it chatters at you and sticks its tongue out. It never attacks.
- A new troop's hollow starts with one find: a stone, flint, feather, shell or piece of cloth, whichever exist as items.
- Things in the hollow age as on the ground.
- Its contents are sent only to survivors near that home, together with the animals.

6. FRUIT AND SWAPPING
- Fruit: berries, coconut half, carrot, and any fruit added since. A whole coconut is taken like a thing, not eaten.
- Fruit on the ground (whoever or whatever put it there) within 250 of a monkey that isn't asleep: the nearest one comes, sits down and eats it, 2 seconds. Being watched doesn't matter for fruit, but it stops 60 units short of anybody who walks about.
- If any monkey of that troop is carrying a thing, it is the one that comes: it lays the thing down and eats.
- Else, if the hollow holds something, the monkey that ate goes to it, carries the newest thing back, lays it where the fruit was, and claps. Things laid down like this are never stolen again until a survivor picks them up.
- Else, it may bring a present: at most one per troop per sky day. A branch, stone, flint, vine, feather or shell, laid down in the same way, with a clap and a heart.
- One fruit, one swap.

7. HITTING THEM
- A swing or throw makes a monkey drop what it carries, play "hit" and flee up a tree for 60 seconds. It can't be killed and leaves nothing.
- Only monkeys within 150 that aren't up a tree look round, each after its own 0.3 to 1.5 seconds; each then decides by itself whether to climb (about half do).
- That one monkey keeps 200 units away from whoever hit it for the rest of the sky day. The others don't care.

8. PICTURES
- Biscu's rule (25 December): before drawing anything, check whether it was already drawn (the art galleries, the art-lab folder, art/source) and use that.
- Use the existing monkey sheet. For what is missing, in tools/animal_art.lua add rows in the same style and size: climb (4 frames, seen from behind, loops), hang (4, by the tail, swaying), sleep (2, curled up), look_away (3, for being watched: head turned away, eyes to the sky).
- A new picture for the hollow, for medium and big trunks.
- Shadow on the ground, none when up in a tree.
- "chatter" in T.NOISE: range 600, prio 4, again after 1 second, through noise.gd, with a small shape of its own in the muted style, so a real recording can be added later.
- Biscu loves cute, readable animals: tongue, scratch, clap and look_away must be clear at the normal zoom.

9. DEBUG MENU (F1)
Monkeys in the add/move animal buttons, like the others. Plus: "steal now" (the nearest monkey goes for the nearest thing, no rests), "fill the hollow", "empty the hollow", and show each monkey's character and whether it feels watched.

NOT IN THIS BUILD
Taming, following, names, babies, throwing fruit at people, stealing from snares, stashes or hands, warning you of strangers, swinging from tree to tree, new forests. Leave room for taming: keep each monkey's id for good.

TESTS MUST COVER
Four troops in Small Grove, each with a home tree that isn't under the leaf roof; old save gets them; a hit monkey runs while its neighbours keep to their own timing; two monkeys of a troop are in different states most of the time; no theft when watched, and theft when the survivor turns away; an asleep, downed or tied survivor doesn't count as watching; every "nothing else is ever taken" case; the 5 seconds, the fire, the leaf roof, the 700, the full hollow and the 3 minutes; a wall between; a sprint catches the thief and a walk doesn't; hit and throw make it drop; the thing is never lost or doubled when two survivors and the monkey want it in the same step, over save and load while carried, when the home falls asleep, and when the home tree is felled; swapping from hand and from hollow, the present and its limit; night; far-away survivors receive nothing about monkeys or hollows; S.ground carries no names; a server step with all four troops awake, measured before and after, in the pull request.

LIST FOR BISCU TO TEST (add it to WHAT-TO-TEST.txt)
1. Walk into Small Grove and just stand there for a minute. Does it feel alive? Does each monkey do its own thing?
2. Tap Ctrl near one. Does it clap?
3. Drop a stone, step back and turn away. Then turn round quickly. Is it funny? Is it clear that looking stops it?
4. Let it steal. Chase it by walking, then by sprinting. Fair?
5. Let it get home. Find the tree and take your thing out of the hollow.
6. Let it steal again and put down berries. Do you understand the swap without being told?
7. Put down berries when they have nothing of yours. Do you like the presents?
8. Hit one. Do the others react each in their own way?
9. Come back at night: all asleep in the trees?
10. Camp in the grove with things lying about, once with a fire and once without. Funny or annoying? If annoying: too often, or too hard to get back?
11. With a friend: one distracts the monkey, the other empties the hollow.
