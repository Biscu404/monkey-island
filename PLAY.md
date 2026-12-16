# How to play Monkey Island (v1)

**Start:** open the game → type your name → **Play**. You land on the shared island with everyone else. Nothing to host or type in.
**Practice offline:** the small link under Play gives you a private island.
**Try the server setup on one PC:** double-click `Test server.bat` (a local island server plus two player windows; click a window to control it).
The real island server is explained in `server/README.md`.

| Key | Does |
|---|---|
| WASD / arrows | move |
| E | pick coconut, search wreck, drink at spring, take from stash, pick up |
| 1 / 2 | eat or drink what's in that hand |
| R | store a held item in the stash you're next to |
| B | build your stash (one each) |
| Q | drop |
| F / Space | hit the nearest survivor (interrupts what they're doing) |
| Enter | talk (only people nearby see the bubble) |
| T | time speed x1 / x10 / x60 / x600 (offline practice only) |
| K | skills: all 8 skills and what every level gives (preview, not trainable yet) |
| H | show controls, Esc back to menu |

The island server runs all the time and saves by itself. When you quit, your survivor sleeps where you left them.
All numbers (drain rates, loot, timings) are in `scripts/tune.gd`.
Rules self-test: `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Monkey Island" -s res://tests/selftest.gd`
