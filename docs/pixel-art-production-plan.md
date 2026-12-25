# Beyond the Reef | Pixel art production plan

22 December 2026 · Methodology approved · Visual Foundation 01 awaiting separate approval

**Start with a standing survivor 26 art pixels tall.** At 1280 x 720 that would look almost exactly as tall as the survivor today. The artist gets nine more rows to describe shoulders, hands, clothes and movement. First prove that two people can recognize each other and read an action on a crowded beach.

**What Biscu reviews** - One playable comparison and a recommendation. Pick the version that feels right, or keep the current one. I handle measurements, file preparation, implementation, checks and documentation. Each later build gets its own short prompt before work begins.

Biscu approved the production workflow. Proposed sizes, test scenes and visual treatments are hypotheses to playtest. Existing decisions and measured facts are identified separately. No production scale has been locked.

## 1 · Establish the ruler

The [survivor drawing](../scripts/art.gd) uses 12 columns and 17 rows. Each row spans 2 world units. The [game camera](../scripts/world.gd) magnifies by 1.5 at the [1280 x 720 reference size](../project.godot). So 17 x 2 x 1.5 = 51 screen pixels. This is calculated from code. The [palm study](vegetation-art-guide.md) separately enlarged the survivor to 64 pixels for comparison.

Define **1H** as the visible height of the standard upright, resting survivor, from the soles to the top of the head. Exclude hair accessories, hats, tools, shadows and transparent padding. Keep the point between the feet fixed. A crouch changes the pose and leaves the ruler unchanged.

| Trial | Drawing height | At 720p | Share of height | Question |
|---|---:|---:|---:|---|
| Current control | 17 at 3x | 51 px | 7.1% | What works today? |
| Recommended | 26 at 2x | 52 px | 7.2% | Can we read the hands and tools at familiar size? |
| Larger alternative | 32 at 2x | 64 px | 8.9% | Does the extra detail justify covering more scenery? |

Use the same pose, palette, surroundings and camera framing. First evaluate the existing drawing as a control. Compare the two new drawings with matched proportions. They change both size and detail. If the result is ambiguous, compare the same drawing at two magnifications separately before deciding.

**Keep three measurements separate.**

- Art pixels describe the drawing. A 26-row body can sit inside any canvas large enough for an extended arm and tool.
- Screen pixels describe the result. A 640 x 360 art view displayed at whole multiples gives 52, 78 and 104 screen pixels at 720p, 1080p and 1440p. This is a display experiment. Preserve the existing world view and readable UI. A smaller viewport alone would change camera coverage.
- World units describe gameplay. Today the body spans 34 units. At the existing zoom, a 52-pixel image spans about 34.67 units. Keep physics, movement, reach, network positions and visibility rules unchanged. Compare fixed landmarks at the screen edges. Never scale the simulation from the sprite.

