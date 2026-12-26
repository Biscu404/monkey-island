Crabs that stay alive after you catch them

GOAL
A caught crab is an animal, not an item. In your hand it wriggles its claws and legs. On the ground it runs for sand and digs itself in. On grass it can't hide, so it runs to find sand. It lives for a while, until you kill it or it dies of being kept too long. The fun: let go of a crab on the beach and you have a second to grab it again; let go of it on grass and you get a silly chase.

HOW TO WORK
- Beyond the Reef (repo Biscu404/monkey-island, folder D:\Monkey Island, Godot 4.8, GDScript). Run on Sonnet 5.6, one fresh chat, one branch, one draft pull request. Read docs/working-rules.md, and only the parts of the code you need.
- BASE: the newest finished experimental branch (the build that ran just before this one). It must already contain the chicken build (claude/chickens-carry-pen) and "Show which way crabs face" (claude/crab-eyes); merge in whichever is missing. If the build before this one isn't finished and pushed, stop and say so. Aim the pull request at that branch. Use your own git worktree. Don't merge the pull request.
- The host decides everything; clients only draw and ask. Every number here is a first guess and goes in scripts/tune.gd as a named dial.
- "Seconds" are real seconds and stop while the island is paused. "Game days" follow the island's clock.
- Don't change SAVE_VERSION. Old saves must load. Raise PROTOCOL by one.
- New code goes in a new scripts/crabs.gd; move the crab functions of scripts/animals.gd there only where you change them. Keep changes to world.gd small.
- Write the tests first, in tests/crab_checks.gd, called by tests/selftest.gd like the others. While working, run only that file, tests/animal_checks.gd and tests/chicken_checks.gd. Run python tools/check.py once, at the end, and show PASS. Update old tests that check a replaced rule; never skip one.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- When the check passes, re-export the experimental exe in D:\Monkey Island\experimental\ (update the one the last build used) and add the test list below to its WHAT-TO-TEST.txt. Never make a new, separately named exe. Leave D:\Monkey Island\build\, the online server and the friend's zip alone.
- Before drawing anything, check whether it was already drawn (art-lab, the galleries) and use that. Art in the game's muted pixel style, listed in docs/art-list.md. No recorded sounds. Update docs/materials-and-recipes.md and docs/decisions.md.
- If the code has changed, keep the goal of a rule and say what you adapted. If a rule can't be built as written, ask; don't guess. Build only this prompt.

WHAT IS THERE TODAY (checked 2026-12-25)
- Wild crabs live in S.homes (animals.gd, _crab). Scared, they play "hide" wherever they stand, grass too. Swings ignore them.
- Catching (E from behind, 1.5 s, from the front it pinches) turns the crab into the item "crab", which then only lies there, and after 2 game days it "went rotten".
- S.loose holds loose chickens; its entries have no kind, and view() sends them all as "chicken".
- art/animals/crab.png has a 2-frame "held" row that nothing uses.
- map.decor.ground_at(pos) answers "sand", "grass", "forest", "ridge" or "".

1. IN THE HAND
- A live crab in the selected slot is drawn alive in the survivor's hand, for everyone who sees them, in every facing and pose: held by the back of its shell, claws opening and closing, legs kicking. Redraw the "held" row as at least 4 frames so it really moves, and match the new eyes.
- Every 3 to 6 seconds it struggles harder for 0.6 seconds: faster legs, claws up, the arm shakes a little. Pictures only, worked out by each client from the clock and the holder's name; nothing extra is sent.
- In the slot its picture moves too: a small claw twitch every few seconds. Slots that aren't selected do the same.
- It never pinches its holder and never gets out of the hand by itself.

2. HOW LONG IT LIVES
- 2 game days from being caught, in a hand or slot (the same time as today, about 5 real hours at x10).
- In the last quarter it is weak: slow claws, no hard struggling, drooping eyes. The holder is told once: "Your crab is getting weak."
- Then it becomes a "Dead crab" in the same slot, with "Your crab died." It never vanishes as rotten any more. The age is kept with the crab when it is given, stolen, robbed, thrown or let go and caught again.
- Digging itself into sand (see 4) makes it fresh: its age starts again.
- In a stash nothing changes: a stored live crab is the guard, lives for as long as it is fed and watered, and leaves a red claw when it starves. Taken out, it starts fresh, as today. A crab in a hole somebody dug counts its 2 days and becomes a dead crab.

DEAD CRAB, a new item
- Food 10.5, water 0, keeps 1 game day, then rots like raw fish. Cooks into "Cooked crab" exactly like a live one. Can't guard a stash. Use line: "Food. Better cooked."
- Own picture: legs folded, eyes shut, a little greyer; clearly different from the live one in the slot, hand and on the ground. Add it everywhere an item is listed: ITEMS, use lines, COOKS_INTO, crab bait stays as it is, item pictures, language files, docs, F1.

