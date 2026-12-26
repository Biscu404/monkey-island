# Lizard and turtle drafts (look A of each has the full moves)

Waiting for Biscu's pick. Nothing is in the game.

| File | Size | What |
| --- | --- | --- |
| lizard.png + .json | frame 24x14, 12 rows, 6 columns | with tail |
| lizard_notail.png + .json | same rows | stump; row 10 is looking at the stump |
| turtle.png + .json | frame 26x18, 14 rows, 6 columns | |
| hatchling.png + .json | frame 10x8: crawl, tumble | sea turtle babies, looks only |
| nest_closed.png, nest_open.png | 20x10 | |
| items/lizard, lizard_tail, turtle_shell, turtle_shell_water | 16x16 | |
| source/*.aseprite | | layers animal, tail (lizard), effects; one tag per row |
| looks/, looks.png | | looks A, B, C |
| *.gif, scene.png, held_test.png, page.html | | for showing |

Foot is the bottom middle. Faces right. No ground shadow. FINE pixels.

Rebuild: `python -I draw.py`, `python -I pack.py`, `aseprite.exe -b --script ase.lua`, `python -I page.py`.

Note for the build: the "hide" row shows no stone (the game draws the stone). The shed row has the dropped tail on the tail layer.
