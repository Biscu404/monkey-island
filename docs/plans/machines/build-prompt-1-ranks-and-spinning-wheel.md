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

MACHINES, PROMPT 1: SURVIVOR RANKS AND THE FIRST SPINNING WHEEL

GOAL
Rope is hard work at first. When a survivor has learned enough to reach rank 2, they can build a
wheel that makes fibre for them, many at a time. Several wheels can stand side by side.
Players do all the gathering; the machine only processes what they bring (Biscu's rule).
Plan: Claude Doc "Machines that ease the grind", https://claude.ai/artifact/RxjWHGhnQs6yKDPic4ELts
Build only what is written here. Rank 3, the strong wheel and the other machines come in later
prompts: don't prepare screens or empty entries for them, and never write "coming soon".

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4.8, GDScript, Compatibility
  renderer). Read docs/working-rules.md first, then docs/decisions.md.
- Start from the newest combined version: ask the coordinator which branch that is. Other
  threads change the same files (start points and hidden recipes, planting, night, animals).
  Merge the newest version again before you finish, and keep their work.
- It must contain part 1 of the skills (XP and the Survival level) and the hidden recipes. If
  either is missing, stop and tell the coordinator.
- Your own git worktree on Biscu's PC, one branch, one draft pull request. Don't merge it.
- The server decides every rule. Clients only show it.
- Every number is a named dial in scripts/tune.gd with a short comment. They are first guesses
  to test.
- Put the rules in a new file, scripts/machines.gd, driven by one small table (what goes in,
  what comes out, seconds, how much it holds), so that a stronger wheel, a saw bench or a furnace
  can join later with one entry. Don't let world.gd grow more than it must.
- Do NOT change SAVE_VERSION: another number throws the whole island away. New fields get a
  default when an old save loads. Raise PROTOCOL to the next free number.
- Write tests for the rules first, in a new file under tests/, run by tests/selftest.gd.
  python tools/check.py must show PASS before you say anything is done. Don't wrap it in an
  outer timeout: killing it leaves its servers running.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- The only game file is D:\Monkey Island\build\MonkeyIsland.exe. Update that one, never make a
  second, separately named exe, and ASK BISCU before replacing it. Don't touch the online server
  or the friend's zip. Tell him the new exe can't join the online server until that is updated
  too.
- Quick actions: no new waiting bars for the player. Little text on screen.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu what
  you adapted. If a rule can't be built as written, ask; don't guess.

RANKS
- A rank follows the Survival level, the overall level that every skill raises (it goes to 40):
  rank 1 from the start, rank 2 at Survival level 6, rank 3 at Survival level 18.
  These are the levels at which skills prompt 3 gives the third and fourth item slot, so that one
  big moment brings both. Keep the two rank levels as one list in tune.gd.
- Don't save a rank. Work it out from the Survival level in one function. After a death it follows
  the new survivor's Survival level by itself.
- Any recipe or build can carry "rank": 2 in tune.gd. No entry means rank 1. Everything in the game
  today stays rank 1.
- A thing appears on the building wheel (B) when BOTH are true: the survivor has the rank, and the
  normal discovery rule holds (they once held one of its parts). Until then it is unknown, like
  every other undiscovered thing. The server refuses to place it too.
- The rank is only needed to place the blueprint. Anyone may add parts, use the machine, take from
  it or break it.
- Reaching rank 2: one short line, "Rank 2: your survivor understands simple machines. (B)" The
  skill window (K) shows the rank next to the Survival level, and what level brings the next one.
  For rank 3, show it only once something in the game needs it.
- The F1 switch that shows every recipe ignores ranks. F1 can already set skill levels; add setting
  the Survival level if it isn't there.

BUILDING THE SPINNING WHEEL
- Rank 2. A yellow ground blueprint like every other build: 2 logs, 2 planks, 3 rope, 2 action
  points. It doesn't block walking. Same placing rules and gap as the crafting table.
- It goes in a new group on the building wheel, "Machines", which only shows once the survivor
  knows something in it. If the wheel can't take one more group, use Building and say so.
- No limit on how many a survivor or group can build.
- Breakable by hand: 16 seconds, loud, half the parts drop. Everything lying on it drops too. If
  abilities for taking down your own builds are in, they apply as usual. It does not burn.

USING IT
- It takes vines, leaves and coconut husks. Each ONE becomes 1 fibre. (By hand a fibre takes a vine
  AND a leaf.) They don't have to be mixed.
- 5 are worked on at the same time, and each takes 3 real minutes. The next ones wait and start by
  themselves when a place gets free.
