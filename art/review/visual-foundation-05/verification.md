# VF05 verification

## Release checks

The game-wide check and the independent review checks cover different projects. The game checker does not load the isolated viewer under build. See qa/check-final.txt for all six results and qa/1280x720.log and qa/1920x1080.log for the release viewer.

| Test | Result |
| --- | --- |
| python tools/check.py | PASS. Project import, scripts/scenes, rules, local client/server and offline boot. No changes to the checker. |
| Aseprite batch reopen | PASS. 10 new 21-layer documents, 1,459 frames per survivor. Every reopened composite compared with the export buffer. The original 02.aseprite remains separate. |
| Artwork | PASS. Both Classic right opening poses match every opaque reference pixel. All 16 standing angles have 32 opaque rows. No opaque art touching the cell perimeter. All 10 preview GIFs decode. |
| Windows release at 1280×720 and 1920×1080 | PASS. 2× and 3× respectively. Zero mismatching opaque pixels in the starting figure at either size. No missing terrain tiles. |
| Scripted viewer exercise | PASS. Eight headings at both paces, circular travel, 120 rapid alternating inputs, running reversals, pace and phase, repeated stops, both spin directions, three pivot settings, iris palette checks, camera lock, shade and grove travel, both survivors, nine comparison captures, pause, step and settings. |

**Frame timing.** The final 720p median / p95 / max was 1.44 / 2.162 / 3.252 ms. At 1080p it was 1.35 / 2.466 / 34.234 ms. The latter includes a long frame, so watch for intermittent stutters. The log for each resolution records 120 successive post-draw intervals while moving in a circle. The QA route advances the animation with a deterministic 1/60 s per frame. The measured wall intervals reflect the test window and rendering workload. They do not measure display latency or guarantee the same cadence during a fullscreen playtest.

**Issues found.** A first export failed to parse during viewer assembly. A later eye test also caught a missing helper. Both were corrected before retest. The first 1080p pixel comparison found 669 mismatches because rounding position and inverse camera translation independently displaced the sprite a screen pixel at half steps. The camera now subtracts the same rounded coordinate used for the figure. See initial-offset.log and the later release logs. The Godot Windows certificate-store warning remains visible. The project's existing checker notes this without failing. The review does not make HTTPS calls.

## Turn measurements

The test in qa/turn.py compares consecutive stationary RGBA cells, including wraparound, across the VF04 Natural idle opening frames and VF05 Compass. It counts changed pixel locations, including the shadow. More views mean less angular distance per step. A smaller difference is not proof of better motion.

| Survivor | VF04 8 views mean / peak | VF05 8 views mean / peak | VF05 16 views mean / peak |
| --- | --- | --- | --- |
| Teal | 254.9 / 292 | 241.5 / 300 | 155.3 / 256 |
| Clay | 267.9 / 313 | 256.6 / 316 | 168.4 / 278 |

The eight-view maximum actually rose. Keep the intermediate views for the full rotation test. The first VF05 16-view pass had peaks of 287 and 299. Holding the front torso, recentering the eyes and changing sleeve shading helped. The largest remaining change is SSW to SW. Inspect the far wrist, bag and hair here. Compare qa/turn-before.txt with qa/turn.txt. The separate qa/art.txt reports successive gait differences for ten destination poses at each sample count. It measures changes in drawings, not foot slip or subjective quality.

## Limitations

This is an isolated art review. It uses drawn motifs, explicit pose curves and procedural assembly. Contact sheets and key comparisons were visually inspected. All frames were checked programmatically, without individually hand-retouching every cel. Movement and camera scenarios use scripted input inside the exported program. Physical keyboard feel, fullscreen switching, comfort over longer play and which option reads best remain human judgments. The gait can still slide on constrained facings and at boundaries. Check the hand crossing the pouch, side iris and ponytail when reversing. There are no independent authored stop clips or environment collision tests. The main game, server and earlier art were not updated.
