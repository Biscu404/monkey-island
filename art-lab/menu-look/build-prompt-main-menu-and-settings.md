# Build prompt: the new main menu and the new settings window

**Status:** look decided by Biscu on 25 December: beach by day, campfire by night, hanging planks on both. APPROVED by Biscu on 25 December, 18:32 UTC.

Game: Beyond the Reef (repo Biscu404/monkey-island, Godot 4.8, Compatibility). Runs in a **fresh Sonnet 5.6 chat** on his PC. Build this, hand it over, stop. It must fit in one evening: if it gets tight, finish in the order below and say what is left.

**Goal:** the first thing a player sees looks as good as the game. Looks only: no game rules, no network messages, no saves, no `PROTOCOL` change.

## Before you start
- Read `docs/working-rules.md` first, then only the parts of files named here.
- Start from the newest experimental branch: the cuttable palms build (draft PR 89), with draft PR 88 merged in if it isn't already. If the palms aren't finished, stop and say so. Own branch, draft PR against the branch you started from.
- Pictures and art, in the project files under `menu-look/`:
  - `day-hanging.png` and `night-hanging.png` (main menu), `settings-screen.png`, `settings-controls.png`, `friend.png`: how it must look, at 1920x1080.
  - `title/`: art ready to use. `beach_4_frames.png` (640x360, four frames under each other, the surf moves), `night.png` (the campfire clearing, fire out), `logo.png`, `logo_night.png`, five palms, `layout.json` (every position, in art pixels: 1 art pixel = 2 units of the 1280x720 screen).
  - `art/`: the Python that painted it, for exact colours and sizes. Don't add it to the game.
- **Don't draw new art.** Everything else already exists: `drift.png`, `drift_hot.png`, `rope.png`, `tab.png`, `tab_on.png`, `paper.png`, `wood_frame.png` in `art/ui/`, the crab sheet, `art/builds/campfire_lit.png` and `fire_big.png` (as the Esc menu uses it), `spark.png`, `art/things/gull_up.png` and `gull_shadow.png`, `art/survivor/down.png`. Copy `title/` to `art/title/`.
- Code: `scripts/main.gd` (`_build_menu`, `_fit_menu`, `_open_options`, `_start`, `_on_leave`), `scripts/settings_window.gd`, `scripts/ui_theme.gd`, `scripts/pause_menu.gd` (it already draws hanging planks with pixel letters: share that code, don't copy it), `scripts/pix.gd`, `scripts/ui_scale.gd`, `lang/game.csv`, `tests/settings_checks.gd`.

## 1. Main menu: new file `scripts/title_menu.gd`
- `main.gd` keeps the starting, joining, hosting and command line. The new file only draws the menu and sends signals.
- The picture fills the window, whole art pixels at 1280x720, 1920x1080 and 2560x1440. On other shapes it covers the window and is cut at the sides, never stretched. The buttons always stay fully visible.
- Buttons are real Godot buttons, 44 units high or more. Tab, arrows and Enter work. The mouse lights a plank up.
- From top to bottom: logo, "Your name" on paper, then four equal planks hanging on two ropes that come from behind the logo: **Wake up on the island** (picked first), **Practise alone**, **Settings**, **Leave**. Under them the small line "Play with a friend on this PC". Version bottom left. The same buttons, code and sizes on both pictures; by day in the middle, at night on the left (`layout.json`).
- "Wake up on the island" does exactly what Play does on the branch you start from. Whether that is the online server or an own island is decided at the release, not here: keep it in one clearly named place.
- "Leave" closes the game.
- Keep the experimental note, but as a small line beside the version. **Remove "Your plane went down. Food and water are scarce."** Food is plentiful in this game. No replacement line.
- Every message of today's `status` label (server not set up, can't connect, name missing, port busy, kicked back to the menu) appears on a strip of paper between the logo and the name. It wraps, and it never covers a button.
- The name keeps its 16 letter limit, is remembered as today, and Enter in the name field starts. Letters the pixel font doesn't have must still show: use the normal font for the name field, in ink on paper.
- **Day or night:** the beach when it is light on the island, the campfire when it is dark there (`Night.darkness` 0.5 or more: the night plus the darkest part of sunset and sunrise, about 25 of every 100 minutes).
  - The menu isn't on an island yet, so it works this out. While you play, remember `S.sky`, the real time and whether that island keeps running without you, in `user://settings.cfg` (own section, saved when you leave or close, never touching name and key). In the menu: an online island = remembered sky + the real time that has passed; your own island stands still while it is closed = the remembered sky as it is.
  - Never played, or no readable value: the beach. After a server restart it can be wrong until you join once; that is fine. Don't ask the server and don't change the network.
  - Coming back from the island shows the right picture at once. If it turns while the menu is open, fade over about 1 second; typed text and the picked button stay. With *Calm effects* on it switches without a fade.
  - Put the choice in one small function that takes sky and seconds and gives "day" or "night", so it can be tested. A command line flag `--menu day|night` forces one, for screenshots and for Biscu.
