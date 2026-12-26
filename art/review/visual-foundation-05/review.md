# Visual Foundation 05  /  The beach test

Open D:\Monkey Island\build\VisualFoundation05\MonkeyIsland.exe. This standalone viewer has no network connection or saves. The separate Windows zip contains this review, not the playable survival game.

**Fellowship** — Can you recognize Teal and Clay while both the silhouette and background change? **Challenge** — Can you tell whether someone is walking away, running toward you or reversing? The first test favors keeping a face visible. The second may favor more views.

## A quick blind pass

Start at default zoom. Walk a circle with WASD, sprint left then right with Shift, then tap A and D rapidly. Try 1, 2, 3 and repeat in reverse order. Decide which feels best before studying individual pixels. Change B and G in the grove. Press C once for synchronized input. Check whether the satchel reads separately from the wrist. At rest use R twice to see both rotation directions. Press 1 to return to Classic. The full turntable overrides the selected movement style until you move or choose a style.

| Key | Action |
| --- | --- |
| WASD, Shift | Move, hold to run. Input overrides an in-place loop. |
| 1 / 2 / 3 | Classic / Full directional / Hybrid |
| C, Shift+C | Next or previous comparison. Cycle back to Beach for free travel. |
| P | Auto → walk in place → run in place → auto |
| Q / E, R | One sixteenth-turn left or right, cycle clockwise / counterclockwise / hold |
| Wheel, + or −, 0 | Integer zoom, reset to game size. Comparison cards limit zoom to fit. |
| Space, left / right | Pause, step a pose. In turntable view step an angle. |
| T, N | Playback rate, 12 → 16 → 8 poses at equal cycle duration |
| B, G, M | Survivor, shade, secondary motion |
| F, Home | Follow → fixed → eased. Home recenters the beach if you leave the fixed view. |
| J, K | Toggle intermediate turns and screen-pixel versus art-pixel rounding independently |
| U | Compare quick, medium and fine pivot spacing with J enabled |
| I | Change the profile iris in motion and highlight the matching study |
| Tab, H, F11, Esc | Details, interface, fullscreen, exit |

C cycles through synchronized styles, VF04 and VF05, standing reference and live figure, all 16 angles, three eyes, walk and run, gear, sample counts and 1H versus magnified. P is useful for comparisons. VF04 uses its previous Natural walk and Urgent run sheets and cadences on the new viewer's clock. This isolates sprite differences but does not reproduce the entire former app. The static control uses the VF03 standing artwork on a new shadow.

## What to decide

1. **Classic first.** [Original renderer](https://github.com/Biscu404/monkey-island/blob/main/scripts/art.gd) keeps the torso, changes the legs and flips horizontally. That preserves facial recognition on a busy beach. VF05 limits reach and keeps the last horizontal sign on vertical input. The cost is a mirrored pouch and approximate foot planting on diagonal and vertical travel.
2. **Full directional** best describes heading. [Turnaround planning](https://spritefy.com/blog/eight-direction-character-sprite) supports checking anchors and asymmetry before diagonals. Eight destinations use intermediate silhouettes with the same gait phase. Extra changes of face, sleeve and bag remain most obvious on reversals.
3. **Hybrid** uses four three-quarter views from the same artwork. It holds the previous horizontal side on vertical travel and front/back preference on horizontal travel. [Stardew Valley's documented farmer movement](https://stardewvalleywiki.com/Modding%3AFarmer_sprite) demonstrates reuse and mirrored lateral views. These specific diagonal choices are our experiment. Hybrid describes approach versus retreat but can suggest a diagonal on a straight path.

My first playtest pick is Classic with 12 poses. Favor Hybrid if you repeatedly mistake approaching for retreating. Only choose Full if heading recognition improves enough to justify the extra silhouette changes. All values and preferences below are hypotheses to playtest.

## Diagnosis and changes

The local VF04 source is in build/VisualFoundation04/.vf04-source/beach.gd and art/review/visual-foundation-04/sources/motion.lua. Its render callback already used delta time, normalized input before half-height projection, rounded camera coordinates, nearest sampling and phase retention across directions. The original controller also used a shared body and four leg indices. Neither viewer relies on a physics-driven character. There is no recorded trace from Biscu's old session to prove a hardware stutter.

- VF04 reused the front face on diagonals, shifted it sideways and replaced it with a narrower profile. Rear and side poses switched the pouch layer and location. The side eye had a light and dark mark without a separate iris. VF05 uses nine head templates including the sampled reference, directional hair, overlap changes, a separate eye layer and a common ground origin. Side studies are deep jade, light sea glass and a white-heavy control. Look for an iris at 2× before choosing. The studio remains a combination of drawn pixel patterns, source samples and generated anatomy.
- VF04 advanced one eighth-turn per eligible update with a 34 ms gate. A half-turn could therefore show three intervening views while already moving in reverse. VF05 keeps displacement immediate, allows larger angle steps for reversals and uses small steps on shallow bends. J isolates the difference. Classic bypasses the pivot path.
- The previous walk held each drawing 100 ms and used a one-pixel lateral sway. Stopping forced a passing frame. Here the torso has no cyclic lateral shove, the walk compresses at loading, the run leans, folds elbows and lifts both boots, and stopping approaches the nearest passing phase over 120 ms. Starting uses passing, and pace changes preserve fraction through the stride. This is a timed recovery, without bespoke braking drawings.
- For the profile, support travels 8 art pixels over half a walk and 10 over one third of a run. Matching projected travel gives 16 pixels per 720 ms and 30 per 480 ms respectively. The horizontal movement per sample at 8 / 12 / 16 poses is 2 / 1.33 / 1 for walking and 3.75 / 2.5 / 1.875 for running. Pixel rounding, constrained headings and boundaries can still produce sliding. The comparison holds duration constant. It tests spacing independently from speed.
- Scale is 32 opaque rows at rest with a separate soft ground shadow. The 48×48 anchor is (24,40). Camera and character positions accumulate as floats. Screen rounding permits one screen pixel of travel, whereas K can advance the camera by 2 or 3 screen pixels at play size. F isolates world scroll and adds an eased chase. Artwork is never filtered between poses.

## Editing

Open sources/02.aseprite for the unmodified VF03 reference. Each survivor has Compass, Classic, Hybrid, Cardinals and Transitions documents. Hybrid and Cardinals together supply Full's eight main directions. Transitions contains the eight intermediate orientations with their own gait loops. See the 21 layers per file for shadow, depth-separated limbs, equipment, clothing, eyes and hair. F3 shows neighboring poses. The independent cels permit local retouching. The quiet atlases are alternate exports from the generator.

The 24-column runtime atlas orders S clockwise through SSE, then Classic right and left. Each direction has 80 cells starting with 8 idle, then 8/12/16 walking and 8/12/16 running. Cells 1440–1455 are turn poses, followed by three eye tests. GIF rows show Classic right and left then S clockwise by 45 degrees. Standalone turn strips are transparent. The GIF timing is rounded to centiseconds.

Regenerate only in a copy of the art directory with Aseprite batch -b --script sources/studio.lua. It overwrites the timelines, PNGs and GIFs. Copy the four *05*.png files from sheets into the standalone review project, import with Godot 4.8 and export the Windows Desktop preset with local templates. Manual timeline edits require re-exporting the edited frames before rebuilding. See qa for the actual test evidence.

