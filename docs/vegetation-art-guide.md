# Beyond the Reef vegetation art guide

## Start here

Source: Biscu's vegetation interview and private visual references, 20 December 2026. See the [art handoff](art-handoff.md) for the updated colour direction.

**Current stage - art review.** Biscu approved the [palm study prompt](prompts/palm-trees-01.md) on 20 December 2026. Review the three crowns beside the player (`art/review/palm-study-01/comparison.png`) before drawing more trees. No crown has been selected.

## Goal and visual references

Populate a large island with reusable trees that still feel varied in groups. Begin with palms. Biscu judges the first study by whether it matches his vision. Use the same player and forest layout to make differences easy to see.

| Interview reference | What to carry forward |
|---|---|
| Environment sheet | Families of related silhouettes, readable individually and together |
| Waterfall | Muted deep greens for dense interiors |
| Bright beach, image 2 | Target detail level and a modest lift in sunlit colours |
| Framing palms, image 3 | Primary palette, cool frond shadows, warm segmented trunks and curved silhouettes |
| Kingdom Two Crowns references supplied by Biscu, light crowns and deep green crowns | Main artistic influence. Keep the organic contours and grouped light and shade. Go two steps simpler by merging fine foliage into larger masses and reducing bark and highlight noise. |

The original images are private. Use these descriptions for discussion and consult the originals before judging visual fidelity.

## Shared decisions

- View from above at an angle. Show the crown top, some lower fronds, the trunk and its contact with the ground. Adapt the landscape references to this camera.
- Use colour contrast to describe volume. Add selective darker pixels in the neighbouring hue along edges. Avoid solid black contours. Light comes from upper left.
- Start with static sprites on transparent backgrounds. Keep all ground shadows separate and omit them from this study. Later explore sun-driven shadow direction and length. Wind is deferred.
- The original study compared a 64 px standing figure with a 109 px palm (about 1.7H). These were trial sizes only. See the [scale comparison](pixel-art-production-plan.md). Leave enough room for the crown. A 64 px square cell is not required.
- Establish movement by how it feels during play. Once the art, camera and movement feel right, measure the crossing and adjust map dimensions if needed. The two-to-three-minute target is deferred. No speed or island width has been chosen.

## Expansion after approval

Use hybrid modular trees. Draw complete silhouettes with separable trunks and crowns. Test which pairings look natural before expanding toward five reusable palms. Optional scars, rot and moss can vary bark later. Defer three visual age stages until the base art works. Exact ages and any growth simulation remain undecided.

Use short dense palms in small groves and occasional tall slender Caribbean forms. A mixed forest can transition from palms near town to broadleaf trees inside. Eastern broadleaf trees, mountain pines, possible western pines and bushes follow later. Reserve a large tree in water for a unique landmark. Skip environment-specific wear rules and visual resource indicators.

Future interactions include damage and chopping. Preserve concealment in the bottom fifth of the tree and fade the tree when the player overlaps higher up. Before implementation decide which player point triggers fading, who sees it in multiplayer and how opaque it remains.

## Pyramid Testing for future sessions

1. Establish what Biscu needs and why. Read back the goal and constraints.
2. For a full Pyramid Testing interview, ask 10-20 questions in three groups. Begin with direct clarifications, explore the desired experience through open questions, then challenge assumptions and raise overlooked alternatives.
3. Review decisions, tradeoffs, hypotheses and open issues together. Repeat the interview where needed. Agree on a written prompt before building one small experiment.
4. Review the result with Biscu. Record what worked, what failed and why, with links to accepted and rejected examples. Repeat before expanding if the direction is still uncertain.

The review images, sheets and executable below are local study files. They are outside this documentation update.

## Review record 01 - 20 December 2026

Biscu approved using the written reference notes for this pass because the original images were unavailable. Colour and detail still need a visual check against the originals. The project overview, working rules and playbook were checked on GitHub main before production.

The comparison (`art/review/palm-study-01/comparison.png`) shows each 109 px palm beside the [standing survivor](../scripts/art.gd) scaled to 64 px for review. The scale is a trial. The game keeps its existing art and scale.

Compare A · Full (`art/review/palm-study-01/grove-a-full.png`), B · Open (`art/review/palm-study-01/grove-b-open.png`) and C · Asymmetric (`art/review/palm-study-01/grove-c-asymmetric.png`). All three use the same eleven positions, terrain (`art/kit/terrain.png`) and ground details (`art/kit/props.png`). The palm on the right stands alone. The cluster on the left shows how the tips and folds read when repeated. Open `build/PalmStudy01.exe` locally and use the arrow keys to switch views or Space to compare.

The transparent sheet (`art/review/palm-study-01/palms.png`) has three 160 x 128 px cells in A, B, C order. The base anchor in each cell is (64, 119), measured from the top left just below the last visible row. Place the crowns (`art/review/palm-study-01/layers/crowns.png`) over the trunks (`art/review/palm-study-01/layers/trunks.png`) at the same origin. The review images use 3x magnification.

**Awaiting Biscu's review.** Which crown works alone and in a grove? Do the colours and edges stay clear where fronds overlap? How does the height feel beside the survivor? Record any requested changes here before expanding the set.
