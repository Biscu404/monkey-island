HISTORY, 25 December 2026: BUILT, experimental version (0.10). Don't build from this file. Its numbers and rules may be out of date; food is plentiful now (no scarcity, no supply formula).

---

PROMPT 2 OF 3: GRAVES YOU CAN DRAW ON

GOAL
Bury a dead survivor, put a wooden marker on the grave and draw on it. Everyone who walks
past sees the drawing. People can find the story of someone they never met.
Plan and pictures: Claude Doc "Flags and graves plan" and project files flags-and-graves/
(5-grave-new-look.png and 6-grave-falls.gif, drawn by grave_art.py: example art, not game code).

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4.8, GDScript, Compatibility
  renderer). Read docs/working-rules.md first, then docs/decisions.md.
- Start from the newest combined version: ask the coordinator which branch that is. Use your
  own git worktree on Biscu's PC. Merge the newest version again before you finish.
- Needs prompt 1 (your own flag), which built how drawings show in the world. Reuse it.
- Needs the digging stick, from part 4 of the plan "More items to play with"
  (https://claude.ai/artifact/3BDueWTMCpRJeyMMcnmWPt). That part comes first. Use its item and
  its digs. Do not make a second digging tool. If it isn't in the game yet, stop and say so.
- One branch, one draft pull request. Build only this prompt.
- The server decides every rule. Clients only show it.
- Numbers go in scripts/tune.gd with a short comment. They are starting guesses to test.
- Do NOT change SAVE_VERSION: a different number throws the whole island away. New fields get
  a default when an old save loads. If what is sent changes, raise PROTOCOL by one above the
  newest number.
- Write tests for the rules first. `python tools/check.py` must show PASS before you call
  anything done. Never wrap it in a time limit.
- Update docs/decisions.md and the other docs this touches.
- Only ever update D:\Monkey Island\build\MonkeyIsland.exe. Never make a second, separately
  named exe. ASK BISCU BEFORE REPLACING IT.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- Do not touch the online server or the public download. Do not merge.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu
  what you adapted. If a rule can't be built as written, ask; don't guess.
- When it is done, tell Biscu in a few plain lines what is new, with a list of things to test.

BURYING
- This is the burying step of friendly play part 3 (Claude Doc "Prompt 2: friendly play and
  alliances"). If that part is already built, keep it and only add the marker. If not, build
  just this, and leave the uneasy feeling near bodies to friendly play.
- E takes hold of a dead body and drags it at 50% speed, E again lets go.
- Burying needs the digging stick in your hand: hold E for 3 s next to the body, on grass or
  sand. It uses 1 dig and no action points. Being hit stops it. Without the stick the hint
  says "You need a digging stick to bury someone." (This replaces the 15 s by hand in friendly
  play and "bury a body faster" in the items plan.)
- Not on rock, water, planks or within 40 units of another grave.
- The body leaves S.corpses and a small mound takes its place. Nothing is inside a grave, so
  there is nothing to dig up or steal: items already dropped when the survivor died.
- Test dummies leave no graves. Bots do.

THE MARKER
- New build "grave_marker" on the wheel, Camp group: 1 plank, 1 branch, no action points. It
  can only go on a mound without a marker, and snaps to it.
- Canvas: 32 x 30 pixels, one pixel = one world unit, shown on the board at that size. The top
  is rounded. Pixels outside the board can't be drawn on. Stored under "grave:<id>".
- E: with a dipped pen you draw, otherwise you look. Anyone may, as on a sign. The screen
  shows the board and under it, small, the name and how long that survivor lived ("Maya, 9
  days"). That line can't be changed. In the world only the drawing shows.
- To know the days, remember when a survivor arrives. For survivors from an old save the line
  shows only the name.
- 1 resin seals the drawing, as on flags. This is resin itself. Glue (items plan) mends, sticks
  and traps, and does not seal drawings.
- The marker can be broken like a sign, loudly, and gives back half. The mound stays and can
  get a new marker. The old drawing is gone.

HOW LONG THEY STAY
- A mound without a marker sinks away after 5 game days, without an animation.
- A marked grave stays 25 game days after somebody last opened it. Opening it is the visit:
  nothing to press, no message. In the last 5 days the board leans and moss grows on it, so
  people can see that it is being forgotten. A visit sets it straight.
- At most 80 marked graves on the island. Above that, the longest unvisited one goes.

HOW A GRAVE ENDS: THE ANIMATION
- See 6-grave-falls.gif. About 4 seconds in total:
    1. 2 s: the leaning board rocks from side to side around its foot, a little further each
       time (from about 2 to 13 degrees), with a tiny pause upright at the end.
    2. 0.4 s: it tips forward over the grave, slowly at first, then fast. Halfway you see its
       thin top edge. It lands flat on the mound with one small bounce.
    3. 1.3 s: a ring of round dust puffs in earth colours rolls outwards, grows, and breaks up
       into single pixels. The mound and the board disappear while the dust covers them.
    4. Only grass or sand is left.
- The drawing stays on the board while it falls.
- So that people really get to see it: when the time is up, the grave waits and falls the
  moment an awake survivor has it on screen. If nobody comes within 5 more game days, it goes
  quietly.
- The server decides when it falls and sends ONE event with the grave's id and the start time.
  Each client plays the animation itself from that. Nothing is sent per frame. Somebody who
  arrives halfway sees the rest. The grave can't be opened, drawn on or broken while it falls.
- A marker that somebody breaks does not use this animation. It breaks like a sign.
- Draw it in code from the board's own picture (turned, then squeezed in height) and one small
  sheet of dust puffs. Move in whole units, so the pixels stay crisp.

SENDING
- Graves are a list of their own (S.graves), not in the 20 times a second updates. Send the
  list when someone joins and one grave when it changes. Drawings travel exactly as in
  prompt 1.

ART (Biscu's review of the first pictures; match 5-grave-new-look.png)
- The board stands IN the earth: its lowest 12 units are under the mound, and an uneven little
  heap of earth covers the front of its foot. No gap, no visible post.
- The board must not look pasted on. It uses the same 2-unit art pixels as the mound, with the
  wood colours of the sign and the chest (light c8a768, middle a07949, shadow 845e3a, outline
  3a281c). Light comes from the upper left: a lit left edge on each of its three planks, a dark
  right side, darker towards the ground.
- It throws a soft shadow on the mound to the right, and the mound throws one on the grass.
- The drawing lies in the wood: ink at about 88%, so the grain shows through, and no ink on the
  outline.
- Files: mound, heap in front, board, mossy board, dust puffs. Small muted pixel art as named
  image files in the style of art/builds, added to docs/art-list.md.
- Replace the small grave stone next to a dead body, so a gravestone only means a grave.
- Take a screenshot next to a chest and a sign, and compare before you call the art done.

ADMIN
- "Clear nearest drawing" also works on graves. F1: "Place a body", "Place a marked grave",
  "Make nearest grave 20 days older", "Let nearest grave fall now".

TESTS
- Drag, bury, stop halfway, get hit, bury in a forbidden place, two people on one body, the
  carrier leaving the game.
- A marker only on a free mound. Drawing, seal, name and days survive save and load. An old
  save loads.
- Without the digging stick nothing is buried. With it, exactly 1 dig is used.
- Ages: 5 days without a marker, 25 with one, a visit resets it, the 81st grave removes the
  right one, and its picture leaves the save.
- The fall is one event, waits for a survivor to be near, plays once, and the grave and its
  picture are gone afterwards. Saving and loading in the middle of it leaves no broken grave.
- snapshot() contains no graves and no pictures.

THINGS FOR BISCU TO TEST
1. F1: place a body, drag it somewhere nice and bury it. Do 3 seconds and
   the digging stick feel right?
2. Put a marker on it and draw. Can you read it while walking past?
3. Look at it without a pen. Do you see the name and the days?
4. Make it 20 days older. Does it look forgotten? Open it and check that it stands straight.
5. Break a marker. Is it loud enough, and does it feel wrong in a good way?
6. Let a grave fall. Is the wobble cute, and is the dust too much or too little?
7. Does the board look like it stands in the ground, next to a chest and a sign?
8. With a friend: let one die for real and hold a funeral.
