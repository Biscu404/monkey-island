# Visual Foundation 03 | Survivor refinement

An isolated Fellowship and Challenge review. Can you recognize a survivor and distinguish a free hand from a pouch or fishing grip at normal play size?

[Leg lineup](captures/08-sun-lineup-1280.png) | [Expressions](captures/08-sun-faces-1280.png) | [Before and after](captures/08-sun-detail-1280.png) | [Beach](captures/08-sun-clay-fishing-1920.png) | [Shade](captures/08-shade-teal-fishing-1920.png)

The initial choice is C with Bright eyes. This is a hypothesis for Biscu to test. The cuff and shin are distinct and the eye highlights make the gaze visible. D adds a broader stance and more calf volume. E conceals the shins under loose trousers. Soft drops the highlight. Focused widens the dark eye marks. Judge at play size before opening the detail panels.

The pouch sits closer to the front of the hip, with a flap, dark seam and brass fastening. The free arm moves outward. While fishing the arm still crosses the top of the bag. Check that the lower flap and fastening remain readable. Shade changes the scenery while keeping the character palette fixed.

## Editable source IDs

| Leg cut | Soft | Bright | Focused |
|---|---|---|---|
| A Original legs | 01 | 02 | 03 |
| B Natural | 04 | 05 | 06 |
| C Athletic | 07 | 08 | 09 |
| D Sturdy | 10 | 11 | 12 |
| E Relaxed | 13 | 14 | 15 |

00 is the untouched VF01 32 px control. Each numbered Aseprite document has six layers and four tags. The frames are Teal standing, Teal fishing, Clay standing and Clay fishing. The foot anchor is (20,40) in each 64 by 48 cell. The sheet uses four cells in a row. Aseprite batch script sources/study.lua takes the review directory as the root parameter and overwrites 01 through 15. Work on a copy when regenerating. Extract the Godot source archive outside the main game. Its Windows preset references local Godot 4.8 export templates.

## Verification

Standalone executable proof PASS at 1280 by 720 and 1920 by 1080. All 64 frames checked for baseline, standing height and consistent upper bodies across leg cuts. Opaque Teal standing pixels for 00 and 08 matched at both resolutions on both backgrounds. The Godot editor logged an image error after packing. The local runtime reported certificate and shader cache access errors. Human readability and manual controls await review. No gameplay or server changes.

[Art brief](https://github.com/Biscu404/monkey-island/blob/main/docs/art-handoff.md) | [Scale and production guidance](https://github.com/Biscu404/monkey-island/blob/main/docs/pixel-art-production-plan.md) | [Playbook](https://github.com/Biscu404/monkey-island/blob/main/docs/playbook.md)
