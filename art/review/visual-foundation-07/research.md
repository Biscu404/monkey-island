# Evidence and art decisions | VF07

The approved VF07 brief sets the scale, Hybrid behaviour, Split default, eight drawings and scope. The older project examples at 26 pixels are superseded for this review. These are development studies. No gameplay or balance rule follows from them.

## Project sources read on main

[Overview](https://github.com/Biscu404/monkey-island/blob/main/docs/README.md) · [Working rules](https://github.com/Biscu404/monkey-island/blob/main/docs/working-rules.md) · [Playbook, sections 1–3 and 7–8](https://github.com/Biscu404/monkey-island/blob/main/docs/playbook.md) · [Art direction](https://github.com/Biscu404/monkey-island/blob/main/docs/art-direction.md) · [Art handoff](https://github.com/Biscu404/monkey-island/blob/main/docs/art-handoff.md) · [Production plan](https://github.com/Biscu404/monkey-island/blob/main/docs/pixel-art-production-plan.md).

The playbook calls for movement studies in an isolated scene, a small set of alternatives and a playtest against the experience goals. The handoff calls for upper-left light and grouped, restrained accents. The approved art prompt supplies the five-direction design. The original user references to Kingdom Two Crowns are colour guidance. No frames from that game were used.

## Movement and construction

- [Walk cycle fundamentals, MHS Computer Graphics](https://www.mhscomputergraphics.com/uploads/1/5/1/3/1513764/a1-09_walk_cycle.pdf#page=5) lays out contact, down, passing and up on each leg. [Pedro Medeiros on Aseprite animation](https://saint11.art/pixel_art_articles/article3/) describes pose-to-pose construction and timing. VF07 sets explicit elbow and wrist keys for the eight drawings, then uses the same keys to sample the other cycle counts. VF06 supplies the 720 ms walk and 480 ms run. The longer holds are Biscu's preference.
- [Interlimb coordination review](https://pmc.ncbi.nlm.nih.gov/articles/PMC5071371/) describes arm motion counterbalancing the legs. [Women's Running on the arm swing](https://www.womensrunning.com/training/beginner/the-basics-of-arm-form-for-runners/) discusses shoulder-led motion, a bent elbow, limiting crossover and a loosely curled hand. [Suunto on running form](https://www.suunto.com/sports/News-Articles-container-page/running-form/) describes relaxed shoulders and neutral head position. These are movement references for a stylized drawing. They establish no exact angle, joint offset or pixel position for the sprite.
- [Interact on foreshortening](https://www.interactevents.co.uk/foreshortening-life-drawing.htm) explains how overlap and projected length change with depth. For the three-quarter study I shortened the departing far arm in projection, kept the near sleeve over the strap, and gave the leading hand a small block of warm light. Wrist and knuckle offsets, foreshortening, the outline by the pouch, and posture variants are visual hypotheses. No source specifies a correct three-pixel fist.
- In the original local art, VF03 sources/02.aseprite has four frames and six layers. VF04 Teal has 512 frames and 25 layers. I opened the VF05 and VF06 Hybrid documents, compared their scripts, exports and prior review records, and rebuilt a synchronized run strip in qa/before.png. VF05 supplies the tiny hand motif. VF06 supplies separate depth layers, the face, palette, hind leg compression, environment and motion timing. No separate arm reference video was attached.

## Shape and inspection

- [Medeiros on clusters](https://saint11.art/pixel_art_articles/article2/) builds masses of colour before detail. [Derek Yu's pixel art basics](https://www.derekyu.com/makegames/pixelart.html) presents a sprite workflow. [21 Draw on clothing](https://www.21-draw.com/how-to-draw-clothes/) connects fold shapes with the material. The asymmetric sleeve lengths, worn flap, patched panel and split tails are experiments in reading clothing by construction at 2× and 3×. The exact costume damage is original.
- [Aseprite onion skinning](https://www.aseprite.org/docs/onion-skinning/) describes viewing adjacent frames as drawing references. The cyan and orange pairing and drag controls come from the approved brief. The range, alpha, labels, frame offset limits, luminance curve and separation defaults are review hypotheses. Matching anchors and checking normalized torso crops are project-specific tests for temporal consistency.
- [Eastward developer interview](https://www.gamedeveloper.com/art/eastward-s-creators-share-insights-on-making-pixel-art-adventures) describes atmospheric lighting and shaders. [Godot's 2D light guide](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html) explains ambient tint and [CanvasItem shader reference](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/canvas_item_shader.html) explains vertex colour and texture sampling. The existing viewer multiplies terrain by #638893 and props by #8BA3A9. VF07 compares unchanged character colour, prop tint and #A7B9BA with a 17% mix toward luminance in the two shaded treatments. These shader values are trial settings. The shader preserves transparency and only processes the component atlas.

## How to decide

Judge each comparison in both reading orders, then move on real terrain at default zoom. For Fellowship, check if Teal and Clay and the two outfits remain distinct. For Challenge, identify the leading hand and the direction before zooming. A three-way still can exaggerate tiny differences.

| Test | Alternatives and tradeoffs | Recommendation to playtest |
| --- | --- | --- |
| Hand | VF06 separates the layers but hooks at the wrist. Restored retains the familiar drop. Refined makes the lead clearer but can touch the strap. | Refined during running. Keep the relaxed compact walk. |
| Posture | Original carries head and shirt forward. Balanced retains head lead. Upright gives a straighter profile with less drive. | Balanced, especially in the side slide. |
| Clothing | Original is familiar. Refined groups the shirt. Survivor changes the contour but adds visual weight. | Refined as the common base. Check Survivor on Clay. |
| Poses | 16 and 12 spread the same motion over shorter holds. Eight gives clearer phases and larger position jumps. | Eight unless the arm reads as folding at real speed. |
| Dusk | Lifted preserves contrast. Matched can hide a boot under cover. Original stays bright. | Lifted as the starting point. Check it against dark grass. |

Biscu's playtest decides the choices. No result here establishes how the motion feels on another monitor.

