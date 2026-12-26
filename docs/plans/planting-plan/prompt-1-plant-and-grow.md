HISTORY, 25 December 2026: BUILT, experimental version (0.10). Don't build from this file. Its numbers and rules may be out of date; food is plentiful now (no scarcity, no supply formula).

---

PLANTING, PROMPT 1: PLANT IT, LEAVE IT, PICK IT

GOAL
A survivor can grow useful things near camp, without daily chores, and gets a surprise from
seeds nobody can name. It should make fibre less of a grind and give a group something worth
hiding, sharing and stealing. It must not replace going out to find food.
Players find out by looking what a plant likes. There is never a table, a score or a timer on
screen.
Plan: the Claude Doc "Planting: three ways to do it",
https://claude.ai/artifact/JHkzwaypUE1N2WjzDmSxpc. Build only what is written here. Mixing two
seeds, strong plants, banana, gourd and compost come in later prompts. Don't prepare screens or
empty entries for them.

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4.8, GDScript). Read
  docs/working-rules.md first, then docs/decisions.md.
- Start from the newest combined version: ask the coordinator which branch that is. Other
  threads change the same files. Merge the newest version again before you finish, and keep
  their work.
- One branch, one draft pull request. Don't merge it.
- The server decides every rule. Clients only show it.
- All numbers go in scripts/tune.gd with a short comment. They are starting guesses to test.
- Put the rules in a new file, scripts/plants.gd. Don't let world.gd grow more than it must.
- Do NOT change SAVE_VERSION: another number throws the whole island away. The new list of
  plants is empty when an old save loads. Raise PROTOCOL by one above the newest number.
- Write tests for the rules first (tests/plant_checks.gd). `python tools/check.py` must show
  PASS before you say anything is done. Don't wrap it in a timeout: killing it leaves its
  servers running.
- Update docs/decisions.md and docs/materials-and-recipes.md.
- Only ever update D:\Monkey Island\build\MonkeyIsland.exe. Never make a second, separately
  named exe. ASK BISCU BEFORE REPLACING IT. Give him a list of things to test with it.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- Don't touch the online server or the friend's zip.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu what
  you adapted. If a rule can't be built as written, ask; don't guess.

THE SEVEN PLANTS (days are game days, for a plant that is "okay")
| Plant        | You plant          | Light | Loves soil | Hates soil | First | Then every | Gives            | Lives for  |
| Berry bush   | berries            | any   | earth      | -          | 3     | 2          | 2 berries        | 5 harvests |
| Coconut palm | a whole coconut    | sun   | sand       | wet        | 8     | 2          | 1 coconut        | always     |
| Sweet potato | a sweet potato     | sun   | earth      | wet        | 3     | -          | 3 sweet potatoes | 1 harvest  |
| Carrot       | a carrot           | shade | earth      | sand       | 3     | -          | 3 carrots        | 1 harvest  |
| Pumpkin      | a pumpkin seed     | sun   | wet        | sand       | 5     | 4          | 1 pumpkin        | 3 harvests |
| Taro         | a taro             | shade | wet        | sand       | 4     | -          | 3 taro           | 1 harvest  |
| Rope bush    | a rope bush cutting| any   | wet        | sand       | 3     | 2          | 2 fibre          | 5 harvests |
- New food (raw / cooked on a campfire like fish / days it keeps raw): sweet potato 8 / 15 / 10,
  carrot 10 / not cooked / 5, pumpkin 20 / 40 / 10, taro 4 / 20 / 10. Cooked ones keep 2 days.
- Eating raw taro also costs 5 health: "Your mouth burns. Taro needs a fire." Never below 1 health.
- Eating a pumpkin, raw or cooked, leaves 1 pumpkin seed in the same slot. Seeds and cuttings
  don't rot.
- A rope bush left alone for 2 days after it is ripe also gives 1 cutting at that harvest.
- Sweet potato, carrot and taro are both food and the next plant: eat 2 and replant 1, or replant
  all 3.

WHERE THE FIRST ONES COME FROM
- Berries and coconuts: the wild ones that are there.
- Wild carrots: a new kind of material spot at trees in forest. Wild pumpkins: on open grass. Rare:
  about 1 for every 12 vine spots, and they come back after 3 game days. Picking is free.
- Sweet potato, taro and rope bush: only from strange seeds (below) and from other plants.

