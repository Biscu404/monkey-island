Carry sleeping chickens home and keep them in a pen

GOAL
At night you sneak up on a sleeping chicken, lift it with both hands and carry it home without waking it. In your pen you feed it, give it water and pet it, and it lays an egg every morning. Neglect it and it dies. Other survivors can sneak in and steal it. The fun is the walk home: hurry and it wakes, squawks and jumps; slow down and it dozes off again. Someone patient can simply crouch the whole way and never wake it; someone skilled gets home faster by switching between walking and crouching at the right moments.

HOW TO WORK
- Beyond the Reef (repo Biscu404/monkey-island, folder D:\Monkey Island, Godot 4.8, GDScript). Run on Sonnet 5.6, one fresh chat, one branch, one draft pull request. Read docs/working-rules.md, and only the parts of the code you need.
- BASE: the finished branch of "Fix settings Apply and tree grass", which stands on draft PR 83 (claude/rocks-and-paying). If it isn't finished and pushed, stop and say so. Say in the pull request which branch you used. Aim the pull request at that branch. Use your own git worktree. Don't merge.
- The host decides everything; clients only draw and ask. Every number here is a first guess and goes in scripts/tune.gd as a named dial.
- "Seconds" are real seconds and stop while the island is paused. "Morning" is the moment the sky (scripts/night.gd) goes from night to sunrise, not the world clock.
- Don't change SAVE_VERSION. Old saves must load, with new fields filled in. Raise PROTOCOL by one.
- Put new code in scripts/chickens.gd and keep changes to world.gd small. scripts/animals.gd holds the wild chickens.
- Write the tests first, in tests/chicken_checks.gd, called by tests/selftest.gd like the others. While working, run only that file and the old test files you touch. Run python tools/check.py once, at the end, and show PASS. Update old tests that check a replaced rule; never skip one.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- When the check passes, re-export the experimental exe in D:\Monkey Island\experimental\ (it already holds PR 83) and add the test list below to its WHAT-TO-TEST.txt. Never make a new, separately named exe. Leave D:\Monkey Island\build\, the online server and the friend's zip alone.
- Art in the game's muted pixel style, as separate files, listed in docs/art-list.md. No recorded sounds. Update docs/materials-and-recipes.md and docs/decisions.md.
- If the code has changed, keep the goal of a rule and say what you adapted. If a rule can't be built as written, ask; don't guess. Build only this prompt.

1. WILD CHICKENS AT NIGHT
- Today a chicken at night is drawn 34 units up in the air and can't be hit or taken. Replace that: at night a flock sleeps on the ground, huddled within 50 units of its home spot, on walkable ground. They walk there at sunset; a home nobody is near can simply be put there.
- A sleeping chicken wakes when an awake survivor walks within 110 units or sprints within 200. Standing still or crouching never wakes it.
- When one wakes, the whole flock wakes, flaps and runs like by day, with one "cluck" sound mark. After 10 seconds with nobody within 220 they walk back and sleep again.
- A sleeping chicken can be hit and killed like by day (2 white feathers, 1 raw meat). The hit wakes the rest of the flock.

2. PICKING ONE UP
- E beside a sleeping wild chicken: "E: pick up the chicken". 0.6 seconds, no action points. Awake wild chickens can't be picked up.
- The wild one is gone from its flock for as long as a killed one (CHICKEN_BACK_DAYS).
- It is held in both hands and never takes a slot. You carry one at a time.
- Hands full: no striking, guarding, throwing, eating, crafting, building, fishing, picking things up, using or switching slots. Trying it shows "Your hands are full." Things in your slots stay there, and a torch in your hand can't light your way. Talking, crouching, sprinting and dashing work.
- Everyone sees the chicken held in front of the chest, in every facing and pose. Only the host's state decides who holds it.
- E puts it down (or into a pen, see 5). A chicken still asleep stays asleep where you put it. An awake one runs.
- Being hit, knocked down, tied, snared, or going to sleep or offline makes it jump out of your hands.

