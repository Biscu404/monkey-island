# Visual Foundation 06 · Inlet

Open **D:\Monkey Island\build\VisualFoundation06\MonkeyIsland.exe**. This standalone beach opens in Hybrid, B Refined, Bridge eyes, 12 poses and live secondary motion. No network or saves. The main game's executable is a different program.

## First minute

1. Press Enter to put A, B and C directly on the same beach. Enter again returns to one survivor. Walk right, then hold S alone. Try left then S. Tap 4 to compare Hybrid against the original. The little sideways glide is deliberate. Reverse rapidly and look for the shoulder changing sides at the wrong time.
2. Tap 5 to compare the original, refined and stronger detail. Press B for Clay and G for shade. Look away from the face and see if you can still separate wrist from bag. Tap the active number again to return.
3. Tap 6. Run horizontally after moving up, then after moving down. Use Space and the arrows at the instant a hand crosses the strap. Tap 7 and hold S for the three leg treatments.
4. Tap 8, R, then period for a rapid turn. R again reverses. Tap 9 to compare three speeds using the same eye treatment. I changes the eyes. Check the nose at your regular play size before magnifying. Backspace restores the beach study.

## Controls

| Key | Action |
| --- | --- |
| WASD, Shift | Move, hold to run. Moving leaves the manual turntable. |
| 1 / 2 / 3 | Classic, Full Directional, Hybrid. The style panel shows all three. |
| Enter | Compare A, B and C directly over the moving environment. Gear stays on for this comparison. |
| 4 / 5 / 6 / 7 / 8 / 9 | Hybrid control, detail, arms, legs, eyes, rotation speeds. Press again to leave. |
| C / Shift+C | Next / previous panel. Also includes the 16-angle sheet, gaits, secondary motion, pose counts, size, gear and styles. |
| V | Cycle B, C and original A on the beach or detail panel. Other panels compare the revised treatments. |
| B / G | Change Teal or Clay, toggle lighting. |
| I / L / Z | Eye treatment, leg treatment, show or hide all equipment. These edits use the revised art. L cycles Refined, Vertical, Original. Vertical acts on straight vertical travel. Panel 7 forces all three samples on the same Hybrid body. |
| X | Cycle near arm, far arm, both, torso, no equipment, silhouette, legs, complete. Use on beach for isolation. Switching panels clears isolation. |
| Y / O | Joint dots and adjacent-frame ghosts. Aqua marks near joints, pink far joints. Top to bottom shows shoulders, elbows, hips and knees. Coincident joints can cover each other. Guides suppressed for legacy limb swaps. |
| Wheel or + / − / 0 | Whole-pixel zoom, reset to play size. |
| Space / arrows | Pause, step backward or forward. Use P before pausing for gait steps. During auto-spin or on the angle sheet, arrows step the angle. |
| Q / E / R | Manual 16-view turn, automatic clockwise / counterclockwise / stop. Manual inspection can show the front. It is independent of Hybrid travel. |
| Period / T | Spin rate (normal, rapid, slow), playback rate. |
| P / N / M | Loop walk, run, free. Cycle 12, 16, 8 drawings. Toggle fabric, breath, ponytail and equipment motion. |
| F / K / Home | Follow, fixed, eased camera. Switch screen or art grid. Recenter on the beach. |
| J / U | Toggle transition drawings, cycle transition timing. |
| Tab / H / Backspace | Help and animation information, hide interface, restore study defaults. |
| F11 / Esc | Fullscreen, exit. |

## Source guide

Editable work lives under D:\Monkey Island\art\review\visual-foundation-06\sources. Open TealB-Hybrid.aseprite first. B and C each have Classic, Hybrid, Cardinals, Transitions (intermediate angles) and Compass. The Studies files contain eye turns, vertical lower-body variants and example pace changes. Stop timing in the viewer follows the VF05 phase logic. It does not play a fixed stop clip. The VF05 subfolder contains the untouched control. 02.aseprite is the VF03 reference.

All working cels are 48 × 48 with feet at (24,40). The flat sheets use 24 columns, 80 cels per facing, ordered S clockwise through SSE then Classic R and L. In each block the starts are idle 0, walk 8/16/28, run 44/52/64. Each gait uses 8/12/16 poses. Cells 1440–1455 form the turn. Layer tiles crop at (8,4) to 32 × 40 with anchor (16,36). The untouched 05 textures bypass the layered renderer.

The Live GIFs are cropped from the running executable at 720p and 1080p with A, B and C left to right. Teal walks on sand. Clay moves through the grove. Each sequence restarts at its original location.

In previews, Detail-ABC repeats A/B/C for rest and run. Eyes shows VF05, Split, Bridge and Early fade from top to bottom. Eye GIFs follow the same order left to right. Anatomy rows show SE, NE, SW, NW, E, W, S, N, Classic R, Classic L. Arms alternate original and revised on the same revised body. Legs repeat original, refined, stronger directional bias for SE then NE.

## Reproduction

The source archive has Artwork and Viewer folders. Work in a copy. From Artwork, run Aseprite in batch with --script sources/studio.lua, then sources/studies.lua and sources/strict.lua separately. These regenerate files, so keep manual edits apart. With Pillow installed run python qa/pack_tiles.py ../Viewer and python qa/verify.py ../Viewer. The viewer is a separate Godot 4.8 project. The Windows export preset uses local template paths. Set them to your 4.8 installation if different. Export Windows Desktop with embedded PCK outside the viewer folder. For scripted checks use --windowed --resolution 1280x720 --disable-vsync -- --proof followed by a quoted absolute capture directory that already exists. Repeat with 1920x1080. Use Artwork/qa as the capture directory, then run sources/filmstrip.lua and sources/live.lua from Artwork in Aseprite batch for the capture previews.
