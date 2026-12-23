# Monkey Island — design one-pager

Plane crash survivors stranded on a tiny island. Food and water are scarce. Fight, trade, ally.
Rule of the project: **something playable right away, tested constantly, grown only from what proves fun.**

Items marked **(guess)** are my calls, not agreed yet. Change them freely. All numbers live in `scripts/tune.gd`.

## Version 1 scope

- **World:** one tiny island, cute bright shapes drawn in code (no art files yet). Plane wreck, 5 palm trees, 1 spring.
- **Movement:** WASD / arrows, live speed. No collisions with props yet **(guess)**.
- **Time dial:** every survival timer (hunger, thirst, regrowth, spoilage, healing) runs on world time. Set on the server (`--speed`), x1 / x10 / x60 / x600; in offline practice **T** cycles it. New islands start at **x60** (test mode). Actions and movement are always real time.
- **Needs:** hunger empties in 1 world day, thirst in half a day. When either is empty you lose health. Eat and drink while both are above 30 to heal slowly.
- **Death is permanent:** at 0 health (starved, dehydrated or beaten) you die. Your items drop where you fell, a body marks the spot for 2 world days, and your skills and XP are gone. You start over as a brand-new survivor from the menu (same name allowed, only your own key can use it).
- **Hands:** exactly 2 slots, one item each, no stacking.
- **Food and water:**
  - Plane wreck: finite opening loot (8 cans of beans, 8 water bottles). Searching takes 4 s and gives one random item.
  - Coconuts, berries and fish share one supply: 110% of the food the survivors burn (awake and asleep), for everyone who played in the last 3 days. Spots empty and refill. Water spots refill on their own in 6 hours and are not part of the supply. No seasons yet.
  - Coconuts spoil 3 world days after picking. Cans and bottles never spoil **(guess)**.
- **Actions take time and show a bar:** pick coconut 3 s, search wreck 4 s, drink at spring 3 s, eat/drink 2 s, build stash 3 s, take/store 1 s. Moving cancels an action. Getting hit interrupts it.
- **Stash:** one per player **(guess)**, 3 items in a leaf stash (12 in a chest), anyone can take from it (theft is allowed).
- **Fishing (Fishing skill, levels 1-4 built):** a jetty on the south-east beach. E casts: 10 s, 50% catch, raw fish = 25 food, rots in 1 world day. 10 Fishing XP per fish (level L to L+1 costs 50 + 25×L). Level 1 casts 10% faster, 2 catches 60%, 3 adds big fish (50 food, 10% of catches), 4 fish stay fresh 25% longer. Fish never run out **(skills doc; playtest whether this kills scarcity)**.
- **Give:** G hands what you hold to the nearest awake survivor: 1.5 s bar everyone sees ("Giving to Bob"), cancelled by moving or a hit, fails if their hands are full. The server logs every give.
- **Admins:** names in `server/admins.txt` (tied to their PC's key) switch admin mode on in the F1 menu to zoom, teleport, change the island's time speed and use the testing keys. Everyone starts in player mode, and the host checks every request.
- **Combat (strike / guard / step):** the server decides every hit. Strike = ~0.3 s visible wind-up wedge (fists), then a hit in the aimed arc; hold ~0.6 s to charge a heavy (let go and it swings 0.7 s later; breaks guard). Guard blocks light strikes from the front (costs stamina), raised just as a light hit lands (0.45 s window) it is a parry that staggers the attacker; walking slows. Step = short dodge with brief invulnerability, costs stamina. Guard beats strike, heavy beats guard, step beats heavy (and leaves the heavy attacker stuck recovering). Hits from behind do x1.5 and ignore guard. Any held item fights like a fist; a branch (reach) and a stone (slow, hard) are test weapons. Stamina is shared by all of it and capped by food/water. 0 HP = downed (bleeds out in 90, then 60, then 30 s; 90 again after 10 minutes without a fight): others can rob, revive (no immunity afterwards) or finish off (permadeath). Numbers: `scripts/tune.gd`.
- **Chat:** Enter to talk. Speech bubbles only reach players within shouting range.
- **Sleeping:** when you disconnect your body stays, asleep and protected (can't be hit, gets hungry and thirsty at a third of the speed, stopping at 10). Your stash is not protected. Press Play again to wake it. Your name is tied to a secret key saved on your PC, so nobody else can wake your body; they get Name2.
- **Multiplayer:** one island server (the same game run headless with `--server`, server-authoritative). It runs 24/7 on a free Oracle Cloud server (`server/README.md`). Everyone's game has its address built in: open it, type a name, press Play. No IPs, no hosting, no VPN. Offline practice = a private island on your own PC.
- **Persistence:** the island keeps running while players are offline, as long as the server is up. It saves every 20 s and on shutdown. See `server/README.md`.

## Later / parking lot

- Skills with levels; teaching and watching others to learn.
- Tech added live: fishing, fish traps, water mill, containers.
- Seasons (normal ~80-90%, harsh ~55-65% supply), catch-up drops, rescue / ending.
- Day/night look, weather, sounds, real pixel art (CC0 tiles).
- Trading UI, alliance markers, stash locks or hiding.
- Several islands / server browser, mobile.
- Research doc: https://claude.ai/artifact/RBXpeBV27HmtmsA8dV4YPb
