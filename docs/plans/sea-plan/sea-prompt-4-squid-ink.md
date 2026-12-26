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

PROMPT 4 OF 4: SQUID INK FOR THE QUILL

GOAL
Squid ink is a better ink for survivors who have learned something: harder to make than
charcoal, but one squid keeps a map maker drawing for days. Pillar: Fellowship (maps and signs
people make for each other). Prompts 1 and 2 must be finished first, and the ranks from
machines/build-prompt-1-ranks-and-spinning-wheel.md. Plan: Claude Doc "Sea, beaches and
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

CATCHING SQUID
- A fish landed from a cast into swim-deep SEA water is a squid in 5% of catches by day and
  25% from 19:00 to 5:00. With a burning fire or lit torch within 200 units of the angler it
  is 35% at night. The game never explains this.
- You reach swim-deep water by casting from the outer part of the shallows or from a bridge.
- A squid counts as one fish for the hidden circle and gives the normal Fishing XP.
- Food value of a normal fish, raw and cooked, and it spoils as fast.

THE INK SAC, A RANK 2 RESOURCE
- Squid selected, press its number key: the first press takes out the ink sac (2 s, free).
  The sac goes into a free slot, else to your feet. The squid stays food; the next press
  eats it. A squid cooked with its sac inside loses it.
- Anyone can take the sac out and carry or trade it. Only the ink blueprint needs rank 2
  (Survival level 6).

STEP 1: DRY IT, OVER A FIRE OR ON A DRYING RACK
- With the sac selected, E at a burning campfire hangs it over the fire, one per fire. It
  dries in 60 real seconds while you do something else. Anyone can take it.
- It only dries on a LOW fire or on embers. On a big fire it starts to smoke black; after 15 s
  it is burnt and gone. Take it off before that and nothing is lost.
- On a drying rack it takes 3 real minutes, but it needs no fuel, can't burn, and four sacs
  can hang there together. So the fire is quick and risky, the rack slow and safe.
- The drying rack belongs to the machines plan (https://claude.ai/artifact/RxjWHGhnQs6yKDPic4ELts).
  If it is already in the game, only add the ink sac to what it dries. If not, build the
  simple rack here as one more row in scripts/machines.gd, by that plan's rules: rank 2,
  4 branches and 1 rope, 1 action point, hangs 4, works while you are away, anyone can take
  from it or break it. It dries only ink sacs for now. Fish, husks and hide come with the
  machines plan. Never make a second kind of rack.
- You see how far it is from the sac itself: wet and shiny, then dull, then black and
  cracked. No bar, no text.

STEP 2: GRIND AND MIX IT AT THE CRAFTING TABLE
- New blueprint "Ink", rank 2, at the crafting table: 1 dried ink sac + 1 resin + 1 stone
  (comes back) + water in its container: a full shell of water, a full water bottle, or a can
  of water. 1 action point. The usual quick building time.
- That container becomes the ink pot. One sac makes 4 dips. A shell holds 4, a can 8, a
  bottle 12. More sacs can be mixed into a pot with room: 1 dried sac + 1 resin + the stone.
  What doesn't fit is lost, and the blueprint shows that before you place it.
- An empty can can now be filled at a drinking spot, like a shell (same two drinks, it
  doesn't crack). Drinking a water bottle leaves an empty bottle, which can be refilled too.
- The item shows how full it is in its picture. Ink never dries up. An empty pot becomes
  the plain container again.

STEP 3: DIP THE QUILL, ANYWHERE, BY HAND
- A quill whose ink runs out no longer breaks: it becomes a "Dry quill" that can't draw.
  Other pens still break as now.
- New ground blueprint "Dip a quill", made by hand like the finger blueprints: 1 quill (dry
  or half used) + 1 ink pot (comes back, 1 dip less). Free. The quill is full again, with its
  normal number of pixels.
- The same blueprint takes 1 white feather instead of the quill, and makes a new full quill.
  The charcoal recipe stays.
- Squid ink draws in the same black as charcoal, so old maps, signs and their colours stay
  exactly as they are.

ART
- Small pictures in the style of the present items: squid, cooked squid, wet, dried and
  burnt ink sac, drying rack (empty and with sacs), shell, can and bottle of ink, can of water, empty bottle, dry quill. Add them to docs/art-list.md for the final art.

TESTS
- Day, night and fire chances, and no squid in lake, river or shallow water.
- A sac dries on a low fire and on embers, burns on a big one, and survives when the fire
  changes from low to big and back in time.
- The rack dries four sacs in 3 minutes, also while nobody is near, and keeps them when saved.
- The ink blueprint can't be placed below rank 2. Sac and pot can be used by anyone.
- One sac = 4 dips in each container; adding sacs never goes above the limit.
- Dipping never makes or loses dips, also with full slots and when two people dip at once.
- Empty ink gives the right container back. A dry quill can be stored, given and stolen.
- Old saves with quills, pens and maps load and look the same.

THINGS FOR BISCU TO TEST
1. Fish into deeper water by day and at night. How long until the first squid?
2. Try it next to a fire at night.
3. Dry the sac on a low fire, then try a big fire. Can you see it going wrong in time?
   Then dry four on a rack. Which one do you prefer?
4. Go from squid to a full quill. Involved in a good way, or too much?
5. Fill a can with two sacs.
6. Draw until the quill is dry, then dip it on the ground with the blueprint.
7. Let a friend use your ink. Then let them steal it.
8. Drink a water bottle and fill it again.
