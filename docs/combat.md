# Combat design (strike, guard, step)

Status: BUILT (PR 10, tuned since). Updated 2026-12-24. All numbers are in `scripts/tune.gd` (combat block).

## Controls
- Strike: left mouse or F. Hold 0.75 s and it charges into a heavy; let go to swing (it swings by itself after 2.35 s).
- Guard: right mouse or V. Step: Space. Aim with the mouse.
- On a downed player: E = rob (or tie up, with rope selected), C = revive, X = finish.

## Rules
- Triangle: guard beats strike, heavy beats guard, step beats heavy. Parry window 0.45 s. A heavy swings as soon as you let go. The guard covers 90 degrees in front and turns slowly. Fist reach 32. Damage per weapon is in [materials-and-recipes.md](materials-and-recipes.md).
- Back hits do x1.5 damage and ignore guard.
- Stamina cap shrinks with hunger and thirst (there is no separate "tired" stat).
- 0 HP in a fight = downed. You bleed out in 90 s the first time, then 60 s, then 30 s, and 90 s again after 10 minutes without a fight. A revive gives no immunity (changed 2026-12-23). Starvation still kills outright.
- Death is permanent (see decisions.md): a new survivor starts after a cooldown at a random spawn point and keeps about 25% of skill XP.

## Sources used
For Honor "Rock-Paper-Guard Breaks" (gamedeveloper.com); Ubisoft For Honor input-delay post (latency hides about 100 ms of a wind-up).

## Watch in playtests
Tap vs hold heavy threshold under lag, parry window, 5-hit fist fights, weapon spawns (not respawning yet).