3. HOW UPSET IT IS
One hidden value from 0 (fast asleep) to 100 (jumps). Never show a bar or a number; the chicken itself shows it.
- Walking: +12.5 a second (from 0, the first flapping after 4 seconds, the jump after 8). Sprinting: +33 a second. Each dash: +25.
- Standing still: no change.
- Crouched, still or moving: -12.5 a second, so every second of walking costs a second of crouching. It only counts after 0.4 seconds crouched without a break, so tapping Ctrl fast (the friendly sign) neither calms nor upsets it.
- Rocking: crouched and changing between left and right at least 3 times in 1.5 seconds calms twice as fast, -25 a second. The survivor's arms rock it. This uses A and D only, never Ctrl.
- By day, a chicken from a pen upsets twice as fast and never goes below 25.
- What you see:
  - 0 to 24, asleep: eyes shut, a small "z" now and then. Silent.
  - 25 to 49, stirring: head up, looks around. Silent. The first time ever for a survivor: "It's waking up. Crouch to calm it."
  - 50 to 99, panicking: flapping wings, a few loose feather specks (picture only, not items), and a "cluck" sound mark every 1.5 seconds. From 80 the flapping is twice as fast and the survivor's arms shake, as the last warning.
  - 100: it jumps out with a "squawk" mark. This is never random: someone who watches the chicken always sees it coming.

4. A LOOSE CHICKEN
- A chicken that jumped or was let out runs from people like a wild one by day. At night, after 6 seconds with nobody walking near it, it sits down and sleeps where it is, so you can try again.
- By day a loose chicken eats berries on the ground like a wild one. It can be hit and killed.
- If no awake survivor is within 900 units of it for 60 seconds, it is gone.

5. THE CHICKEN PEN
- A new thing on the build wheel, "Chicken pen": 6 branches, 1 rope, 2 palm leaves; 2 action points; one per survivor; breakable like a leaf wall. It is one ready piece, 3 x 2 wall squares: a low branch fence, a small leaf roof in one corner with a nest, a food bowl and a water bowl. Both bowls look empty, half full or full.
- Its squares block walking like walls. Everything is done with E from outside, over the fence. It needs open, dry, walkable ground in the sun (Plants.shade_at says no; in the shade the blueprint is refused with "Chickens need sun."), and can't be placed on a person or where it would shut somebody in.
- It holds up to 3 chickens. They walk about inside, and sleep under the roof at night. They can't be hit while inside.
- E at the pen does the first of these that fits:
  a) holding a chicken and there is room: put it in;
  then a dead chicken in the pen: take it out (see 6);
  b) a berry in the selected slot and room in the food bowl: put it in (holds 6, and they don't rot there);
  c) water in the selected slot (Fire.is_water) and the water bowl not full: fill the bowl to 6 drinks with one use of it (Fire.use_water);
  d) eggs in the nest: take one egg;
  e) by day, a chicken in the pen that was not petted by you since the last morning: pet it (see 7).
  Holding E always lifts out a chicken instead (0.6 seconds). Asleep at night it starts at 0. By day it starts at 50, so already flapping.
  The hint always says what E and holding E will do.
- Anyone can do all of this, not only the owner. Nobody is told who took something.
- Breaking the pen makes the chickens loose, the eggs and berries fall on the ground, and the water is lost.

6. WHAT A CHICKEN NEEDS AND GIVES
- Every chicken needs three things: food, water and sun. Each morning, one chicken at a time, it eats 1 berry and drinks 1 drink from the bowls, and the pen must not be in the shade (somebody may have put up a leaf shade or a roof beside it).
- All three there: it is healthy, and lays 1 egg if there are fewer than 3 in the nest.
- Anything missing: no egg, and it counts as one bad morning. It still eats or drinks what there is.
  - 1 bad morning, sad: head low, slow, feathers a little grey.
  - 2 in a row, sick: lies down, hardly moves.
  - 3 in a row: it dies. The dead chicken lies in the pen until somebody takes it out with E (hands not needed): it leaves 2 white feathers and no meat. A dead one still takes up a place.
  - One good morning makes it healthy again at once.
- Bad mornings only count while the pen's owner is awake in the game, and has been for at least 10 minutes. While the owner is offline, or that survivor is dead, the chickens still eat, drink and lay until something runs out or the nest is full. After that everything waits: nothing more is eaten and no bad morning is added. So nobody loses chickens by being away.
- With the owner in the game and the nest full, they keep eating and drinking but lay nothing.
- A chicken's bad mornings stay with it when it is carried or stolen. A chicken put into a pen skips the next morning's count, so a new one is never sad at once.
- What is missing is easy to see: a small picture (empty food bowl, empty water bowl, or a sun) floats over the pen for anyone within 200 units. The owner, if awake, is told once per bad morning wherever they are: "Your chickens need water." (or food, or sun), and when one dies: "One of your chickens died. It had no water."
- The egg is described in full in the next point.

