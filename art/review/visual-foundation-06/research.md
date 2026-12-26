# Evidence and art decisions · VF06

**Goal** — Recognize a companion in motion on sand and under cover (Fellowship) and distinguish a free hand from a strapped bag (Challenge). This is an isolated art study. All local offsets, timing alternatives and judgments about perceived motion are playtest hypotheses unless inherited from VF05 or specified in Biscu's approved VF06 brief.

## Project sources opened on main

[README](https://github.com/Biscu404/monkey-island/blob/main/docs/README.md) · [working-rules](https://github.com/Biscu404/monkey-island/blob/main/docs/working-rules.md) · [playbook](https://github.com/Biscu404/monkey-island/blob/main/docs/playbook.md) · [art-direction](https://github.com/Biscu404/monkey-island/blob/main/docs/art-direction.md) · [art-handoff](https://github.com/Biscu404/monkey-island/blob/main/docs/art-handoff.md) · [pixel-art-production-plan](https://github.com/Biscu404/monkey-island/blob/main/docs/pixel-art-production-plan.md)

The approved brief fixes the newer 32-row study and Style 3. The older proposed 26-row trial is superseded. The playbook's sections 2, 3 and 7 favor an experience goal, an isolated scene and a test. Section 8 informs the display check. The addendum below is local to this review so shared gameplay documentation remains untouched.

## What the sources establish

- [Stardew Valley farmer tables](https://stardewvalleywiki.com/Modding%3AFarmer_sprite) list a repeated neutral pose for each walking sequence and grouped horizontal views. [Kingdom Two Crowns interview](https://www.gamedeveloper.com/design/-i-kingdom-two-crowns-i-and-the-practical-intersection-of-pixel-art-and-roguelike-design) discusses the detail a viewer supplies and aliasing from rotating pixel art. These support trying a restricted set of authored views. Neither prescribes the four diagonal facings or drift. Biscu selected those after playing VF05.
- [Eastward interview](https://www.gamedeveloper.com/art/eastward-s-creators-share-insights-on-making-pixel-art-adventures) describes preparing art as structural layers in Aseprite and controlling visibility in a fixed view. Here the separated arm, sleeve, boot, strap and pouch layers make occlusion inspectable. [Core Keeper's description](https://store.steampowered.com/app/1621690/Core_Keeper/) establishes cooperative exploration of contrasting biomes. We use its recognition problem as context only. No directional counts or rig details inferred.
- [Pedro Medeiros on clusters](https://saint11.art/pixel_art_articles/article2/) starts with connected masses and cautions against isolated pixels. [Derek Yu](https://www.derekyu.com/makegames/pixelart.html) discusses small-sprite tradeoffs among limbs, face, outlines and shading. B uses a continuous crown, broken warm and cool beard planes, a folded cuff and a single lit fastener. C increases the cheek, seam and flap contrast. The local treatment of facial hair, the nose bridge and the number of eye marks are experiments.
- [Adobe walk cycle](https://www.adobe.com/in/creativecloud/roc/blog/video/animation-walk-cycle.html) describes opposing arms and legs, shoulder and hip counter-rotation and personality in the swing. [Pixeli walk and run](https://pixeli.pebbly.space/knowledge/rules/42-walk-and-run) separates contact, compression, passing and recovery. Our foreshortening, shoulder spread, bent run keys and raised heel join are original projected drawings. Near and far indicate depth relative to the camera. The front and rear diagonals project the same near shoulder to opposite sides of the spine. At the two end-on views a consistent tie-break orders the arms.
- [Animation timing](https://saint11.art/pixel_art_articles/article3/) and [Aseprite onion skinning](https://www.aseprite.org/docs/onion-skinning/) inform studying adjacent frames. The motion test compares whole cells at a fixed anchor. [Godot display sizes](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html) explains integer scaling. This viewer retains the previous custom nearest-filtered draw path and integer character scale.

## Local observations and hypotheses

The reference is the supplied VF03 02.aseprite. See qa/history.png for its unarmed and tool poses, VF04 and VF05. VF04 had broken highlights at the sleeve, shoulder and shirt. VF05 held the face more consistently but used broad flat shirt bands, a short uniform jaw, a warm #8b5841 crown mark and particularly narrow separation near profile. A bright run of successive eye positions may read as a visor even though there is no literal solid line. Visual persistence was not measured. The earlier webp screenshot could not be retrieved. Diagnosis used the supplied source sheets and scripts.

| Decision | Options and tradeoffs | Test |
| --- | --- | --- |
| Identity | C has stronger seam wear and a thicker chin. B leaves more quiet shirt space. A preserves VF05's clean silhouette. | Start with B. Compare both people at base scale before zooming. |
| Eyes | Split retains two explicit whites longer. Bridge keeps a small dark far pupil past the last far white. Early fade drops the far eye at the diagonal and can feel one-eyed. | Start with Bridge. Reject it if a rapid reversal joins the eyes. |
| Feet | A stronger vertical bias shortens the lateral reach. Refined keeps more swing. VF05 keeps its exact old crossover. | Hold S after moving left and right. Keep the version that glides without the knee snapping inward. |

Only the art is under review. No external game sprites, mechanics, multiplayer changes or server deployment are included.
