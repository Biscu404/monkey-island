HISTORY: replaced on 27 December 2026 by docs/plans/skills-screen/build-prompt-skills-book.md. Don't build this one.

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
- The Survival level changes this prompt: read survival-level/changes-for-the-skills-prompts.md too.

---

PROMPT 5 OF 5: A BETTER SKILL SCREEN

GOAL
Biscu wants a better UI for the skills. Opening it should answer three questions at a
glance: how good am I, what do I get next, and how far away is it. Levelling up should feel
like a small win every time. Prompts 1 to 4 must be finished and merged first.

HOW TO WORK
- You are building in the Monkey Island repo (Godot, GDScript). Read
  docs/working-rules.md first, then docs/skills-design.md.
- Start from the latest main. The crafting wheel (pull request 40) must be in it.
  If it is not merged yet, start from its branch and say so. Other chats are changing
  the same files (big trees, animals, Sector 1): merge the newest main before you
  finish.
- One branch, one draft pull request. Build only this prompt.
- The server decides everything about XP, levels and effects. Clients only show it.
- Numbers go in scripts/tune.gd. Skill names, texts and levels go in
  scripts/skills.gd, with one small function per effect. Never copy a number into
  world.gd.
- Do NOT change SAVE_VERSION: a different number throws the whole island away. New
  fields must be filled in when an old save loads. Raise PROTOCOL by one above the
  newest number on main.
- Use test-driven development for the rules. tools/check.py must show PASS before you
  call anything done.
- Do not touch the online server or the public download. Ask Biscu before replacing
  build/MonkeyIsland.exe.
- Test windows open with --screen 0 or headless, never on Biscu's main monitor.
- Little text on screen. You may paint new UI pictures, see THE LOOK.
- If the code has changed since this was written, keep the goal of the rule and tell
  Biscu what you adapted. If a rule can't be built as written, ask; don't guess.

STEP 1: SHOW IT FIRST
Before building, make two pictures of the screen at 1280x720, with real skill names and
numbers, and send them to Biscu. Wait for their pick or changes.
- Picture A, a survivor's notebook: left page the eight skills, right page the chosen one.
- Picture B, a carved wooden board: eight round badges in a ring with the survivor level in
  the middle, and the chosen skill on paper beside it.

THE LOOK
- It must look like the crafting wheel and the table menu: same wood, paper and gold, same
  pixel size. Use art/ui/ and scripts/ui_art.gd. Add missing pieces through
  tools/gen_ui_art.py, never by painting over existing files.
- Each skill has its own colour and a pixel icon you recognise without reading.
- Icons and shapes carry the meaning, not colour alone.

WHAT IS ON IT
- Survivor level, large, with its bar and a picture of the next reward: points, a slot or a
  bigger refill.
- All eight skills at once, each with icon, level number and progress to the next level.
- For the chosen skill:
  1. Next: the next level, XP still needed, and what it brings. This is the largest text.
  2. Its three stats as short lines: what you have now, and an arrow to the next level.
  3. A path of 20 steps. Ordinary levels are small notches. Levels with an ability have its
     icon. Reached ones are filled in, the next ability stands out, later ones are plain.
     Pointing at one shows its name and one sentence.
  4. One line on how to earn XP in this skill.
- Abilities with several steps (Mend, Thrifty, Pickpocket) share one icon with I, II, III,
  IV.
- Levels 11 to 20 without an ability yet are ordinary notches. Never write "coming soon".

IN THE GAME
- XP gained: a small skill icon with its bar near the item slots, for 2 s. Several gains
  close together share one. No text for each fish or branch.
- A normal level: a small plaque at the top for 2.5 s with icon, new level and the stats
  that rose.
- An ability: a larger plaque for 4 s with its name and one sentence.
- A survivor level: the same larger plaque with its reward.
- During a fight these wait until 5 s after the last hit. They never block a key or cover
  the item slots, health or the middle of the screen. Several wait in line, at most 3; the
  rest become one line.
- If the game has sounds by then, use a short one for a level and a fuller one for an
  ability. Otherwise leave sounds out.

HOW IT WORKS
- K opens and closes it, Esc closes it. The game keeps running behind it, and being hit
  closes it.
- Mouse: click a skill, point at the path. Keys: up and down change skill, left and right
  move along the path.
- It opens on the skill that last earned XP.
- Nothing is cut off at 1280x720, 1920x1080 and 2560x1440. No text under 14 pixels at
  1280x720.
- Remove the old window's code and art once nothing uses it.
- It only redraws when something changed. Measure the frame time with it open and closed.

TESTS
- Every skill, level and ability text fits its space at 1280x720.
- The numbers shown are the ones the game really uses: read them from the same functions.
- Level-up plaques wait during a fight and appear after it.
- Send Biscu screenshots of the real game: a new survivor, one at level 7, one at level 20,
  and each plaque.

DONE
Check passes and docs/skills-design.md has a current picture. Tell Biscu in under ten plain
lines what changed and what to look at.
