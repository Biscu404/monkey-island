# VF07 | Production review and verification

**Recommendation.** Keep the balanced Refined silhouette, new running fist, Split eyes, eight poses and lifted dusk for the VF08 review. The movement set is close to an art lock. Game integration, multiplayer validation and customization remain outside this build.

## Findings from the drawings

- **Hands.** VF05 used a small hanging cluster. VF06 placed the fist at the wrist and switched its drawing and vertical origin at elbow height. In the front diagonal this could leave the hand visually behind the forearm. The restored study keeps the small hand on the new joint path. The refined study places the curled hand one pixel beyond the wrist along the projected forearm, with a bright top and shaded lower edge. At the high front catch I separated the knuckles from the leather and tucked the far hand behind the body. The near hand still overlaps the strap during the swing. Check whether it stays legible at 2×, particularly on Clay.
- **Shoulders.** VF06 translated the shirt and shoulders forward and added another rounded head offset on a run. In the balanced study the shirt sits over the hips, with a small head lead and restrained shoulder travel. Upright shifts the projected shoulder further back and centers the head. I prefer the middle version because there is still a sense of drive. The approved legs and the north view's separate foot tracks are retained. Profile boots can briefly overlap.
- **Hem.** The intermittent lower-shirt change was a four-pixel fill gated by the second half of a stride. The dark end of the fill looked like a single changing pixel. Once aligned by bounding box, 432 of 1,296 moving control torsos per character differ from the first walking pose of their direction. In B and C the count is zero. The whole shirt still rises and falls. The Refined shirt has a continuous hem, one broad side shade and rolled cuffs. Survivor has one shortened sleeve, a wider opposite cuff, split tails, a repair and a worn flap.
- **Motion.** Five principal orientations cover four diagonals and north. The left/right memory survives W, so S keeps its intentional slide. Brief pivots add transitional drawings. Eight poses use 90 ms for a walk drawing and 60 ms for a run drawing. Twelve and sixteen reduce the gaps between drawings without changing the cycle. The eight-pose catch reads more distinctly in the strip. Only a live trial can settle the preferred cadence.
- **Light.** VF06 tinted the tiles and props while the character used white modulation. The matched and lifted options tint and slightly desaturate all visible parts together. For the same 335 opaque neutral Teal samples the mean weighted RGB value was 83.76 originally, 50.91 matched and 58.57 lifted. This is a pixel comparison, not a physical brightness or visibility measurement. In the palm and grove captures the lifted version separates the cheek and sleeve better. Boots are still dark against the trunk.
- **Inspection.** Arrows in VF06 explicitly entered pause and the movement update returned immediately. The revised viewer displays a pause banner and accepts a fresh WASD key, Backslash or the return button. Space resumes the current inspection. Previous and next now keep fabric shading inside their cyan and orange tints. Guides come from the same joint coordinates as the drawings and follow the selected component. At a shared projected pixel the topmost marker can cover the other one.

## Evidence under qa

| Test | Result |
| --- | --- |
| Prior documents | read.log records VF03 through VF06. The two VF05 control runs compare 2,918 reopened poses to their original sheets. |
| Aseprite | art.log and studies.log record 20 tagged animation documents with 5,848 frames and two study documents with 384 frames. Reopened, rendered and compared with source buffers. There are 23 animation layers and a hidden guide layer in the two study files. |
| Assembly | verified.txt records 11,648 exact layer composites, including quiet versions. All neutral views span 32 opaque rows. All 28 GIFs decoded. |
| Anatomy and eyes | strict.log records zero internally disconnected limbs over 56,320 four-neighbour checks. anatomy.txt covers torso stability, hand centres and GIF timing. eyes.txt records two pixels between Split eye clusters across 158 non-blink diagonal samples per character and outfit. No warm VF05 crown mark was found. |
| Export | The Windows release ran with scripted input at 1280 × 720 and 1920 × 1080. Both logs end in VF07 PASS. Each has 19 zero-mismatch pixel checks including the opening view. film.txt checks all 80 walk/run poses per character at each size against the Refined sheets, 320 rendered poses in total. Neutral display heights are 64 and 96 pixels. |
| Controls | The executable exercises lateral memory, directions, circles, reversals, braking, gait phase, pause, recovery, turning, camera, zoom, comparisons, eight isolations, all four onion states, joint overlays, both slider limits, drag/release events, six terrain positions and resets. pixels.txt records three treatments at identical camera positions. |
| Timing | For one 120-frame circular sequence per size with fixed simulation steps and VSync disabled, median / p95 / max render intervals were 1.162 / 1.864 / 3.301 ms at 720p and 1.415 / 2.685 / 36.695 ms at 1080p. The longer 1080p interval is worth watching. These are local samples, not input-latency tests. |

I inspected the actual artwork and captured frames, including near and far arm poses, the front catch, hips and feet, isolated shirt, eye spacing, ponytail, dusk and inspection controls. I used authored keys and pixel motifs with procedural assembly and targeted corrections. I did not repaint every generated cel. Automated input cannot establish the feel of direction changes, monitor persistence, mouse comfort or fullscreen switching. Both release logs include the Windows certificate-store warning. The viewer has no network operations.

## VF08 decision

1. Check the high front catch against the strap and the brief rear pouch crossing, especially on Clay. Retouch only poses that still read as a backward hand at play size. Spin once at speed and confirm Split remains readable.
2. Select the posture and dusk treatment in the grove, freeze the selected layers and anchors, and prepare one integration sheet with its timing manifest. Move on to environment assets if these checks hold.

## Project checker

**Shared working folder — PASS.** See qa/check-final.txt for the unchanged python tools/check.py run. The project checker runs local test sessions. I did not deploy a server or change gameplay, networking or any tests.

**Committed project plus VF07 — PASS.** I also exported Git commit 5d6ce0acca9040647e9206ddfec30054930435ac to a temporary directory, copied the two VF07 folders there, and ran the same unmodified checker. Import, all scripts/scenes, rules, client join, server and offline boot passed. See qa/check-committed.txt and qa/snapshot-revision.txt.

Earlier runs are retained in qa. The main game's recursive script loader initially picked up the archived copy of VF06 beach.gd. I renamed that reference copy to beach.gd.txt inside VF07. A parallel combat edit left the 37-unit fist assertion temporarily inconsistent with the reach value. A subsequent run exceeded the existing rules timeout. Later an in-progress debug script conflicted with Godot's inherited _set signature. The shared tuning and debug script changed independently during this review. After _set became _flag, three debug assertions still failed for walking speed and reset. The final rerun used the subsequently updated shared debug tests. See check-first.txt, check-timeout.txt check-debug.txt and check-debug-rules.txt for the earlier failures. No changes were made to tools/check.py.

