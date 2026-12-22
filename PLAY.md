# How to play Monkey Island (v1)

**Start:** open the game → type your name → **Play**. You land on the shared island with everyone else. Nothing to host or type in.
**Practice offline:** the small link under Play gives you a private island.
**Try the server setup on one PC:** double-click `Test server.bat` (a local island server plus two player windows; click a window to control it).
The real island server is explained in `server/README.md`.

| Key | Does |
|---|---|
| WASD / arrows | move |
| E | pick coconut, search wreck, drink at spring, take from stash, pick up, fish (on the jetty) |
| 1 / 2 | select that slot; press the selected slot's number again to eat or drink it |
| R | store the selected item in the stash you're next to |
| B | build your stash (one each) |
| Q | drop the selected item |
| G | give the selected item to the nearest survivor (1.5 s, they see it coming) |
| Left mouse (or F) | strike where you aim: tap = light; keep holding ~0.6 s and it charges into a heavy (red wedge, "HEAVY!" pop), let go to swing it; breaks guard |
| Right mouse (or V) | guard (hold): you walk slowly; raise it just as a hit lands = parry |
| Space | step: quick dodge in your move direction (backwards if you stand still), costs stamina |
| E / C / X | next to a downed survivor: rob / revive (4 s) / finish off (3 s, permanent death) |
| Enter | talk (only people nearby see the bubble) |
| T / Shift+T | time speed x1 / x10 / x60 / x600 (island admins and offline practice only) |
| P / O | testing, host and admins only: +10 action points / points to 0 |
| K | skills: all 8 skills and what every level gives. Fishing levels 1-4 work now; the rest is the plan |
| H | show controls, Esc back to menu |

**Action points:** whoever hosts picks "Action points" or "Real time" in the menu, and a refill time of 6, 12 or 24 hours. A new player has 40 points and gets 5 at each refill, also while asleep or while the island is closed. Fishing costs 1 point per finished cast. Fighting and everything else is free. After dying you keep your points, with at least 10. Refills follow the time speed, so at x60 a 6 hour refill takes 6 minutes. Costs are in `AP_COSTS` in `scripts/tune.gd`.

**Fishing:** walk to the jetty on the south-east beach and press E. A cast takes about 10 s and half come up empty. Each fish gives 10 Fishing XP. Raw fish rots in about a day.

The island server runs all the time and saves by itself. When you quit, your survivor sleeps where you left them.
All numbers (drain rates, loot, timings) are in `scripts/tune.gd`.
Rules self-test: `Godot_v4.8-stable_win64_console.exe --headless --path "D:\Monkey Island" -s res://tests/selftest.gd`

**Fighting:** aim with the mouse. A strike shows a wedge for about half a second before it lands, so you can see it coming. Guard beats strike, heavy beats guard, step beats heavy. Stamina (green bar) pays for strikes, blocks and steps, and its cap shrinks when you are hungry or thirsty. You fight with the selected item: anything that isn't a weapon (or an empty slot) fights like a fist; a stick (long reach) and a rock (slow, hard) lie near the starting beach. At 0 HP you are downed, not dead: you bleed out in 90 s unless someone revives, robs or finishes you. All combat numbers are in `scripts/tune.gd`.
