Less XP for spamming one skill, plus a hidden record of it

GOAL
Each real day, a player gets full XP in a skill until they have gained 3 levels in it that day. After that, the XP from that skill sinks slowly, down to 65% three levels later. The next real day it starts again at full XP. The first 5 levels of a skill are always full and don't count. The player can see it. This replaces "the first 250 XP a day count fully, then 80%". The host also writes a small record, so we can see later whether these numbers are right.

HOW TO WORK
- Beyond the Reef (repo Biscu404/monkey-island, folder D:\Monkey Island, Godot 4.8, GDScript). Run on Sonnet 5.6, one fresh chat, one branch, one draft pull request. Read docs/working-rules.md, and only the parts of the code named below.
- BASE: the newest finished experimental branch. On 26 Dec that was draft PR 92 (on PR 90); use a newer one if there is one. If a build is still running, stop and say so. Aim the pull request at that branch, use your own git worktree, don't merge.
- The host decides everything; clients only draw. Every number is a first guess and goes in scripts/tune.gd as a named dial.
- Don't change SAVE_VERSION; old saves must load. Raise PROTOCOL by one (what `p.var` holds changes shape).
- Write the tests first, in tests/skill_checks.gd. While working, run only that file's checks. Run `python tools/check.py` once, at the end, not inside a timeout, and show PASS. Never skip a test.
- Test windows: without a window or with --screen 0, never on Biscu's main monitor.
- When the check passes, re-export the experimental exe the last build used, in D:\Monkey Island\experimental\, and add the test list below to its WHAT-TO-TEST.txt. If the game is running, don't stop it: say so and wait. Never make a new, separately named exe. Leave D:\Monkey Island\build\, the online server and the friends' zip alone.
- If the code has changed, keep the goal of a rule and say what you adapted. If a rule can't be built as written, ask. Build only this prompt.

WHAT IS THERE TODAY (read in PR 92, 26 Dec)
- scripts/skills.gd: `earn()` is the one place XP is given. It calls `vary()`, which holds the 250/80% rule and the +30% bonus. `variety_of()` keeps, per player name: day, n (XP per skill today), carry (fractions), bonus, left. `variety_tick()` runs every step for awake players. `_show_variety()` fills `p.var` with bonus, left and slow.
- scripts/tune.gd: XP_DAY_FULL 250, XP_DAY_SLOW 0.8, XP_BONUS 0.3, XP_BONUS_SECS 1200, XP_BONUS_POOL.
- `w.variety` (world.gd) is saved with the island, survives death, and follows a renamed player.
- scripts/skill_tree.gd (K window) shows "80% XP until tomorrow".
- There is no file of statistics anywhere yet.

1. COUNTING LEVELS
- For each XP bar, each player has a count of the levels gained in it this real day, as a number with a fraction. Bars, not skills: melee and ranged each have their own count, because each has its own levels.
- Level with its fraction = the level plus the share of XP already collected towards the next one (`xp_to_next`). After each XP gain, add (new level with fraction) minus (old one), counting only the part above level 5 (XP_DAY_FREE_LEVEL).
- Count the XP really given, after the drop and the bonus.
- A bar at its highest level still raises the Survival level. There, add the XP given divided by what that bar's last level cost.
- All counts go back to 0 when a new real day starts: `real_day()`, midnight UTC, the moment `variety_of()` already uses. Nothing else lowers them: not switching skill, resting, leaving, or dying (as today). Losing XP by dying doesn't make a count negative.
- Keep the counts in `w.variety` beside day and n. An old save without them starts at 0.
- Straight-to-Survival XP (cooking, lighting, reviving, refills) and first-time items (`full`) don't count and always give full XP, as today.

2. THE DROP
- Up to 3 levels gained today (XP_DAY_LEVELS 3.0): 100%. From there in a straight line to 65% (XP_DAY_LOW 0.65) at 6 levels (XP_DAY_LOW_AT 6.0). Never lower.
- 4 levels = 88.3%, 5 levels = 76.7%, 6 and more = 65%.
- Below level 5 it is always 100%, also when that day's count is already above 3 (after a death).
- Use the count from before this XP gain for the whole gain, then move the count. The drop applies to the skill's XP and to the Survival XP that comes with it, as the 80% does today. Keep `carry`, so small XP amounts (2 or 3) lose the right share over time instead of being rounded.
- The daily limit of 100 XP from one other survivor stays and is applied first.

