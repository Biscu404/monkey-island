# How to play Monkey Island (v1)

**Start:** double-click `Play.bat` → type your name → **Play solo**.
**Try multiplayer on one PC:** double-click `Test 2 players.bat` (two windows; click a window to control it).
**With friends:** you click **Host a game**. Your IP shows top-right ("Friends join: ..."). Friends open the game, type that IP, click **Join**.
Same Wi-Fi works directly. Over the internet, the easiest way is everyone installing Tailscale and using the host's Tailscale IP. Port is 24565 (UDP); Windows may ask to allow Godot through the firewall the first time, say yes.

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
| T | time speed x1 / x10 / x60 / x600 (host only) |
| H | show controls, Esc back to menu |

The host's island saves automatically and continues next time. Menu → "Start a fresh island" wipes it.
All numbers (drain rates, loot, timings) are in `scripts/tune.gd`.
Rules self-test: `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Monkey Island" -s res://tests/selftest.gd`
