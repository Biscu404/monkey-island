ART BRIEF, VERSION 3: NEW COLOURS AND A SLIMMER LIZARD, TURTLE FINISHED (26 December 2026)
For ONE fresh Sonnet drawing chat on Biscu's PC. What they do in the game: build-prompt-2-lizards.md and build-prompt-3-turtles.md, same folder.

WHAT BISCU SAID about the first drawings (https://claude.ai/artifact/HYCtydm8vRyTT69JUrWBsV, picture reference/first-drawings.png), 26 December 17:55 UTC:
- He LOVES the lizard's animations, all of them. Keep every row, its frames and its timing.
- "The turtle is perfect, like 100% perfect." DON'T TOUCH THE TURTLE, its hatchlings, nests or shell.
- The lizard looks like a SQUIRREL (one of his players said it, he agrees): try a couple of other colours.
- Later he wants variations of each animal. For now ONE lizard.
His harder words of 17:53 (squares, texture breaking from the legs) were about Claude's rough stand-ins in the sketch, not about these drawings.

SO THE JOB IS SMALL: recolour the lizard and slim it. No redraw from zero.
- Why it reads as a squirrel: warm brown, cream belly and a thick tail rolled up behind the head. Colour alone may not be enough.
- Colours: 3 or 4 sets, each different in lightness too, none warm brown, none the turtle's green. Ideas: stone grey with a blue tail; pale sand with dark bands;
  blue-green with a pale stripe; dark slate with a yellow-green throat. Test on stone, dry grass, sand and green grass, and in grey.
- Shape: thinner tail that tapers to a point, longer flat snout, slimmer body. In calm rows the tail lies out behind; the roll stays in "tail_curl".
- Legs in the body's colours instead of near-black. Fix only frames where a leg is loose from the body.
- Show the sets as GIFs with all animations next to one another and ask one thing: which colour?
Everything below is background and rules for new frames. Where it says to draw the lizard from zero or change the turtle, the lines above win.

THE STYLE TO MATCH: chicken, crab, boar, parrots, monkey, drawn in the thread "Add chickens and crabs" (23 and 24 December).
Picture: reference/the-style-to-match.png. Moving: chicken.gif, monkey.gif, cute_chicken.gif, cute_monkey.gif in the project files.
How they were made: tools/animal_art.lua. This is what makes them good:
- ROUND, CLEAR OUTLINE SHAPE. Body rows get wider, then narrower; no straight side longer than 3 pixels. Head, neck, body and tail are four shapes you
  can tell apart in plain black. Head a little too big, one big eye with a light pixel.
- PARTS, THEN ONE ANIMAL. Every animal is built from hand-typed parts (body, head, head with shut eye, tail, several leg poses), placed per frame.
  Legs use the SAME colours as the body, one shade darker for the far pair, and overlap the body by at least 2 pixels: a shoulder and a hip, not sticks.
- THE OUTLINE COMES LAST, once, round the finished animal (a darker shade of the pixel it touches). Never outline parts on their own.
- THE WHOLE BODY MOVES. When the body rises a pixel, the whole body part rises and another leg pose is drawn for that height. Never shift single rows,
  never stretch, never move the body over legs that stay the same.
- 3 tones per material, light from the top left.

THE LIZARD, SHAPE AND MOVEMENT
- Side view, slim: small round snout, clear neck, body like a long drop, thin waist before the hips, long tail in a soft S out behind it, its tip a little up.
  Knees and elbows bend outward, small toes, a pixel or two of ground visible under the belly between the legs.
- The tail curls up only in "tail_curl", and then with ground showing between the curl and the back.
- One clear marking (a pale stripe along the side or a few back spots) that stays on the same place of the body in every frame.
- Walk: diagonal legs together, the body bends, the tail swings the other way. Four leg poses, like the chicken's step, stand, step, stand.
- Run: legs far out in front and behind, then gathered under the body; always joined at shoulder and hip.
- Push-ups: three complete drawings, low, middle and high. Hind feet and tail tip stay on the ground, the back is one straight slope from hip to head,
  the front legs are drawn bent, half bent and straight.
- Every jump: the whole animal leaves the ground, feet too, legs tucked or hanging, tail trailing. One squashed frame before and after.
- Sleep: seen a little from above, round like a cat, the head resting on the tail, shut eye and legs still readable.

HOW TO WORK
- Drafts only, in D:\Monkey Island\art-lab\animals\lizard-turtle\. No game file, branch, commit or exe. Test windows, if any, on --screen 0.
- Look first at art/animals/chicken.png, crab.png and monkey.png with their .json, docs/art-list.md ("Animals and their drops") and
  tools/animal_art.lua, all on the branch of draft PR 94. The new sheets must look like the same set and use the same format.
- Copy the parts you need out of tools/animal_art.lua into your own script. Never run that file itself: it overwrites the finished animals.
- Aseprite without a window: D:\aseprite\build\bin\aseprite.exe -b --script file.lua. Save .aseprite and .png of everything.
- Don't draw twice: baby turtles exist as the wild card of the Palm Coast batch (art-lab\flora\, palm_coast_options.png). Start from them.
  The rock_lizard of flora batch 5 IS this lizard; that batch no longer draws one.

SIZE AND FORMAT (same as chicken and crab)
- FINE pixels: 1 art pixel = 4/3 world units, shown 2x2. A standing survivor is 26 of these tall, a chicken's frame 20x16, a crab's 20x14.
- One PNG per animal, one row per animation, frames left to right. A .json beside it: {"frame":[w,h],"foot":[x,y],"tags":{"idle":{"row":0,
  "loop":true,"ms":[900,350]}, ...}}. Foot = bottom middle, where it stands.
- Faces RIGHT; the game mirrors it. No ground shadow inside the picture, the game draws it. Every pixel fully solid or fully empty.
- Layers in the source: animal, tail (lizard only), effects.
- The same thin, dark, warm outline as the chicken and crab, so they belong to that set. (Biscu's "no dark outlines" is about trees and rocks.)
- Big readable eye, head a little too large: that is what makes the others cute.

STEP 1: THE STANDING LIZARD FIRST
Settle the slimmer standing pose, put it beside the chicken, crab and monkey at game size, and once in plain black. If the black shape is a block or could be a
log, redraw it before you animate anything. Try two or three shapes yourself, go on with the best; don't wait for Biscu.
Test on grey stone (#8f9892), dry grass, sand and green grass: it may blend in a little, but once it moves everybody must see it, also in grey (colour-blind
friends). No red or orange round dots (berries), no yellow with black (wasps). A turtle must never look like a stone you can pick up.

STEP 2: THE FULL SET (the frame may grow to 28x16 if the longer tail needs it; then say so in files.md)

LIZARD, frame 24x14, the animal itself about 17 long and 7 high
 row  tag        frames  loop  what happens
 0    idle        2      yes   lies in the sun, slow breath, a blink
 1    walk        4      yes   low, body bends like an S
 2    run         4      yes   fast, chest up, about 280 ms for the round
 3    eat         4      no    stares, snaps a fly, gulps, licks its lips
 4    hide        4      no    slips flat under the edge of a stone until only the snout shows. Backwards = coming out
 5    sleep       2      yes   curled round its own tail, eyes shut
 6    held        4      yes   held behind the front legs, legs paddle, tail swings
 7    shed        3      no    a jump, the tail comes off (stump, no blood)
 8    dead        1      no    on its back, eyes shut
 9    pushups     6      no    CUTE: three push-ups with the whole front body and legs, chest out, proud pause. Lizards really do this to show off
 10   tail_curl   6      no    CUTE: rolls the tail up like a snail and lets it spring back
 11   yawn        5      no    CUTE: huge yawn, tongue stays out a moment, looks embarrassed
Export the sheet TWICE: lizard.png with the tail layer, lizard_notail.png with a short stump. Same rows, same .json layout. Row 7 only matters in the
first, row 10 in the second = it looks round at its stump, puzzled.

TURTLE, frame 26x18, the animal itself about 20 long and 13 high
 row  tag        frames  loop  what happens
 0    idle        2      yes   stands, slow blink, neck goes a pixel up and down
 1    walk        4      yes   slow and heavy, about 1000 ms for the round, the shell rocks a little
 2    eat         4      yes   stretches the neck, bites, chews with full cheeks
 3    hide        3      no    head and legs go in, the shell drops down with a small bump
 4    peek        5      no    nose out, one eye, looks left, looks right, back up on its legs
 5    clonk       2      no    shell only: jumps one pixel, two small white hit lines
 6    sleep       2      yes   shell only, breathing slowly
 7    held        4      yes   carried in two arms: legs paddle as if swimming, looks about
 8    sniff       4      no    lifts the head high, nostrils move, turns to look ahead. "Water is that way"
 9    dead        1      no    shell flat on the ground, head and legs limp, eyes shut
 10   wiggle      4      yes   being petted: eyes shut, head left and right (compare the chicken's wiggle row)
 11   sunbath     6      no    CUTE: neck all the way out, one back leg stretched, blissful face
 12   sneeze      6      no    CUTE: nose tickles, sneezes, the sneeze pops it into its shell, one surprised eye looks out
 13   butterfly   6      no    CUTE: a small blue butterfly lands on its nose, both eyes cross, it flies off
Held frames: the game draws the turtle in front of the survivor's chest, like a carried chicken. Make one test picture with a survivor.

HATCHLINGS (sea turtles, looks only), frame 10x8, the animal about 7 long: crawl 4 yes / tumble 5 no (falls on its back, paddles, flips over) CUTE.
Plus nest_closed.png and nest_open.png, 20x10, FINE: a low sand mound; the same with a small hollow and a few white eggshell pieces.
The nests, hatchlings and items of the first attempt may stay if they fit the new look; redraw the lizard and tail items.

ITEMS, 16x16, same style as art/items: lizard (alive, looks at you), lizard_tail, turtle_shell (empty, upside down like a bowl),
turtle_shell_water (the same with water). The turtle itself is never an item.

STEP 3: CHECK IT YOURSELF
- By script, for every frame: without effects, the animal is ONE connected shape (only "shed" has two, the lizard and its tail). Nothing is cut off at the frame's edge.
- By eye, one enlarged picture per row with its frames side by side: do legs, body and tail move together? Redraw what doesn't, don't nudge it.

STEP 4: SHOW IT THE WAY THE OTHER ANIMALS WERE SHOWN
- One GIF per animal, laid out like chicken.gif and monkey.gif: green ground, 4 animals per row, EVERY animation playing at the same time next to one
  another, its name underneath, the cute ones included. 880 pixels wide, enlarged like chicken.gif. No page to scroll and no separate boxes.
- Under it one line-up standing on the same ground: chicken, crab, monkey, lizard, turtle, survivor.
- Say in one line each what still looks weak. Ask one thing: does the lizard belong with the others now?
- List the final files and sizes for the build chat in art-lab\animals\lizard-turtle\files.md.
