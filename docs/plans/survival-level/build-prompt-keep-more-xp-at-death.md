BUILD PROMPT: KEEP MORE SKILL XP AT DEATH (26 December 2026)
APPROVED by Biscu, 26 December, 18:01 UTC ("Do the math and then go for it"). Small. Sonnet builds it, low effort.

START FROM the branch of the thread "Build the new trees" once it is finished, before the eleven areas, PART A. Own git worktree, one branch, one draft
pull request into that branch. No exe of its own: PART A starts on this branch and exports it, Windows and Linux. Run only the affected tests; PART A
runs the full check. Test windows on --screen 0 or without a window. Function names below are from an older branch, so search by name, not by line.

THE RULE
Today every new survivor keeps 25% of each skill's XP (KEEP_XP). From now on the share depends on the Survival level of the survivor who died.
Biscu: someone who dies at level 40 must still lose much more than someone who dies at level 5, but gets a safety net.
  Survival level   0 to 5   10    20    30    40
  XP kept          25%      35%   42%   50%   55%
Between two points it rises in a straight line, ALSO INSIDE A LEVEL (level 12 and a half counts as 12.5). That is needed: with whole levels somebody
who just reached a new level would lose up to 213 XP less than a moment before. Calculated in steps of 5 XP: with the smooth line the XP you lose never goes down.
The same share counts for every skill bar and for the Survival XP. Above 43,000 Survival XP it stays 55%.

BUILD
1. tune.gd: replace KEEP_XP with KEEP_XP_AT := [[0, 0.25], [5, 0.25], [10, 0.35], [20, 0.42], [30, 0.50], [40, 0.55]], with a comment on the rule above.
2. skills.gd: keep_share(sxp) from Survival XP to share. kept(v, share). legacy(p) works out the share once from p.sxp BEFORE it takes anything
   away, and uses it for all bars and for _sxp. A save where someone is already dead keeps what was stored for them.
3. The death message in world.gd ("keeps a quarter of your XP") says the real number: "A new survivor keeps 42% of your XP." The server sends it. Do the same
   in every other text that says a quarter or 25% (death page, skills screen, comments), and nowhere else.
4. If the skills screen has a place for the Survival rewards, show one line there: "If you die, you keep 42% of your XP." No new window.
5. Docs: game-doc.md, skills-design.md, decisions.md, combat.md, bots-research.md still say 25%. Correct them.

TESTS
- Share at 0, 5, 10, 15, 20, 30, 40 and above: 25, 25, 35, 38.5, 42, 50, 55, 55 percent (a tolerance for rounding).
- For Survival XP 0 to 43,000 in steps of 50: the XP lost never goes down by more than 1 (rounding).
- Death at Survival level 5: 1,000 XP becomes 250, level 2. Death at level 40: 43,000 becomes 23,650, level 29. A skill at level 20 (5,750 XP) becomes level 14.
- Dying twice in a row uses the lower level's share the second time.
- The existing 25% tests (skill_checks.gd, selftest.gd): their survivors are below level 5, so they must still pass unchanged.

WHAT BISCU TESTS (goes into PART A's list): as admin set your Survival level to 5, die, and read the message and your new level. Then the same with 40.
Expected: 5 becomes 2, 40 becomes 29.