LIGHT AND SOIL
- Light has two values. Shade = under the leaf roof (island_decor.gd, under_canopy; check that a
  felled giant's hole counts as sun on the server too) or within 60 units of a leaf shade.
  Everything else is sun, also at night.
- Soil has three values. Wet = within 180 units of a river or lake (the same distance as moss).
  The sea doesn't count. Otherwise sand, or earth (grass and forest ground).
- Mood:
    sad   = the wrong light, or the soil it hates
    happy = the right light (or any) and the soil it loves
    okay  = everything else
- Speed: happy 1.25, okay 1, sad 0.5. A sad plant never dies of it.
- Mood shows only in the picture: happy stands upright in bright colours, okay is as drawn, sad
  hangs and is paler. When you point at a sad plant, one line says why: "It wants more sun.",
  "It wants shade.", "It doesn't like this soil."
- Light can change: felling a giant or losing a leaf shade changes the mood at once.
- New build on the wheel (Camp): leaf shade, 2 branches and 2 leaves, 1 action point. A low leaf
  roof on sticks. You can walk under it, it burns and breaks like a leaf wall.

PLANTING
- One new entry on the wheel (B), in Camp: "Plant". It works with the plantable thing in the
  selected slot. With anything else it says "Hold something that grows."
- It shows the normal placing outline: white where it can stand, red where it can't. When this
  survivor has already grown this plant to "full", the outline shows what they learned: green for
  happy, white for okay, yellow for sad. That knowledge is lost at death, like recipes.
- Red on: water, rock, floors and bridges, within 40 units of another planted plant (100 for a
  palm), and wherever a campfire may not be built.
- Planting takes 2 seconds and 1 action point. It uses up the one item.
- A survivor can have 7 living plants. An eighth: "You can't look after more than seven."
- When a survivor dies, their plants stay and belong to nobody.

GROWING
- Four looks: sprout, young, full, ripe. The first three take a third of the time each.
- Growth follows the island's clock, also while everyone sleeps. Do NOT tick every plant every
  step: save when it was planted and how much it had grown at the last change of speed, and work
  the rest out when needed.
- Water: one drink from a shell of water makes a plant grow 1.5 times as fast for 1 game day, on
  top of its mood. Not more than one at a time. Watering is free, takes 1 second and is never
  needed. The soil looks darker while it lasts.
- Nothing ever dies because nobody came. A ripe plant waits with one harvest on it.
- After its last harvest the plant withers and leaves the spot free.
- Trees and material spots that grow back must wait while a plant is in their place, as they do
  for builds. Nothing can be built on a plant.

PICKING, STEALING, PULLING UP
- E picks a ripe plant: 3 seconds, free, by anyone. What doesn't fit in your slots lands at your
  feet. The owner gets no message.
- Hold E for 5 seconds to pull a plant up: 1 action point, a noise others nearby can notice (use
  the noise system that is there), gone for good. If it was at least full grown, you get back
  what is planted to grow it. This is open to anyone, the owner too (free for the owner).

STRANGE SEEDS
- Picking dry grass, moss or wild berries has a 1 in 12 chance to also give 1 strange seed. It
  goes in a free slot, else it lands at your feet.
- What it is, is decided when it is PLANTED: sweet potato, taro or rope bush, equal chances. Clients
  are not told which until the plant is "young". Until then it shows as "Something is growing."
- The outline for a strange seed is always white or red. While unknown, its mood is not shown and
  not sent. The speed does follow what its real kind likes.
- The first time a survivor sees their strange plant turn young, they get one short line: "It's
  a rope bush."

FOOD SUPPLY
- Planted food is on top of the shared food supply. It must not make wild spots grow less, and
  planted plants are not in food_held() or food_limit(). The rare wild carrots and pumpkins are
  outside it too.

SCREEN
- Pointing at a plant shows its name, its look in one word and what E does. No numbers and no
  timers.

NETWORK
- Send the full list of plants when a player joins, then only changes (planted, new look or
  mood, watered, picked, gone), the way felled trees are sent. Nothing about plants in the regular
  state update.

SKILLS
- If the Foraging skill is in the version you start from: a harvest of a planted plant gives the
  same XP as picking one material, only when the plant is ripe. Change nothing else in skills.

BOTS
- Bots may pick ripe planted food like a wild spot if that is a small change. They don't plant.
  If it is not small, leave them alone and say so.

ART
- Biscu asked for alpha art in Aseprite: extend the scripts in tools/ (Aseprite on his PC:
  D:\aseprite\build\bin\aseprite.exe). 1 art pixel = 2 world units. A survivor is 26 art pixels
  tall. Same muted colours, 3/4 view, light from the top left. No black outlines.
- One shared sprout picture. Then young, full and ripe for each of the seven, and a
  sad version (hanging, paler) of young, full and ripe. Ripe must be clear
  from across the screen by colour and shape: red berries, a brown coconut, yellowed leaves with
  potatoes showing in the soil, orange carrot tops, a big orange pumpkin, pale strips of bark on the
  rope bush.
- Use the berry bush and the coconut palm of the newest version for "full" and "ripe".
- Item pictures: every new item, the leaf shade, and the wild carrot and pumpkin spots.
- Show Biscu a screenshot in the game before you ask about the exe.

TESTS, AT LEAST
- Each plant ripens at its time: happy, okay, sad, watered.
- Light and soil at known places, under a leaf shade, and before and after felling a giant.
- Growth is the same whether the clock moves in small steps or one big jump, and over a save and
  load halfway.
- Limit of seven, spacing, points taken once, refused planting takes nothing.
- A client is never sent the kind of an unrevealed strange plant.
- Two players picking the same plant at once: only one gets it.
- An old save loads with no plants. Planted food doesn't change the shared supply.

FOR BISCU TO TEST (admin time speed makes this quick)
1. Plant a carrot in the forest and one on open grass. Can you see which is happy?
2. Build a leaf shade over the sad one. Does it cheer up?
3. Plant a coconut on the beach and a pumpkin by the lake.
4. Pick dry grass and moss until you find a strange seed. Plant it. Was the surprise fun?
5. Without reading anything, could your friend work out what a plant likes?
6. Leave the island while something grows and come back.
7. Let your friend steal your harvest, then pull a plant up.
8. Make rope from a rope bush and compare it with collecting vines and leaves.
9. Do seven plants feel like too few, enough or too many?
