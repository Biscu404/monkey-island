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

---

BUILD PROMPT 1: THE TWO-FLOOR TEST HOUSE

GOAL
One finished house with two floors on the small test island. Biscu walks in, climbs the stairs and stands
on the balcony, with a friend outside. Walls block sight and
windows open a moving view cone. The questions it answers: is a second floor clear and pleasant in our
top-down view, and does looking through windows feel good? Players can't build floors yet. That is a later prompt.

HOW TO WORK
- Model: Sonnet. Repo: https://github.com/Biscu404/monkey-island (Godot 4, GDScript, Compatibility).
  Read docs/working-rules.md and docs/islands.md first.
- Plan: https://claude.ai/artifact/8xRKs3fT9RrZTpL47V5eo5. Biscu chose the look: the
  cutaway. Copy it from the walkable mock-up in project file multi-floor-bases/window-house.html (open it in a
  browser and walk around). It has the sight rules in working code: lines(), sight() and seen().
- Start from the newest combined version: ask the coordinator which branch that is. The builds that run now
  must be joined first, because this touches world.gd and island_map.gd. Use your own git worktree.
  One branch, one draft pull request. Don't merge it.
- The host decides every rule. Clients use the same functions for their hints and their view.
- New rules go in a new file, scripts/floors.gd. In other files only add calls to it.
- Every number is a named dial in scripts/tune.gd with a short comment.
- Do NOT change SAVE_VERSION. New fields get a default when an old save loads. Raise PROTOCOL by one.
- Few steps, short chat: read only the parts of files you need, send long output to a file. While fixing,
  run only the affected test. At the end run python tools/check.py once: it must show PASS. No outer timeout.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- The only game file is D:\Monkey Island\build\MonkeyIsland.exe. Never make a second one, and ASK BISCU
  before you replace it. Don't touch the online server or the friend's zip.
- If the code has changed since this was written (it was read on main, version 0.9), keep the goal of the rule
  and tell Biscu what you adapted. If a rule can't be built as written, ask; don't guess.

THE HOUSE
- Part of the small test island's data (small_island.gd), on the open building ground near (3100, 2300),
  lined up with the wall squares (T.WALL_SIZE). Nobody can break, burn or change it.
- Ground floor, 9 x 5 squares. North is up. W wall, . floor, D open doorway, S stairs:
      W W W W W W W W W
      W . . . . . S . W
      W . . . . . S . W
      W . . . . . . . W
      W W D W W W W W W
- Upper floor, the same squares. The left 6 columns are a room, the rest is a balcony with a railing on its
  outer edges. O is the opening above the stairs, D the open doorway to the balcony:
      W W W W W W . . .
      W . . . . W O . .
      W . . . . W O . .
      W . . . . D . . .
      W W W W W W . . .
  You start the stairs from the south, inside the house. They end on the balcony, in its top row. From there you
  walk around the opening to the doorway.
- Windows, counted from the top left square (column, row, starting at 0). Ground floor: (4,0), (4,4), (5,4),
  (0,2), (8,2). Upper room: (2,0), (1,4), (3,4), (0,2). Nobody can walk through a window.
- Each window has wooden shutters. E next to it opens or closes them at once, from the inside only.
- The front door (2,4) is a doorway with a door that opens when somebody stands at it and closes behind them.
- Inside: a crafting table look and a chest look downstairs, a bed look and a sign look upstairs. They only
  block and look nice. They do nothing.

HOW FLOORS WORK IN THE CODE
- A position stays one Vector2. The upper floor is the same place plus Vector2(0, T.FLOOR_GAP), with
  FLOOR_GAP = 200000. Helpers: Floors.of(pos), Floors.ground(pos) (the real place), Floors.at(pos, floor).
- Why: the game measures distance everywhere. This way reach, hits, stealing and picking up stay apart
  between floors by themselves. This idea is not tested yet. If it causes more trouble than it saves, stop
  and tell Biscu before you change the approach.
- Walking: on the upper floor you can stand only on squares that have a floor there. Ask Floors before
  inside(), natural_ground(), is_water(), decor and the border: the far numbers look like open sea to them.
  Nobody upstairs may count as wet, swimming, in grass or under leaves.
- You stop at every edge. No falling and no jumping down.
- Client gliding (disp) and the camera must jump with the floor change, never slide 200000 units.
- A survivor saved upstairs whose floor is gone on loading stands on the ground at the same place.

STAIRS
- The two S squares belong to the ground floor. You enter them only from the south, and their sides block.
- Walking north over their top edge puts you on the upper floor, on the square north of them. Walking south
  from there puts you back on the stairs. No key, no pause. The other sides of the opening are blocked.
- On the stairs you are drawn higher bit by bit, from 0 to one floor. Nothing jumps on the screen when the
  floor changes. Two people must be able to use the stairs right after each other without getting stuck.

DRAWING
- One floor is 24 art pixels (T.FLOOR_RISE = 48 units) higher on the screen: draw the upper floor at its
  real place minus FLOOR_RISE. The mouse on the upper floor uses the same shift the other way.
- You are outside: the whole house with its roof. You are on the ground floor inside: no roof and no upper
  floor, and the front wall is cut low. You are upstairs: the upper floor covers the rooms below, no roof,
  the front wall of the upper room is cut low.
  On the balcony the room keeps its roof; in the room it is gone.
