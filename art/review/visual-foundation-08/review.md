# Visual Foundation 08 — survivor consolidation

Status: review candidate; final approval belongs to Biscu. No gameplay or server changes. The main executable has not been replaced.

## Goal and scope
Fellowship: recognizable survivors. Challenge: readable direction, gait, hands and equipment. Preserve VF07's 32-art-pixel neutral height, five-way hybrid, eight-frame default, downward slide, lighting and inspection.

## Changes (visual hypotheses to playtest)
- Authored the revised eight walk/run joint keys. Stabilized shoulder sockets during stride, moved running shoulders back one projected pixel when appropriate, centered the head and oriented a small VF05-inspired fist at the forearm endpoint. Simplified hand shading and removed the phase-gated pouch-overlap recoloring. The silhouette is still assembled from anatomical pixel motifs and authored coordinates, not individually painted every frame.
- North gait: both arms remain in their lanes; adjusted projected north stride, knee clearance and symmetric boot shape. Diagonal leg component bytes remain unchanged.
- Turning: removed the running head lead across reversals, made the crown edge more stable and switched complete hybrid silhouettes on horizontal reversals. Manual and full compass turning remain. These changes address plausible causes of the phantom pixel, not proof of the original physical-display issue.
- Kept the existing B and C clothing treatments without adding outfits. VF07 Refined is the untouched A control in comparisons. All three are rendered on the same viewer and lighting; that does not reproduce the entire VF07 executable's input model.
- Added 12.5% speed to T cycle and playback comparison. Existing live movement, frame stepping, zoom, onion neighbours, joint guides, anatomy isolation, day/dusk and manual turns remain.

## Test route (when executable replacement is approved)
1. Enter compares VF07 Refined (left), VF08 Refined (center), VF08 Survivor (right). At default zoom run the diagonals and watch the fists and shoulder line.
2. Tap W repeatedly then S; verify north leg tracks and intentional down slide. Alternate A/D rapidly, repeat at a walk and run; look for hair or eye trails.
3. Press 6, P twice, X, Tab, Space and arrows to inspect arms. T cycles 100, 75, 50, 25, 12.5 and 125%. O selects onion neighbours. 0 returns to game scale.
4. G tests dusk; B switches survivor; Z toggles gear; F2 compares posture; F3 compares lighting. Backspace resets and Backslash returns to live movement.

## Files
- `sources/{Teal,Clay}{B,C}-Hybrid.aseprite`: five orientations and tagged rest/walk/run takes. Compass, Classic, Cardinals, Transitions documents remain editable. `sources/studio.lua` is the canonical generator. The prior generator, source reference and component control sheets remain available; use a copy when regenerating.
- `previews/Teal-run-comparison.png` and `Clay-run-comparison.png`: comparative miniatures; actual 2x/3x viewer captures are in `qa`.
- `D:\Monkey Island\build\VisualFoundation08\.vf08-source\project.godot`: isolated Godot 4.8 viewer source. This is not a second executable. `build\MonkeyIsland.exe` remains the game until explicit permission and release verification.

## Authority and approach
Read latest main [README](https://github.com/Biscu404/monkey-island/blob/main/docs/README.md), [working rules](https://github.com/Biscu404/monkey-island/blob/main/docs/working-rules.md), [playbook](https://github.com/Biscu404/monkey-island/blob/main/docs/playbook.md), [art direction](https://github.com/Biscu404/monkey-island/blob/main/docs/art-direction.md), [art handoff](https://github.com/Biscu404/monkey-island/blob/main/docs/art-handoff.md), [production plan](https://github.com/Biscu404/monkey-island/blob/main/docs/pixel-art-production-plan.md). The playbook suggests movement test scenes before gameplay changes and the production plan requires pose, onion-skin, size and contact checks. Read local VF05–VF07 reviews/verification and inspected VF07 Fists comparisons and source. Options were keep the VF07 pose control, use relaxed VF05-inspired hands, or use compact closed running fists on revised anatomy; compare all against recognition and direction readability. Preferences and exact pixel edits are hypotheses, not external facts. Human playtest is final judge.
