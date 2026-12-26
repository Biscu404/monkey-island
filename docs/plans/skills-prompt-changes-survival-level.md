HISTORY, 25 December 2026: REPLACED by survival-level/changes-for-the-skills-prompts.md. Don't build from this file. Its numbers and rules may be out of date; food is plentiful now (no scarcity, no supply formula).

---

REPLACED by survival-level/changes-for-the-skills-prompts.md (2026-12-25). Do not build from this file.

CHANGES TO THE SKILLS PROMPTS: THE SURVIVAL LEVEL
Merging the two was decided by Biscu, 2026-12-24 20:20. The numbers (40 levels, the stats) wait for
his OK: don't build this before the coordinator says he gave it. Where this differs from skills prompts 1, 2, 3 and 5, this wins.

THE RULE
The Survival skill and the overall survivor level become ONE thing, called the Survival level.
There are now SEVEN normal skills (foraging, fishing, building, crafting, fighting, defence,
sneaking), each up to 20. The Survival level stands above them, rises with all of them, and goes
up to 40.
Why 40: a normal skill at 20 costs 5,750 XP. All seven cost 40,250 XP, which is Survival level 38 on
the present curve. Four skills at level 15 give about level 21, four at level 20 about level 28. 60
would cost 94,500 XP and 80 would cost 166,000, more than the skills can give before they are full.

PROMPT 1 (being built)
- Rename "survivor level" to "Survival level" everywhere a player can read it. Remove survival from
  the list of normal skills.
- Highest Survival level: 40, one number in tune.gd. The cost stays: N to N+1 costs 100 + 50*N XP.
- All XP earned in any normal skill also counts for the Survival level, as now. Skill XP earned
  after a skill has reached its highest level still counts here.
- What used to give Survival skill XP (campfire lit, fish cooked, reviving, refill while alive) now
  goes straight to the Survival level, once, with the same amounts and the same limit per other
  survivor per day.
- The three Survival stats now follow the Survival level. Values at level 40, each level gives 1/40:
  hunger and thirst drop 30% slower; health comes back 75% faster; fuel you put on a fire burns 75%
  longer. Keep the list easy to extend: Biscu wants to add more to it.
- The rewards stay as they are: 5 action points for each level, once per player; a refill of 6
  points from level 10 and 7 from level 20. Nothing extra above that yet, so that strong players
  don't run away from new ones.
- Death: the next survivor keeps 25% of the Survival XP, as now (level 40 comes back as 19, level 12 as 5).
- Old saves: Fishing XP stays and the Survival XP starts at the same number, as written.
- K window: seven skills, and the Survival level apart from them, with its three stats and next
  reward. F1 sets it like a skill.
- Tests: cooking counts once, not twice; an old save loads; level 40 is the end; a maxed skill still
  raises the Survival level.

PROMPT 2
- The four Survival abilities (4 Know your body, 6 Smoking, 8 Iron stomach, 10 Campfire rest) unlock
  at those Survival levels. Smoking XP goes straight to the Survival level.

PROMPT 3
- The third slot comes at Survival level 5 and the fourth at level 12, as written.

PROMPT 5
- Seven round badges in the ring, with the Survival level in the middle. It also shows the
  survivor's rank (rank 2 at level 5, rank 3 at level 12) once ranks are in the game.

ALL NUMBERS are first guesses to test.