- Changes fade in about 0.15 seconds. Each player sees their own view.
- When you are behind the house and it covers you, it fades like a tree crown, for you only. Another
  person hidden behind it stays hidden.
- Sort people, walls and furniture within each floor as today; the upper floor comes after the ground floor.
- Draw the house as a few batches or a ready picture per floor, not one call per square per frame.
- Art: use log_wall.png, plank_floor.png and the other pictures that exist. Draw only what is missing (roof,
  stairs, railing, bed) in the muted style, 1 art pixel is 2 units, with the scripts in tools/. It is
  placeholder art. List it in docs/art-list.md.

SEEING AND HEARING
- Nobody sees through a wall. An open window or an open door is a gap in it. Closed shutters and a closed door
  block like a wall. Trees, plants and furniture don't block.
- What you see is one shape around you, worked out from where you stand. So the view through a window is a cone:
  wide when you are close, narrow when you are far, and it turns as you walk. Draw it from the wall ends
  (https://www.redblobgames.com/articles/visibility/). A wall blocks along its middle line, not its full
  thickness, and every opening counts as 5 art pixels (10 units) wider on each side than it looks. Biscu wanted
  the cones a bit wider: keep this width, as a dial.
- What is outside that shape gets dark: strong when you are in a room (about 0.8), medium on the balcony
  (about 0.4), light when you are outside (about 0.2). Dials. The edge is a little soft. Ground, trees and
  water stay faintly visible in the dark.
- People, their names, bubbles and health, animals, bodies and items on the ground are not drawn at all outside
  the shape. They fade in and out in about 0.15 seconds. You can't point at them or use them.
- The sight of a floor uses the walls of that floor. From upstairs or the balcony you look down at the ground, so
  only the walls of the upper floor block. Between two people on different floors, use the walls of the
  higher one. Somebody on the ground floor under a floor square and somebody upstairs never see each other.
- It works both ways: if you see somebody, they can see you. Within about 3 squares of an open window or the open
  door you can look in from outside: the part of the room that you see is drawn over the front wall.
- At night, the light of the lamp inside falls out through open windows as cones, with the same function. Light
  is not endless: it gets dimmer step by step from the lamp and is gone at its reach (210 art pixels, a dial), with
  no hard edge. The same goes for campfires.
- At night, people are as clear as the light on them. In the dark they are a faint shape, and their name fades out
  before the shape does. Bubbles and health fade with the name. Use one function for the light at a place.
  The mock-up has it as lightAt(). If the night build is not in yet, leave the two night rules out.
- Put this in a new file, scripts/sight.gd, that takes any list of walls and gaps. The later prompt "walls hide
  what is behind them" (items prompt 2) must be able to use it for player-built walls. For now only the test
  house uses it. Ask it from _hidden_from_me, so there is one answer.
- Work the shape out again only when you moved, or a door or shutter changed. No walls near: no cost.
- Clients still receive people that they can't see, as they do under leaves today. Write that in the docs.
- Between floors, sounds and speech use the real places, with the range times 0.6 (a dial).

WHAT STAYS OUT
- No building upstairs or inside the house: the outline says "You can't build here yet."
- No hits, throwing or grabbing between floors, also not at the stairs. Animals and bots stay on the ground:
  the walls stop them and bots never plan a way through the house.
- No breaking, climbing or throwing through windows yet, and no window that players can build.
- No gate, no third floor, no support rules, no new prices, no lights.

TESTS (new file tests/floor_checks.gd, run by selftest.gd)
- Walk in, up, over the balcony, back down and out, from every side. No step leaves the floors.
- Every upper edge and every side of the opening stops you, also with a dash or sprint if they are in.
- A survivor upstairs right above another one: no hit, no stealing, no picking up, no E target.
- Seeing is the same both ways for: outside and balcony, outside and upper room, downstairs and upstairs,
  outside and downstairs through the doorway.
- A window hides and shows: a person in the cone is seen, one step out of it is not. The same with the shutters
  closed: never. A corner where two walls meet doesn't leak.
- Drop an item upstairs: it stays there and can be picked up there. The same for dying upstairs.
- Save and load upstairs. Load without the house: on the ground, alive.
- A client that asks for something on the other floor is refused by the host.
- Speed with tests/bench_perf.gd: at most 3% slower than before on sector 1, where there is no house.

THINGS FOR BISCU TO TEST (put this in your last message; host the "Small test island", the house is east of the start)
1. Walk in through the door. Is it clear at once that you are inside?
2. Go up and down the stairs five times quickly. Smooth, or does your eye lose you?
3. Stand upstairs. Do you always know which floor you are on?
4. Stand on the balcony with a friend walking around outside. Do you both see each other?
5. Let your friend go inside while you wait outside. You must not see them.
6. Walk behind the house. Does the fading feel right?
7. Walk along a window while your friend walks outside. Does the view turn the way you expect?
8. Close the shutters with E. Do you feel safe, or locked in?
9. Look in through a window from outside. Is it fun or unfair?
10. At night, let your friend walk away from a lit window. Do they fade into the dark the way you want?
11. Is the dark part too dark, too light or right?
12. The big one: would you want to live in it?
