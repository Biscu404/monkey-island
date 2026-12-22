# Visual Foundation 02 | Survivor refinement
22 December 2026 • Awaiting Biscu's visual approval

Goal: help players distinguish another survivor and read their hands and held equipment on a busy beach. Fellowship and Challenge under scarcity.

## Visual findings and hypotheses
Compare the original first, then 01–02, 03–05, 06–08 and finally 09–11. The organic taper in 02 breaks the squared cuffs and shortens the visible toe edge. The narrower ankles may feel too delicate. Colour alone in 03 still leaves the hand touching the leather. In 04 and 05 the hanging hand has a clearer outside contour. I prefer 05 for its darker edge and visible flap. In the fishing poses the raised forearm naturally covers the flap. The grip and rod stay visible. Both outfits read on sand and darker ground. Natural eyes soften in shade. My provisional pick is 10 for clearer gaze. Compare 09 for restraint and 11 for softer contrast. No human recognition result yet.

## Evidence
The numbered Aseprite sources and PNGs correspond to the IDs in Controls.txt. 00 is a byte-identical copy of VF01 B. Aseprite 1.3.18.7-dev ran sources/refine.lua against that copy and reopened each result. Rebuilding the studies overwrites 01–11, so use a separate copy for edits. Four tagged static poses, six layers, 64 x 48 cells, anchor (20,40), standing rows 14–39. Rod tip (39,7). Captures contain 12 studies x two backgrounds x three views at native 1920 x 1080. The shade test tints terrain and props. The original private colour references were unavailable.

Standalone automated proof PASS at 1280 x 720, 1437 x 853, 1920 x 1080 and 2560 x 1440. All four Windows processes exited 0. No missing terrain combinations. Speed 130 world units/s = 3.75H/s. Movement, diagonal speed, palm traversal, comparison switching and capture checked. Teal standing opaque pixels match 3x enlargement exactly for all twelve IDs on both backgrounds at 1080p. Five script/scene files loaded with zero bad. Manual input and visual preference need player review. Export logged an editor image error after packing. Godot also logged certificate and user storage errors including unavailable shader cache. See build/VisualFoundation02 logs.

**Shared python tools/check.py — FAIL**. Import and loading exited 0 with root certificate errors and log access errors. Rules timed out after 180 seconds. A bounded diagnostic run with redirected logging passed 82 assertions then stopped at tests/selftest.gd:427. The parsed user://selftest.save was Nil. scripts/world.gd:366–378 does not report failed temporary opens or renames. Restricted user data access is a plausible cause, unconfirmed. Server and client checks were not reached. No project test, certificate, permission, map or deployment changes made.

Source ZIP contains an independent Godot 4.8 project. Extract outside the game. The export preset references local D:/godot-templates-dl templates. Use the source ZIP for rebuilding and the Windows ZIP for playing.

[Project process](https://github.com/Biscu404/monkey-island/blob/main/docs/working-rules.md) • [Playbook](https://github.com/Biscu404/monkey-island/blob/main/docs/playbook.md) • [Art brief](https://github.com/Biscu404/monkey-island/blob/main/docs/art-handoff.md) • [Clusters](https://saint11.art/pixel_art_articles/article2/) • [Contrast](https://www.derekyu.com/makegames/pixelart2.html)