THE EGG (a finished item in this build, not a placeholder; Biscu asked for it)
- "Egg": food 10, water 0, keeps 6 game days. "Cooked egg": food 20, water 0, keeps 2 game days. Both take one slot each, like a fish. Add both everywhere an item is listed: ITEMS, use lines, COOKS_INTO, item pictures, the language files, the docs.
- Use lines: "A small meal. Better cooked." and "A good small meal."
- It does everything other food does: pick up, drop, give, put in a stash, steal, eat raw, cook over a campfire like a fish, spoil and look spoiled.
- Own pictures, drawn for real in the game's style: a raw egg (cream with a few brown specks), a cooked egg (white with a yellow yolk, on its half shell), and the spoiled look other food gets. They must read clearly in the slot, in the hand, on the ground and over the fire.
- The nest in the pen shows exactly how many eggs are in it: 0, 1, 2 or 3.
- Laying is something you see if you are there: the chicken sits in the nest for a moment, stands up and does its happy hop, and the egg lies there.
- F1 can give both, like every other item.

7. PETTING
- Anyone can pet a chicken in a pen by day, from outside, with free or full slots, but not while carrying a chicken. No points. 1.2 seconds; moving stops it.
- The nearest chicken comes to the fence. The survivor leans over and lays a hand on its head, the chicken wiggles its head left and right with its eyes shut, two or three small hearts float up, and it gives a quick, cute "peep". Everyone nearby sees it. Draw both animations properly: this is the cute moment of the whole build.
- A sad chicken can be petted too and gives one heart. A sick one or a sleeping one can't.
- What it is good for: a chicken that was petted since the last morning and lays an egg has a 1 in 3 chance to leave a white feather beside the pen as well. At most 2 feathers wait there. Petting is never a need: a chicken nobody pets does not get sad or die.

8. THE PEN AS AN ALARM
- At night, somebody other than the owner who walks within 110 units of a pen, or sprints within 200, wakes the chickens: they flap, with a "cluck" mark every 1.5 seconds for as long as that person keeps moving like that, then sleep again after 6 seconds.
- Crouching or standing still never wakes them. By day there is no alarm. There is no message; the owner has to be close enough to notice.

9. SOUNDS YOU CAN SEE
Three new kinds in T.NOISE, with their own small beak shape, in the muted style:
- "cluck": range 500, priority 5, again after 1.4 seconds.
- "squawk": range 900, priority 6, again after 1 second.
- "peep": range 150, priority 1, again after 1 second. Tiny and soft.
Everything goes through noise.gd, so real recordings can be added later. The person carrying the chicken sees the marks too.

10. DEBUG MENU (F1)
Buttons: give me a sleeping chicken, put a finished pen here with 2 chickens, 3 berries and full water, next morning now, make the chickens in the nearest pen sad / sick / healthy.

NOT IN THIS BUILD
Chicks, hatching and breeding, roosters, names, throwing eggs, a gate you walk through, live chickens from snares (snares stay as they are), riding or pets.

TESTS MUST COVER
Waking by walking and not by crouching; the pick-up at night only; one at a time and hands full; the four stages and their times; crouch, rocking and Ctrl tapping; the jump, and the jump on a hit, on being knocked down and on going offline; no chicken lost or doubled when two people grab the same one in the same step, or after saving and loading while one is carried (it becomes loose) or in a pen; the pen's walls; eggs with everything there and with a full nest; food, water and sun each missing on their own; sad, sick, dead and recovered; many mornings with the owner offline and with a dead owner (no bad morning, no death); an owner who came online 5 minutes ago; petting, its feather and that nobody needs it; what E does in every case of the list; the egg picked up, given, stashed, stolen, eaten raw, cooked, eaten cooked and spoiled; a stranger waking the pen and the owner not; breaking the pen.

LIST FOR BISCU TO TEST (add it to WHAT-TO-TEST.txt)
1. Go to a flock at night on foot, then again crouched. Is the difference clear?
2. Pick one up and just walk. Do you see it coming before it jumps?
3. Carry one home crouched the whole way, then again by walking and crouching in turns. Is the second way harder and faster, and is it fun?
4. Crouch and rock it with A and D. Nicer than only crouching?
5. Sprint with it. Is it funny?
6. Let it jump at night, wait, and catch it again.
7. Carry one in the dark: do you miss your torch? Try it with a friend holding the light.
8. Build the pen, put in chickens, berries and water, and wait for the morning. Is it clear what each bowl is for?
   Pet every chicken. Cute enough?
   Give one pen no water (F1: next morning). Do you notice in time, and does its death feel fair?
9. Eat one egg raw and cook another. Do both look right in the slot, in your hand and on the fire? Is it worth the berries?
10. Let a friend steal one while you stand nearby, once walking and once crouched.
11. Leave for a few hours and come back: eggs waiting, chickens still there?
