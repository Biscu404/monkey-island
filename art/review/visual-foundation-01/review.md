# Visual Foundation 01 | Reef Gulf

22 December 2026 · Static pose review · Awaiting Biscu's visual decision

**Recommendation — retain B, the 26-pixel standard.** The raised bamboo rod, turned stance, ponytail and contrasting shirts distinguish the two survivors at 1080p. C makes the hands more legible, but takes 18 more screen pixels of height. In shade the coconut loses contrast against the ground. Test whether a player can locate it before changing the prop. These are visual observations. No player recognition test has been conducted.

## Review on Windows

Open the standalone MonkeyIsland.exe in build/VisualFoundation01. It starts on B. In the 1080p [comparison](captures/comparison.png), the rows are A, B and C from top to bottom. Keep the camera still while switching.

| Key | Action |
|---|---|
| 1 / 2 / 3 or Space | Original / standard / larger, or cycle |
| WASD or arrows | Move the teal survivor |
| F | Cycle between the companion fishing, both standing and you holding the rod |
| G | Switch between daylight and darker surroundings |
| Tab | Toggle standing height and ruler |
| R | Reset position, facing and pose |
| H / F11 / Esc | Hide interface / toggle fullscreen / exit |

Find the other person, identify the action and locate the coconut before opening measurements. Walk left to the palm. Pass behind its trunk and then in front. Repeat in shade. Tell us what was hard to identify and whether C solved it.

| View | Standing art rows | Nominal pixels at 1080p | Evidence |
|---|---:|---:|---|
| A · Current drawing and rod | 17 | 76.5 | [Control](captures/original-1920.png) |
| B · Standard | 26 | 78 | [Beach](captures/standard-1920.png) · [Shade](captures/shade-1920.png) |
| C · Larger | 32 | 96 | [Beach](captures/large-1920.png) |

B and C use the same palette, poses, feet origin, scene and camera. A retains the original palette logic, front-facing body and existing rod drawing. Compare B to C to assess scale. The characters stay static during movement. The ground tint is a contrast test. Only the teal survivor is controlled. The companion, chat and fishing are staged. This is a local visual study with no network, inventory, map changes or fishing simulation.

## Art handoff

The two editable Aseprite sources and the generating Lua file are in `sources/`. Work on copies before rerunning the generator, which rewrites both originals. The transparent PNGs in `sprites/` each contain four 64 × 48 cells in one row. The centre between the feet is (20, 40) from the top left of each cell. Order is teal standing, teal fishing, clay standing, clay fishing. These are separate static tags with no playback timing. The ground shadow and line to the float are drawn separately. Rod tips in local cell coordinates are (39, 7) and (43, 1) for B and C. The rod and grip remain on separate layers.

The source archive contains a separate Godot project. Extract it outside the gameplay checkout to keep its resource root independent. It includes a pinned snapshot of the [kit](https://github.com/Biscu404/monkey-island/blob/d56b1529411a61861692498b7f8e7a1d05ea7aa6/scripts/kit_data.gd), [original survivor](https://github.com/Biscu404/monkey-island/blob/d56b1529411a61861692498b7f8e7a1d05ea7aa6/scripts/art.gd#L269) and [input and movement logic](https://github.com/Biscu404/monkey-island/blob/d56b1529411a61861692498b7f8e7a1d05ea7aa6/scripts/world.gd#L541). The review applies Biscu's selected 3.75H/s locally, equivalent to 130 world units/s. The scale stays fixed across drawings. The scene uses the existing 1.5× magnification and expand behaviour. See the [art brief](https://github.com/Biscu404/monkey-island/blob/main/docs/art-handoff.md) and [production plan](https://github.com/Biscu404/monkey-island/blob/main/docs/pixel-art-production-plan.md). The reference images were unavailable for direct fidelity checks. The new sprites were drawn on exact Aseprite grids from the session's original outfit study.

## Checks

- Aseprite reopened both sources. Four tagged poses and six layers per file. Standing silhouettes measure 26 and 32 rows. Both end on row 39.
- Standalone Godot script and scene load checked five files with zero bad. Exported Windows executable passed automated position, speed, view switching, palm traversal and screenshot checks at 1280 × 720, 1920 × 1080, 2560 × 1440 and 1437 × 853. Zero missing terrain combinations. Manual key handling and human recognition still need player review.
- Shared checkout on claude/full-island — `python tools/check.py` returned **FAIL**. Rules self-test passed. Godot reported Windows root certificate store errors during import, loading and client runs. Server startup was unconfirmed. The standalone preview ran despite the certificate error. No server redeploy or gameplay edits.
