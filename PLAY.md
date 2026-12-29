# How to play Beyond the Reef

This describes the experimental version (0.10). `docs/materials-and-recipes.md` has every number.

**Start:** open the game → type your name → **Wake up on the island**. You land on the shared island with everyone else. Nothing to host or type in.
In the experimental exe, it opens your own island instead, because the online server runs an older version.
**Practise alone:** **Practise alone** gives you a private Sector 1 island (the big map isn't ready yet). To play with a second window on the same PC, use **Play with a friend on this PC** at the bottom.
**Try the server setup on one PC:** double-click `Test server.bat` (a local island server plus two player windows; click a window to control it).
The real island server is explained in `server/README.md`.

| Key | Does |
|---|---|
| WASD / arrows | move |
| E | pick up materials, add a part to a blueprint, open the crafting table, cook on or feed a campfire, pick coconuts or berries, search wreck, drink, take from stash, pick up, fish. Point at an item with the mouse to take exactly that one |
| 1 / 2 | select that slot; press the number again to eat or drink it, or, for anything else, to select nothing and use your fists |
| R | store the selected item in the stash you're next to |
| B | the wheel: everything you can make, in six groups (Tools, Fire, Camp, Building, Animals, Fight). Pick one, then click the ground to put its blueprint down (right click or Esc cancels). Mouse wheel or the tabs change group |
| X | break a campfire or wall you're next to (slow and loud), or remove your own unfinished blueprint (points come back, the parts drop) |
| G | drop the selected item |
| Q | give the selected item to the nearest survivor (1.5 s, they see it coming) |
| Left mouse (or F) | strike where you aim: tap = light; keep holding ~0.75 s (an orange ring fills) and it charges into a heavy (red wedge, "HEAVY!" pop), let go and it swings at once; breaks guard |
| Right mouse (or V) | guard (hold): you walk slowly; raise it just as a hit lands = parry. Pressed during your own attack or throw, it calls it off (the stamina stays spent) |
| Space | step: quick dodge in your move direction (backwards if you stand still), costs stamina; while sprinting it is a dash. Also works while an attack is charging (not once it is heavy): you dash and keep charging |
| Shift (hold) | sprint, uses the same stamina bar as fighting |
| Ctrl | crouch: tap to switch, or hold. Half speed, almost silent |
| Z (hold) | aim and throw the selected item; right click calls it off |
| E / C / X | next to a downed survivor: rob / revive (4 s) / finish off (3 s, permanent death). Somebody who collapsed from hunger needs food or water in your hand (C) |
| Enter | talk (only people nearby see the bubble) |
| T / Shift+T | time speed x1 / x10 / x60 / x600 (admin mode only) |
| P / O | testing, admin mode only: +10 action points / points to 0 |
| F1 | player or admin mode, and the debug menu (host and admins only) |
| M | your own map (a dipped pen in hand draws on it) |
| - and = / mouse wheel | three views, near to far; in admin mode out over the whole island, click to teleport |
| K | skills: the seven skills, the Survival level and what they give you now |
| H | list of keys |
| Esc | menu and settings (screen, keys, text size) |

**Action points:** whoever hosts picks "Action points" or "Real time" in the menu, and a refill time of 6, 12 or 24 hours. A new player has 70 points and gets 5 at each refill, also while asleep or while the island is closed. Fishing costs 1 point per finished cast. Trees and rocks take their points when they come down. Placing a blueprint costs points too: campfire 2, leaf stash 1, leaf wall 1. They come back if you remove an unfinished one with X, or if nobody touches it for a game day. Fighting and everything else is free. After dying you keep your points, with at least 10. Refills follow the time speed, so at x60 a 6 hour refill takes 6 minutes. Costs are in `AP_COSTS` in `scripts/tune.gd`.

**Dragging:** you can also drag an item from a slot onto a blueprint, on the ground or on the crafting table. Items are never dragged onto each other.

**The marker:** a small arrow shows the nearest thing you can use with E.

**Materials and building:** branches, stones, palm leaves, vines, moss and dry grass lie around the island; picking one up takes a few seconds and is free. One per slot. Anyone can add to a blueprint. Only its owner can remove it, which drops the parts. The blueprint fills in as materials go in, and standing close shows what is still missing. A raw fish feeds 70% of what a cooked one does.

**Coconuts:** put the coconut down (G) and hit it with a stone in your hand: it breaks into two halves. Flint, a knife or fists don't open it. A half gives 10 food and a little water and leaves an empty shell. Hit a shell with a stone for husk. An empty shell held at a drinking spot fills with two drinks; after the second it cracks.

**Fire:** a finished campfire has its wood laid but is not lit. Make tinder (B, Fire: husk, dry grass or a branch, plus a stone you get back) and put it on the fire with E. Then light it with a fire bow (branch and fibre; good for 5 fires) or with flint and a piece of plane steel from the wreck (never wears out). Lighting always works and costs 1 point. A branch burns 1 minute and a log 5, in real time. A well fed fire grows big; a hungry one sinks to embers, and a branch on embers brings it back for free. Standing in the flames hurts.

**Torches:** made from branch, resin, dry grass and fibre. Light it at any fire, or at the smoking plane on day 1. It burns for 4 minutes and also lights campfires without tinder. With a lit torch selected, E sets a leaf wall or leaf stash alight; it takes a minute to burn and everyone nearby sees the smoke. Log walls only burn after someone smears resin on them. E with a bottle or a full shell selected puts a fire out.

**Clay:** dig it up at lake and river banks. E on a wall with clay selected makes it fireproof for 3 game days.

**Drawing:** make a pen (B, Tools: branch and flint; you get the flint back), then dip it in charcoal. Charcoal comes from logs: after 2 minutes in the flames a log breaks into a black pile with glowing edges. Put the fire out with water, then press E with an empty hand to take a piece (two per log), or E holding a dry pen to dip it straight in the pile. A pen draws 5000 pixels and then breaks; erasing is free. **M** opens your own map, which takes no slot, is yours alone and stays with you when you die. Without a dipped pen in your selected slot you can only look. A **sign** (B, two planks) is drawn on the same way with E; everyone sees it, one person draws at a time. A hit closes the drawing screen.

**Food and water:** there is plenty of food. Coconuts give 20, berries 10 (they spoil after 2 game days), fish 25 when cooked and 17.5 raw. A place can be picked or fished empty and is full again after 6 game hours. Drinking is free: press E at the lake shore or any river bank (the sea is salt), or at a spring or rain pool. An empty drinking spot also fills in 6 game hours.

**Offline:** while your survivor sleeps, hunger and thirst drop at a third of the speed and stop at 10. Time only passes while the island is running (the server, or whoever hosts).

**Fishing:** near bubbling water, press E. You can walk around inside the faint ring while the line is out; leaving it stops the fishing. A cast takes about 10 s and half come up empty. Each fish gives 10 Fishing XP. Raw fish rots in about a day.

The island server runs all the time and saves by itself. When you quit, your survivor sleeps where you left them.
All numbers (drain rates, loot, timings) are in `scripts/tune.gd`.
Rules self-test: `Godot_v4.8-stable_win64_console.exe --headless --path "D:\Monkey Island" -s res://tests/selftest.gd`

**Fighting:** aim with the mouse. A quick punch shows a wedge for about a third of a second before it lands, so you can see it coming. Guard beats strike, heavy beats guard, step beats heavy. Stamina (green bar) pays for strikes, blocks and steps, and its cap shrinks when you are hungry or thirsty. You fight with the selected item: anything that isn't a weapon (or an empty slot) fights like a fist; a branch, a stone and both axes are weapons. You have 100 health and damage is a small random range (quick / heavy): fists 2-5 / 6-10, branch 4-6 / 8-12, stone 5-7 / 10-14, flint axe 8-9 / 15-19, stone axe 10-14 / 20-28. The shield covers the quarter circle in front of you and you turn slowly behind it. At 0 HP you are downed, not dead: you bleed out unless someone revives, robs or finishes you. You get 90 s the first time, then 60 s, then 30 s, and 90 s again after 10 minutes without a fight. A revive gives no immunity. All combat numbers are in `scripts/tune.gd`.

## Debug menu (F1)

For testing. It works for the host of an island (and offline practice) and for island admins; the host checks every request. The game always starts in **player mode**, where F1 shows only the switch and zoom, teleport and every testing key are off, the same as for anyone else. Switch to **admin mode** to use them; "ADMIN" shows on your own screen. Switching back ends your cheats (items you gave yourself stay), and the clock pause and test survivor once nobody is in admin mode. Four tabs: **Player** (separate switches for endless points, can't be hurt, no hunger, no thirst and walk through things; sliders for walking speed, x1 to x10, and item slots, 2 to 10; fill or empty your bars, points, give), **Items** (any item, in alphabetical order with a search box, free building, remove a build), **World** (time speed and pause, time of day, refill or empty spots, a test survivor that stands still, guards, or attacks with quick or heavy hits, cheap (A) or expensive (B) prices for the whole island, info on screen, reset the island) and **Places** (teleport, map, beaches). "Debug on" shows while a cheat is active; **Turn all cheats off** ends them. Cheats never survive a restart. The online island can't be reset from the menu.

## Making things
Press **B** for the wheel, pick a thing, and click the ground: its yellow blueprint lies there. Stand by it and press **E** to add each part you carry. When the last one goes in, the thing is in your hand. **X** removes your blueprint and gives everything back.

- **What the wheel shows:** a new survivor sees only "?". A thing appears once you have held one of its parts.
- **The crafting table:** planks (1 log) and rope (2 fibre, 3 at prices B) are made only there. Press **E** at the table for its menu. **E** or a click on a slot puts a part on; click a part to take it back; click what it made (or press E) to pick it up.
- **Things already in the world:** hold the item and press E: clay on a wall, tinder on a campfire, a shell at water, a pen at charcoal.

| On the ground | Parts |
|---|---|
| Fibre | vine + leaf |
| Flint axe | branch + flint + fibre |
| Flint pickaxe (small rocks only) | branch + flint + fibre |
| Stone pickaxe (every rock; made at the crafting table) | branch + 2 stones + rope |
| Digging stick | branch + stone + fibre |
| Flint knife | flint + fibre |
| Flint spear | 2 branches + flint + fibre |
| Stone axe (cuts twice as fast; made at the crafting table) | branch + 2 stones + rope |
| Fishing rod | branch + fibre |
| Torch | branch + resin + dry grass + fibre |
| Fire bow | branch + fibre |
| Two coconut halves | coconut + stone (you keep the stone) |
| Tinder | husk, dry grass or branch + stone (you keep the stone) |
| Pen | branch + flint (you keep the flint) |
| Charcoal pen | pen + charcoal |


## Cutting trees
Select an axe and **swing** at the trunk (left mouse button). There is no bar: each hit shakes the tree and throws chips.

The stem tells you the size: thin, thicker, or very thick. Flint / stone axe swings:

| Tree | People, points | Swings | Gives | Back after |
|---|---|---|---|---|
| Fallen dry tree (lies on the ground) | 1, free | 4 / 3 | 1 log | 5 game days, when nobody is looking |
| Small | 1, 1 point | 8 / 6 | 2 logs, leaves, sometimes resin | 3 game days |
| Medium (sea almond, island pine, pale tree) | 1, 2 points | 14 / 10 | 5 logs, leaves, sometimes resin | 5 game days |
| Big (kapok, strangler fig, great pale tree, great pine) | 2, 3 points each | 16 / 12 each | 24 logs, leaves | 10 game days |

Small and medium trees fall away from you and hurt nobody. A big one falls to the side of the first cut, hurts whoever stands under it and leaves a hole in the leaf roof.
- When a giant leans and leaves drift down, don't stand on that side: it takes 40 health from whoever is under it.
- No cutting for 5 seconds after a fight. A cut left for 10 minutes closes up.
- **Testing alone (F1):** "Chop" under Test survivor does the second half, "One axe fells" (Player tab), "Regrow trees" and "Falling trees hurt" (World tab).
- Fishing needs a rod in your selected slot.

## Rocks, planting, flags and graves
- **Rocks:** swing a pickaxe at them. Small ones break alone, big ones need two people.
- **Planting:** select a seed, a root, berries or a whole coconut and pick Plant on the wheel (Camp). Look at the plant to see if it likes the light and the soil. Nothing dies if you leave it alone.
- **Your own flag:** build it (Camp), draw on it with a dipped pen, cut its shape with snips, and smear resin on it to seal it for good.
- **Graves:** E takes hold of a body. Hold E with a digging stick to bury it on grass or sand, then put a grave marker on the mound and draw on it.
- **Washed ashore:** circling gulls and junk along the water mean a piece of the plane is near.

## Tall grass, flat rocks and the wreck trail

- **Hide:** stand still in tall grass for a second and you are hidden from anyone more than a few steps away. Moving, hitting, talking or a lit torch gives you away.
- **Stashes and items** lying in tall grass can only be seen from close by. You always see a faint ring round your own.
- **Burn it:** E with a lit torch. The fire spreads to patches close by and takes leaf walls and leaf stashes inside. It grows back in 2 game days.
- **Flat rock:** E with a dipped pen draws on it like a sign. Tinder laid close by needs no stone.
- **Testing alone (F1):** "Regrow grass" (World tab).
