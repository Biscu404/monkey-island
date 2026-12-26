Good moments: the game shows you when something went well

STATUS: PROPOSED. Don't start before Biscu says yes. Reasons and sources: https://claude.ai/artifact/Tuh3dDETYZNk1CGi7vHuEU

GOAL
Today hitting a tree or a survivor gets words, shake and flying bits, while making a tool, catching a fish or saving a friend gets one line of text in the same box as "Your hands are full." After this build, success is easy to see and work is a little calmer. Nothing gets slower and no balance number changes.

HOW TO WORK
- Beyond the Reef (repo Biscu404/monkey-island, folder D:\Monkey Island, Godot 4.8, GDScript). Run on Sonnet 5.6, one fresh chat, one branch, one draft pull request, your own git worktree. Read docs/working-rules.md and only the code you need. Don't merge.
- BASE: the newest experimental branch. Ask the coordinator which one it is, name it in the pull request, and aim the pull request at it. The facts below were read on 26 December 2026 at the branch of PR 91.
- The host decides everything. All of this is display, except the message kind that the host sends along. Raise PROTOCOL by one. Don't change SAVE_VERSION or TREE_LAYOUT.
- Food is plentiful in this game. Actions are quick: no action time may grow, and no effect may block walking or the next action.
- Every number here is a first guess and goes in scripts/tune.gd as a named dial.
- Write the tests first. While working, run only the test files you touch. Run python tools/check.py once, at the end, and show PASS. Never skip a test.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- When the check passes, re-export the existing experimental exe in D:\Monkey Island\experimental\ and add the test list below to its WHAT-TO-TEST.txt. Never make a new, separately named exe. Leave D:\Monkey Island\build\, the online server and the friend's zip alone.
- Art: no strong dark outlines. Before drawing anything, check whether it was already drawn; art/things/grave_puffs.png has dust puffs.
- If the code has changed, keep the goal of a rule and say what you adapted. Build only this prompt.

1. THREE KINDS OF MESSAGE
- _tell() and cl_toast() in scripts/world.gd carry a kind: "plain" (as today), "good" or "no". Default is plain.
- good: made a tool, finished a build, caught a fish, cooked, a new recipe, a level, saved or was saved, gave or was given. no: refusals ("Your hands are full", "Not enough points...").
- A good message appears above your own survivor, with the item's small picture when there is one, rises a little and fades after GOOD_SECS (2.5). At most 2 at once; the rest wait their turn. Good messages don't count in MESSAGES_MAX.
- Plain and no stay in the box above the slots. A good message is never lost because of them.
- Longer texts (recipe lists, Survival level with its action points) stay readable: MESSAGE_SECS applies to them, not GOOD_SECS.
- "X's campfire is finished" goes only to its owner and to survivors who have the spot on screen, not to the whole island. Deaths, waking up and falling asleep stay as they are.

2. MADE IT
- New _fx("made", pos) when a thing on the ground, at the table, or a build is finished: a small settle and 4 to 6 dust puffs, over in 0.3 s.
- The first time this survivor ever makes that kind (p.made in craft.gd, read before it is set): the survivor holds the thing up for 0.5 s. Drawing only, in pose.gd. Walking, striking or any action ends it at once.
- A snare or an alarm makes no visible effect for others.

3. SAVED AND GIVEN
- Saving somebody (both cases of "revive": out of a fight, and from hunger): _fx("saved", pos), a soft warm ring that opens once, and the words "Ana saved Biscu" that everybody with the spot on screen can read.
- Giving: the item flies from one hand to the other in 0.25 s after the giving is finished. Both already have the right slots.
- No new XP for either. A theft shows nothing new.

4. PICKING UP
- When an item lands in one of your slots, its picture flies from where it lay to that slot in 0.2 s and the slot grows by 10% and back. Your own screen only. The slot counts as full from the start.
- Several at once: each flies, 0.05 s apart.

5. LEVEL MESSAGES
- GAINS in skills.gd says the same line at every level. Work out from the same functions the game uses whether a whole step changed with the player's skill: swings for a small and a medium tree with a flint axe, casts out of 10, uses of a new flint axe. Say the biggest one: "Building 7: small trees take one swing less."
- If nothing whole changed: "Building 5." and no promise.
- Never mention later levels or highest values.

6. FRESH INSTEAD OF SLOW
- XP earned stays exactly as it is. Only the skills window changes: while a skill is still under XP_DAY_FULL today it says "Fresh: +25% XP". After that it says nothing. Remove "80% XP until tomorrow". No countdown.
- The 30% bonus keeps its own line.

7. CHOP AND TIMBER
- No "CHOP!" word on normal hits. Chips, the tree's jolt, the small shake and the sound mark stay. "TIMBER!" stays.
- When a big tree falls, each cutter gets a good message: "You and Ana brought it down." Use felling.gd payers().

SETTINGS
- "Shake" off or half applies as today. With "Calm effects" on: no flying items, no ring, no settle. The words still appear.
- Nothing flashes more than three times a second.

TESTS TO WRITE
- Every refusal text has kind "no". The events listed in 1 have kind "good".
- A finished build reaches the owner and near survivors, not somebody far away.
- The hold-up happens once per kind and never delays the next action or a step.
- Exactly the same XP before and after for 600 XP in one skill.
- The level line for Building 7 with a flint axe names the swing; Building 5 names nothing.
- Saving gives the same XP as before; giving gives none.
- An old save loads.

WHAT BISCU TESTS
1. Pick up five branches and stones quickly. Does it feel nice, or does it get in the way?
2. Make your first flint axe, then a second one. Only the first is held up.
3. Finish a campfire while a friend is far away. They get no message.
4. Save a friend who is down. Does it feel like something happened?
5. Give a friend a coconut.
6. Cut a small tree. Do you miss the word "CHOP!"?
7. Cut a giant together with a friend, or with the test survivor (F1, "Chop").
8. Open the skills window (K): "Fresh" is there, "80%" is gone.
9. Turn on Calm effects and pick something up: nothing flies.
