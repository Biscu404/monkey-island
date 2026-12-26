READ THIS FIRST (updated 25 December 2026). Where the prompt below differs, this part wins.
- FOOD IS PLENTIFUL (Biscu, 24 December). There is no food scarcity, no supply formula, no shared
  supply and no SUPPLY_SHARE. Never limit food because it is "scarce".
- START FROM the newest experimental branch: ask the coordinator which one. Older pull requests named
  below (40, 60) are already inside it. Open the draft pull request into that branch, and never merge.
- UPDATE ONLY the experimental exe in D:\Monkey Island\experimental\ (it has its own save folder) and
  its WHAT-TO-TEST.txt. Leave D:\Monkey Island\build\, the online server and the friend's zip alone.
  Never make a new, separately named exe.
- Actions are QUICK. What limits players is action points, not waiting. Never
  build long action times. New survivors start with 70 points.
- Already in the game: campfire you feed, night, sprint (Shift), crouch (Ctrl), throwing (Z, 180
  units), seven skills and the Survival level, four sizes of trees, rocks and pickaxes, digging stick
  and holes, planting, flags, graves, settings with changeable keys, hidden recipes. Trees and rocks
  cost their points when they come down. Read docs/game-doc.md for the rest and don't build it twice.
- The game is called Beyond the Reef. Folder, repository and exe keep the old name.
- Sonnet builds, in one fresh chat, in its own git worktree, and only after Biscu has approved this
  prompt. One build at a time. Run only the affected test while fixing, and python tools/check.py
  once at the end (about 20 minutes, never inside a timeout).
- Update docs/ in the same pull request, and change old lines that the build makes wrong.
- The shared food budget named below is already gone; each place refills itself in 6 game hours.

---

PROMPT 1 OF 4: FISH ANYWHERE THERE IS WATER

GOAL
With a rod in hand you can fish from any shore. You see how good the water is from the life
in it: jumping fish, shadows, rings and bubbles. The more you fish a place, the quieter it
gets, until nothing moves. So survivors move along the coast.
Pillar: Challenge without hunger as a punishment. Plan: Claude Doc "Sea, beaches and
fishing plan", https://claude.ai/artifact/1GSmykUPgaSxAJybd1egNN

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4.8, GDScript, Compatibility
  renderer). Read docs/working-rules.md first, then docs/decisions.md.
- Start from the version that joins all builds of 25 December (campfire, sprint, night,
  skills part 1, flags, graves, planting, washing ashore, tree sizes). Ask the coordinator
  which branch that is. If it doesn't exist yet, stop and say so.
- While fixing, run only the tests you touch. Run the full check once, at the end.
- Biscu dislikes extra UI. Show things in the world with animation, not with text or icons.
- One branch, one draft pull request. Build only this prompt.
- The server decides every rule. Clients only show it.
- Numbers go in scripts/tune.gd with a short comment. They are starting guesses to test.
- Do NOT change SAVE_VERSION: a different number throws the whole island away. New fields
  get a default when an old save loads. If what is sent between server and players changes,
  raise PROTOCOL by one above the newest number.
- Write tests for the rules first. `python tools/check.py` must show PASS before you call
  anything done. Change an old test only when this prompt changes the rule it checks.
- Update docs/decisions.md and the other docs this touches.
- Only ever update D:\Monkey Island\build\MonkeyIsland.exe. Never make a second,
  separately named exe. ASK BISCU BEFORE REPLACING IT.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- Do not touch the online server or the public download.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu
  what you adapted. If a rule can't be built as written, ask; don't guess.
- When it is done, tell Biscu in a few plain lines what is new and give a list of things
  to test.

WHERE YOU CAN FISH
- With a fishing rod or hook rod selected, E fishes when water (sea, lake or river:
  IslandMap.is_water) lies within 100 units of you. Also from planks over water.
- The cast lands in the water up to 140 units from you: the way you aim if that is water,
  otherwise the nearest water. Store the landing point in act_target. The line and float
  are drawn to it.
- You may walk up to FISH_AREA (110) from where you cast, as now.
- Fishing comes last in find_target, except that with a rod in hand it still beats clay and
  moss on the bank, as now. Picking things up must not get harder.
- Only inside the border of sector 1.
- Time, action points (1 a cast), rod wear and XP stay exactly as they are.

BETTER ODDS
- FISH_CHANCE 0.50 becomes 0.65. LURE_CHANCE 0.65 becomes 0.80. SPEAR_FISH_CHANCE stays
  0.35: Biscu wants the spear to stay a raw tool. FISH_CHANCE_ADD 0.4 becomes 0.3, so Fishing 20 ends at 95%, not above 100%.
  The skill window shows the new numbers by itself: check it.

THE BITE (with a rod)
- See biting-float.gif in project files, folder sea-plan/. It works like Minecraft: the float
  stays on top of the water, twitches 1 to 3 times while a fish shadow nibbles, and then goes
  right under. Press E while it is under and the fish is yours.
- The server decides at the start of a cast whether a fish will bite (the chance above) and
  when: somewhere between 40% and 90% of the cast time. Landing it ends the cast at once.
- You have 1.5 s to press at Fishing 0, growing evenly to 2.5 s at Fishing 20. The server
  allows 0.3 s more, so that lag never costs a fish.
- Too late: the shadow swims off and the float pops up. Pressing during the twitches pulls the
  line in and the cast is over (E in the first second of a cast does nothing, so nobody does
  that by accident). No fish will bite: the float only twitches, then pops up at the end.