3. ON THE GROUND
- A live crab never lies on the ground as an item. However it gets there (dropped, slots full, a robbery, being knocked out, death, a thing that breaks or burns, F1), it becomes a loose crab. Do this in one place, where items land on the ground (_drop_at, and the few places that add to S.ground themselves), not in every caller. A crab that lands from a throw does the same where it lands, if crabs can be thrown today; don't add throwing.
- Loose crabs go in S.loose with "kind": "crab". An entry without a kind is a chicken (old saves). A live crab lying on the ground in an old save becomes a loose crab.
- After landing it sits stunned for 0.6 seconds, then acts as in 4.
- E catches it by the same rules as a wild one: empty hand, from behind, 1.5 seconds; from the front it pinches. While your hand is over it, it holds still. The hint is the same. This is also how you grab one that is running over grass.
- It is an animal, so it takes bait like a wild one.
- With no awake survivor within 900 units for 60 seconds, it is gone (like a loose chicken). At most 30 loose crabs; above that the one furthest from any awake survivor goes.
- The guard crab that pinches a thief now really runs off: it becomes a loose crab beside the stash, and anyone can catch it.

4. SAND AND GRASS: FOR WILD AND LOOSE CRABS ALIKE
- A crab can hide only where ground_at says "sand", and not where a building, stash, prop or rock stands. Nowhere else, ever.
- Scared (the same notice ranges as today) or just let go, on sand: it scuttles away from the nearest person, 40 to 90 units, then digs in. Digging in takes 0.8 seconds: it wriggles down with a few flying grains of sand until only its two eyes show, on a small mound. A wild crab that is scared where it already stands digs in on the spot, as today.
- Dug in, it can't be caught or hit, as today. It comes out after 8 seconds without anybody walking near, then lives like a wild crab around that spot, on sand.
- Until it has dug in fully it can be caught and hit.
- Scared or just let go, on anything else: it runs, sideways, to the nearest sand within 1,500 units, going round walls and fires like other animals, and bending away from people on its way. On the sand it goes 60 units further in and digs in.
- No sand within reach, or no way there: it runs away from people, and otherwise stops, looks about, and tries another direction every few seconds. With nobody near it wanders. It never digs in there. Inside a wall ring on grass it stays, so walls make a crab pen by themselves.
- Speed: 120 units a second running (a survivor walks 173), 80 when weak. After every 5 seconds of running it stops for 1 second to breathe.
- Wild crabs start, wander and come back only on sand. A crab home with too little sand within 90 units moves to the nearest beach that has it.
- Keep it cheap: look for sand at most once a second per crab and remember the answer; only loose crabs and homes with somebody near do anything. Measure the time of one step with 30 loose crabs on grass and report it: at most 0.5 ms on average.

5. KILLING ONE
- Any hit that would hurt a chicken (swing or thrown weapon, whichever work on chickens today) kills a crab that isn't dug in, wild or loose. It leaves one Dead crab where it was. A killed wild one is replaced after CRAB_BACK_DAYS, like a caught one.
- Eating a live crab raw and cooking a live one work as today.

6. DEBUG MENU (F1)
Buttons: give me a live crab, give me a weak crab (1 minute left), let 10 crabs loose here.

NOT IN THIS BUILD
Crabs that pinch from the hand, digging a hidden crab out, crab pots, breeding, names, crab sounds, throwing crabs.

TESTS MUST COVER
Every way a live crab can reach the ground makes one loose crab and no item, and never two; its age survives giving, dropping and catching again; weak, then dead, in a slot, in a hole; the guard in a stash still never dies while fed; hiding on sand works and on grass, forest, ridge and under a building never does; from grass it reaches sand and digs in; no sand in reach; closed in by walls; two people grabbing the same crab in the same step; catching one half dug in; a hit on one that is out and on one dug in; the guard running off after a theft; saving and loading with crabs in a hand, loose and dug in; an old save with a live crab on the ground and with loose chickens; every crab home on the map has sand to hide in; a client is sent the right kind for loose chickens and crabs.

LIST FOR BISCU TO TEST (add it to WHAT-TO-TEST.txt)
1. Catch a crab and hold it. Does it look alive in your hand and in the slot?
2. Let go of it on the beach. Do you see it run and dig in? Can you grab it before it is gone?
3. Let go of it on grass near a beach. Does it run to the sand? Is the chase fun, too easy or too hard?
4. Let go of one far inland. Does it look lost, and never hide?
5. Build a small ring of walls on grass and put one inside.
6. Hit one with your axe. Is the dead crab clearly dead? Cook it.
7. F1, weak crab: do you notice in time that it is dying?
8. Drop a crab by accident because your slots are full. Funny or annoying?
9. Let a friend steal from a stash with a guard crab. Do they get pinched, and does the crab run off?
