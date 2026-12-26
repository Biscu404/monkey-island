HISTORY, 25 December 2026: BUILT, experimental version (0.10). Don't build from this file. Its numbers and rules may be out of date; food is plentiful now (no scarcity, no supply formula).

---

PROMPT 1 OF 3: YOUR OWN FLAG

GOAL
Put up a flag, cut it into your own shape with the snips and draw on it. Everyone who walks
past sees that exact shape and drawing on the pole. It gives no protection and no bonus.
Plan and pictures: Claude Doc "Flags and graves plan" and project files flags-and-graves/
(mock.py draws the example pictures; it is a mock-up, not game code).

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4.8, GDScript, Compatibility
  renderer). Read docs/working-rules.md first, then docs/decisions.md.
- Start from the newest combined version: ask the coordinator which branch that is. Use your
  own git worktree on Biscu's PC. Merge the newest version again before you finish.
- One branch, one draft pull request. Build only this prompt.
- The server decides every rule. Clients only show it.
- Numbers go in scripts/tune.gd with a short comment. They are starting guesses to test.
- Do NOT change SAVE_VERSION: a different number throws the whole island away. New fields get
  a default when an old save loads. If what is sent changes, raise PROTOCOL by one above the
  newest number.
- Write tests for the rules first. `python tools/check.py` must show PASS before you call
  anything done. Never wrap it in a time limit.
- Update docs/decisions.md and the other docs this touches.
- Only ever update D:\Monkey Island\build\MonkeyIsland.exe. Never make a second, separately
  named exe. ASK BISCU BEFORE REPLACING IT.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- Do not touch the online server or the public download. Do not merge.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu
  what you adapted. If a rule can't be built as written, ask; don't guess.
- When it is done, tell Biscu in a few plain lines what is new, with a list of things to test.

THE FLAG
- New build "flag" on the wheel, Camp group: 1 log, 2 leaves, 1 fibre, 1 action point. The
  cloth is woven leaves. Breakable like a sign (TIME_BREAK, loud). At most 3 standing per
  survivor. Not a wall, blocks nothing. Label "Flag", use "Cut it and draw on it."
- The pole is 108 world units tall. The cloth is 64 x 44 world units, hangs at the top and
  flies to the right. It starts as a full rectangle.

THE PICTURE
- Drawing canvas: 64 x 44 pixels, one pixel = one world unit. What you draw is exactly what
  flies: never shrink or smooth it.
- Reuse the Picture class, rules and screen in scripts/drawing.gd and draw_screen.gd. Same
  pens, inks, brushes, eraser, wipe, one drawer at a time, closes when you are hit.
- Each cloth has its own id from S.next_id. The build keeps b.cloth = that id, the picture is
  stored under "cloth:<id>". (Prompt 3 lets a cloth leave its pole, so do not use the pole's
  id.) Teach size_of(), _on_open(), _sign_of(), tick(), to_save() about it. Several places
  test for "map:" and treat all else as a sign: check each one.
- A new pixel value T.CLOTH_CUT = 255 means "cut away". Pens, eraser and wipe never change
  such a pixel.
- E on a finished flag: with a dipped pen you draw, with snips you cut, otherwise you look.

CUTTING WITH THE SNIPS
- The same screen, with the snips instead of brushes. Hold the left button and drag a dotted
  line. Holding Shift makes straight pieces. Right click or Esc drops the line.
- ONE RULE: whatever is no longer joined to the pole side falls off. So a line from edge to
  edge cuts off the outer part, and a closed loop inside cuts a hole.
- While you drag, everything that would fall turns dark. Letting go cuts it. If nothing would
  fall, nothing happens: no slits are left behind.
- How: the line's pixels, drawn as an 8-connected line, count as cut. Flood fill through the
  remaining cloth in 4 directions from the pole column. Every pixel not reached becomes
  CLOTH_CUT, and so does the line itself.
- Refuse a cut that would leave under 500 pixels or under 8 pixels on the pole side: "Too
  little cloth would be left." A cut can't be undone. A new flag is cheap.
- The client sends the line's points (at most 256) once, on letting go. The server checks the
  snips, the distance and the limits, works out the cut itself, and sends the result to
  everyone looking at that picture.
- Snips do not wear out from this. Cutting makes no sound event.

SEALING (like signing a book in Minecraft)
- E on a finished flag with resin in hand uses 1 resin and seals it: from then on nobody,
  the owner included, can draw on it, wipe it or cut it. It can still be broken.
- Unsealed flags can be drawn on, wiped and cut by anyone, like signs.
- This uses resin itself, never the glue from the items plan, which mends, sticks and traps.
- A sealed cloth has a slight shine at its edge, and the hint says "sealed".

SHOWING IT IN THE WORLD, WITHOUT LAG
- The pole and cloth must not look pasted on: light from the upper left, a dark right side on
  the pole, a small heap of earth at its foot, a soft shadow on the ground, and folds that get
  lighter and darker as the cloth waves. Wood colours as in art/builds/sign.png and chest.png.
- Pictures are NEVER in the 20 times a second updates. The flag only carries its cloth id and
  a small number "rev" that goes up when its picture changed. If builds are already sent only
  when they change, use that.
- rev goes up when the person drawing or cutting closes the screen, and at most every 2 s
  while they are still at it.
- A client asks for a picture once, when a flag comes within its view plus VIEW_MARGIN and it
  does not hold that rev. The server checks the distance and answers reliably with
  Picture.packed(), at most 8 pictures a second to each player. Until it arrives, draw a plain
  cloth. Measured on example drawings: about 200 bytes, 800 for a full scribble.
- The client turns a picture into one 64 x 44 texture (cloth colours, ink, a darker edge
  along the cut) once, when it arrives. Keep at most 128, drop the longest unseen.
- Waving: draw the texture as 8 upright strips, each moved up or down by whole units on a slow
  sine that grows towards the free end. No shader, no redrawing of the texture.
- The pole stands in the normal draw order. If a survivor your screen may show is behind the
  cloth, draw that cloth at 50%, so it never hides anyone. Tree leaves cover a flag as they
  cover everything else.
- No arrow, map mark or name shows a flag from further away.

ADMIN
- The server remembers who last changed each picture. Admins see that name in the hint.
- F1 menu: "Clear nearest drawing" (flag or sign), and "Place finished flag" plus snips, both
  pens and resin, so Biscu can test alone.

TESTS
- Cut from edge to edge, a corner, a loop inside, a line that separates nothing, and a line
  that would take everything. Same line gives the same result on client and server.
- Pens, eraser and wipe leave cut pixels cut.
- A sealed flag refuses pens and snips. Without snips or out of reach nothing is cut.
- Shape, drawing and seal survive save and load. An old save loads. A broken flag's picture
  is removed from the save.
- snapshot() contains no picture. A client asks once per rev, not every frame.
- Host plus one client: B sees A's flag change without opening it.
- 40 flags with different drawings on one screen: compare frame times with and without, using
  tests/bench_perf.gd, and report the numbers.

THINGS FOR BISCU TO TEST
1. Put up a flag and draw on it. Is the drawing clear from a few steps away?
2. Cut a swallowtail, a pennant and a hole. Does the dark part make it clear what will fall?
3. Try to cut off everything.
4. Is 64 x 44 enough room, and is the flag too big or too small next to a survivor?
5. Seal it with resin, then try to draw on it.
6. With a friend: does the friend see the flag right after you close the drawing?
7. Walk behind the flag. Can you still see yourself?
8. Walk through a place with many flags. Any stutter?
