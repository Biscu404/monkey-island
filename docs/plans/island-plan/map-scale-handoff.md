# Monkey Island | Map scale for Claude

22 December 2026 · Decisions from Biscu · Map coding only

**Goal** — Give the island a 12-minute crossing at normal walking speed. Use the same survivor height for geography and future art. Test how distance affects the challenge of reaching resources and the opportunities for survivors to meet and cooperate.

## What Biscu selected

| Parameter | Value | Meaning |
|---|---:|---|
| Reference display | 1920 × 1080 | Judge play at 1080p, 16:9 |
| Standard survivor, 1H | 26 visible art pixels | Upright, resting, soles to top of head |
| Normal walking speed | 3.75 H/s | Per real second, with no modifiers |
| Crossing target | 12 real minutes | 720 seconds of uninterrupted normal walking |

These choices replace the 10-minute discussion target and the earlier proposed area multiplier as the basis for sizing the map. The 17-row character can remain a placeholder. The 32-row study and 64-pixel palm-review figure do not define the ruler. Keep the point between the feet fixed. Exclude padding, headwear, tools and shadows. Poses do not change 1H.

## Exact conversion for the current camera

The [production plan](https://github.com/Biscu404/monkey-island/blob/main/docs/pixel-art-production-plan.md) gives 3 screen pixels per art pixel at 1080p. With the [1280 × 720 base and expand mode](https://github.com/Biscu404/monkey-island/blob/main/project.godot#L24-L27) and [1.5× camera zoom](https://github.com/Biscu404/monkey-island/blob/main/scripts/world.gd#L108), the effective scale at 1080p is 1.5 × 1.5 = 2.25 screen pixels per world unit.

| Quantity | Calculation | Result |
|---|---|---:|
| Visible survivor at 1080p | 26 × 3 | 78 screen pixels |
| World units per H | 78 ÷ 2.25 | 104/3 ≈ 34.6667 |
| Base walk speed | 3.75 × (104/3) | **130 world units/s** |
| Crossing distance in H | 3.75 × 720 | **2,700H** |
| Crossing distance in world units | 130 × 720 | **93,600 world units** |

Use the exact fraction `104.0 / 3.0` for the conversion. Keep simulation values fixed at every resolution. Changing monitor size or replacing the placeholder sprite must leave travel time unchanged. The 1080p choice sets the review resolution. Preserve camera coverage, aspect behaviour and the existing base viewport.

## How to size the map

**Proposed benchmark for Biscu to confirm** — Walk west to east between two fixed mainland shore points along a direct, legal ground route. Include required detours around water and impassable terrain. Exclude pauses, gathering, combat, speed bonuses and optional sightseeing. Record both endpoints and the route so the test is repeatable. The exact endpoints remain open.

**93,600 is the target path length.** A straight, unobstructed crossing would also be 93,600 units wide. A route bending around the Reef Gulf can reach the same walking time on a narrower island. The old schematic's approximate 21,000-unit span alone cannot determine the multiplier.

1. Follow the [confirmed geography](https://github.com/Biscu404/monkey-island/blob/main/docs/decisions.md) and [island plan](https://github.com/Biscu404/monkey-island/blob/main/docs/island-plan.md), including the northern changes. Check which layout is current before using the local map pack labelled “Earlier layout”.
2. Measure the proposed route along its segments in the source map's coordinate system. Call that length `L`. With uniform normal walking, use `scale = 93600.0 / L`. Apply one scale about a common origin to geographic positions and boundaries. Keep the source aspect ratio.
3. Keep survivor dimensions, collision radii, interaction reach, reveal distances and other gameplay ranges independent of the geography multiplier. Recheck that passages are traversable with actual collision shapes. Measure again after collision or grid adjustments.
4. Report the resulting east–west width, north–south extent, path length and timed crossing separately. Leave the terrain grid, final artwork and population balance open.

## Proposed coding prompt for Claude

Read [README](https://github.com/Biscu404/monkey-island/blob/main/docs/README.md), [working rules](https://github.com/Biscu404/monkey-island/blob/main/docs/working-rules.md) and the [playbook](https://github.com/Biscu404/monkey-island/blob/main/docs/playbook.md) on main. Check parallel changes. Present the proposed route and first playable coding step for Biscu's approval before building.

Use existing placeholders to make the agreed crossing walkable. The current [MOVE_SPEED](https://github.com/Biscu404/monkey-island/blob/main/scripts/tune.gd#L70) is 150. The selected target is 130. Use the existing [movement calculation](https://github.com/Biscu404/monkey-island/blob/main/scripts/world.gd#L541) with normalized input, real elapsed time and existing movement modifiers. Preserve server authority. Leave the accelerated island clock independent of walking. Identify any impact on existing gameplay before changing the shared speed.

Keep the task to map geometry, walkability, scale and timing. No new sprites, terrain artwork, animation, Aseprite work, new mechanics or server deployment. Preserve the art team's files and existing review builds.

## Verification for the future build

- On clear ground at normal speed, 60 real seconds should cover 225H or 7,800 world units. Verify equal travel distance for straight and diagonal movement and repeat at another resolution.
- Time the benchmark in the playable build. Compare measured time with 720 seconds. Report deviations and their causes before adjusting geography. At the old speed of 150, the same path takes 624 seconds (10 min 24 s), which indicates a speed mismatch under baseline conditions.
- For code delivery, show `python tools/check.py` **PASS**, build and smoke-test `build/MonkeyIsland.exe`, and package `MonkeyIsland-win.zip`. Biscu tests through the executable. No server redeploy.

This handoff records the selected targets and derived calculations. The route definition is a playtest proposal. No crossing has been timed yet.
