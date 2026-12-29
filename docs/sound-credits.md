# Sound credits

The game has four axe sounds in `art/sounds/chop/`. All sources are CC0 (free to publish, no credit required). We note them anyway. Licence pages were checked on 2026-12-26.

## Sources

- "TreeChop5.wav" by super8ude: https://freesound.org/s/442538/
- "Wood Crack 1" by utsuru (formerly shown as corkscr3w): https://freesound.org/s/183453/
- "rip of a rotten bough, close up, H6.wav" by Bini_trns: https://freesound.org/s/354097/

The last two were received as short clips already cut by the game project Shantodotdev/zombie-village. Get the originals from Freesound before the final version.

## Files

- `small.wav`: the base chop (442538), high-passed, with the high end slightly shelved.
- `medium.wav`: that chop plus a copy pitched down 3 semitones, low-passed.
- `big.wav`: `small.wav` plus a copy pitched down 5 semitones, low-passed.
- `fallen.wav`: softened chop plus cracking wood (183453) and a quiet rotten-bough tail (354097).

## Adding a sound

Put the files in `art/sounds/`, add one entry to `scripts/sound_table.gd`, and note the source, author, licence and link here.
