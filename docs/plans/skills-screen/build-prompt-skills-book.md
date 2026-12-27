# Build prompt: the skills book (K)

For one fresh **Sonnet 5.6** chat on Biscu's PC. Biscu loves the look (27 December 2026) and called the camp that grows "fantastic". It replaces `docs/plans/skills-prompt-5-skill-screen.md`. Start only when Biscu or the coordinator says go, on the newest experimental branch (ask the coordinator which one).

## Goal
K opens a homemade field journal in place of today's plain skills window: a Survival page whose painted camp gets one new thing every 2 Survival levels, and one page for each of the seven skills. Only the look and the texts of this window change. XP, levels, effects, saves and the network protocol stay as they are.

## The drawings are finished. Do not redraw, recolour or rescale them
Everything is in `art-lab/skills-book/` (branch `claude/skills-book-drawings`, merge it in if it isn't on your branch yet).
- `art/`: 54 pictures the game needs. Copy them to `art/ui/skills_book/`.
- `pages/`: how every page must look: `survival_01.png` to `survival_40.png` and one for each skill. They were put together from only the pictures in `art/` and the game's own letters, so the game can match them exactly.
- `source/export.py`, function `compose()`: **the exact layout**, every position and colour. Read it before you write anything. (`source/` also holds the scripts that draw the pictures. You don't need to run them.)

If a picture seems to be missing or wrong, stop and tell Biscu. Drawing is done in an Opus chat.

## How it fits the screen
- The book is 640 x 360 art pixels. One art pixel is 2 game units, so it fills the 1280 x 720 view. Centre it when the window is wider or taller. Use nearest-neighbour filtering and whole positions.
- Outside the wooden board `book_*.png` is see-through. Keep today's dark layer over the game behind it.
- Letters come from `scripts/pix.gd`. It draws at one size: add an optional scale (default 1, so nothing else changes). The book uses 1, 2, 3 and 4. In `compose()`, `k=2` means scale 2. `text()` there starts at the same top left corner as `Pix.draw`, always without the dark rim.
- Colours used (RGB): INK 59,47,47; CHAR 46,38,36; SEP 110,78,58; SOFT 122,100,80; RUST 166,64,40; GREEN 46,112,52.

## Pictures
| File | Use |
|---|---|
| `book_<tab>` | The whole empty book with that tab pulled out: `survival` and the seven skill ids. Rope, holes, stains and underlines are in it. Drawn at 0,0 |
| `camp_00` ... `camp_40` | The camp, drawn at 22,56. Number = Survival level rounded down to an even number |
| `painting_<skill>` | The skill's painting, drawn at 26,60 |
| `mark_<skill>` | Small picture in "What my hands know" |
| `ring_level_1`, `ring_level_2` | Red ring round a level of one or two digits |
| `ring_next_s/m/l` | Green ring round the next value, picked by the width of the text |
| `arrow_green`, `arrow_rust` | From today's value to the next one |
| `xp_line`, `xp_ink`, `xp_tip` | The XP stroke: the thin line, the ink cut off at your share, the green tip at its end |
| `row_line` | Thin line between two stats |

## Steps
1. **Rewrite `scripts/skill_tree.gd`** (keep the file name, `toggle()`, `visible` and `world`; `world.gd` uses them). The Survival page is the first page and the one that opens first.
2. **Tabs.** Clicking a tab opens its page. Each tab's click area is its drawn shape: Survival y 24 to 66, then seven of 33 high with 4 between them, starting at y 74, all from x 600 to 638. Up and Down (and the keys set for walking up and down) go through the pages. Esc, Tab, the skills key and a click outside the book close it, as today.
3. **Survival page.** Big level number, XP, "8 things each refill" with "9 at level 9" under it, "If I die I keep 30%" (`Sk.keep_share`), six bonuses from now to next, the seven skill levels. Clicking a skill's name opens its page.
4. **Skill pages.** All numbers come from `Sk.stats(xp, skill)` now, `Sk.stats(xp, skill, 1)` for the next level and `Sk.stats({}, skill)` for "first day". The layout takes 3, 4 or 5 stats (84, 66 or 53 apart). Defence shows the three stats the game has. Don't add a fourth just because an old mock-up had one.
5. **Fighting** has two XP bars, Melee and Ranged, each with its own level, stroke and line for today. The big number is the higher of the two.
6. **Today's XP line** under the stroke, from today's `_day_line()`: "Full XP for 1.4 more levels today", later "82% XP. Full again in 5 h 10 min". As now, only from level 5 on (`T.XP_DAY_FREE_LEVEL`). The bonus line "+30% XP for 12 min" is green, under it.
7. **Words.** The book is written by the survivor, so "my", not "your". Use the names and the short sentences in `compose()` and `D_`. Change `Sk.stats()` and `Sk.bonuses()` names only where nothing else reads them (search first); otherwise rename inside the window.
   Walking and hand work move by a quarter of a percent a level: show one decimal for those two (+1.8%), or now and next look the same.
8. **Never show what comes later.** No highest level, no "of 40", no empty places, no later camp pictures, no "Highest level". The only thing ahead is the next level's value and the next refill. At the last level the arrows, green values and XP stroke simply aren't there (see `survival_40.png`).
9. Load each camp picture when it is needed, not all 21 at start. Redraw only when something shown changed, not 60 times a second.

## Rules
- Nothing clean or straight: no rectangles, bars, frames or dots drawn by code. If something isn't in `art/`, leave it out.
- Everything must also read without colour (some friends are colorblind). The arrows and rings do that, so keep them.
- FOOD IS PLENTIFUL. Never limit it or write that it is scarce.
- Actions are quick. Don't add waiting, page-turn delays or animations.
- Test windows on Biscu's PC open on the FIRST monitor: `--screen 0`, never `--screen 1`. Write nothing to AppData.
- Work in your own git worktree and branch. Open a draft pull request into the branch you started from. Never merge it yourself.

## Check
- Write one small test that opens the window without a screen and checks: the camp picture for levels 0, 1, 2, 7, 39 and 40; a skill at level 0 and at its last level; Fighting with two bars; the tab clicks; no text wider than its page with four-digit XP.
- Take game screenshots of Survival at levels 1, 7 and 40, Fishing 9 and Fighting 5/2 at 1280 x 720, and one at 1920 x 1080. Compare them with `pages/`. Look at them yourself before you say it is done.
- While fixing, run only the affected test. Run `python tools/check.py` once at the end (about 20 minutes, never inside a timeout).
- Update `docs/skills-design.md` ("Press K to open the skill window") and `docs/game-doc.md` in the same pull request.
- Update ONLY the experimental exe in `D:\Monkey Island\experimental\`, for Windows AND Linux, and its WHAT-TO-TEST.txt. Leave `build\`, the server and the friends' zip alone. Never make a new, separately named exe.

## Tell Biscu what to test
1. Press K. Does the book open on Survival, and can you read everything?
2. Click every tab, then use Up and Down.
3. Gain 2 Survival levels: is there something new in the camp?
4. Use one skill a lot: does the line under the XP change?
5. Close it with K, Esc and a click next to the book.
