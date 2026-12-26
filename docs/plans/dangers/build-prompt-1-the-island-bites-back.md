BUILD PROMPT 1 OF 5: THORNS, WASPS, BEES AND THE SURVIVOR'S THOUGHTS (version 3, 26 December 2026, after Biscu's feedback)
Prompt 2 = things that fall, and wreck fires. Prompt 3 = rattlesnake, poison ivy and puff mushrooms.
Prompt 4 = leeches. Prompt 5 = jellyfish, after the water update. The boar gets its own plan. One build at a time.
Waits for Biscu's OK. Sonnet builds it in one fresh chat, one build at a time.
Can run now, on draft PR 94, or after the eleven areas (areas-plan/build-prompt-1). If it runs first, pick places by rule at world start
(nearest free ground, nearest standing tree) and never by fixed tree ids, because the areas build moves the trees.
Plan and sources: the Claude Doc "Dangers in sector 1" (link in project memory, dangers.md).

GOAL
Today almost only people, hunger, thirst and your own fire or falling tree can hurt you. Add the first dangers that belong to the place:
thorn thickets you SEE, and wasp and bee nests you PROVOKE.
Biscu, 26 December: thorns "a great thing" (no roses, those come later for dye and decoration); the wasp nest is "such a good idea" because it
needs teamwork and rewards a smart player who thinks of how it works in real life and has the courage to try it; add bees too, wasps are bigger.

RULES FOR EVERY DANGER
1. You can see or hear it before it hurts. No danger is ever invisible.
2. The first touch is small. Health is 100 and comes back at about 100 per island day (about 10 health in 15 real minutes).
3. Leaving always works: walking away stops it.
4. Every danger has something good in or behind it, and nothing basic is locked behind it. Food is plentiful, never limit it.
5. Never on a start: none within 700 world units of the seven starts, none within 220 of a drinking spot.
6. Sleeping, downed and offline survivors are never hurt.
7. You only get hurt when you miss or ignore a warning. That is the whole difficulty.
8. HEAT: all of sector 1 is the starting area, so its stings are small: at most 15 health at once and 20 per attack. Put one number per
   sector in tune.gd (DANGER_HEAT, sector 1 = 1.0) that multiplies danger damage. Later sectors get more (first guess 2 to 3), so the stove
   burns hotter there. Only sector 1 matters now.
9. White Sands has no dangers, on purpose.
10. The game itself explains nothing. Only your own survivor thinks out loud about the PROBLEM, never the answer (part D). Players learn it like a hot stove. Actions stay quick.

STANDING RULES
- Read docs/working-rules.md, then docs/decisions.md. Start from the newest experimental branch (ask the coordinator). Own git
  worktree, one branch, one draft pull request into that branch, never merged by you. Test windows on --screen 0.
