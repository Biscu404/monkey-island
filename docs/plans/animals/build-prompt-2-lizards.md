BUILD PROMPT: LIZARDS (version 2, FINAL, 26 December 2026)
APPROVED by Biscu, 26 December 18:21 UTC. One fresh Sonnet chat, one build. Runs after: XP at death, eleven areas PART A, three hills, colorblind help.
It starts from the newest experimental branch, which then holds all four. The live crabs and the berries are NOT built yet.

GOAL
A small animal that makes stones feel alive. It lies in the sun, does push-ups, and is gone under a rock when you walk up. Creep up and you catch it.
Grab too hastily and you hold only a wriggling tail. A living lizard in your stash eats the flies, so your food lasts longer.

DECIDED BY BISCU
All FOUR colours go in: "you can add them all, maybe in different areas, maybe some of the colors in the same areas, and there's like a random chance
for them to spawn, but they're amazing." He loves all the lizard's animations: change no frame and no timing.
Wants lizards, with a cute animation and all the animations the other animals have. Loves animals and wants many. Food is plentiful: never limit it.
Actions are quick. Every item needs a use. No animals in Broken Wood.
EVERYTHING ELSE HERE IS CLAUDE'S PROPOSAL; numbers are first guesses.

STANDING RULES
- Read docs/working-rules.md and docs/decisions.md, then scripts/animals.gd, scripts/chickens.gd and the "Animals" block of scripts/tune.gd. Start from the newest
  experimental branch (ask the coordinator). Own git worktree, one branch, one draft pull request into that branch, never merged by you. Test windows on --screen 0.
- Update ONLY the experimental version in D:\Monkey Island\experimental\, for Windows AND Linux (one step exports both), and its WHAT-TO-TEST.txt.
  Never a new exe name. Leave build\, server and zip alone. If the game is running, ask Biscu to close it.
- The host decides everything, clients draw and ask. Raise PROTOCOL by one. Don't change SAVE_VERSION; old saves must load (init_homes fills in new homes).
- New rules go in a new scripts/lizards.gd. All numbers in one block in tune.gd.
- While fixing run only the affected test; python tools/check.py once at the end. Update docs/ in the same pull request.
- If the code has changed, keep the goal of a rule and say what you adapted. Build only this prompt.