- **Movement, day:** surf frames about 3 per second, going 0, 1, 2, 3; crabs take a few steps now and then; the gulls glide slowly across with their shadow; the palm crowns move one art pixel in the wind. **Night:** the flames flicker with the Esc menu's fire, a few sparks rise, fireflies blink here and there. With *Calm effects* on, only the surf or the flames move, slowly. Nothing on the menu runs or draws while you are on the island.
- No sound.

## 2. "Play with a friend on this PC"
- One paper page (`friend.png`) with today's options: mode, points refill, first start, island, **Host this island**, friend's address, **Join**, **Back**. Same choices, same defaults, same saved values as now. Refill is grey in real time mode, as now. Esc goes back.

## 3. Settings window
- Same settings, same tabs, same rules: nothing changes until **Apply**; leaving drops what wasn't applied. `pick`, `apply`, `pending` and changing a key keep working as they do now. This is a new look, not new behaviour.
- Tabs hang left as planks on ropes, the picked one light and moved out a little. **Back** is a plank under them.
- Each setting has its name and one short grey line under it. On/off is a switch with the word beside it. More than two values is one box with `<` and `>`; it stops at both ends; a value that isn't possible now (text size too big for this window) is skipped and the reason shown at the bottom. Hold or press on/off (guard, sprint) is a box too.
- A setting you changed but didn't apply lights up in yellow. Bottom right: "2 changes" and Apply with a gold rim. Nothing changed: Apply grey, no text.
- Controls: groups with a thin line, keys as dark key caps, the waiting key gold. **All** keys of `keys.gd` are in it, plus the "always the same" lines, so it scrolls. Shorten long key texts in `lang/game.csv` so they fit on one line, but keep the meaning.
- Pixel letters everywhere in this window. If a text has a letter the pixel font lacks, use the normal font for that text.
- From the main menu the beach or the clearing is behind it, darker. From the Esc menu your own island at dusk, as now.
- At text size 125% and 150%, and in a 1280x720 window, nothing is cut off or overlaps. If it doesn't fit, scroll inside the paper.
- No setting may give an advantage (no brightness, no camera distance), and no sound tab yet.
- All new text through `Lang.t()` in `lang/game.csv`.

## 4. Check
- Test windows open on `--screen 0`, never on his main monitor.
- Update `tests/settings_checks.gd` where the buttons changed, and add: a choice waits for Apply; the box stops at both ends; the friend page saves mode, refill and start as before; an empty name shows its message; day or night for a running island, a closed island, nothing remembered and a broken value; name and key survive; closing settings returns to the main menu with the right button picked.
- Look at your own screenshots next to the pictures at 1280x720, 1920x1080 and once at 150% text size: main menu by day and by night, a long status message, friend page, all four settings tabs, settings from the Esc menu.
- While fixing run only the settings checks. Run `python tools/check.py` once at the end, output to a file, no timeout.

## 5. Hand over
- Update the docs in the same pull request (`docs/decisions.md`, `PLAY.md`, `docs/art-list.md`).
- Export to the **experimental exe only**. Don't touch `main`, `build\`, the zip or the server. No new, separately named exe.
- Give him the pull request link and this test list:
  1. Start the game: does the picture look right on your main monitor, in a window and in full screen?
  2. Type a name, press Enter: you wake up on the island. Come back: the name is still there.
  3. Settings: change two things, press Back without Apply: nothing changed. Again with Apply: both changed.
  4. Change a key, then set all keys back to normal.
  5. Open settings from the Esc menu: your island is behind it.
  6. Text size 150%: is everything readable and nothing cut off?
  7. Play with a friend: host in one window, join in a second one.
  8. Calm effects on: only the sea, or the fire, still moves.
  9. Press F1 on your own island, make it night, go back to the menu: the campfire is there. Make it day and go back: the beach.
