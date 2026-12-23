# How to play Monkey Island (v1)

**Start:** open the game → type your name → **Play**. You land on the shared island with everyone else. Nothing to host or type in.
**Practice offline:** the small link under Play gives you a private island.
**Try the server setup on one PC:** double-click `Test server.bat` (a local island server plus two player windows; click a window to control it).
The real island server is explained in `server/README.md`.

| Key | Does |
|---|---|
| WASD / arrows | move |
| E | pick up materials, add them to an outline, cook on or feed a campfire, pick coconuts or berries, search wreck, drink, take from stash, pick up, put something on the crafting table or take it back, fish. Point at an item with the mouse to take exactly that one |
| 1 / 2 | select that slot; press the number again to eat or drink it, or, for anything else, to select nothing and use your fists |
| R | store the selected item in the stash you're next to |
| B | your notebook: what you have discovered and its parts. Click a building, then the ground (right click or B cancels) |
| X | break a campfire or wall you're next to (slow and loud), or remove your own unfinished outline (points come back, the parts drop) |
| Drag a slot onto the other | make things: combine the two items |
| Drag a slot onto the world | use it on a blueprint, fire, wall, stash, crafting table or water |
| Right click a half-made thing | take it apart: every part and point comes back |
| Q | drop the selected item |
| G | give the selected item to the nearest survivor (1.5 s, they see it coming) |
| Left mouse (or F) | strike where you aim: tap = light; keep holding ~0.6 s and it charges into a heavy (red wedge, "HEAVY!" pop), let go to swing it; breaks guard |
| Right mouse (or V) | guard (hold): you walk slowly; raise it just as a hit lands = parry |
| Space | step: quick dodge in your move direction (backwards if you stand still), costs stamina |
| E / C / X | next to a downed survivor: rob / revive (4 s) / finish off (3 s, permanent death) |
| Enter | talk (only people nearby see the bubble) |
| T / Shift+T | time speed x1 / x10 / x60 / x600 (admin mode only) |
| P / O | testing, admin mode only: +10 action points / points to 0 |
| F1 | player or admin mode, and the debug menu (host and admins only) |
| M | your own map (a dipped pen in hand draws on it) |
| - and = / mouse wheel | admin mode only: zoom out over the island, click to teleport |
| K | skills: all 8 skills and what every level gives. Fishing levels 1-4 work now; the rest is the plan |
| H (hold) | show controls, Esc back to menu |

**Action points:** whoever hosts picks "Action points" or "Real time" in the menu, and a refill time of 6, 12 or 24 hours. A new player has 40 points and gets 5 at each refill, also while asleep or while the island is closed. Fishing costs 1 point per finished cast. Placing an outline costs points too: campfire 2, leaf stash 1, leaf wall 1. They come back if you remove an unfinished one with X, or if nobody touches it for a game day. Fighting and everything else is free. After dying you keep your points, with at least 10. Refills follow the time speed, so at x60 a 6 hour refill takes 6 minutes. Costs are in `AP_COSTS` in `scripts/tune.gd`.

**Materials and building:** branches, stones, palm leaves, vines, moss and dry grass lie around the island; picking one up takes a few seconds and is free. One per slot. Anyone can add to an outline. Only its owner can remove it, which drops the parts. The outline fills in as materials go in, and standing close shows what is still missing. A campfire burns one branch every 6 game hours and, once out, needs a branch and then dry grass. A raw fish feeds 70% of what a cooked one does.

**Coconuts:** drag a stone onto a coconut (or the other way round) to crack it: one half stays in your hand and one drops. A half gives 10 food and a little water and leaves a shell and some husk. An empty shell held at a drinking spot fills with two drinks; after the second it cracks.

**Fire:** a finished campfire has its wood laid but is not lit. Make tinder (drag a stone onto husk, dry grass or a branch) and put it on the fire with E. Then light it with a fire bow (drag fibre onto a branch; good for 5 fires) or with flint and a piece of plane steel from the wreck (never wears out). Lighting always works and costs 1 point. Feed it branches or resin, or it goes out.

**Torches:** made by hand from branch, resin, dry grass and fibre. Light it at any fire, or at the smoking plane on day 1. It burns for 4 minutes and also lights campfires without tinder. With a lit torch selected, E sets a leaf wall or leaf stash alight; it takes a minute to burn and everyone nearby sees the smoke. Log walls only burn after someone smears resin on them. E with a bottle or a full shell selected puts a fire out.

**Clay:** dig it up at lake and river banks. E on a wall with clay selected makes it fireproof for 3 game days.

