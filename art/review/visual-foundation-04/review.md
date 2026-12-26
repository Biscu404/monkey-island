# Visual Foundation 04 | Survivor motion

Can a player recognize a companion and read their pace at a glance? These are the Fellowship and Challenge tests. The viewer is an isolated Godot 4.8 project based on the VF03 beach. It has no network, save or gameplay dependencies.

## First review

Start at default size. Walk east and west, break into a run, then reverse direction. Repeat on the green verge with G and B. Use P once from Auto and press C twice for the three walks. Try the options from right to left as well. Pause and step at high zoom only after judging them at play size.

| Study | What to judge |
| --- | --- |
| Subtle / Natural / Expressive | Subtle leaves the silhouette quiet. Natural adds a shoulder lift and hip shift. Expressive also moves the head and hand. Does the latter look restless? |
| Grounded / Natural / Purposeful | Grounded minimizes lift and reach. Natural gives a readable passing pose. Purposeful lengthens the stride, bringing hands closer to equipment on diagonals. |
| Controlled jog / Urgent | Compare the forward lean, elbow drive, hair trail and recovery time. Is urgency clear without the caption? |

My starting hypothesis is Natural idle and walk, with the jog as the everyday faster pace. Urgent is the clearest high-effort study. The silhouette changes more in profile than facing the camera. All eight views are present. The front preserves the approved slightly turned gaze, so the turn toward southeast is subtle. The far side of the bag is deliberately occluded. Check diagonal wrist crossings, ponytail settling on reversals and foot drift on sand. The next pass should refine the selected poses and add custom braking and pivot drawings before any integration. No choices are locked.

## Artwork

Open sources/Teal.aseprite or sources/Clay.aseprite. Each has 25 layers including reserved slots, 64 tags and 512 frames. The original VF03 document is copied as sources/02.aseprite. The 48 by 48 cells have a ground anchor at (24,40). The original anchor was (20,40). All standing reference pixels are preserved at the opening south pose, plus a separate ground shadow.

Sheets have eight frames per row. Each block runs S, SW, W, NW, N, NE, E, SE. The eight blocks follow the study table in order. The directions PNGs use those same columns and study rows. Each GIF shows a full loop in eight directions. The -still sheets retain primary motion with secondary offsets disabled. Restrained idle poses can repeat. The assets use an Aseprite Lua pose generator with source pixel sampling, directional pixel drawings and articulated limbs. Cels are independent to keep edits local. The timeline is editable, with some anatomy and fabric drawn only where visible.

Regenerate only on a copy. From the artwork folder run Aseprite in batch mode with --script-param root=. --script sources/motion.lua. This overwrites the generated documents, sheets and previews. Copy the four PNG sheets into the standalone Godot project after regeneration. Open project.godot outside the game repository. The Windows export preset uses the existing local 4.8 templates.

## Evidence and test dials

- [Project rules](https://github.com/Biscu404/monkey-island/blob/main/docs/working-rules.md), [overview](https://github.com/Biscu404/monkey-island/blob/main/docs/README.md), [playbook sections 3, 7 and 8](https://github.com/Biscu404/monkey-island/blob/main/docs/playbook.md), [art direction](https://github.com/Biscu404/monkey-island/blob/main/docs/art-direction.md) and [handoff](https://github.com/Biscu404/monkey-island/blob/main/docs/art-handoff.md) guide the isolated playtest, treatment and scale. The attached brief and VF03 source 02 take precedence for proportions.
- [Pixel Art Maker](https://pixelartmaker.org/learn/walk-cycle/) compares abbreviated cycles with eight poses. Eight exposes contact, down, passing and up for each leg. Its walk timing and faster airborne run informed these studies. The low-amplitude idle uses repeated holds and a blink. All offsets, projected travel, transition times, idle holds and cadence choices are playtest hypotheses. Walk uses 100 ms per frame, jog 80 ms and urgent 64 ms. GIF timing rounds to centiseconds. Stops reuse passing poses. Turns step through intermediate facings. These are experimental transitions.
- [Aseprite sheets](https://aseprite.org/docs/sprite-sheet/), [linked cels](https://aseprite.org/docs/linked-cels/) and [onion skinning](https://aseprite.org/docs/onion-skinning/) informed layout and editing options. F3 enables neighboring frame inspection. [Godot sprite animation](https://docs.godotengine.org/en/stable/tutorials/2d/2d_sprite_animation.html) describes sheet playback. This viewer selects regions directly for synchronized inspection. The requested Saultoons video could not be viewed and was not used.

## Verification

- Aseprite batch PASS for both sources. Every composite was compared on reopen. Frames were checked for opaque boundary clipping and missing artwork. Zero differences on original opaque standing pixels. See qa/aseprite.txt.
- Exported MonkeyIsland.exe scripted review PASS at 1280 by 720 and 1920 by 1080. Zero mismatches against the rendered opaque reference pixels at 2x and 3x. Tested movement in eight directions, run, walk, stop, stationary turn, pause and stepping, zoom input, speed selection and state toggles. Captured both sizes across beach, shade, detail and five comparisons. See qa/*.log and PNGs. The Windows root certificate read error appears in both launch logs. Manual keyboard feel, fullscreen toggling and subjective sliding remain for playtest.
- Project-wide python tools/check.py FAIL. See qa/check-final.txt. The rules self-test passed. Godot reported a Windows root certificate store error during import, script loading, client, server and offline checks. The server check also reported no startup line. Earlier runs had log access, timeout and nested project path errors. The last run used writable application data and an isolated dot-prefixed project folder. Those earlier errors did not recur. No check filters were changed. No deployment.
