# Combat design (strike, guard, step)

Status: BUILT (PR 10, tuned since). Updated 2026-12-25 against PR 84. All numbers are in `scripts/tune.gd` (combat block).

## Controls
- Strike: left mouse or F. Hold and it charges into a heavy; let go to swing (it swings by itself 3.4 s after the press). The charge takes 1.8 s at Fighting level 0, drops in even steps to 1.2 s at level 9, and is 0.9 s at level 10 (2026-12-29).
- Guard: right mouse or V. Step: Space. Sprint: hold Shift while moving. Aim with the mouse.
- Dash mid-charge (2026-12-29): Space during a wind-up dashes and the attack keeps charging (the dash counts toward the charge, a tap lands as the dash ends). Not once it is a heavy. A hit after the dodge window still breaks it.
- Call off (2026-12-29): right mouse during any attack or throw, up to the moment it lands or leaves the hand, drops it for the guard. Stamina already spent stays spent. It replaces the planned "Feint at Fighting level 5".
- On a downed player: E = rob (or tie up, with rope selected), C = revive, X = finish.

## Rules
- Triangle: guard beats strike, heavy beats guard, step beats heavy. Parry window 0.45 s. A heavy swings as soon as you let go. The guard covers 90 degrees in front and turns slowly. Fist reach 32. Damage per weapon is in [materials-and-recipes.md](materials-and-recipes.md).
- Back hits do x1.5 damage and ignore guard.
- Stamina cap shrinks with hunger and thirst (there is no separate "tired" stat).
- Sprint (2026-12-25, first guesses): 1.35 x walking speed, 10 stamina a second from the same bar fighting uses, no refill while sprinting. After emptying the bar it starts again at 20. Striking, charging, throwing, staggering, guarding, fishing, being down, tied or snared stop it. Bots do not sprint.
- Crouch (Ctrl, 2026-12-25): fighting stands you up, and crouching wins over sprint. See [decisions.md](decisions.md).
- Sprint dash: a step taken while sprinting goes the way you run, at least 1.35 x sprint speed, and with Shift held you sprint straight on. No strike, guard or new step for the usual 0.30 s. Step cost and dodge window are unchanged.
- 0 HP in a fight = downed. You bleed out in 90 s the first time, then 60 s, then 30 s, and 90 s again after 10 minutes without a fight. A revive gives no immunity (changed 2026-12-23). From hunger or thirst you collapse in the same way, with 180, 90 and 45 s to be saved with food or water.
- Death is permanent (see decisions.md): a new survivor starts after a cooldown at a random spawn point and keeps 25% to 55% of skill XP, by the Survival level of who died (25% up to level 5, 35% at 10, 42% at 20, 50% at 30, 55% at 40).

## Flint knife and flint spear (2026-12-24, every number a first guess)
| Weapon | Reach / arc | Wind-up / recover | Quick / heavy | Notes |
|---|---|---|---|---|
| Flint knife | 40 / 90 | 0.22 / 0.28 s | 4-6 / 9-13 | 8 stamina a strike, x2 from behind. Selected, it halves the time to pick vine, leaf and dry grass and to cut someone loose. 40 such jobs or throws |
| Flint spear | 88 / 35 | 0.50 / 0.50 s | 7-10 / 13-18 | E at a fishing spot fishes without a rod (35%). 25 throws or casts |

## Throwing (Z)
- Hold Z for a thin line only you see, let go to throw the selected item at the mouse (180 units at most). Right click while holding calls it off.
- 0.35 s visible wind-up, 0.5 s recover, 10 stamina, flies at 399 units a second (`scripts/shots.gd`).
- Damage: spear 12-16, knife 8-11, stone 5-7, branch 4-6, any axe half its quick damage, anything else none.
- It hits the first standing, awake survivor within 14 units of its path. Guard blocks or parries it (no stagger for the thrower), a back hit counts x1.5, the first part of a step dodges it, the push is a third.
- Trees, rocks and walls stop it, water does not. What would sink washes up. A shell of water puts out the fire it lands on.

## Fire (2026-12-25)
- Standing in flames hurts: feet within 20 units of the middle of a burning campfire, or on burning grass. It costs 2 health at once and then 2 more every 1.0 s. Several fires still give 2. The rhythm stays 1 s after you step out. An orange flash and smoke come from your feet.
- Guard and dodging do not help. Fire can knock you down with no attacker named. Pushing someone into a fire is allowed.
- Fire never hurts sleeping, knocked-down or tied survivors, or admin god mode. Embers and cold fires do not hurt.
- Bots and animals walk round burning fires.

## Sources used
For Honor "Rock-Paper-Guard Breaks" (gamedeveloper.com); Ubisoft For Honor input-delay post (latency hides about 100 ms of a wind-up).

## Watch in playtests
Tap vs hold heavy threshold under lag, parry window, 5-hit fist fights, weapon spawns (not respawning yet).