- Every one of those ends costs the normal 1 action point and gives the normal XP for an empty
  cast. Only a landed fish feeds the hidden circle.
- The float is drawn big enough to notice while you look around, with a ring at every twitch
  and a clear splash at the bite. No button picture, no bar, no text over it.
- The spear has no float and no bite: it works as now.
- Bots press in time 9 times out of 10.
- One number in tune.gd turns the pressing off (the fish then lands by itself), in case it
  gets tiring.

THE HIDDEN CIRCLE
- The server keeps S.fished: a list of circles {pos, count, time}. A landed fish adds 1 to
  the circle its cast landed in, a big fish adds 2, an empty cast adds nothing. No circle
  there: a new one starts at the landing point. In several circles: use and feed the one
  with the highest stage.
- Stages (tune.gd):
    stage            1     2     3     4     5
    fish landed      2     4     7    10    13    (13 is also the most a circle counts)
    radius         120   200   300   420   560    (a circle below stage 1 also has 120)
    chance times  0.90  0.75  0.55  0.30     0    (fresh water: 1, so 65% at Fishing 0)
    game hours to
    drop a stage     2     3     5     8    12
- Multiply the final bite chance (after level and lure) by the stage's number.
- Recovery is worked out from the time passed, only when a circle is needed: within a stage
  the count falls evenly, so it takes the listed hours to reach the stage below. Below
  stage 1 it falls as fast as in stage 1. A circle at 0 is removed. No circle is touched
  every step. Once a game day, sweep out circles that have fully recovered.
- Circles are saved. Leave them out of snapshot(). Players only get place, radius and stage
  of the circles within 1,500 units of them, when one of those changes. Never the count.
- At stage 5 nothing can be caught. The float lies dead still and is pulled back in after
  2 s. It costs no point and no rod wear. The same if it becomes stage 5 during a cast.
- No text about any of this. Remove the "Nothing bit." message too: the float shows it.
- Admin only: a switch "Show fished circles" in the F1 menu. The server sends the circles
  near that admin, about once a second, only while it is on.

LIFE IN THE WATER
- See living-water.gif and living-spot.gif in project files, folder sea-plan/ (example code:
  living-water-example.py). These are the look to match, drawn as pixel art.
- Ordinary water (sea, lake, rivers), per place of about 260 by 170 units; most water has no
  such place on screen, on average two or three are:
    stage            fresh  1  2  3  4  5
    fish shadows       5    4  3  2  1  0
    rings (each 5 s)   4    3  2  1  0  0
    jumps (each 5 s)   1    0  0  0  0  0
- A bubbling spot must look incredible next to that: boiling water, many bubbles, shadows
  circling in two rows, fish jumping:
    stage            fresh  1  2  3  4  5
    fish shadows      11    8  6  3  1  0
    bubbles           16   11  7  3  1  0
    jumps (each 5 s)   5    3  1  0  0  0
    boiling water     all  3/4 1/2 a little none none
- When a stage changes the life fades over a second or two. A landed fish makes one shadow
  dart off, so you see that you took it.
- Fish shadows avoid survivors in the water. Nothing is drawn on land or on bridges.
- Cheap to run: every player's game makes this up itself from the place, the clock and the
  stage, so all players see the same fish without anything being sent. One node, small
  pictures from one sheet, 10 steps a second, only what is on screen, at most 60 small
  pictures. Hidden when no water is near. Measure with tests/bench_perf.gd at a beach with a
  bubbling spot, before and after: at most 0.2 ms longer per frame.
- No seagulls here. They already mean that something washed ashore.

THE BUBBLING SPOTS THAT EXIST
- They stay where they are and still bubble. A cast that lands within 250 units of one has
  1.2 times the bite chance (never above 0.95), and its circle needs twice as many fish for
  every stage. The circle remembers this when it is made.
- The old spot pictures are replaced by the life above.

FOOD SUPPLY
- Fishing spots no longer hold stock. Coconuts, berries,
  chickens and crabs keep whatever numbers the newest version has. Old fish stock in a save
  is ignored. This is on purpose: Biscu wants food scarcity gone.

BOTS
- They keep fishing at the bubbling spots through the same rules. They leave a place when a
  cast says there are no fish.

TESTS
- Fishing works from a sea beach, a river bank, the lake and a plank bridge, and not
  inland or outside the border.
- Each stage starts at its number. Two survivors in one circle feed the same circle.
- Recovery gives the same result in one long wait and in many short ones.
- Moving 600 units away from an empty circle finds fresh water.
- Circles survive saving and loading. Players never get a circle's count.
- The chance is right at Fishing 0, 10 and 20, with lure and spear, at every stage.
- Two players see the same fish in the same place.
- The bite: pressing in time, too late, too early, in the first second, and with 250 ms lag.
  A changed player program can't find out from the server early whether a fish will bite.
- An old save loads.

THINGS FOR BISCU TO TEST
1. Fish from Crash Beach, the lake shore and a river bank.
2. Catch ten fish with the float. Is 1.5 s right? Is it still fun after thirty casts?
3. Keep fishing one place until it is empty. Can you see it getting tired, stage by stage?
4. Walk along the shore until the water is lively again. Is that distance right?
5. Find a bubbling spot. Does it look incredible? Is it worth walking to?
6. F1: show the circles and speed up time. Do they shrink and disappear?
7. Pick up something at the shore with the rod in hand. Does E still do what you expect?
