# Beyond the Reef | Art department handoff

22 December 2026 · Start here for art work in a new chat

## Read first

Before any work read [README](https://github.com/Biscu404/monkey-island/blob/main/docs/README.md) and [working rules](https://github.com/Biscu404/monkey-island/blob/main/docs/working-rules.md) on GitHub main. Then read [playbook](https://github.com/Biscu404/monkey-island/blob/main/docs/playbook.md) and [art direction](https://github.com/Biscu404/monkey-island/blob/main/docs/art-direction.md). Keep the source and playtest rules. This brief records the approved art methodology and the proposed next task.

Biscu is project lead and final visual reviewer. ChatGPT owns art direction, research, original artwork, animation, Aseprite sources, exports and visual QA. Claude works in parallel. Check current changes before editing shared files. Coordinate gameplay or engine changes with Biscu. No Asana setup. Present concise recommendations and visual comparisons. Handle routine technical choices independently.

## Colour direction from Biscu

**Tropical, alive and harmonious.** Kingdom Two Crowns is the reference for how colours work together. Keep the island's own angled top-down perspective and original designs. Earlier references to muted colour mean restraint with the brightest colours. Avoid both grey, washed-out scenery and neon, cartoon-like brightness.

Proposed daylight test: warm sand and sunlit frond tips, rich leaf greens, cool deep folds, warm brown bark and blue-green shallows. Let some colours sing while the surrounding colours stay quieter. Use upper-left light, grouped shapes and selective darker local edges. Judge a whole beach and a shaded grove at gameplay size. Can you feel the tropical sunlight and still pick out a survivor, their tool and a coconut? Adjust colour relationships before increasing saturation everywhere.

Use the [vegetation guide](vegetation-art-guide.md) for descriptions of Biscu's private references, including the two Kingdom Two Crowns images, framing palms, bright beach and waterfall. Inspect the originals when available. Say if unavailable. Written notes are guidance, not proof of an exact match.

## First decision and build prompt

Biscu approved the methodology and colour clarification on 22 December 2026. The implementation prompt is a separate decision. Check the new message for explicit approval of the build prompt. If missing, present this short prompt for approval before implementation. Do not start a build solely from this handoff.

> **Visual Foundation 01.** Help two survivors recognize each other and read an action on a busy beach. Make an isolated Windows comparison using the existing survivor and two original rough studies at 26 and 32 visible art pixels. Keep framing, palette, surroundings and poses consistent. Show a second survivor, existing vegetation, grass, sand, shallows, rock, coconut, fishing tool and chat bubble. Compare standing and fishing poses with instant switching. Check against darker ground and walk around a trunk using the existing controller. Preserve the existing palm study, gameplay, network rules and aspect-ratio behaviour. No new tree production, finished animations or server deployment. Deliver a tested executable and a concise visual recommendation.

The [detailed plan](pixel-art-production-plan.md) contains the calculations, playtest and technical checklist. The current drawing is 17 rows x 2 world units x 1.5 camera zoom = 51 screen pixels at 720p. Test 26 at 2x (52 px, preferred hypothesis) and 32 at 2x (64 px). Measure 1H from soles to head in a neutral stance, excluding accessories, padding and shadow. The old 64 px figure and 109 px palm were review trials. No final size, terrain grid or palette is locked. Leave hardware visibility differences alone.

## Working order

1. Review references and provisional colours. Sketch the player and a rough representative scene together before finalizing either. Keep the comparison fair by changing one variable at a time where possible.
2. Compare silhouettes, proportions, light and dark shapes, then colour and shading. For small sprites allow colour blocks to define shapes. For foliage start with grouped masses. For terrain compose the scene before extracting reusable tiles.
3. Review at gameplay size. After Biscu selects the direction, record the Art Bible v1 and finish the survivor. Revisit existing palm A, B and C alone and in groves before making more trees. No crown selected. Keep shadows separate and defer wind.
4. For each later asset plan independent parts early, block movement before detail, refine materials, clean pixels, preserve editable sources, export, test in context and document. Bring Biscu the significant visual decisions.
5. Aseprite previously passed a temporary Lua test with layers, frames, save, reopen and sheet export. Recheck availability. Keep sources and exports in the project. Preserve generators and other contributors' work.
6. Check the current build environment before integration. For code delivery run `python tools/check.py`, show PASS, build and smoke-test the Windows executable and package the friends' ZIP per working rules. Biscu tests via executable only. No server redeploy.

Workflow references: [Derek Yu](https://www.derekyu.com/makegames/pixelart.html), [Pedro Medeiros on clusters](https://saint11.art/pixel_art_articles/article2/), [animation](https://saint11.art/pixel_art_articles/article3/), [Ikenfell environment process](https://www.gamedeveloper.com/design/the-art-visual-language-of-ikenfell). The proposed scene, colour treatment and sizes are hypotheses to playtest.