- Export for Windows AND Linux (Biscu's rule since 26 December). Update ONLY the experimental exe in D:\Monkey Island\experimental\ and its WHAT-TO-TEST.txt. Leave build\, server and zip alone.
- The server decides everything (hits, positions, finds). Raise PROTOCOL. SAVE_VERSION stays 2: a missing entry means "untouched".
- All numbers below go into one block in scripts/tune.gd. They are first guesses to playtest.
- While fixing run only the affected test; python tools/check.py once at the end. Update docs/ in the same pull request.

ART (Biscu approved it on 26 December; "add as is, change later")
In D:\Monkey Island\art-lab\dangers\, not committed yet, so copy it into the game's art folder and commit it.
Coarse (1 px = 2 units): thorn_2, thorn_stump, and thorn_1 (redrawn, use it only if he has said yes; else thorn_2 mirrored).
Fine (1 px = 4/3 units): wasp_nest(_empty), bee_nest(_taken), wasp_1..3, wasp_swarm_1..2, bee_1..2, honeycomb_icon, honeycomb_ground.
Wasps are bigger, long, bright yellow and black. Bees are small, round and amber. Nobody should mix them up.

A. THORN THICKETS (you see it)
- 8 thickets, each a ring or a horseshoe of thorn bushes about 250 to 350 units wide and about 120 deep, with a small open middle.
  Each ring has ONE narrow gap (60 units) on a side that you don't see at first, so a player who looks around gets in unhurt.
- Around plan units: (7050,12300) (8700,12700) (6700,13300) (8600,10500) (9700,11250) (7000,8900) (5900,9500) (12300,11300). Move each to the
  nearest clear ground: no trunk, build, path of water or landmark in it.
- Walking inside thorns: 45% speed, and 2 health every 0.5 s, ONLY while moving. Standing still does not hurt. Going straight through
  costs about 6 health. No sprint and no dash inside; a dash into it stops at the edge. Thorns never take you below 10 health.
- A knife or any axe clears one bush per swing. No action points. It gives nothing, so nobody farms it. Cut bushes grow back in 2 island days.
- In the middle of 4 of the 8, chosen at random, lies one loose find that already exists (bottle, can, rope, cloth or flint).
  New random 4 every 2 island days. Never the same four on purpose: places must not be learned by heart.
- Bushes don't block the view or hits. No building on them.

B. WASP NESTS (you provoke it)
- 5 nests, each on a standing medium or big tree near one of (8900,10900) (8100,10600) (9300,11700) (8300,9200) (6500,9700) (11300,10350)
  (two stay empty). A taken or destroyed nest comes back after 3 island days at another of these places, on a random tree.
- Warning 1: from 300 units you hear and see a "buzz" sound mark (add it to NOISE, low priority) and a few wasps circle the nest.
- Warning 2: closer than 80 units the circle gets wide and fast. Stay there 3 s and they attack. Passing by is safe.
- Hitting the tree, the nest or a wasp, or throwing something at the nest, makes them attack at once. If the tree falls, everybody
  within 150 units is attacked.
- Attack: one swarm (one entity, not single wasps) flies at 200 units a second at the nearest awake survivor. Walking is 173, sprinting 233:
  you must sprint. While it is on you: 2 health every 0.75 s, at most 20 per survivor per attack. It gives up after 8 s, or 450 units from
  its tree. It takes whoever is nearest, so you can lead it to someone else. That is wanted.
- Smoke: a lit campfire within 150 units of the nest, or someone standing within 80 with a lit torch, makes them calm after 5 s, for 30 s.
  Then hold E for 1 s to take the honeycomb. Alone it works with a campfire, or you run in and pay with stings.
  With two people one holds the torch and one takes it. No action points. The game never explains the smoke.
- A wasp nest gives 2 HONEYCOMBS.

C. BEE NESTS (the friendly first lesson)
- 4 nests in a hollow in a trunk, low on a standing medium or big tree, near (7700,12600) (8700,11500) (7300,10300) (9900,12900). Same return rule.
- Same code as the wasps, with softer numbers. A soft hum from 200 units. Bees never attack because you stand there. They attack only if you
  take honeycomb without smoke, hit the tree or fell it.
- Attack: 160 units a second, so walking away is enough. 1 health every 0.75 s, at most 8. Gives up after 5 s.
- Smoke calms them like wasps. A bee nest gives 1 HONEYCOMB.

HONEYCOMB: food 25, spoils after 10 days, gives back 15 health over one minute. A second one in that minute only feeds you.
Both kinds ignore animals. Bots: treat a nest like a fire, keep 100 units away.

D. THE SURVIVOR'S THOUGHTS (a small system the later prompts reuse)
Biscu, 26 December: some of the tutorial should come from the character looking at something, with a text bubble like "Oof, I should find a way
to remove this."
- A bubble over your own survivor, drawn like the chat bubble (Art.bubble) but clearly a thought: rounder, paler, small dots leading to the head.
- Only YOU see it. It is not chat: it makes no sound mark, parrots don't repeat it and nothing goes over the network. The client shows it.
- At most 8 words. It names what is wrong or what looks interesting, never the solution, a key or a number.
- It shows for 4 s, at most one a minute, never in a fight, while downed or over a chat bubble. Each thought shows at most twice per player
  (kept in the local settings file), so players who know the game never see it again.
- All texts in one table in tune.gd, so new ones are one line:
  first thorn hurt: "Ow! These grab me when I move."      near a thicket's gap for 3 s: "Hm. That looks a bit thinner."
  first close wasp nest: "They don't like me here."       first wasp sting: "Too many! I have to run!"
  first close bee nest: "Something sweet in there?"       stung while taking honeycomb: "There must be a calmer way."

DON'T: falling things, snakes, poison (prompts 2 and 3), roses, new items from bees or wasps (wax, stings; saved for later), weather, damage to
builds, new menus.

CHECK
- Tests: thorns hurt only while moving and never below 10; the gap lets you in unhurt; no danger near a start or a drinking spot; sleeping and
  downed survivors are never hurt; the wasp swarm stops at 20 health, at 8 s and at 450 units; you can walk away from bees; standing by a bee
  nest is safe; smoke calms both; a thought shows at most twice, only to its owner, never in a fight; a save from before loads.
- Frame time with a swarm and a thicket on screen, before and after.

GIVE BISCU A LIST TO TEST
1. Walk into thorns, stand still, walk on. Is it clear that moving is what hurts? 2. Find the gap of a thicket without help.
3. Stand by a bee nest, then by a wasp nest. Can you tell which is which, and did you feel warned? 4. Get stung by each and escape.
5. Take a honeycomb with a torch, with a friend if possible. 6. Lead the wasps to a friend. 7. Did the thoughts help without giving it away? 8. After an hour: too many dangers, or too few?
