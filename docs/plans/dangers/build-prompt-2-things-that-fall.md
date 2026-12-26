BUILD PROMPT 2 OF 5: THINGS THAT FALL, AND THE BURNING WRECK (26 December 2026)
Waits for Biscu's OK and for prompt 1. Sonnet, one fresh chat. The burning wreck and the broken trees need the eleven areas build (Broken Wood).
READ FIRST: "RULES FOR EVERY DANGER" and "STANDING RULES" in build-prompt-1-the-island-bites-back.md. They count here too.

GOAL
Noise shakes things loose. Biscu, 26 December: a coconut falls if you make too much sound, "too many vibrations in the air"; it wiggles from side to
side and after about 3 seconds it falls. Also when you cut the tree. In Broken Wood half-broken trees fall by the same system, and fires still
burn from the plane crash.

A. THE SHAKE SYSTEM (one system for both)
- The host already sends every sound through one place (scripts/world.gd calls sounds.make(kind, pos, ...)). Hook in there, host only.
- "Shaky" things: a palm that holds a coconut, and a half-broken tree. A sound within 150 units of one adds shake:
  a tree falling = 3 (starts it at once); fight, breaking a build, shouting for help, an alarm can = 2; chop, mine, pull, cracking a coconut = 1.
  Talk, footsteps and animals = 0. Shake is forgotten 10 s after the last sound.
- At 3 shake it starts: it wiggles from side to side for 3 s, leaves rustle or wood creaks (quiet sound mark), and a shadow grows on the ground
  where it will land. Then it falls. The wiggle must be easy to see from the edge of the screen half.
- A fall is itself a sound of 0 shake, so nothing sets off a chain. That is a fairness rule, not a detail.
- Only shaky things near a sound are looked up. No check every frame for every palm.
- Calm effects ON: a slower, smaller wiggle, never none, because it is the warning.

B. COCONUTS
- The landing spot is fixed when the wiggle starts: under the nearest awake survivor beneath the crown (60 units), else a random spot there.
  Step out of the shadow and nothing happens.
- Hit: 8 health and a 0.4 s stagger, never below 10 health.
- At most one coconut per palm in half an island day, so a palm you are cutting drops one on the way and you step aside once. The rest come
  down with the palm as they do today.
- It is one of that palm's own coconuts and lies there for anyone. So a clever player can make noise to get one without climbing. That is wanted.

C. HALF-BROKEN TREES (only Broken Wood)
- 8 of them: snapped trunks that hang or lean clearly to one side. Art: areas-plan/burnt-pieces.md. None within 700 units of start 1.
- Same system. The lean shows the way it will fall, and the shadow is the whole trunk (about 170 long, 40 wide).
- Hit: 15 health and a 1 s stagger, never below 10. After the fall it is a normal lying trunk that you can chop for the usual logs.
- You may chop a standing one on purpose: the first chops shake it, you step to the other side, it falls. Good for players who look first.
- Comes back after 3 island days at another of 14 places in Broken Wood, never on a build or a sleeping survivor.

D. THE WRECK STILL BURNS
- 4 small fires in and around the wreck, over 700 units from start 1's exact spot (if the crash site is smaller than that, put them on its far side).
- They burn day and night and never go out. Same harm as today's flames (2 health a second while you stand in them). Light and smoke as a campfire.
- They light a torch, like any fire. You can't cook on them or add fuel. Good reason to come here: fire without making one.
- They never spread to grass, trees or builds, and nobody can build closer than 100 units.

E. THOUGHTS (system of prompt 1, part D): first wiggle nearby: "Did that just move?"   first hit: "Ow. Noise and trees don't mix."
   first wreck fire seen: "Still burning. That could be useful."

DON'T: rolling stones (they wait for the terrain height, then use this same shake system), storms, damage to builds, chain reactions.

CHECK
- Tests: three chops start the wiggle; one chop does not; shake is forgotten after 10 s; it lands 3 s later on the fixed spot; stepping aside is safe;
  one coconut per half day per palm, and the palm has one less; no chain; none near a start; sleeping and downed survivors are not hurt;
  a torch lights at a wreck fire; an old save loads.
- Time per tick with a fight among 30 palms, before and after.

GIVE BISCU A LIST TO TEST
1. Chop a palm with coconuts. Do you see the wiggle in time? 2. Hit two things near a palm. Does noise feel like the reason? 3. Get a coconut only by
noise. 4. Cut five palms in a row. Is the one falling coconut fun or annoying? 5. Fell a half-broken tree without getting hit. 6. Light a torch at the
wreck. 7. Fight near palms. Fair?