- It holds 15 things in all: waiting, being worked on and finished together.
- The island's time speed doesn't change the 3 minutes, and they stand still while the island is
  paused. Nobody needs to stay near it. It goes on as long as the island runs, also when its
  builder is offline.
- No menu. One key, E:
    the selected slot holds something that goes in, and there is room: put in everything you
    carry that fits, in one action, as long as adding one part to a blueprint;
    otherwise, if fibre is ready: take as much as you have free slots, same length.
  Dragging a slot onto the wheel puts that one item in, as with blueprints.
- What is in can't be taken out unfinished, except by breaking the wheel.
- Loading and taking cost no action points and give no XP. Building it gives the normal XP.
- Nobody is told when someone else loads it or takes from it. Two survivors taking the last fibre
  at once: one gets it, the other gets "Someone got there first."
- Fibre by hand and rope at the crafting table stay exactly as they are.

WHAT YOU SEE AND HEAR
- Five spindles. Each one that is working turns and has a green strand on it. Waiting plants lie in
  a heap on one side, finished fibre in a basket on the other. From a few steps away you can see
  whether it is empty, busy or full of fibre.
- Pointing at it: its name, and what E does now ("Put in 2" or "Take fibre"). While you stand at it,
  a small ring fills for the next finished one. No numbers for time.
- While it works it creaks: a new quiet noise in the system that shows sounds on screen, every
  4 seconds, noticed within 500 units, with one small symbol. Wheels within 200 units of each other
  creak together as one noise, not five.

SPEED AND NETWORK
- Store a few small whole numbers and the time left per working place. No item lists.
- The regular state update may carry only: waiting, working and finished counts. The ring's progress
  goes only to whoever stands at the wheel, or the client counts it itself.
- Work machines out once a second, only those with something in them.
- Measure with tests/bench_perf.gd before and after, with 25 working wheels. It may not get slower.

ART
- Draw it with the Aseprite scripts in tools/ (D:\aseprite\build\bin\aseprite.exe), in the game's
  muted pixel style: 1 art pixel = 2 world units, a survivor is 26 art pixels tall, 3/4 view, light
  from the top left, no black outlines, no scaling.
- A rough wooden wheel about chest high, on a log frame, with five spindles. A later, stronger one
  must be able to look clearly better, so keep this one crude: bark still on, crooked, tied with
  rope. 4 pictures for turning, the heap, the basket in 3 fill levels, the outline, one picture per
  part, the creak symbol. Separate files. Add them to docs/art-list.md.
- Show Biscu a screenshot in the game before you ask about the exe.

ALSO
- Bots don't build or use wheels in this step. They must not get stuck on one.
- Update docs/decisions.md, docs/skills-design.md (ranks) and docs/materials-and-recipes.md.

TESTS, AT LEAST
- Survival level 5 is rank 1, 6 is rank 2, 17 is rank 2, 18 is rank 3.
- At level 4 with every part held, the wheel can't be seen or placed, also not by a changed client.
  At level 6 with no part ever held, it can't be seen either. With both, it can.
- Losing the rank through death: the old wheel still works for that player, but they can't place
  another.
- A rank 1 survivor can add parts to a friend's blueprint, load the wheel and take from it.
- 5 vines give 5 fibre after 180 seconds, not one after another. 15 take 540 seconds.
- The same at x1, x10 and x600 time speed, and no progress while paused.
- 15 things in it: the 16th doesn't go in and isn't lost. Taking one makes room for one.
- Five wheels next to each other work at the same time and don't mix up their loads.
- Save and load halfway: nothing lost, nothing doubled.
- Breaking a loaded wheel drops its plants, its fibre and half the parts.
- No points and no XP from loading or taking.
- An old save loads.

FOR BISCU TO TEST (put this list in your last message, with where to stand and which keys)
1. Start fresh and make a few ropes by hand. Does it feel like work, but not hopeless?
2. Play until rank 2. Did it come too early, too late, or about right? Did it feel like a big moment?
3. Build the wheel. Was it expensive enough to be proud of?
4. Put in 5 vines, then only leaves. Is it clear what goes in and what is ready?
5. Fill it with 15, walk away for a few minutes and come back.
6. Build a second and third wheel next to it. Are several worth it, or can one keep up with you?
7. Build 4 log walls with that fibre. Is the boring part gone? Is it now too easy?
8. With a friend who is still rank 1: can they help build it and use it? Do they hear the creak?
9. Is 3 minutes too slow, right, or too fast?