**Terrain is a separate choice.** The separate [art kit study](https://github.com/Biscu404/monkey-island/blob/d56b1529411a61861692498b7f8e7a1d05ea7aa6/scripts/kit_data.gd) uses 16 art pixels over 32 world units, or 48 reference screen pixels. To match that footprint on a 2x drawing grid would take 24 art pixels. Test one patch before considering a redraw. Keep the existing kit as a control. A tile is a ground area, so it need not equal the height of a person.

## 2 · First build prompt for approval

Use the [Visual Foundation 01 prompt](art-handoff.md#first-decision-and-build-prompt). Keep the studies static during movement and label that limitation. Show an unobstructed view before displaying measurements.

**Playtest script.** Without zooming in, find the other person, identify what they are doing, locate the coconut, then walk around the trunk. Switch views without moving. Check feet, hands, chat placement, accidental concealment and how much beach remains visible. Repeat against darker ground. Record what was misread before discussing preferences. If neither candidate works, revise shape and contrast before increasing size again.

**Decision rule.** Prefer 26 when both read equally well. Choose 32 if it resolves a recurring misread without crowding the scene. Keep the original if neither improves recognition. If 32 wins, retest contact with props and reach before extending the scale. Do not infer the final island dimensions from this comparison.

## 3 · Production sequence after the scale review

Each row is a milestone. Split its work into individually approved, playable steps. A failed check sends the affected asset back for revision before more variants are drawn.

| Order | Work I will handle | Evidence required to advance |
|---|---|---|
| 1. Art Bible | Record the winning survivor, view angle, feet origin, palette, light, contours, display settings and examples of rejected results. Save a reference scene with a person and familiar objects. | A new prop can be positioned without guessing scale, perspective or light. |
| 2. Survivor | Establish grounded proportions and a readable stance. Test walking first, then one action at a time. Check facing, hand placement, tool attachment, feet, chat, damage and downed poses. | Another player can identify the action. The feet stay planted when poses change. |
| 3. Palm review | Revisit the [three existing crowns](vegetation-art-guide.md) alone and in their matching groves. Keep the original files. Review crown shape separately from tree height. Recover the original references before judging fidelity. | Biscu selects a crown direction and approves the apparent height. No new trees before this review. |
| 4. Palm integration | Fit one approved silhouette to the winning grid. Keep trunk and crown aligned at the base. Preserve existing coconut behavior. Test one tree before mixing compatible trunks and crowns. | No seams, floating fruit, clipping or unintended hiding. Verify the lone tree and the grove. |
| 5. Ground | Compare the existing terrain with one matching-density patch. Test grass, sand, wet sand and water, including corners, narrow strips and repeating patterns. Separate distinctive decorations. | No distracting grid, gaps or misleading walkable edges while moving. |
| 6. Depth | Check existing foot-position sorting, trunk footprint, ground shadow and overhead canopy separately. Verify local and remote visibility with two clients. | Walking around a trunk reads correctly. No new information about concealed players leaks through art or UI. |
| 7. Motion | Test one walk loop, then a fishing action. Check water alongside still foliage. Later compare still crowns, hand-drawn movement and shader wind if needed. | Movement conveys the action without flicker, sliding or distracting from another survivor. |
| 8. Prop families | Build a representative resource, obstacle, shelter and wreck section individually. List only supported states. Compare available and depleted appearances where gameplay already distinguishes them. | Players can tell what they can use and where they can walk. Decorations avoid false cues. |
| 9. Island expansion | Expand approved palms toward the planned five, then broadleaf trees, bushes and regional vegetation. Test repeated groupings and transitions before populating large areas. | The forest reads as a place, paths remain legible and important landmarks remain distinctive. |
| 10. Final review | Compare a quiet beach, dense grove and busy multiplayer scene. Check movement, interaction, UI and performance against the original. Measure travel only after movement feels right. | Record the selected assets, remaining issues and reproducible Windows build. |

### How the palm measurement changes

The old 109-pixel palm was drawn against a 64-pixel review figure. Its ratio was roughly 1.7H. If we retained that ratio with a 26-pixel character, the palm would be about 44 art pixels tall, or 88 pixels at 720p. **This is a comparison point only.** At that size the fronds may lose their character. Compare the old ratio with a taller silhouette in context before redrawing. Keep giant forest crowns tied to the approved visual width in people, measured shoulder to shoulder, independently of standing height.

## 4 · Checklist for every asset

1. **Purpose.** Identify what the player must recognize, what changes during play and which existing mechanic it serves. Collect references and record usage rights. Label experiments.
2. **Block in.** Place a flat silhouette next to the standard survivor on real terrain. Choose the ground contact, viewing angle and space for movement. Check recognition at actual size.
3. **Paint.** Follow [Biscu's colour clarification](art-handoff.md). Aim for lively, harmonious tropical colour with restrained highlights. Avoid washed-out greys and cartoonish brightness. Group lit and shaded forms under upper-left light for the initial study. Use selective darker local edges. Remove accidental speckles, broken curves and shading that just follows the outline. Check against light and dark backgrounds.
4. **Organize.** Preserve editable Aseprite sources for hand work. Preserve generators and inputs for generated art. Keep guides out of exports. Avoid manual edits to regenerated outputs. Separate only the parts that need independent control in Godot.
5. **Animate when justified.** Mark key poses and timing. Link unchanged cels. Check neighboring drawings with onion skinning. Inspect the loop boundary and contact frames. Synchronize visible actions with their existing timing.
6. **Export.** Use transparent PNGs or sheets. Record frame size, order, timing, ground origin and attachment points. Keep padding sufficient for movement. Verify that reassembling exported parts reproduces the source pose.
7. **Integrate.** Check nearest filtering, whole-pixel enlargement, camera motion, draw order, collisions, interactions and any UI tied to the sprite. Test 720p, 1080p, 1440p and a non-integer window size. Check for cropped UI and changes to visible world area.
8. **Verify.** Compare stills and moving scenes. Record results for each candidate, including failures. For code work run `python tools/check.py` and show PASS. Build and smoke-test `build/MonkeyIsland.exe` and package `MonkeyIsland-win.zip` for friends. Preserve existing review builds. Never redeploy the server without explicit instruction.

## 5 · Decisions intentionally left for later

- Wind, moving shadows, modular outfits and age variants each need a demonstrated benefit before production. Static palm review comes first.
- The [vegetation guide](vegetation-art-guide.md) proposes concealment near the base. Confirm the trigger point, opacity and who sees the fade before changing multiplayer behavior. Preserve current rules meanwhile.
- Scope the existing art separately from new exports. Record time spent and performance on a representative scene before deciding whether a full terrain conversion is worth it.

## Evidence and further reading

- Project authority - [Overview](https://github.com/Biscu404/monkey-island/blob/main/docs/README.md), [working rules](https://github.com/Biscu404/monkey-island/blob/main/docs/working-rules.md), [playbook](https://github.com/Biscu404/monkey-island/blob/main/docs/playbook.md), [art direction](https://github.com/Biscu404/monkey-island/blob/main/docs/art-direction.md), [palm study prompt](prompts/palm-trees-01.md).
- Display and depth - Godot [camera zoom](https://docs.godotengine.org/en/stable/classes/class_camera2d.html), [multiple resolutions](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html), [filtering and sorting](https://docs.godotengine.org/en/stable/classes/class_canvasitem.html), [terrain and collision](https://docs.godotengine.org/en/stable/tutorials/2d/using_tilesets.html).
- Drawing and readability - Derek Yu [basics](https://www.derekyu.com/makegames/pixelart.html) and [common mistakes](https://www.derekyu.com/makegames/pixelart2.html), Paul Conway [game art readability](https://80.lv/articles/best-tools-tricks-for-pixel-art).
- Production - Aseprite [saving source](https://aseprite.org/docs/save/), [linked cels](https://aseprite.org/docs/linked-cels/), [onion skinning](https://aseprite.org/docs/onion-skinning/), [sprite sheets](https://aseprite.org/docs/sprite-sheet/), Godot [animation](https://docs.godotengine.org/en/stable/tutorials/2d/2d_sprite_animation.html), Factorio [tree movement](https://www.factorio.com/blog/post/fff-324).
