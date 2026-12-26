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

PROMPT 3 OF 3: TAKE A FLAG AND CARRY IT

GOAL
A flag can leave its pole. You can take somebody's flag, carry it home as a trophy, hang it
on your own pole or burn it. The shape and drawing go with it.
Plan and pictures: Claude Doc "Flags and graves plan" and project files flags-and-graves/
(mock.py draws the example pictures; it is a mock-up, not game code).

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4.8, GDScript, Compatibility
  renderer). Read docs/working-rules.md first, then docs/decisions.md.
- Start from the newest combined version: ask the coordinator which branch that is. Use your
  own git worktree on Biscu's PC. Merge the newest version again before you finish.
- Needs prompt 1 (your own flag).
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

TAKING IT DOWN
- The break action on a flag with a cloth now takes down the cloth first: 3 s, loud like
  breaking. It lands in your hands as the item "flag_cloth", or on the ground if both slots
  are full. The pole stays, bare. Breaking a bare pole works as before.
- Anyone can do it, sealed or not. No message goes out, and nobody is told who did it.

THE CLOTH AS AN ITEM
- It takes one slot and keeps {cloth: id, sealed}. Pocketed, dropped, stashed, given, robbed or
  swapped, it stays the same cloth. It never rots.
- Slot and ground picture: a tiny folded cloth. Hovering shows its real shape and drawing.
- Held in your hand it flies on a short stick above your shoulder at half size, so others can
  see whose flag you carry. Ask for its picture in the same way as for flags on poles.
- E with it on a bare pole hangs it up. E with it on a burning fire burns it: gone for good.
- You can't draw on it or cut it while it is off the pole.

KEEPING PICTURES
- A picture stays as long as its cloth is anywhere: a pole, a slot, the ground, a stash, a
  chest, a table or a blueprint's parts. Collect the ids in use when saving and delete the
  rest.

TESTS
- Take, drop, pick up, stash, give, rob, die with it, hang, burn. The picture stays correct
  and exists once: no copy and no loss.
- Two people taking the same flag in the same moment: one gets it.
- Save and load with a cloth in every one of those places. An old save loads.

THINGS FOR BISCU TO TEST
1. Take down your own flag and hang it on another pole.
2. Steal the test survivor's flag and walk around with it. Can you see whose it is?
3. Hide it in a stash, leave the game, come back. Is it the same flag?
4. Burn it.
5. With a friend: steal each other's flags. Does it start a good fight?
