# Visual Foundation 07 | Beach review

Open **D:\Monkey Island\build\VisualFoundation07\MonkeyIsland.exe**. This standalone Windows build contains its resources. It has no server, accounts or saved preferences.

**Goal.** Recognize Teal and Clay among palms and other props (Fellowship) and read direction, fist movement and carried gear on a busy surface (Challenge). The default is Teal, Refined, Split, five-way Hybrid, eight poses, daylight, gear and secondary motion on. The camera follows at 2× at 720p or 3× at 1080p. A neutral body measures 32 art pixels, excluding shadow.

## A short review route

1. Run right, press W alone, then S alone. The survivor faces north, then slides down facing right. Repeat from the left. Press **4** to see how VF06 handled W. Return with 4.
2. Tap **P twice** from automatic gait for a stationary run. Use **6** for hands. Compare the thumb and leather at the fifth pose, then use **F2** for shoulders. Press **X** to isolate the near arm. Use **Y** for its attachments. Backspace resets everything except location. Home returns to the starting sand.
3. Press **Tab**, turn on both neighbours, zoom in, then drag the spacing slider. Arrows step and pause. Space resumes inspection. Tap a movement key while paused to return to the beach. **Backslash** reliably exits inspection even if a loop or turntable is playing.
4. Compare the outfits with **Enter**, then try **F3** among the trees. The three figures on F3 use the same drawing under different light. Use **B** for Clay. Check the worn sleeve against the ponytail.
5. Try rapid left-right reversals without zoom. Check whether Split still looks like a continuous line on your display. Use **8** for the three eye choices.

## Controls

