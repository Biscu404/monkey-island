# HANDOFF: how to continue Beyond the Reef in another chat (26 December 2026, 20:40)
For any Claude or ChatGPT chat that only sees this repository. Read this first, then docs/working-rules.md and docs/decisions.md.

## Where things stand
- `main` has everything finished up to the new trees (PR 96), full check passed.
- PR 97 (keep more XP at death) sits on top. Then comes the areas build, draft PR 98, on top of PR 97: its description lists done, in progress, still to do and what was tested. Before you touch it, check that nobody else is working on it.
- The online server still runs an old version that can't talk to the new one.

## What is left for the release (alpha 0.2), strictly one after another
1. Eleven areas, PART A: docs/plans/areas-plan/build-prompt-1-areas-on-the-ground.md. Being built. Half built in draft PR 98: finish it on that branch, never start it a second time.
2. Three hills: docs/plans/elevation/build-prompt-1-three-hills.md. Built: draft pull request on top of the hills drawing branch, waits for Biscu's playtest.
3. One full check, one experimental exe, Biscu plays it.
4. Only after Biscu's yes: normal exe, itch zips for Windows and Linux, and the server update at the same moment. Tell Biscu before anything on the server gets wiped.

## Next update, in this order
1. Colorblind help, approved: docs/plans/colorblind/build-prompt-colorblind.md, its pictures in docs/plans/colorblind/art/. Built: draft pull request on top of the hills branch; no exe exported yet (waits until the hills are tested).
1. Colorblind help, approved: docs/plans/colorblind/build-prompt-colorblind.md, its pictures in docs/plans/colorblind/art/.
   Then soft borders between the areas (after the admin zoom and the sea, before the release): docs/plans/borders-plan/build-prompt-borders.md. The look is picked by Biscu, the shader and pictures lie next to it; drawing board in art-lab/borders/ (open index.html, press 7).
2. Lizards, approved: docs/plans/animals/build-prompt-2-lizards.md, pictures in art-lab/animals/lizard-turtle/lizard-opus/.
3. New plants in the areas: pictures in art-lab/flora/*-opus/ and art-lab/forests/. Biscu's picks so far: Palm Coast = all spider lilies, all vines, sea grapes A and B (not C), the new sunflower, four palms on stilts. The rest is not picked yet.
4. Parrots that act one by one (PR 65): its check fails, needs a small fix.
Approved for later: berry bushes, monkeys, living crabs, bigger map paper, boar (docs/plans/berries, monkeys, crabs, bigger-map, animals).
NOT approved yet, ask Biscu first: dangers (thorns, bees, wasps), areas PART B, turtles, ponds.

## Rules Biscu set
- Discuss first, Biscu approves each build. One build at a time, each on the newest branch, own branch, draft pull request.
- Food is plentiful. Never limit it. Water is a bit scarce. Actions are quick; action points are the limit, not waiting.
- Every version is made for Windows AND Linux. Never a new separately named exe: update experimental\ only. build\MonkeyIsland.exe, the zip and the server only on Biscu's word.
- With every new exe give Biscu a short list of things to test, in plain words.
- Drawing: only with Opus 5.6 (Claude). First check whether the picture already exists. No strong dark outlines, one asset set. Pieces differ in lightness and shape, not only colour. Every plant and tree has a shadow. Every tree can be cut.
- Sizes: plants, trees and rocks 1 art pixel = 2 world units (survivor about 17 px); people and animals 4/3 units (survivor 26 px).
- Broken Wood: no animals and no plants in the burnt part, only burnt trees and crash pieces.
- Show Biscu playable pages or pictures, not long papers. Plain words, no jargon.
- Fixing: run only the affected test. Once at the end: `python tools/check.py` (about 20 minutes, never inside a timeout).
- On Biscu's PC: test windows on `--screen 0` (their first, main monitor; checked 27 December 2026, screen 1 is the second monitor), or without a window. Write nothing to AppData.

## Needed to work on it
Godot 4.8 standard with its export templates, Git, Python. A chat without Biscu's PC can write code and run the tests without a window, but the exe has to be exported on a PC with Godot.
Plans in docs/plans/ that start with "HISTORY" are finished or replaced. The newest message from Biscu wins over any file.
