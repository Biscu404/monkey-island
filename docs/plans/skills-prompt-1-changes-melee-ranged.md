HISTORY, 25 December 2026: BUILT, experimental version (0.10). Don't build from this file. Its numbers and rules may be out of date; food is plentiful now (no scarcity, no supply formula).

---

CHANGES TO skills-prompt-1-all-eight-skills.md (2026-12-24, from "Plan weapons, shields and armour")
Biscu's request: melee practice must not improve the bow. The two-bar shape is the thread's proposal, not yet confirmed by Biscu.
These changes win over the prompt where they differ. Combat prompt 1 stays unchanged.

A. Replace the fighting line under STATS with:
- fighting: ONE skill in the list, with two XP bars inside it, "melee" and "ranged". There is no third XP number. The Fighting level is the higher of the two.
  - melee (own level): melee damage is rolled as now, then moved 80% of the way to that hit's highest number; recovery after a strike -20%.
  - ranged (own level): the same 80% for thrown things and arrows; draw and throw wind-up -20%.
  - shared (Fighting level): stamina cost of strikes, heavy hits, throws and shots -30%.
  Melee level never changes a throw or a shot, and the reverse.

B. Replace the fighting line under XP with:
- fighting: quick hit 3, heavy hit 5, knockdown 20. It goes to melee for a strike and to ranged for a thrown thing or an arrow that hits. The weapon in flight decides, not what is in the hand when it lands. Things that do no damage give nothing.
  The limit of 100 per other survivor per day counts melee and ranged together.

C. Add under LEVELS:
- Melee and ranged stop at level 10 for now. Prompt 4 decides what happens above that. Keep this as one number in tune.gd. Survivor XP still comes in after that.

D. DEATH: both bars keep 25%. SKILL WINDOW: Fighting shows both bars under it. F1: set each one separately.

E. Replace the Fighting 20 test with: "The highest damage at melee 10 and ranged 10 equals the highest at level 0", and add: "100 melee hits leave the ranged level and every ranged stat unchanged except stamina cost, and the reverse."

If throwing is not on main yet when prompt 1 is built, make the ranged bar anyway. It just stays at 0.

SKILLS PROMPT 4: Shove, Feint and Disarm need the melee level, Read them needs the Fighting level. Leave out its THROWING section if combat part 1 is merged, apart from giving the XP. The path choice at level 10 (Brawler or Hunter) and the ranged abilities get added once Biscu has answered. Don't start prompt 4 before that.