3. THE +30% BONUS STAYS AS IT IS
- Keep its rules: each 250 XP in one skill in a day gives another peaceful skill +30% for 20 minutes of play, on that skill's first 250 XP of the day. `day` and `n` stay, now for the bonus only. Rename XP_DAY_FULL to XP_BONUS_EVERY; remove XP_DAY_SLOW.
- The bonus multiplies with the drop.

4. WHAT THE PLAYER SEES
- In the K window, in place of "80% XP until tomorrow", for each bar from level 5 up:
  - still full: "Full XP for 1.4 more levels today" (one decimal, rounded down, never 0.0: then show 0.1);
  - after that: "82% XP. Full again in 5 h 10 min" (time to the reset; under an hour, only minutes).
  - Below level 5, and for a bar at its highest level, nothing extra.
  - The line about the +30% bonus stays; show both when both apply.
- The first time each day that a bar falls below 100%, one message: "You've learned a lot of Fishing today. It gives less XP until tomorrow."
- `p.var.slow` becomes `p.var.day`: {bar: [percent, tenths of a level left]}, whole numbers, only bars used today, plus the minutes to the reset. The host works these out, never the client's own clock. A bar that isn't in it shows 3 levels left.

5. THE HIDDEN RECORD
- New small file scripts/xp_log.gd. The host collects, per player and skill, in blocks of 10 real minutes, and adds one line of JSON per block and skill used. Write a block when it is over, when the player leaves, and when the host closes. Nothing is written per XP gain.
- Files: user://stats/xp-YYYY-MM-DD.jsonl (UTC). Delete those older than 30 days when the host starts.
- One line: t (start of the block, unix), who (first 8 characters of the sha256 of the player's name, never the name), bar, mins (minutes spent on it: each gap since the player's last skill XP goes to the bar that earns now, at most 2 minutes per gap), plain (XP it would have been without the drop), got (XP given), low (lowest percent in the block), gained (levels counted today so far), lv (level at the end).
- Only a running server or a hosted game writes it. Not "Practise alone", not clients, not dummies or bots. If a file can't be written, carry on silently after one line in the server log.
- Never sent to any client and never shown in the game. Say in server/README.md where it lies and what each field means.
- It answers: how many levels people gain in a skill per day (gained); how often the drop is reached and how deep (low); how much XP it costs (plain minus got); whether they switch after it (that player's next lines); how long 3 levels really take in each skill (got / mins).

TESTS (tests/skill_checks.gd; move the saved time back instead of waiting)
- Update the "80% after 250 in a day" block, which tests the old rule. Keep the bonus tests in it, and the daily limit tests.
- From level 10 (1625 XP), 975 XP is exactly 3 levels and all of it is full. At 4, 5, 6 and 8 levels gained: 88.3%, 76.7%, 65%, 65%.
- From level 0, everything up to level 5 (500 XP) is full and counts nothing; from there 600 XP (levels 5 to 8) is full.
- Fishing's count doesn't touch foraging's; melee's doesn't touch ranged's.
- A new real day: every count is 0 and XP is full again. Changing the island's speed changes nothing.
- 2 XP at a time at 65%, 100 times: 130 XP.
- Bonus and drop together: 100 XP at 76.7% with the bonus = 99, with the fraction kept.
- New items and cooking are full at 6 levels and count nothing. Dying keeps the counts; below level 5 the new survivor still gets full XP. A bar at its highest level still counts. An old save loads and starts at 0.
- The record: one block gives one line per skill with the right numbers, has no player name in it, isn't written by Practise alone, and a 31-day-old file is deleted.

DOCS, in the same pull request
- docs/skills-design.md, "The variety rule" and "Where to see it"; docs/decisions.md; search docs/ for the old 250/80% rule and change those lines.

GIVE BISCU TO TEST, in plain words
1. Start a new survivor and level one skill to 5: XP is never reduced.
2. Go on in that skill and press K: "Full XP for ... more levels today" goes down as you gain XP.
3. After 3 more levels: one message, then a percentage in the K window that slowly sinks, and when it is full again.
4. Press K on another skill: it still has its own 3 levels.
5. Play again the next day (the reset is at 2:00 at night in winter, 3:00 in summer, in Romania): everything is full again.
