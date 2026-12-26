BUILD PROMPT: TURTLES (version 1, 26 December 2026)
NOT APPROVED YET. One fresh Sonnet chat, one build, after build-prompt-2-lizards.md. The turtle art is finished (Biscu: "100% perfect"), don't change it. Best after the eleven areas, because the
ponds come with them; without ponds use the lake and springs.
Rough playable sketch: linked in project memory animals.md.

GOAL
A slow, friendly animal that always knows where water is. Pick it up, put it down, and it lifts its head and walks toward the nearest place to drink. Or you break
its shell and get a bowl that never cracks. Alive or dead, never both: that is the choice.

DECIDED BY BISCU
Wants turtles, with a cute animation and all the animations the other animals have. Loves animals, wants many. Water is a bit scarce, food is plentiful. Actions are quick.
Every item needs a use. The sea can't be entered yet, so turtles stay on land. No animals in Broken Wood. The turtle shell as a water bowl is already in docs/decisions.md.
DECIDED (Biscu, 26 December 17:53 UTC): players can kill turtles. TURTLE_CAN_DIE := true in tune.gd stays as a switch (false = see 5).
EVERYTHING ELSE HERE IS CLAUDE'S PROPOSAL; numbers are first guesses.

STANDING RULES
The same as in build-prompt-2-lizards.md, word for word. New rules go in a new scripts/turtles.gd. Read scripts/chickens.gd first: carrying is reused from there.

1. WHERE
- Homes of 2 turtles each, on land within 150 units of the water: the Central Lake's south shore at three spots inside sector 1, and each pond that exists
  (areas-plan/regions.json "reserved": big_pond_berry_meadow, big_pond_pines, pond_old_forest, pond_boulder_fields, pond_pale_wood).
  Two homes of 1 on beaches: White Sands (4100,11700) and Palm Coast (7600,14400). Never in Broken Wood.
- Plan points times MAP_SCALE, settled with near_walkable. Uses the normal home code. A taken or dead one is back after 1 island day.

2. HOW IT LIVES
- Walks at 14 within 150 of home, nibbles berries lying about (bait "berries"), and now and then does sunbath, sneeze or butterfly. At night it sleeps in its shell.
- Somebody walking within 90, or sprinting within 180: it pulls into its shell (hide). After 4 quiet seconds it looks out (peek). It never runs.
- It must not give away hidden players: somebody in tall grass or under leaves counts only within 40. Crouching or standing still never scares it.
- A normal hit makes "clonk": two hit lines, no damage.

3. CARRYING
- E with both hands free picks it up, 0.6 seconds, in or out of its shell. It is held in both arms, never in a slot, seen by everybody. Reuse p.hen and
  the code around it: give the carried animal a "kind" (missing = chicken, for old saves) instead of writing it a second time.
- It never gets upset and never escapes. You can walk and crouch, but not sprint or dash.
- Everything that makes you drop a chicken makes you drop the turtle too. Dropped, it is a loose turtle: S.loose, "kind": "turtle". Same limits as loose crabs, at most 20.
- Petting: the same control that pets a chicken in a pen also pets a turtle that stands out of its shell in front of you: wiggle row and hearts. A bonus, never a need.

4. IT KNOWS WHERE WATER IS (its main use)
- Put down, it waits 1 second, sniffs (sniff row), turns, then walks at 25 in a straight line toward the nearest drinking place that has water left right now: spring,
  pool, pond or lake shore, any distance inside sector 1. It goes round walls, rocks and fires with the normal step.
- It leaves a line of small footprints for 30 seconds, so the direction can be read even if you see only left or right in the picture. Clients draw them from its positions.
- Somebody walking close still sends it into its shell; it goes on after that. So step back and watch.
- At the water it drinks and lives around that spot like a wild one until nobody has been near for 60 seconds.
- Hint the first time you carry one: "Put it down and watch where it goes." No arrow, no marker, no text about water.
- Works for everybody who sees it, so somebody may follow your turtle.

5. THE SHELL
- TURTLE_CAN_DIE true: 3 heavy strikes or 3 pickaxe hits on the same turtle within 20 seconds kill it. It leaves 2 "meat" and 1 "turtle_shell". No action points.
- TURTLE_CAN_DIE false: nothing kills it. Instead one empty turtle_shell lies near each home, picked up like a material, back after 2 island days.
- "turtle_shell": item, one slot, never rots. Fill it at any drinking place like a coconut shell: "turtle_shell_water", 4 drinks of the same size as a drink from the coconut shell.
  Never cracks: empty, it is a turtle_shell again. Puts out fires like the coconut shell. It takes as many portions from the spot as go in, and never more than are left.
- Not in this build: soup, catching rain. Note them in docs/ as later uses.

6. BABY TURTLES, ONLY TO LOOK AT
- One nest each on Palm Coast and White Sands, a low mound 200 to 300 units from the water. Every second island day at nightfall 7 hatchlings dig themselves out one after the other
  and crawl to the sea at 14, with small tracks; now and then one tumbles onto its back and turns over. At the water they are gone. The nest stays open until morning.
- Worked out by each client from the island clock and the nest's key alone. Nothing is sent or saved, and they react to nobody. So everybody sees the same and they
  give nobody away. Nobody can pick them up or hurt them.
- They are sea turtles. The grown ones come with the water update, not now.

7. EVERYWHERE AN ITEM IS LISTED
ITEMS, TOOLS uses, ITEM_USE (short), pictures, lang/, docs/materials-and-recipes.md, docs/art-list.md, docs/decisions.md, F1 give menu, test island. F1 buttons: a turtle here, put one in my
arms, hatch the nests now.

NOT IN THIS BUILD
Taming, names, pens for turtles, breeding, grown sea turtles, swimming, soup, sounds.

TESTS MUST COVER
From 20 random places the turtle's first 60 units go toward the nearest drinking place with water, and to the next one when that is dry; walls in between; a hidden player at 41 to 220
units never scares it; normal hits never hurt it; three heavy hits do, spread over more than 20 seconds they don't; shell and meat appear exactly once when two people hit together; the
bowl holds 4 drinks, never cracks, never takes more than the spot has; both settings of the switch; chickens can still be carried, put in pens and petted; an old save with a carried
chicken; saving and loading with a turtle in the arms and loose; hatchlings are in the same place on two clients; no home in Broken Wood.

LIST FOR BISCU TO TEST
1. Find a turtle at a pond. Does it look alive, or like a stone?
2. Walk up to it, then wait. Do you like how it looks out again?
3. Carry it far away, put it down, step back. Do you understand that it shows you water, without me telling a friend?
4. Too slow, or just right?
5. Break one open. Does it feel like a real choice?
6. F1, hatch the nests, and watch the babies until they reach the sea.
