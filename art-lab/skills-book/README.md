# Skills book (K): finished drawings
Approved look: the field journal of round 5, with a camp that gets one new thing every 2 Survival levels (Biscu, 27 December 2026).
- `art/`: the 54 pictures for the game. `pages/`: every page put together from them.
- `source/`: Python + Pillow scripts. Draw everything again: `cd art-lab/skills-book/source`, then `python export.py ..`
  `camp.py` = the camp (each thing is its own layer with a fixed seed, so between two stages only the new thing changes), `paintings.py` = the seven skill paintings, `export.py` = cuts the pictures and lays out the pages.
- Build prompt: `docs/plans/skills-screen/build-prompt-skills-book.md`.

Camp: 2 fire, 4 leaf shelter, 6 log seat, 8 chest, 10 fish rack, 12 crafting table, 14 garden, 16 firewood, 18 torches, 20 hut, 22 chicken pen, 24 jetty, 26 garden full grown, 28 second palm, 30 flag, 32 roasting meat, 34 log wall, 36 second floor, 38 parrots, 40 sailing boat.
