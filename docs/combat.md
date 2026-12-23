# Combat design (strike, guard, step)

Status: BUILT in PR 10 (merged 2026-12-18, network PROTOCOL 5), awaiting playtest. All numbers are in `scripts/tune.gd` (combat block).

## Controls
- Strike: left mouse or F. Hold 0.25 s for a heavy strike (the heavy is hold 0.6 s then release in the latest build).
- Guard: right mouse or V. Step: Space. Aim with the mouse.
- On a downed player: E = rob, C = revive, X = finish.

## Rules
- Triangle: guard beats strike, heavy beats guard, step beats heavy. Parry window 0.45 s. A heavy swings 0.7 s after you let go. Fist reach 32.
- Back hits do x1.5 damage and ignore guard.
- Stamina cap shrinks with hunger and thirst (there is no separate "tired" stat).
- 0 HP in a fight = downed; bleeds out in 90 s. Revived players are immune to the one who downed them for 10 min (a guess, tune it). Starvation still kills outright.
- Death is permanent (see decisions.md): a new survivor starts after a cooldown at a random spawn point and keeps about 25% of skill XP.

## Sources used
For Honor "Rock-Paper-Guard Breaks" (gamedeveloper.com); Ubisoft For Honor input-delay post (latency hides about 100 ms of a wind-up).

## Watch in playtests
Tap vs hold heavy threshold under lag, parry window, 5-hit fist fights, weapon spawns (not respawning yet).
