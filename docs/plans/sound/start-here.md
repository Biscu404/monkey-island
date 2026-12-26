# Sound work: start here (for the next sound chat, Sonnet)

Read the guide first: https://claude.ai/artifact/XBFtyDZZ3HY7qsbMviFMZK, and project memory sound.md.

## Final picks (Biscu, 2026-12-25)
WAVs in axe-round-3/single/: small = "Small tree (A)", medium = "Medium tree", big = "Big tree (C)",
dried-out fallen = "Dried-out tree 2 (crumbly)". Sources and licences: axe-round-3/sources.md.
Still to do for these: 3-5 versions of each so repeats don't sound the same; higher quality originals from Freesound
(ours come from compressed copies). Dried-out tree 1 is rejected.

## How each sound is made
1. One simple sound at a time. Find 3-5 CC0 clips (CC BY only with credit, never NonCommercial).
   Freesound downloads are blocked here: search GitHub code for "freesound" in other games' CREDITS/SOURCES files,
   clone only those files, and check every licence on its Freesound page.
2. Post the raw clips, let Biscu say what they feel, then mix what they liked. Claude decides the mixing.
3. Mix with numpy + ffmpeg: copy the helpers in mk3.py. an.py measures a file.
   Loudest 100 ms at -21.7 dBFS, peaks at or below -1.5 dBFS, WAV 48 kHz 16-bit mono in single/,
   an mp3 that plays it 3 times. That level is for comparing by ear; in-game volumes are set later.
4. ALWAYS post the originals next to the edits at the same loudness. One question at a time, plain words.
   Claude can't hear: say so, measure, and never claim how it sounds as a fact.

## In the game (not built)
Play the chop from the "chop" effect (felling.gd, w._fx("chop", ...)), the same signal as the shake and the chips.
It fires when the arm comes down. Test the delay for players who aren't the host.
The build prompt for the sound system is planned on Opus and needs Biscu's OK.

## Next
Footsteps on sand (proposed, after Biscu's yes), then waves, then wind: the "beautiful corner".
