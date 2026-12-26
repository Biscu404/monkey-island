# Beyond the Reef game design playbook

> **Food is plentiful (Biscu, 24 December 2026).** The sources below still hold, but the "For Monkey Island" notes were written on 16 December, when food was scarce. Don't use them to limit food. "Monkey Island" is the game's old name.

Every rule below comes from a source that was opened and read on 2026-12-16, and each one links to it. Two labels keep facts and judgement apart:

- **Source says** is what the source states.
- **For Monkey Island** is how I apply it to this game. Applying a rule is my judgement, so treat it as a hypothesis to playtest, which is itself what the sources recommend.

Where a source couldn't be read in full, the "Limits" section at the end says so.

---

## 1. How Claude makes design decisions (the "council")

**What "council" means.** Two things go by that name:

- [LLM Council](https://github.com/karpathy/llm-council) by Andrej Karpathy sends one question to several AI models. Each model answers, then each ranks the others' answers with the authors hidden, and a "Chairman" model writes the final reply. Karpathy calls it a "99% vibe coded" weekend hack that he won't support.
- Claude Code "council" skills, such as [Daniel Miessler's](https://smithery.ai/skills/danielmiessler/council), run several role-playing agents through rounds of debate and then a synthesis.

**What the research says about councils:**

- Debate between several model instances improved reasoning and reduced made-up facts in [Du et al., ICML 2024](https://arxiv.org/abs/2305.14325).
- But [Smit et al., ICML 2024](https://proceedings.mlr.press/v235/smit24a.html) found debate does not reliably beat simpler methods such as sampling several answers and taking the majority (self-consistency).
- [Zhang et al. 2025](https://arxiv.org/html/2502.08788v3) found the same across 9 benchmarks, and found that mixing *different* models was the one thing that consistently helped.
- AI judges show position bias (favour the first answer), verbosity bias (favour longer answers) and self-enhancement bias (favour their own answers), per [Zheng et al., NeurIPS 2023](https://arxiv.org/abs/2306.05685). That is why LLM Council hides authors.
- Anthropic's own guidance, [Building effective agents](https://www.anthropic.com/engineering/building-effective-agents), says to start with the simplest approach. It recommends a generate-then-evaluate loop when there are clear criteria, and voting when you need higher confidence.

**For Monkey Island: the decision protocol every thread follows.**

1. **Find the rule.** Look the question up in this playbook first. If no sourced rule covers it, research it, and add the new rule with its link.
2. **Write two or three options**, each tied to a sourced rule.
3. **Judge them against Biscu's experience goals** (section 2), not by length or polish. Swap the order of options when judging, because of position bias.
4. **Don't decide by debate alone.** For a design question, the real judge is a playtest (section 3). A council narrows the options; play decides.
5. **For a big call**, such as a core rule or something hard to undo, run an independent review: a separate agent judges the options with no author names. Only do this when the decision is costly, since the evidence says it often doesn't beat simpler checks.

---

## 2. Design process

**Start from the experience, not the features.**
- Source says: MDA splits a game into Mechanics (rules), Dynamics (what happens when people play them) and Aesthetics (what players feel). Designers build mechanics, but players meet aesthetics first, so start the analysis from the intended feeling. Its eight kinds of fun are Sensation, Fantasy, Narrative, Challenge, Fellowship, Discovery, Expression and Submission. [Hunicke, LeBlanc & Zubek 2004](https://users.cs.northwestern.edu/~hunicke/MDA.pdf)
- Source says: Fullerton's playcentric method begins by writing *player experience goals*, the situations players should find themselves in, then tests every feature against them. [Fullerton, Game Design Workshop excerpt](https://gamedeveloper.com/design/book-excerpt-game-design-workshop)
- For Monkey Island: the experience goals are Fellowship and Challenge: deals, betrayal and survival (food scarcity was removed on 24 December). Every new feature must state which one it serves.

**Iterate with ugly prototypes.**
- Source says: games are a "second-order design problem": you design rules, and play only emerges from them, so you must test. The cycle is prototype, test, analyse, refine. "Initial prototypes are usually quite ugly." "Just be sure not to let your design get ahead of your iterative research." [Zimmerman, Play as Research](https://static1.squarespace.com/static/579b8aa26b8f5b8f49605c96/t/59921253cd39c3da5bd27a6f/1502745178453/Iterative_Design.pdf)
- Source says: in SiSSYFiGHT, testers showed that defensive play led to standstills, so the team punished anyone who "cowered" twice in a row. (Same source.)
- For Monkey Island: this matches Biscu's rule of staying playable at all times. If players turtle in stashes and nothing happens, the fix is a rule that makes waiting costly, not more content.

**Make decisions interesting, and cut what doesn't work.**
- Source says (Sid Meier, GDC 2012): an interesting decision has a trade-off, depends on the situation, and lets players express their style, such as cautious or aggressive. Common types are risk against reward and short against long term. Give players enough information to choose, and always respond to their choice: "The worst thing you can do is just move on." Don't assume others play like you. "Be ruthless in terms of cutting things out": a third or more of ideas get cut. [Game Developer report](https://gamedeveloper.com/design/gdc-2012-sid-meier-on-how-to-see-games-as-sets-of-interesting-decisions)
- For Monkey Island: the 2 slots, the stealable stashes and the visible timed actions are all risk-against-reward choices. Every action needs instant feedback, such as a sound, a bar or a speech bubble.

**Know what keeps players playing.**
- Source says: across four studies, feeling *competent* and *autonomous* predicted enjoyment and wanting to play again. In an MMO sample of 730, *relatedness* (connection to others) added to both, and competence and relatedness predicted weekly hours. [Ryan, Rigby & Przybylski 2006](https://www.rochester.edu/warner/lida/wp-content/uploads/2022/11/02bfe513dd59366750000000.pdf)
- Source says: data from over 1.25 million gamers groups motivations into Action, Social, Mastery, Achievement, Immersion and Creativity. Social splits into Competition and Community. [Quantic Foundry model](https://quanticfoundry.com/wp-content/uploads/2019/04/Gamer-Motivation-Model-Reference.pdf)
- For Monkey Island: alliances serve relatedness, skills serve competence, and open-ended choices of how to survive serve autonomy. A feature that serves none of the three is a candidate to cut.

---

## 3. Playtesting

- Source says (Valve): the goal of playtesting is fun. It is not bug testing, balancing or focus testing. Designs are hypotheses and playtests are experiments. Watch "what people do, not what they say", because people "don't know why they do what they do." Use think-aloud play, questions that don't lead, and logged stats such as deaths and time taken. "Get data early, get data often." [Valve, GDC 2009](https://cdn.fastly.steamstatic.com/apps/valve/2009/GDC2009_ValvesApproachToPlaytesting.pdf)
- Source says: the typical study with 5 users finds about 85% of usability problems. Rather than one study with 15 people, run 3 studies of 5 with a redesign between each. [Nielsen Norman Group](https://www.nngroup.com/articles/why-you-only-need-to-test-with-5-users/)
- Source says: feedback from players and non-developers shows better than fellow developers' feedback whether core ideas work. Developer feedback tends to be kind, which misleads. [Derek Yu via Game Developer](https://gamedeveloper.com/design/-i-spelunky-i-designer-want-to-be-an-indie-then-learn-how-to-finish-games-reliably)
- For Monkey Island:
  - Each session has one hypothesis, written down first, for example "with 4 players and 70% food, at least one alliance forms within 30 test-mode minutes".
  - The server logs the numbers: deaths, steals, gives, time starving.
  - Biscu watches and doesn't explain the game.
  - Ask afterwards with open questions, such as "what did you try to do?", not "did you like stealing?".
  - Run small, frequent tests with friends who aren't developers.

---

## 4. Multiplayer social dynamics

**Player types affect each other.**
- Source says (Bartle 1996): players sort into Achievers, Explorers, Socialisers and Killers, who impose on others. More Killers means fewer Achievers, but too few Killers cheapens achievement. Socialisers are the most fragile: more Killers cuts them "by a much greater degree", and their decline feeds on itself. Stable worlds are a Killer-Achiever balance, a Socialiser world that keeps Killers off Socialisers, or a hard-to-reach all-round mix. [Bartle, Players Who Suit MUDs](https://mud.co.uk/richard/hcds.htm)
- For Monkey Island: theft and attacks attract Killers, while alliances need Socialisers. Watch that raiding doesn't drive off the people who form alliances. Protecting sleeping players is already a step towards that.

**Laws of online worlds** ([Koster's collection](https://raphkoster.com/games/laws-of-online-world-design/the-laws-of-online-world-design%20/)):
- "If something can be abused, it will be" (Hyrup), and "players will eventually find the shortest path to the cheese" (Lambert).
- Conflict drives the formation of social bonds and communities (Baron).
- Players whose needs go unmet "vote with their feet" (Sellers).
- A sense of ownership is a barrier to leaving.
- Ideal community size is no larger than 250.
- Violence and harassment will happen whatever the combat rules, so plan for them.

**Griefing.**
- Source says: players report three kinds: repeated or unbalanced killing, scams and theft, and emotional griefing. Victims describe being stalked and killed repeatedly, alt accounts dodging ignore lists, and reports that led to nothing. [Nick Yee, Faces of Grief](https://nickyee.com/daedalus/archives/print/000893.php)
- For Monkey Island: before a public release, the game needs a block on repeated killing of the same victim, a report button that someone actually reads, and blocks tied to accounts rather than names.

**Shared resources (Ostrom).**
- Source says: groups that manage a shared resource well tend to have:
  - clear boundaries for who may use it and for the resource itself
  - rules that fit local conditions, with benefits in proportion to effort
  - a say for the people affected in changing the rules
  - monitoring of both users and the resource
  - sanctions that start small and grow with repeat offences
  - quick, cheap ways to settle disputes
  - recognised rights to organise
  - nested layers of organisation
  
  A review of 91 studies found these principles "well supported". [Cox, Arnold & Villamayor-Tomás 2010](https://wikis.mit.edu/confluence/download/attachments/142935647/ES-2010-3704%20%281%29.pdf?api=v2)
- For Monkey Island: to let alliances run a fishing spot well, give players tools for these principles, not rules from above. Seeing who is fishing a spot is monitoring. Claim markers are boundaries. Visible theft makes sanctions possible.

---

## 5. Economy, scarcity and feedback loops

- Source says: rewarding the leader is positive feedback, a "snowball effect" that pulls players apart. Helping whoever is behind is negative feedback, which stabilises and pulls players together. [LeBlanc, feedback systems handout](https://www.8kindsoffun.com/algorithmancy/Workshop/2009/Handout.pdf)
- Source says: without ongoing costs, wealth piles up. Players "will hate having this drain", but without it you get runaway riches. [Koster's laws](https://raphkoster.com/games/laws-of-online-world-design/the-laws-of-online-world-design%20/) Faucets bring goods in and drains take them out. Everyone, new players included, must be able to gather what they need, and specialisation creates interdependence. [Ludgate, The F-Words of MMOs](https://gamedeveloper.com/design/the-f-words-of-mmos-faucets)
- Source says: Machinations is a free tool for diagramming and simulating an economy of sources, drains, pools, converters and feedback loops. It can run many simulations quickly and use artificial players to look for a dominant strategy. [Dormans, Game Developer](https://gamedeveloper.com/design/the-designer-s-notebook-machinations-a-new-way-to-design-game-mechanics)
- For Monkey Island:
  - Strong alliances are positive feedback: more people means more gathering, more protection and more food. The planned brakes are spots that run out, food needs that grow with the group, and skills that fade. Those are negative feedback.
  - Food spoiling is a drain. Wreck loot and spawns are the faucets.
  - Before changing a food number, simulate it, either in Machinations or as a small script, rather than guessing.

---

## 6. Progression and balance

- Source says: progression curves can be linear, exponential or triangular (1, 3, 6, 10, 15...), where the step grows by a fixed amount each level, so the total grows quadratically. Measure balance in playtests, because instinct is unreliable. [UBC CPSC 427 balancing lecture](https://www.cs.ubc.ca/~rhodin/2023_2024_CPSC_427/lectures/17_balancing.pdf), which cites Ian Schreiber's Game Balance Concepts. Maths "can be slow and dangerous if you get it wrong". [Wodtke, Game Balance slides](https://eleganthack.com/wp-content/uploads/2019/06/GameBalance.pdf)
- For Monkey Island: the draft skill cost of 50 + 25×level is that triangular shape: each level costs 25 XP more than the last. Whether level 20 feels earned and not grindy is a playtest question, so log XP per hour in tests.

---

## 7. Game feel

- Source says: game feel is "a combination of sights, sounds, and instant response to action". Work on it in a test area separate from design problems, tune the response to input, test movement among real obstacles, and add only the polish that conveys physical properties, such as particles, shake, or squash and stretch. [Swink, Game Feel: The Secret Ingredient](https://www.gamedeveloper.com/design/game-feel-the-secret-ingredient)
- Source says: [Juice It or Lose It](https://gdcvault.com/play/1016487/Juice-It-or-Lose) (Jonasson & Purho, GDC Europe 2012) live-tunes a dull game into a satisfying one with small tricks such as particles and reactions.
- For Monkey Island: Biscu's feedback that "character animations are too limited" is a game-feel task. Fix it in a movement test scene before touching mechanics.

---

## 8. Godot 4 and networking

**The server owns the truth.**
- Source says: "Always assume the worst – that players will try to cheat." The server is "the one and only authority". Clients send inputs and draw the state the server sends back. [Gambetta, Part I](https://www.gabrielgambetta.com/client-server-game-architecture.html)
- Source says: other players are drawn about 100 ms in the past, between two known positions. That is fine except for precise aiming. [Gambetta, Entity Interpolation](https://www.gabrielgambetta.com/entity-interpolation.html) The local player uses prediction and correction. [Part II](https://gabrielgambetta.com/client-side-prediction-server-reconciliation.html)
- Source says (Godot docs): send "player input or movement intent" to the server, and validate it there instead of accepting a client's position. `@rpc("any_peer")` lets clients call a function, so check `multiplayer.get_remote_sender_id()`. Every RPC must be declared on both client and server with the same signature. [Godot high-level multiplayer](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html)
- Source says: export the server with the `dedicated_server` feature and "Strip Visuals" for resources. It runs headless. [Godot: exporting for dedicated servers](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_dedicated_servers.html)

**Project structure.**
- Source says: "If at all possible, you should design scenes to have no dependencies." Parents give children what they need; children report back with signals named in the past tense, such as `item_collected`. A node is a child only if removing the parent should remove it too. [Godot: scene organization](https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html)
- Source says: autoloads (global singletons) create global state and global access, so a bug can come from anywhere. Keep state inside scenes where you can. [Godot: autoloads versus regular nodes](https://docs.godotengine.org/en/stable/tutorials/best_practices/autoloads_versus_regular_nodes.html)

**Pixel art display.**
- Source says: set the base size to the intended viewport, with 640×360 a good baseline because it scales cleanly to 720p, 1080p, 1440p and 4K. Use stretch mode `viewport`, aspect `keep` or `expand`, and scale mode `integer`, or pixels scale unevenly. [Godot: multiple resolutions](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html)

**Security.**
- Source says: networking "may lead to cheats or exploits" and can expose the machines your game runs on. (Godot multiplayer page, above.)

---

## 9. Running the project

- Source says (Game Outcomes Project, a survey of hundreds of developers):
  - Managing design risk correlated most strongly with good outcomes (over 0.57), and communicating design changes clearly reduced their damage.
  - A design document alone correlated weakly (below 0.2).
  - A shared vision correlated at 0.50.
  - Crunch correlated negatively.
  
  [Part 3](https://gamedeveloper.com/business/the-game-outcomes-project-part-3-game-development-factors), [Part 1](https://gamedeveloper.com/business/the-game-outcomes-project-part-1-the-best-and-the-rest)
- Source says: finishing is a skill, so practise full cycles. Don't fall in love with your tools. [Derek Yu via Game Developer](https://gamedeveloper.com/design/-i-spelunky-i-designer-want-to-be-an-indie-then-learn-how-to-finish-games-reliably)
- For Monkey Island: keep the one-page DESIGN.md as the shared vision, and log every design change with its reason in the roadmap. That is the "clear communication of changes" the data rewards.

---

## 10. Monkey Island decisions checked against the sources

| Decision | Sources | Verdict |
|---|---|---|
| Server owns food, timers and fights | Gambetta; Godot docs | Supported |
| Start tiny, test in fast mode, add one mechanic at a time | Zimmerman; Fullerton; Valve | Supported |
| Visible, interruptible timed actions | Meier (risk against reward, respond to choices) | Supported in principle; playtest needed |
| 2 slots, stealable stashes | Meier trade-offs; Koster on ownership | Supported; watch Bartle's Socialiser loss |
| Food spoils, spots run out | Koster and Ludgate on drains | Supported |
| Alliances with brakes | LeBlanc feedback loops; Ostrom | Brakes are the right kind (negative feedback); strength is untested |
| Sleeping bodies protected | Bartle on Socialiser fragility; Yee on griefing | Supported |
| Skill XP cost 50+25L | Triangular curve (UBC lecture) | A known curve shape; numbers need playtest data |
| Pixel art rendering | Godot docs | Check the project uses viewport + integer scaling |
| Name "Monkey Island" | (trademark, from earlier research) | Rename before public release |

---

## Limits

- Ian Schreiber's *Game Balance Concepts* blog and book, and Tracy Fullerton's book, were read only through a lecture that cites them and a publisher excerpt.
- Foo & Koivisto's 2004 paper on grief play was blocked, so Nick Yee's griefing survey stands in for it.
- Ostrom's own 1990 book wasn't read. The principles come from the 2010 review of 91 studies.
- The Machinations research paper was blocked; the description comes from Dormans' own article.
- The Juice It or Lose It talk is a video. Only its official description was read.

## Personal map navigation

Use [discrete zoom](https://docs.krita.org/en/reference_manual/tools/zoom.html) and [middle-button pan](https://docs.krita.org/en/reference_manual/tools/pan.html) to inspect existing marks. Keep geography player-authored. See the [resolution and ink trial](personal-map.md).