**Drawing:** drag flint onto a branch for a pen (you keep the flint), then drag charcoal onto the pen. Charcoal comes from a campfire that burned out: a black pile lies on it. Drag it into a slot, or press E with an empty hand selected (two pieces per fire). You can also drag a dry pen straight onto the pile. A pen draws 2048 pixels and then breaks; erasing is free. **M** opens your own map, which takes no slot, is yours alone and stays with you when you die. Without a dipped pen in your selected slot you can only look. A **sign** (B, two planks) is drawn on the same way with E; everyone sees it, one person draws at a time. A hit closes the drawing screen.

**Food and water:** coconuts (20 food), berries (10, spoil after 2 game days) and fish (25 when cooked, 17.5 raw) share one supply. The island grows 110% of the food its survivors burn, counting everyone who played in the last 3 game days, and the spots together hold about a day and a half of it (in a small group, at least one portion each). A spot can be picked or fished empty and fills again over time. Drinking is free and separate: an empty drinking spot fills in 6 game hours.

**Offline:** while your survivor sleeps, hunger and thirst drop at a third of the speed and stop at 10. Time only passes while the island is running (the server, or whoever hosts).

**Fishing:** near bubbling water, press E. You can walk around inside the faint ring while the line is out; leaving it stops the fishing. A cast takes about 10 s and half come up empty. Each fish gives 10 Fishing XP. Raw fish rots in about a day.

The island server runs all the time and saves by itself. When you quit, your survivor sleeps where you left them.
All numbers (drain rates, loot, timings) are in `scripts/tune.gd`.
Rules self-test: `Godot_v4.8-stable_win64_console.exe --headless --path "D:\Monkey Island" -s res://tests/selftest.gd`

**Fighting:** aim with the mouse. A quick punch shows a wedge for about a third of a second before it lands, so you can see it coming. Guard beats strike, heavy beats guard, step beats heavy. Stamina (green bar) pays for strikes, blocks and steps, and its cap shrinks when you are hungry or thirsty. You fight with the selected item: anything that isn't a weapon (or an empty slot) fights like a fist; a branch, a stone and both axes are weapons. You have 100 health and damage is a small random range (quick / heavy): fists 2-5 / 6-10, branch 4-6 / 8-12, stone 5-7 / 10-14, flint axe 8-11 / 16-22, stone axe 10-14 / 20-28. The shield covers the quarter circle in front of you and you turn slowly behind it. At 0 HP you are downed, not dead: you bleed out unless someone revives, robs or finishes you. You get 90 s the first time, then 60 s, then 30 s, and 90 s again after 10 minutes without a fight. A revive gives no immunity. All combat numbers are in `scripts/tune.gd`.

## Debug menu (F1)

For testing. It works for the host of an island (and offline practice) and for island admins; the host checks every request. The game always starts in **player mode**, where F1 shows only the switch and zoom, teleport and every testing key are off, the same as for anyone else. Switch to **admin mode** to use them; "ADMIN" shows on your own screen. Switching back ends your cheats (items you gave yourself stay), and the clock pause and test survivor once nobody is in admin mode. Four tabs: **Player** (endless points, can't be hurt, walk through things, 10 slots, walking speed, fill or empty your bars, points, give), **Items** (any item, in alphabetical order with a search box, free building, remove a build), **World** (time speed and pause, time of day, refill or empty spots, a test survivor that stands still, guards, or attacks with quick or heavy hits, cheap (A) or expensive (B) prices for the whole island, info on screen, reset the island) and **Places** (teleport, map, beaches). "Debug on" shows while a cheat is active; **Turn all cheats off** ends them. Cheats never survive a restart. The online island can't be reset from the menu.

## Making things
Everything starts as a yellow blueprint, and you fill it by dragging things onto it. What you are making decides where the blueprint is.

- **In your hands:** drag one held item onto the other. Two parts are done at once. With more parts you hold a half-made thing; drag the next part onto it. If two things can become more than one, pick a picture.
- **On the crafting table:** drag the parts onto the table (or E). Planks (1 log) and rope (2 fibre, 3 at prices B) are made only there. E with an empty hand takes a part back.
- **On the ground:** pick a building in the notebook (B), click the ground, then drag the materials onto the outline (or E).
- **The notebook** only shows things you have discovered: a page appears once you have held all its parts, or made it. A new survivor starts with an empty one.

| Made by hand | Parts |
|---|---|
| Fibre | vine + palm leaf |
| Flint axe | branch + flint + fibre |
| Stone axe (cuts twice as fast) | branch + stone + rope |
| Fishing rod | branch + fibre |
| Torch | branch + resin + dry grass + fibre |
| Fire bow | branch + fibre |
| Two coconut halves | coconut + stone (you keep the stone) |
| Tinder | husk, dry grass or branch + stone (you keep the stone) |
| Pen | branch + flint (you keep the flint) |
| Charcoal pen | pen + charcoal |

- With an axe selected, **E** fells a small tree (2 logs, sometimes resin). It grows back in 3 game days.
- Fishing needs a rod in your selected slot.
