# VF06 · Verification and recommendation

**Start with B, Bridge eyes, Refined legs and 12 poses.** Press Enter and move downward after a horizontal run. The left figure is the VF05 control, the middle is B and the right is C.

## What changed

VF05 assigned depth with a fixed screen-side offset. In profile it moved the near anchor two pixels across a one-pixel offset, bringing the two shoulders together. On the rear diagonals the body turned away while the near arm stayed on its front-view side. In near-front views the generator also wrote both arms into the same foreground pair of layers. VF06 separates the far arm behind the shirt, places the near arm over the shirt and bag and changes the shoulder projection as the chest turns away. The shoulder cap, elbow, wrist, cuff and closed hand use new drawings and walk/run keys. The hands counter the legs. Facing due north or south makes the two shoulders equal-depth approximations.

The raised boot initially touched the calf at a corner in profile. The revised heel connects along the compressed calf. North and south use parallel tracks, shorter lifted legs and different soles. Hybrid keeps the previous timing, normalized phase, lateral memory, speed, braking and camera tracking. The new artwork substitutes a shallow three-quarter pivot when VF05 would briefly cross the direct front drawing. The A control still uses the original pivot. Manual turntable inspection spans all drawings.

VF05's near eye, iris and adjacent far white occupied four eye pixels with a single skin pixel between the eyes in the forward diagonals. Their changing horizontal locations are a plausible source of the visor impression. Bridge uses three eye marks with two skin pixels between eyes. The far white recedes before the pupil. The bright near white and colored profile iris remain. Split keeps both whites visible longer. Early fade drops the far eye sooner. The old warm spot was a crown highlight. The revised crown keeps a continuous cool dark ridge and Clay's tie stays in the hair palette.

B restores a broken beard edge, layered hair, shoulder light, sleeve folds, a dark cuff edge, leather flap and strap with a shaded underside. C adds stronger seam contrast, a split collar, a worn flap and a wrist wrap. I prefer B because the bright cuff and belt compete less with the face on sand. C's stronger contrast helps the sleeve in the grove. The hand still passes in front of the pouch in the swing and a profile boot can briefly cover the far boot. Inspect these crossings with 6, 7 and X before deciding.

## Technical evidence

| Check | Result and evidence under qa |
| --- | --- |
| Main project | python tools/check.py — PASS. See check-final.txt. The check runs a local test server. No deployment. |
| Aseprite sources | 22 new 21-layer files with 6,216 frames reopened and flattened against the source buffers. lua.log records the B and initial C run. survivor.log covers the revised C files and studies.log the two 184-frame studies. reference.log covers VF03 and 2,918 VF05 control frames. |
| Layer assembly | verified.txt records 11,648 exact RGBA comparisons across two people, two revised treatments and two secondary settings. All neutral angles have 32 opaque rows. All four control textures matched the reference copies byte for byte. All 30 GIFs decoded. |
| Anatomy | strict.log records zero internally disconnected limbs in 56,320 four-neighbor tests across both people, B/C, both secondary settings, both lower-body options where applicable and all counts. A connected limb can still be badly posed. |
| Face | eyes.txt measures 158 non-blinking forward diagonal cells per person and treatment. Every default B and C gap was two pixels, versus one on A. The crown check excluded the original #8b5841 mark from its top four rows. |
| Release 1280 × 720 | PASS at 2×, neutral 64 pixels. Zero opaque-pixel mismatches in the opening pose and 12 running comparisons covering all four Hybrid facings across A/B/C. |
| Release 1920 × 1080 | PASS at 3×, neutral 96 pixels. The same 13 image tests recorded zero mismatches. |
| Runtime | 1280x720.log and 1920x1080.log record eight headings, both paces, circles, pivot settings, starts, stops, reversals, camera, shade, grove, layers, three spin rates, both spin directions, panels and style/eye/count exercises. movement.txt records identical movement and phase code blocks in the two local viewers. |

The final circular sample used 120 render intervals with fixed 1/60 s simulation steps and VSync disabled. Median / p95 / max in ms were 2.319 / 6.566 / 7.970 at 720p and 2.575 / 5.114 / 19.428 at 1080p. These are local samples, not input-latency measurements. A longer frame occurred at 1080p.

An early headless export lacked a writable user directory. A temporary application data directory resolved that. A later packing change produced blank B and C figures. The release pixel test caught it. The debug log showed a floating-point JSON index used in integer remainder arithmetic. Explicit integer conversion fixed it. See floating-index.log and debug.log for the failure, debug-final.log and the resolution logs for retests. The Windows certificate-store warning remains visible. No checker edits were made.

## Visual review limits

I inspected comparison sheets, the major walk and run poses, face sequences, the interface and captured play-size frames on sand and greenery at both scales. The test route used scripted input inside the exported Windows application. The original issue screenshot could not be retrieved. Generated motion uses authored keys, pixel motifs and interpolation of joint positions. Each resulting cel is editable. I did not individually repaint every generated frame or judge rapid-turn persistence on a live physical display. The feel of repeated reversals, monitor-specific eye trails and fullscreen switching remain human checks. Nothing was integrated into gameplay.
