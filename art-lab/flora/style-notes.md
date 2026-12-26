# Flora drafts: style notes (set in batch 1, The Pines)

**Scripts to reuse**
- `flora_lib.lua`: canvas with tone ramps, `line`, `shade` (edge and light pass), `ascii` (hand-placed pictures), `save` (contact shadow, .png and .aseprite).
- `pines/draw.lua`: run with `D:\aseprite\build\bin\aseprite.exe -b --script draw.lua`. It has `frond`, `fan`, `bed` (flat ground carpet).
- `pines/sheets.py <refdir>`: options sheet, set check, 1920x1080 scene. refdir holds reference PNGs from the game (trees.png sits one folder above it).

**Tones**
- Foliage 1f4542 2a574e 37685a 487a66 5c8c72; silver-green 2a574e 487a66 6c9a86 8fb6a0
- Copper 5c2f22 803f22 a2592a b48854; dry tan adds 9a7a4c cda86c
- Wood 2e1f16 453120 5d3f29 8a623c b48854; pink 6e3a66 a5588c cf86b0 e8b4d0

**Edge and shadow recipe**
- No ink outline, no black. Pixels with nothing below them go one tone darker, and every other pixel on the right side too.
- A pixel with nothing above or left of it goes one tone lighter.
- Contact shadow #0a140c alpha 60, 1 to 2 px high under the foot. Flat ground pieces have none.

**Look**
- Leaves in separate fingers or tables with ground showing between, never a solid slab.
- Ground carpets: darkest two copper tones in patches, lighter needle strokes, dithered rim, no regular hole pattern.
- COARSE pieces are shown 3x, FINE (walking animals) 2x.

## Batch 2, Palm Coast (`palm_coast/draw.lua`, then `python -I palm_coast/sheets.py .` from the project root)
- Leaves 1f4230 2f5f2c 4a7f32 709552 8aab60; test ground sand cdb682, grass 74924a.
- Round leaf (`leaf`, `plate`): light upper left, one tone darker lower rim, so overlapping leaves stay apart without grain.
- Flowers are placed by hand after `L.shade`, so the shading pass cannot muddy them.
- Gallery pictures: find each size by its empty columns (they are not equal thirds) and paste, never rescale.
- Flat runners: enter and leave at y = h-4 so pieces join. A 1 px stem needs leaves every 4 px or it reads as wire.
- Cream on sand is weak: give small animals a darker brown rim.
- Newest palms: `art/palm_cut.png` + frames in `scripts/palm_art.gd` (branch claude/chop-sounds). Frames 4 and 6 are the dry and broken ones.
- Red leaves repeated along a hedge read as berry dots: at most one flat dark one, on the large size only.

## Batch 3, Crab Rocks (`crab_rocks/draw.lua`, then `python -I art-lab/flora/crab_rocks/sheets.py <ref dir>`; ref dir holds rock_group, seaweed, berry_bush, tall_grass_1, crab, palm_cut .png and palm_art.gd)
- Cleanest result: hand-placed letter pictures with every tone set by hand (no `L.shade`), leaves as small fat 4x3 beads placed one by one.
- Ground #bba772. Wet stone 45483e 5e6050 788066, damp rim 97885f; pool 2c4e50 3f7270 9cc2b4. Lobed shapes, a few cracks and stones, not one polygon.
- Very small dark animals need a lighter top edge and 2 pale eye pixels. 4x2 pool fish barely read on any water.
- 1 px bare wood in a light tone reads as wire: use the middle tone.

## Batch 4, White Sands (`white_sands/draw.lua`, then `python -I art-lab/flora/white_sands/sheets.py <ref dir>`; ref dir holds tall_grass_1, shells, seaweed_1, beach_vine_1, beach_4 .png)
- Ground #eadfb4. The brief's light straw (#d9c48f, #e6cc90) is invisible on it: straw stems use 6e5630 8f7238, seed heads d2a85c c2954e.
- Pale small animals need a dark brown rim (#58462a) and a near-white body; a mid-tone rim disappears at game size.
- A grass foot of short same-colour blades reads as an anchor or a stake: use a few longer grey-green blades.
- Joined flat lines (wrack): pieces share their end height; keep the slope under 2 px per piece or the line breaks into dashes.
- White flowers on sand only read with dark leaves around them.

## Batch 5, Boulder Fields (`boulder_fields/draw.lua`, then `python -I art-lab/flora/boulder_fields/sheets.py <ref dir>`; ref dir holds rock_group_1, rock_group_2, flat_rock, pebbles, survivors-26 .png)
- Ground #8f9892, stone 535148 68665c 7c796c 8a8676. A dip in stone: shaded wall above (#535148), broken pale lip below (#a9ada0 #c2c6b8).
- Flat mats: build from a few ellipses with one lit and one dark edge, then place beads and flowers by hand.
- Gravel: clumps of 3 to 6 px stones. Single specks over a big area look like noise.
- Red moss stays strong in grey. Yellow daisies and blue-green cactus are weak on this ground in grey: shape has to carry them.
- The lizard: art-lab/animals/lizard-turtle/looks/lizard_a.png (24x14, FINE).

## Batch 6, Broken Wood (`broken_wood/draw.lua`, then `python -I sheets.py <art dir of the newest worktree>` from that folder)
- Ground #7a7c56, ash about #707078. New green needs the yellow ramp 2f5f2c 4a7f32 6fa83a 97c94e c2e07a; plain leaf greens vanish.
- Middle pink #a5588c is as light as the ground: stem 46222f and tips e8b4d0 carry fireweed.
- One-pixel diagonal leaves read as speckle: use flat 2 px dashes.
- A moss cushion with thin legs under it reads as a beetle (no animals here): let its lower edge drape unevenly.
- Lighter ash: blend the burnt ground's _ash and _core 24% towards c4beae.

## Batch 7, Old Forest and Pale Wood (`old_forest_pale_wood/draw.lua`, then `python -I sheets.py <art dir of the newest worktree>` from that folder)
- Big leaves: `paddle` in draw.lua (curved lens, lit half, dark lower rim, pale midrib) gives clean leaves with no grain. `frond` makes single-feathered ferns with gaps.
- Game trees for scenes: flood-fill one tree out of art/trees/trees.png (`tree`, `crop_at` in sheets.py); standing trunks show bromeliads and woodpeckers, full crowns only round the rim or they hide everything.
- Old Forest ground #4c6640: leaves 4a7f32 to b4cc74 read well; white and pale caps are the only things that survive the night tint.
- Pale Wood ground #a3b272 (grey about 170): white reads, mid pink does not; keep leaves at 2f5f2c or darker.

## Batch 8, Gold Plains and insects (`gold_meadow_lake/`: `draw.lua`, then `python -I sheets.py`; `page.html` is the animated page template)
- Insects: letter pictures with every pixel set, 2 frames each. They read because of movement: the page draws frames on a canvas with a path per kind (fly, dart, hover, hop, skate) and a soft ground shadow under flyers.
- Dark brown rim on warm insects over gold ground; pale clear wings are what show over water.
- Low see-through grass needs 6+ blades per tuft, or it looks like scattered sticks. In a wide belt it reads well.
- Gold ground #c2b468: cream heads are faint in grey; long sideways shapes work better than small puffs.
- A JSON-fed canvas page with data URIs works as one artifact and previews in the browser pane.
