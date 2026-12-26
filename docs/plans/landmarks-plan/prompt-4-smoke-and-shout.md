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
- The campfire changes are in the game now.

---

# Part 4 of 4: smoke signal and shout

Model: Sonnet 5.6, medium effort. Status: waiting for Biscu's OK. Build after the campfire changes are in.

Add two ways to be found in Monkey Island (repo Biscu404/monkey-island, Godot 4.8). Read `docs/working-rules.md` first. Work on a new branch from the newest joined playtest version (draft PR 60, `claude/project-thread-ml5gy4`, or whatever newer joined version exists by then). Open a draft PR; do not merge.

**Goal.** Survivors who have never talked can find each other on purpose. Anyone can answer a call, friend or not.

## Smoke signal
1. With a leaf in your hand, E at a burning campfire says "Make a smoke signal". It uses the leaf, costs no action points, and works however the campfire's fuel works by then.
2. For 2 real minutes the fire gives thick white smoke in three slow puffs. The end time is stored on the fire. A second leaf starts the 2 minutes again; putting the fire out ends it.
3. Everyone within 28,000 units (all of sector 1 from a fire near its middle) sees it at the edge of their screen, in the fire's direction, like today's campfire smoke (`smoke_marks`, `_draw_smoke`). It is white, about three times as large, fainter the farther away it is, and in pixel blocks like the rest of the game. See the picture `landmarks-plan/smoke-and-shout.png`. Normal campfire smoke keeps its look and its 14,000 units.
4. It names nobody and shows no distance.

## Shout
5. C, when you are awake, standing and nobody next to you needs saving, is a shout: "Hey!" stands over your head and everyone within 2,500 units gets a mark at the edge of their screen, or on the spot if you are on their screen. Use the existing noise system (`T.NOISE`, a new kind `shout`, `per: maker`, `loud: true`, again after 4 seconds). It is free.
6. C keeps its two jobs of today, saving someone and calling for help while down, and they always come first.
7. A shout ends sneaking.

## Tests to add
- A leaf is used once; the signal ends after 2 minutes, when the fire is put out and when it burns out, and survives save and load.
- A player 25,000 units away gets the white smoke mark, one at 30,000 doesn't; normal smoke is unchanged.
- C next to a downed survivor with food in hand still saves them and doesn't shout. Two shouts within 4 seconds make one mark.
- The mark a listener gets off screen holds only a direction, never the spot or the name.

## Rules
- `python tools/check.py` must show PASS before you say it is done. Don't wrap it in an outer timeout.
- Only ever update `D:\Monkey Island\build\MonkeyIsland.exe`. Never a new name or a second exe. **Ask Biscu before replacing it**: he may be playing.
- Open test windows with `--screen 0` or without a window; his main monitor is screen 1.
- No bot runs, no server update and no change to the public download unless Biscu asks. This part raises `PROTOCOL`: tell Biscu that nobody can join his online server with the new exe until the server is updated too.
- Biscu has a base in his sector 1 save: test on a copy, never on the real one.
- Colours and drawing style: `docs/art-direction.md`. 1 art pixel = 2 world units.
- Update `docs/decisions.md` and `docs/combat.md` if C is described there.
- Finish with the list of things to test below, corrected to what was really built.

## Things to test (for Biscu)
1. Light a campfire and hold a leaf at it. Thick white smoke, for 2 minutes.
2. A friend far away: do they notice it, and can they tell it from normal campfire smoke?
3. Follow it. When you are close, shout with C. Do you find each other?
4. Does it feel risky to call, because anyone can come?
5. Knock a friend down and save them with C: that still works.
