READ THIS FIRST (updated 25 December 2026). Where the prompt below differs, this part wins.
- THE DRAWINGS ARE READY (approved by Biscu, 27 December): art-lab/swimming/ in the repository, from the draft
  pull request "Swimming drawings" (make sure your branch contains it). Read its README.md first: frames, foot
  point, which animation when, waterline, rings, wake. Match the approved page
  https://claude.ai/artifact/Y6JPkbvnLA6ts97PuukA9V. Don't draw anything new. The see-through body under water
  also replaces the flat box of water round a wader.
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

PROMPT 3 OF 4: SWIMMING AND GETTING TIRED

GOAL
You can swim past the shallows, but every second costs strength, and the deep sea turns you
back. Pillar: Challenge. Prompt 2 must be finished first. Plan: Claude Doc "Sea, beaches and
fishing plan", https://claude.ai/artifact/1GSmykUPgaSxAJybd1egNN

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4.8, GDScript, Compatibility
  renderer). Read docs/working-rules.md first, then docs/decisions.md.
- Start from the version that joins all builds of 25 December (campfire, sprint, night,
  skills part 1, flags, graves, planting, washing ashore, tree sizes). Ask the coordinator
  which branch that is. If it doesn't exist yet, stop and say so.
- While fixing, run only the tests you touch. Run the full check once, at the end.
- Biscu dislikes extra UI. Show things in the world with animation, not with text or icons.
- One branch, one draft pull request. Build only this prompt.
- The server decides every rule. Clients only show it.
- Numbers go in scripts/tune.gd with a short comment. They are starting guesses to test.
- Do NOT change SAVE_VERSION: a different number throws the whole island away. New fields
  get a default when an old save loads. If what is sent between server and players changes,
  raise PROTOCOL by one above the newest number.
- Write tests for the rules first. `python tools/check.py` must show PASS before you call
  anything done. Change an old test only when this prompt changes the rule it checks.
- Update docs/decisions.md and the other docs this touches.
- Only ever update D:\Monkey Island\build\MonkeyIsland.exe. Never make a second,
  separately named exe. ASK BISCU BEFORE REPLACING IT.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- Do not touch the online server or the public download.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu
  what you adapted. If a rule can't be built as written, ask; don't guess.
- When it is done, tell Biscu in a few plain lines what is new and give a list of things
  to test.

SWIMMING
- Swim depth in the sea opens. Lake and rivers stay edge only: there the water plants or the
  current visibly push you back. No text.
- Speed keeps falling gradually with the formula from prompt 2: 45% at 600 units, 34% at
  1,000, 27% at 1,750. No sprint. Nothing changes suddenly where swimming begins.
- The body keeps sinking gradually, until only the head and shoulders show at 600 units,
  with a ring and a small wake. The frames are in art-lab/swimming/.
- While swimming you can't strike, guard, dodge, eat, drink, build, fish, pick up, give or
  use an item. You can talk, drop an item and use the map. Items stay in your slots. A
  burning torch goes out and becomes a normal torch.
- Going from wade to swim cancels the current action.
- Swimmers can be hit by anyone who can reach them from the shallows or a bridge.

STAMINA
- Swimming uses the same stamina as fighting: 2 a second, also when you hold still. It
  does not come back while you swim. A hungry or thirsty survivor's lower limit still
  counts, so they swim less far. Use the newest stamina rules if the sprint has changed them,
  and leave one place where a later skill can make swimming cheaper.
- At 30 stamina you see yourself struggle: the head dips under and splashes, more and more.
  No text.

OUT OF STAMINA
- You faint, exactly as in prompt 2: the screen fades to black, you drift ashore, and the
  colour comes back slowly on the beach. You cough up water and stand up by yourself.
- You lose 25 health and 20 water. If that would take your last health, you collapse on the
  beach with the present "collapsed" state and can be saved. Water never does more than that:
  no sudden death.
- One random carried item is washed off you and comes ashore 300 to 600 units along the
  coast, 60 s later. If you carry nothing, nothing.
- You stand up with 20 stamina. No text.

DEEP SEA
- Past 1,750 units the speed away from the shore falls gradually to nothing within 150
  units, and a gentle current carries you back. No wall, no text, no damage of its own.
- So nobody can faint in the deepest water yet. Biscu wants that to be different from the
  first two depths: it is decided with the boat. Keep "what happens to a swimmer here" in one
  function per depth, and leave the depth check so that a boat can later cross it.

THINGS THAT END UP IN SWIM OR DEEP WATER
- Items dropped there, and what a dead survivor carried, wash up on the nearest beach after
  60 s, a little spread out. Never lost and never inside something solid. They are saved.
- Knocked-down, sleeping and dead survivors drift to the beach as in prompt 2.
- Animals and bots don't swim. A bot that lands in the water walks or swims straight out.

TESTS
- Full stamina (100) lasts 50 s; a starving survivor's lasts 20 s; 150 stamina lasts 75 s.
- Going under never kills, never loses an item for good and always ends on dry, open sand,
  everywhere along sector 1's coast (try 200 random places) and never past the border.
- Every blocked action is really refused by the server while swimming.
- The deep sea can't be crossed. The lake islet can't be reached by swimming.
- Items waiting to wash ashore survive saving and loading.

THINGS FOR BISCU TO TEST
1. Swim out from Crash Beach and come back. Is the bar fair?
2. Swim into the dark water. Does the push feel natural?
3. Swim until you go under. What did you lose, and can you find the item again?
4. Try the same when hungry.
5. Have a friend chase you into the sea. Is swimming too good an escape?
6. Hit a swimmer from the shallows.
7. Drop something far out and look for it on the beach.