THE ART (finished, on Biscu's PC: D:\Monkey Island\art-lab\animals\lizard-turtle\lizard-opus\, read files.md there first if it exists)
Four colours: grey (light grey, blue tail), sand (pale sand, dark bands), blue (sea blue, pale stripe), slate (dark slate, lime throat). Each has a sheet with tail and
one without. Page: https://claude.ai/artifact/XuxLtS6jjmKNFVT2hJkQd6. Copy them to art/animals/ as lizard_<colour>.png and lizard_<colour>_notail.png with
their .json. Items: one picture of the lizard and one of the tail per colour, in art/items/. If an item picture is missing, cut it from the idle frame or from
the tail in the shed row and say so. Don't use the older brown lizard one folder up.

1. WHERE, AND WHICH COLOUR
- 16 homes of 3 lizards. Plan points (times MAP_SCALE, settled with near_walkable; checked against area-map.png), and the chance of each colour in percent:

  area             homes at                                              grey  sand  blue  slate
  Boulder Fields   (5400,11600) (6100,11100) (5400,12400) (5250,12050)    60     0     5    35
  Gold Plains      (10100,12700) (9900,13300)                             15    75     0    10
  Crab Rocks       (2900,14300) (4300,14100)                               0    30    40    30
  White Sands      (2600,11800) (4100,11700)                               0    70    30     0
  Palm Coast       (7600,14400)                                            0    45    55     0
  Lakeside         (11300,10000)                                          30     0    60    10
  Berry Meadow     (7700,10700)                                           50    20    30     0
  Old Forest       (6700,12700)                                           20     0     0    80
  Pale Wood        (6700,9100)                                            70     0     0    30
  The Pines        (11700,13500)                                          30     0     0    70
  Broken Wood      none, ever

  So every area has a usual colour and a rarer one, and blue is the rarest of all, about 1 in 5. The table stands in tune.gd, each row adds up to 100.
- The colour is rolled by the host when a lizard appears, from the row of map.area_at(home), and rolled again when a caught or killed one is replaced. It is saved
  as "look" in the lizard's own entry and never changes: not when it loses its tail, is carried, stashed, dropped, robbed or loaded. A missing "look" counts as grey.
- Colour is only for looks. All four act the same, cook the same and guard food the same. Every tail works for the lure.
- Each home picks up to 3 real stones or rocks within 300 units as its sunny stones: in the open, not under a leaf roof, not on a hill's cliff or slope, and in
  the same area. None there: move the home to the nearest such stone in its area. No stone in the whole area: a lying trunk or a stump will do.
- Uses the normal home code (awake within HOME_WAKE). A caught or killed one is back after half an island day.

2. HOW IT LIVES
- By day it lies beside or on its stone and now and then does pushups, tail_curl or yawn (IDLE_EXTRAS). Sometimes it walks 40 to 80 units and snaps a fly (eat).
- At night it sleeps under the stone and is not drawn.
- Startled it runs at 260 to the nearest of its stones and hides. Out again after 6 quiet seconds, snout first.
- What startles it: somebody awake who WALKS within 110 or sprints within 200. Standing still or crouching never does.
- IT MUST NOT GIVE AWAY HIDDEN PLAYERS. Somebody in tall grass or under leaves (same places as grass.covers and under_canopy) startles it only within 40.
  A test must show this.
- No bait and no snares for lizards.

3. CATCHING (E, empty hand, within 40)
- Crouched: 0.6 seconds, no action points, then you hold a "lizard". While the hand is over it, it keeps still.
- Not crouched: at once, but you only get its tail. It sheds it (shed row), runs off and hides. You get the item "lizard_tail". Message once: "Only the tail! Creep up next time."
- A lizard without a tail uses lizard_notail.png for 1 island day, then the tail is back. Without a tail it can still be caught by creeping. Grabbing it standing: it
  just runs.
- A hit (swing or throw): with tail = it loses the tail and runs. Without = it dies: dead picture for 20 seconds and 1 "meat" on the ground.

4. THE LIZARD IN YOUR HAND
- Item "lizard" with its "look" and whether it has a tail, one slot, never rots. Drawn alive in the hand with the held row, seen by everybody. It never escapes by itself.
- On the ground it is never an item. However it lands there it becomes a loose lizard: S.loose with "kind": "lizard" and its "look". Today
  S.loose holds only chickens and its entries have no kind: no kind = chicken (old saves). Go through every place that reads S.loose (animals.gd, chickens.gd, view()) so a
  lizard is never treated, herded, penned or drawn as a chicken. The live crabs will use the same list later. Do this in one place, where items land on the ground. It runs to the
  nearest stone within 1,500 and hides, otherwise away from people. Anyone may catch it. Nobody awake within 900 for 60 seconds: gone. At most 20 loose.
- Over a burning campfire it cooks into "cooked_meat".

5. THE LIZARD IN YOUR STASH (its main use)
- Put into a stash or chest it stays there and eats flies: everything in it that rots lasts twice as long. One is enough, a second does nothing more.
- Build it like this, so nothing rots suddenly when it is taken out: in _spoil(), for each stash holding a lizard, move "born" of every rotting item forward by half
  the world time that passed since the last call. Never past now.
- It needs no food or water. It can share a stash with a guard crab, but each takes one place. A lizard is no guard: it pinches nobody.
- Its picture in the stash blinks and yawns now and then. Line: "Eats the flies. Food here keeps twice as long."
- Anybody who opens the stash can take it, like anything else.

6. THE TAIL
- Item "lizard_tail" with the lizard's "look", rots after 1 island day. It wriggles on the ground for 6 seconds (move the picture, no new frames), then lies still.
- Use: a new way to make the existing rod lure: fishing_rod + lizard_tail gives the same lure as with a white feather.

7. EVERYWHERE AN ITEM IS LISTED
ITEMS, ITEM_USE (short), COOKS_INTO, pictures, lang/, docs/materials-and-recipes.md, docs/art-list.md, docs/decisions.md, F1 give menu, test island. F1 buttons: 5 lizards here,
one of each colour, make them lose their tails, startle all.

NOT IN THIS BUILD
Taming, names, breeding, lizard sounds, poison, abilities per colour, looks for other animals (Biscu wants those later), turtles.

TESTS MUST COVER
Creeping catches a whole one, standing gives only a tail; a tail grows back; two people grabbing the same one in the same step; a hidden player at 41 to 220 units never
startles one; food in a stash with a lizard lasts twice as long, and taking it out never makes food rot at once; two lizards don't give four times; every way to reach the ground
makes one loose lizard and no item; the lure from a tail; no home in Broken Wood; 1,000 rolls per area give only the colours of its row, roughly
in its shares; the colour survives hand, stash, giving, dropping, robbery, death of the carrier, saving and loading; a loose lizard is never a chicken; saving and loading with lizards in a hand, stash and loose; old saves.

LIST FOR BISCU TO TEST (add how to reach each place with the admin teleport)
1. Walk to the Boulder Fields. Do you notice the lizards without looking for them?
2. Walk up to one, then creep up to one. Is the difference clear?
3. Grab one standing. Is the tail funny or annoying?
4. Watch one for a minute. Which cute move do you like best?
5. Put one in your stash with raw meat. Do you see why it is useful?
6. Drop one on grass far from stones.
7. Walk from the Boulder Fields to the White Sands. Do the colours change with the place? Did you find a blue one?