| Key | What changes |
| --- | --- |
| WASD, Shift | Walk, hold Shift to run. A fresh press cancels manual turns or a pinned gait. A fresh press during pause also closes inspection. |
| 1 / 2 / 3 | Classic keeps one of two lateral drawings. Full uses the compass with cardinal poses. Hybrid uses four diagonals plus north. Sideways motion retains the last front or rear inclination. Full, the comparisons and manual or automatic rotation expose the square front. |
| Enter | Compare VF06, Refined and Survivor on the beach, with shared motion. Press again to leave. |
| 4 / 5 / 6 | Old and new Hybrid, clothing, arms. For 6 compare VF06, the restored small hand and the fist following the forearm. The latter two share the relaxed walking hand. Run to expose the difference. |
| 7 / 8 / 9 | Leg comparisons, eye comparisons, simultaneous slow / medium / fast turntables. |
| F2 / F3 | Original, balanced and upright posture. Original, environment-matched and readability-lifted shade. F3 forces dusk while open. |
| C / Shift+C | Next / previous page. Full order below. Direct shortcuts toggle their page. |
| Wheel, +, −, 0 | Whole-number magnification, then return to gameplay scale with 0. Cards and separated neighbours can limit enlargement to fit. |
| Space / arrows | Freeze or resume. Left and right pause and step one pose, or one heading during a turntable. Q/E sets a manual direction for a gait. |
| Q / E, R, period | Rotate one drawing. R cycles forward spin, reverse spin, stop. Period changes inspection holds between 240, 110 and 38 ms. This leaves input turning unchanged. |
| T / P / N | Time at 100%, 75%, 50%, 25%, 125%. Loop automatic, stationary walk or stationary run. Walk/run drawings per cycle 8, 12, 16. Idle retains eight timed holds. |
| J / U | Toggle transition drawings. U chooses quick, middle and fine transitions. North and the downward slide respond immediately in Hybrid. |
| B / V / I | Teal or Clay. V cycles VF06, Refined and Survivor. I cycles Split, Bridge and Early Fade. The posture and hand pages hold eyes at Split. |
| G / [ | Day or dusk. Left bracket cycles unlit control, matched and lifted survivor in dusk. |
| M / Z | Toggle follow-through on carried equipment, idle details and hair. Z hides or shows the satchel and its strap. |
| L | VF05 leg reference, approved legs, or vertical bias on diagonals. The old leg reference has no joint overlay. |
| F / Home | Follow, fixed camera or eased follow. Home centers the camera and person at the opening location. The old K stepping switch is removed. |
| X / Y | Complete, near arm, far arm, both arms, torso, no equipment, silhouette and legs. Y overlays joints. Turquoise is near, pink is far, white marks the wrist and gold the fist. VF06 has shoulder, elbow, hip and knee data only. |
| O / Tab | O cycles off, previous, next and both. Tab shows the clickable inspection tray. Cyan precedes the current pose and orange follows. Drag spacing from 0 to 34 art pixels, opacity from 5 to 100%, and either offset from 1 to 7 drawings. The loop wraps. During automatic rotation neighbours are adjacent headings. Labels hide when too close to fit. |
| H / Backslash / Backspace | Hide or reveal UI. Backslash returns to movement and keeps appearance and scale. Backspace restores review defaults at the current location. |
| F11 / Escape | Toggle fullscreen or exit. |

**C page order** — Beach, Hybrid, Detail, Arms, Turnaround, Eyes, Gaits, Secondary, Frames, Scale, Legs, Equipment, Styles, Turn speed, Live A/B/C, Posture, Shade, Playback and Direction. Gaits locks walk and run to the same phase to compare poses. Frames shares the phase across three sampling counts. Scale holds one drawing at gameplay size beside a magnified view. Playback compares normal and quarter speed. Direction isolates the four-way versus five-way rule with the same art. Turnaround lays out all sixteen drawings. In comparison cards use X after switching pages to inspect a part.

## Artwork index

The working folder is **D:\Monkey Island\art\review\visual-foundation-07**. The source ZIP contains Artwork and Viewer. Open the tagged documents in Artwork/sources. B is Refined, C is Survivor. The original control is archived under VF06. Each Hybrid document has SW, NW, N, NE and SE in order. Classic holds right and left. Cardinals holds south, west and east. Transitions contains the eight intermediate orientations. Compass holds sixteen turntable frames and six eye studies. Comparisons holds the run studies and all three eye turns, with a hidden guide layer.

Full PNG sheets use 24 columns of 48 × 48 with feet at (24,40). The first 18 blocks each contain 80 cells, in order S, SSW, SW, WSW, W, WNW, NW, NNW, N, NNE, NE, ENE, E, ESE, SE, SSE, Classic R, Classic L. In each block offsets 0, 8, 16, 28, 44, 52 and 64 begin idle, walks 8/12/16 and runs 8/12/16. Cells 1440–1455 are turntable poses and 1456–1461 are eye studies. Components use 32 × 40 cells with feet at (16,36). Quiet sheets hold secondary movement still.

In previews, Fists rows show original, restored and refined. Posture rows show original, balanced and upright. Detail, Clothing and Torso rows show original, Refined and Survivor. Warm and green backgrounds separate groups. Animated gait strips run SW, SE, NW, NE and N. The environment and onion previews are captures of the actual viewer.

## Source package notes

The Windows archive includes the embedded game and documents. The source archive includes the isolated Godot 4.8 project and all review artwork. Open Viewer/project.godot for the local viewer or open an individual .aseprite directly. The snapshot folder in Viewer carries the original beach assets. The Windows export preset refers to the local Godot 4.8 release template on D:. Select a local release template on another computer. The project is self-contained for playback and editing.

The generator sources are archived for reproducibility. Use a copy when regenerating because the tools write over generated cels.

- From Artwork, Aseprite batch mode with sources/studio.lua generates the 20 primary documents and sheets from sources/02.aseprite. sources/comparisons.lua writes two more. sources/VF06 is the original reference. The old viewer script is stored as text to keep project-wide script discovery from treating it as a gameplay script.
- qa/pack_tiles.py takes the Viewer directory as its argument and packs the transparent component sheets with Python and Pillow. The generated viewer uses 128 atlas columns. qa/marks.lua records the joint positions in qa/marks.json. Viewer/marks.gd contains that JSON as a multiline RAW constant. The complete viewer, shader, marks and atlas are already included.
- Verification scripts are evidence from the original workspace. The original VF04 samples are bundled in sources/VF04. Local repackaging checks control files against the adjacent VF06 workspace. They are unnecessary for opening any new document or playing the executable.
- For visual comparisons use the PNG sheets or the executable as the colour reference. GIFs are previews with indexed palettes. The beach strips are cropped from release captures. Lighting columns run original, matched and lifted. Rows cover sand, grass edge, palm shadow, deep cover, water and foreground props.

