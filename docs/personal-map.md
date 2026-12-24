# Personal map precision trial

The goal is Fellowship through readable directions and Challenge through remembering the island. Every mark is still made by hand. Only the player's M map changes. The admin overview and signs retain their separate controls.

## Choice and evidence

[PR 35](https://github.com/Biscu404/monkey-island/pull/35) established compressed pictures outside snapshots, line messages, private maps and a pen with 2,048 uses. Compare the three options with that same byte per pixel and an RGBA8 screen image.

| Grid | Picture | CPU ink image | Trade-off |
| --- | ---: | ---: | --- |
| 1024 × 640 | 640 KiB | 2.5 MiB | Most space for letters, four times B's image upload per changed stroke |
| 256 × 160 | 40 KiB | 160 KiB | Cheapest, zoom alone adds no landmark positions |
| 512 × 320 | 160 KiB | 640 KiB | Twice the original precision on both axes with a smaller upload than C |

B is the playtest hypothesis. Figures exclude compressed caches, textures on the GPU and temporary arrays. One local scripted drawing with a coast, river, three houses, trees, a cross and the label BAY took 2,442 changed pixels, 1,874 bytes of compressed picture data and 8,474 characters in the text save representation of that array. The entire picture travels on open or refresh. A line adds a colour ID to its request. Navigation is local. Dense drawings will vary.

Old maps expand each cell into a 2 × 2 block on load. Blank stays 0, charcoal stays 1. IDs 2 through 8 are map colours only. Fine uses one new pixel. Small, Medium and Big use 2, 4 and 8, preserving the old widths on paper. Four changed pixels spend one use. The pen carries spent quarters across strokes and saves. Signs still consume one whole use per changed pixel. Erasing and tracing the same colour remain free. The HUD rounds remaining uses up. Protocol 22 requires matching builds. The host checks the sender's survivor, pen, map, brush and admin identity. Palette access follows identity even in player mode. No new transfer action is introduced. Returning under a new name moves the picture only if the destination has none.

## Interaction and test

[Krita zoom](https://docs.krita.org/en/reference_manual/tools/zoom.html) and [pan](https://docs.krita.org/en/reference_manual/tools/pan.html) inform discrete steps and middle drag. [Godot CanvasItem](https://docs.godotengine.org/en/stable/classes/class_canvasitem.html#class-canvasitem-method-draw-texture-rect-region) supplies source rectangles for paper and ink. The pointer uses the same region. The nearest valid origin wins at an edge when zooming out, including Fit. [Godot multiplayer](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html) documents reliable RPCs and sender identification.

At 1920 × 1080 paper measures 1536 × 960. The framed paper covers about 79% and the drawing area 71%. Fit preserves the 8:5 ratio in narrower windows. The sizes, shades and zoom steps are trial values. Try drawing a route at 2×, small houses at 4× and a label at 8×. Check whether another person can read them at Fit and whether ink feels fair. The scripted sample verified placement and legibility, not human drawing comfort.

## Verification notes

Using [Godot MultiplayerPeerExtension](https://docs.godotengine.org/en/stable/classes/class_multiplayerpeerextension.html) with in-memory packets, a client joined the host as peer 7. Both sides matched on drawing bytes and ink as the host granted and revoked palette access. The ordinary client sent a purple request which the host discarded. This exercises the game RPCs independently of UDP transport. A separate local ENet connection attempt timed out.

At 1280 × 720 and 960 × 540 the paper still filled 71.1% of the screen. At 800 × 600 the fixed aspect ratio and side controls reduced the paper to 58%. Tests also covered each colour at every brush width, wipe cancellation and pen breakage.

## Bigger paper (2026-12-24)

After playing, the paper grew to 896 x 560 (1.75 times each way) at the same pixel size, with a fifth zoom step of 14x. Older drawings load centred. With 600 random lines a map is about 23 KB to send (14 KB before), 104,000 characters in the save (66,000), and takes about 54 ms to open (21 ms).
