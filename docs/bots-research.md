> Older research. Bots are now being built from the [bots plan](https://claude.ai/artifact/QsXjHGd6iKGUkmTratye11), which wins where they differ.

# Monkey Island --- Bot Research & Implementation Planning

**Purpose:** Research-only planning document for sharing with another AI
or developer.\
**Project:** Monkey Island, a 2D top-down multiplayer survival game in
Godot 4 / GDScript.\
**Important constraint:** This document describes recommendations and
estimates only. No project files have been modified.

------------------------------------------------------------------------

## 1. Five-line executive summary

-   **Difficulty:** Tier 1 load-test bots: moderate (about 4/10); Tier 2
    believable social bots: moderately hard to hard (about 7--8/10).
-   **Total time:** Preliminary likely estimate: 15--35 hours for Tier
    1; 70--130 cumulative hours for Tier 2.
-   **Recommended approach:** Utility AI combined with a small finite
    state machine (FSM), implemented locally in GDScript.
-   **Recommended deployment:** External headless Godot clients on a
    developer PC for realistic network/load testing; server-side bots
    for a persistent simulated population.
-   **What may break first:** CPU time spent on pathfinding, physics and
    multiplayer synchronization is more likely to become a bottleneck
    than simple AI scoring. This is a hypothesis to measure, not a
    finding about the current server.

## 2. Project description and known specifications

Monkey Island is described as a server-authoritative 2D top-down
multiplayer survival game. Plane-crash survivors compete over scarce
food and water, steal from one another, and form alliances naturally.

  -----------------------------------------------------------------------
  Specification                       Known information
  ----------------------------------- -----------------------------------
  Engine                              Godot 4

  Language                            GDScript

  Game type                           2D top-down multiplayer survival

  Architecture                        Server authoritative

  Hosting                             Oracle Always Free

  Server CPU                          1 CPU

  Server RAM                          1 GB

  Exact Godot version                 Not supplied

  Current player cap                  Not supplied

  Server tick / physics rate          Not supplied

  Map dimensions                      Not supplied

  Approximate node count              Not supplied

  Idle CPU and RAM                    Not supplied

  CPU and RAM with real players       Not supplied

  Intended populations to test        5, 10, 15, 20 and 30

  Developer hours per day             Not supplied

  AI services                         No AI language models, paid
                                      services or internet services
  -----------------------------------------------------------------------

### Source-code access status

The previous research attempt did not successfully locate or inspect the
Godot project. Therefore, no claims in this report should be interpreted
as findings from a source-code audit. No code was changed.

The most important unanswered architectural question is whether player
actions (gathering, eating, drinking, fishing, stash transfers, combat,
etc.) already exist as reusable server-side gameplay functions, or
whether they are tightly coupled to UI input, local-player references or
network peer IDs.

## 3. Two bot tiers

### Tier 1 --- Simple load-testing bots

**Likely estimate: 15--35 hours.** These bots exist primarily to
generate server activity, not to convincingly imitate humans.

Minimum behaviours: - Walk around the island. - Avoid obstacles and
water. - Search wrecks, gather coconuts and fish. - Eat and drink. -
Manage the two-slot inventory. - Compete for scarce resources. -
Connect, disconnect and respawn for lifecycle testing.

They do not need personalities, grudges or complex social behaviour.

### Tier 2 --- Believable survivors

**Likely estimate: 70--130 cumulative hours**, including the Tier 1
foundation, assuming existing game actions already work.

Additional behaviours: - Persistent relationships and memories. - Trust
and grudges toward individual survivors. - Share food with trusted
survivors. - Stay near allies and help them in fights. - Steal from or
attack distrusted survivors, especially when desperate. - Different
personalities: greedy, generous, aggressive and cautious. - Fight,
assess danger and flee. - Sleep/log off and return. - Die, respect the
normal cooldown, respawn with a new survivor identity, and retain 25-55%
XP. - Contextual short chat lines from a fixed list.

## 4. Where the bots should run

### Option A --- Inside the game server

Bots are simulated characters within the same Godot server process. They
use the authoritative game logic without connecting as network clients.

**Advantages** - No separate Godot process for each bot. - No per-bot
network connection. - Lower network traffic than external clients. -
Bots can remain active when the developer's PC is off. - Useful for a
persistent island population.

**Disadvantages** - AI consumes the server's limited CPU. - Internal
bots may see information unavailable to human players unless perception
is deliberately restricted. - Does not fully test multiplayer
networking. - May require decoupling survivor identity from connected
network peer IDs.

### Option B --- External headless Godot clients on the developer's PC

Each bot runs as a headless client and connects to the server like a
normal player. Headless means no graphical window is displayed.

**Advantages** - Tests actual multiplayer connections, requests and
synchronization. - Moves bot decision-making off the small Oracle
server. - Naturally limits bot knowledge to what clients receive,
assuming the server does not leak hidden state. - Exercises
authentication, disconnect and reconnect handling.

**Disadvantages** - Developer PC must remain on. - Thirty Godot
processes can use substantial local RAM and CPU. - Clients from one PC
do not simulate the varied latency of geographically distributed
players. - Requires a way to control clients without keyboard/mouse
input.

Godot supports headless operation and dedicated-server exports: -
Official dedicated-server export documentation:
https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_dedicated_servers.html -
Godot command-line/headless documentation:
https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html

### What each approach tests

  Test                                Internal server bots   External clients
  --------------------------------- ---------------------- ------------------
  Movement and collisions                              Yes                Yes
  Resource competition                                 Yes                Yes
  Hunger, thirst and inventory                         Yes                Yes
  Stashes and combat                                   Yes                Yes
  Server CPU scalability                               Yes                Yes
  Incoming network traffic                              No                Yes
  Outgoing traffic to each bot                          No                Yes
  Authentication                                   Partial                Yes
  Real client connections                               No                Yes
  Network latency and disconnects                Simulated               Real
  Persistent world population                    Excellent     Less practical

**Recommendation:** Use external headless clients first for
multiplayer/load testing. Later, add internal server-side bots for
persistent island population. Ideally, both use the same AI decision
logic but submit actions through different adapters.

## 5. AI approaches

All of these methods can be implemented in GDScript without language
models, paid APIs or internet services.

### Approach 1 --- Utility AI (recommended)

Utility AI assigns a score to each possible action. The bot chooses the
action with the highest current score.

Example: a thirsty survivor may score "drink at spring" at 92/100, "eat
coconut" at 71, "gather supplies" at 45, and "steal" at 28. After
drinking, the scores change and another action may become the best
choice.

Scores can depend on: - Hunger and thirst. - Health and danger. -
Distance and travel cost. - Inventory space. - Personality. - Trust and
grudges. - Known resources and visible survivors. - Desperation.

**Pros** - Excellent for competing survival needs. - Personality is easy
to express through numerical weights. - Relatively inexpensive to
calculate. - Easy to add new actions. - Can create emergent behaviour
from simple rules.

**Cons** - Scores need balancing. - Similar scores can cause rapid
switching between goals. - Multi-step activities need a separate
execution mechanism. - Poorly tuned scores can create strange behaviour.

**Relevant games / sources** - Halo Infinite: GDC 2022 developer
presentation, "Thinking Like Players: How Halo Infinite's Bots Make
Decisions":
https://media.gdcvault.com/GDC%2B2022/Speaker%2BSlides/ThinkingLikePlayersHowHaloInfinitesBotsMakeDecision_ChinDeyerle_Brie.pdf -
Guild Wars 2: GDC 2015 talk, "Building a Better Centaur: AI at Massive
Scale": https://www.gdcvault.com/play/1021848 - The Sims is a well-known
needs-driven autonomous-character example, although its exact internal
implementation should not be assumed to match a simple utility-scoring
system.

### Approach 2 --- Behaviour trees

A behaviour tree is a structured decision diagram. It checks conditions
and follows branches until it finds an action.

Example priority: 1. If in danger, flee or fight. 2. Else if thirsty,
find and drink at a spring. 3. Else if hungry, find and eat food. 4.
Otherwise, explore or gather.

**Pros** - Predictable and relatively easy to debug. - Good for
sequences such as approach palm → climb → collect coconut. - Useful for
combat behaviours. - Modular branches can be reused.

**Cons** - Fixed priorities can make bots predictable. - Trees can grow
large as social behaviour expands. - Competing needs and personality are
less natural to express than with utility scores.

**Relevant games / sources** - Halo 2: Bungie developer paper, "Handling
Complexity in the Halo 2 AI":
https://www.gamedeveloper.com/programming/gdc-2005-proceeding-handling-complexity-in-the-i-halo-2-i-ai -
Spore: Chris Hecker's developer documentation on behaviour trees:
https://www.chrishecker.com/My_Liner_Notes_for_Spore/Spore_Behavior_Tree_Docs

### Approach 3 --- GOAP (Goal-Oriented Action Planning)

GOAP chooses a goal and calculates a sequence of actions to achieve it.
For example, to satisfy hunger when inventory is full, a bot might
locate its own stash, store an item, find a palm, collect a coconut and
eat it. If the coconut is no longer available, it can plan another
route.

**Pros** - Strong for multi-step problem solving. - Can adapt when an
action becomes impossible. - Can create varied combinations of
behaviour.

**Cons** - More complicated to implement and debug. - Every action needs
prerequisites and effects. - Planning can become expensive as possible
actions and world states increase. - Probably unnecessary for the
current scope and hardware.

**Relevant games / sources** - F.E.A.R.: Jeff Orkin's GDC talk, "Three
States and a Plan":
https://gdcvault.com/play/1013459/Three-States-and-a-Plan - Jeff Orkin's
GOAP research page:
https://static.hlt.bme.hu/semantics/external/pages/GOAP/alumni.media.mit.edu/\_jorkin/goap.html -
Condemned: Criminal Origins used the same GOAP architecture developed at
Monolith Productions; see Orkin's research page above.

### Comparison

  Characteristic              Utility AI    Behaviour tree   GOAP
  --------------------------- ------------- ---------------- -----------
  Implementation difficulty   Low--medium   Medium           High
  CPU requirements            Low           Low              Variable
  Survival decisions          Excellent     Good             Excellent
  Personalities               Excellent     Good             Good
  Social interactions         Excellent     Moderate         Good
  Multi-step planning         Moderate      Good             Excellent
  Ease of debugging           Good          Good             Difficult
  Suitability for this game   9/10          7/10             5/10

These ratings are project-specific assessments, not general algorithm
benchmarks.

## 6. Recommended architecture: Utility AI + finite state machine

Use Utility AI to decide **what the survivor wants to do** and a small
finite state machine (FSM) to manage **how it does it**.

Suggested flow:

1.  Perception and memory: needs, visible objects, trust, personality
    and known locations.
2.  Utility AI: score eat, drink, steal, share, fight, flee, explore,
    sleep, etc.
3.  State machine: idle, moving, interacting, fighting, fleeing,
    sleeping or dead.
4.  Action adapter: submit an internal bot request or a normal
    network-client request.
5.  Existing authoritative server: validate and execute the action.

This lets internal bots and external headless clients share
decision-making logic.

A small number of general states should be sufficient. Avoid building a
separate giant state machine for every personality.

## 7. How existing code affects difficulty

This is likely the largest factor in the real development estimate.

### Good architecture

A human player and a bot both call the same server-side gameplay
function. For example, a coconut-picking function checks distance,
inventory space, availability and cooldown, then updates authoritative
game state.

### Difficult architecture

Coconut picking is embedded in a UI button handler, assumes a local
player, reads keyboard/mouse state, or requires a connected network
peer. In that case, gameplay rules need to be separated from input and
networking.

  -----------------------------------------------------------------------
  Existing system         Easier if...            Harder if...
  ----------------------- ----------------------- -----------------------
  Movement                Accepts a direction or  Directly tied to
                          movement request        keyboard input

  Gathering               Shared server action    Logic embedded in UI
                          functions               

  Inventory               Central inventory       Separate client-side
                          management              inventories

  Stashes                 Server validates        Client directly
                          transfers               modifies contents

  Combat                  Shared damage/cooldown  Combat tied to local
                          rules                   input

  Identity                Persistent survivor IDs Everything tied to
                                                  network peer IDs

  Navigation              Existing walkable       Only visual tiles and
                          map/navigation          collisions

  Saving                  Reusable survivor       Requires a connected
                          records                 client

  Events                  Signals for damage,     No centralized event
                          gifts and theft         notifications

  Networking              Separate requests and   Gameplay embedded
                          game logic              inside RPCs
  -----------------------------------------------------------------------

RPCs (remote procedure calls) are not inherently a problem. Ideally, RPC
handlers call shared gameplay functions rather than containing all
gameplay rules themselves.

Godot multiplayer feature documentation:
https://docs.godotengine.org/en/latest/about/list_of_features.html

## 8. Implementing the 13 required actions

Assuming the human-player versions already work:

  -----------------------------------------------------------------------
  Action                  Bot implementation      Difficulty
  ----------------------- ----------------------- -----------------------
  1\. Walk and avoid      Navigate to a           Medium
  obstacles/water         destination and submit  
                          movement                

  2\. Search wrecks       Discover, approach and  Easy
                          search a wreck          

  3\. Climb palms and     Approach palm, climb,   Medium
  pick coconuts           wait, collect           

  4\. Drink at spring     Locate spring, approach Easy
                          and drink               

  5\. Eat inventory item  Select edible item from Easy
                          two slots               

  6\. Build/use hidden    Choose hiding place,    Medium--hard
  stash                   build, deposit,         
                          retrieve                

  7\. Steal from another  Discover stash, assess  Medium--hard
  stash                   risk, request transfer  

  8\. Fish and earn XP    Find spot, wait,        Medium
                          collect and award XP    
                          normally                

  9\. Give item           Approach recipient and  Medium
                          request transfer        

  10\. Fight/flee         Chase, attack, assess   Hard
                          danger, escape          

  11\. Sleep/log off and  Choose safe location    Medium
  return                  and manage session      

  12\. Die and respawn    Enforce cooldown, new   Medium--hard
                          identity, random spawn, 
                          25-55% XP               

  13\. Fixed-list chat    Choose                  Easy
                          context-appropriate     
                          line                    
  -----------------------------------------------------------------------

### Two-slot inventory

When both slots are occupied, the bot must decide whether to eat, store,
give away, discard if allowed, or abandon a new resource. Without this
logic, it can repeatedly approach items it cannot collect.

### Hidden stashes

Bots should choose hiding locations based on explored places, distance
from frequently visited areas, obstacles and whether other survivors are
watching. They should remember their own stash but discover other
stashes through normal gameplay. Concurrent theft attempts must be
handled atomically by the server so two survivors cannot both receive
the same item.

### Combat

Combat needs the most testing. Bots should respect range and cooldowns,
use reaction delays, avoid hidden enemy health information, and
sometimes make imperfect decisions. Logging out should not be an escape
from combat unless human players have the same rule.

## 9. Trust, grudges and personalities

### Trust per survivor

Each bot can keep a score for survivors it has encountered, from -100 to
+100.

Illustrative starting values: - Gives bot food: +15. - Gives food when
bot is starving: +25. - Helps in a fight: +30. - Peaceful time nearby:
+2. - Steals from bot's stash: -30. - Attacks bot: -35. - Knocks bot
out: -50.

These are proposed tuning values, not measured balance values.

A bot should only blame someone for theft if it witnessed the theft or
learned the identity through a legitimate game mechanic. Finding an
empty stash must not magically reveal the thief.

### Grudges fade over time

One simple model: move the trust score gradually toward zero. For
example, decay 20% of the remaining negative score every 10 minutes.
Calculate this when the relationship is next accessed rather than
updating every frame.

### Personality weights

Use the same AI system with different numerical weights:

  Personality   Typical tendencies
  ------------- --------------------------------------------
  Greedy        Hoards, steals more readily, shares less
  Generous      Shares food, helps trusted survivors
  Aggressive    Initiates fights and retaliates more often
  Cautious      Avoids conflict, prefers safe locations

Add small random variation so all bots of one type do not behave
identically. Desperation should sometimes override personality: a
generous survivor who is starving may refuse to share.

### Emergent alliances

An explicit alliance system may not be necessary. A bot can increase the
utility of staying near, sharing with, defending and travelling with
survivors it trusts. Repeated local decisions can produce groups and
alliances naturally.

### Fixed-list chat

Use short contextual lines, for example: - Hungry: "Anyone got food?" -
Thirsty: "Need to find water." - Receives food: "Thanks. I owe you
one." - Sees ally: "Let's stick together." - Witnesses theft: "Stay away
from my stuff." - Losing fight: "I'm getting out of here." - Empty
stash: "Someone took everything." - Leaving: "I'm going to rest."

Use message cooldowns to avoid spam.

Further reading on utility AI: https://www.gdcvault.com/play/1015683/

## 10. Limited vision and navigation

### Recommended vision rules

Bots should know the geography they have legitimately learned, but not
the current state of every hidden object.

  Information                          Should bot know?
  ------------------------------------ ----------------------------
  Walkable terrain                     Yes
  Water and permanent obstacles        Yes
  Own hunger and inventory             Yes
  Nearby visible survivors             Yes
  Previously discovered spring/wreck   Yes
  Own stash location                   Yes
  Undiscovered enemy stashes           No
  Hidden survivors                     No
  Enemy inventory contents             No
  Exact enemy health                   Only if players can see it
  Identity of unwitnessed thief        No
  Resources collected while absent     No, until discovered

For Tier 1, simplified known resource destinations are acceptable for
stress tests. They are not a fair test of believable perception.

A spatial grid can group objects by map area so bots only search nearby
areas rather than iterating over every object.

### Navigation choices

  Method              Best use
  ------------------- -------------------------------------------
  NavigationAgent2D   Irregular terrain and continuous movement
  AStarGrid2D         Tile-based island maps
  Waypoint graph      Small maps with predictable routes

Choose after inspecting the map. Calculate paths when destinations
change, reuse paths, rate-limit recalculation, avoid repeated requests
to unreachable targets, and stagger path requests between bots.

Official Godot references: - Navigation performance:
https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_optimizing_performance.html -
AStarGrid2D:
https://docs.godotengine.org/en/stable/classes/class_astargrid2d.html -
NavigationAgent2D:
https://docs.godotengine.org/en/stable/classes/class_navigationagent2d.html

## 11. Development-time estimates

Assumptions: - All 13 gameplay actions already work for human players. -
Full project source is available. - An AI coding assistant is used. - No
new art or major gameplay mechanics are needed. - Estimates include
integration, debugging and basic testing. - Worst case assumes
substantial integration problems, not a complete multiplayer rewrite.

### Tier 1 --- Load-testing bots

  Step                                                Best         Likely          Worst
  ------------------------------------------ ------------- -------------- --------------
  Bot controller and shared actions                 2--3 h         3--7 h        8--16 h
  Movement and navigation                           2--4 h         4--8 h       10--20 h
  Eat, drink and gather                             2--3 h         3--7 h        8--15 h
  Headless clients and population controls          1--2 h         2--5 h        6--12 h
  Load testing and debugging                        1--3 h         3--8 h        8--17 h
  **Total**                                    **8--15 h**   **15--35 h**   **40--80 h**

### Tier 2 --- Believable survivors, cumulative

  Step                                            Best          Likely            Worst
  ------------------------------------- -------------- --------------- ----------------
  Tier 1 foundation                            8--15 h        15--35 h         40--80 h
  Stashes, inventory and fishing                4--6 h         8--12 h         16--25 h
  Stealing and giving                           3--5 h         6--10 h         12--20 h
  Fighting and fleeing                          4--6 h         8--15 h         18--30 h
  Trust, grudges and personalities              5--8 h        10--18 h         20--35 h
  Sleep, death, XP and persistence              4--6 h         8--12 h         16--25 h
  Chat behaviour                                1--2 h          2--3 h           4--6 h
  Balancing, security and performance          6--10 h        13--25 h         24--39 h
  **Total**                               **35--58 h**   **70--130 h**   **150--260 h**

All estimates are the researcher's engineering estimates, not measured
project results or published productivity benchmarks.

### Calendar-time formula

Calendar working days = estimated work hours ÷ hours worked per day.

Working weeks = estimated work hours ÷ (hours per day × working days per
week).

Example at 2 hours/day, 5 days/week: - Tier 1 likely: 15--35 hours =
7.5--17.5 working days = 1.5--3.5 working weeks. - Tier 2 likely
cumulative: 70--130 hours = 35--65 working days = 7--13 working weeks.

## 12. Server CPU and RAM estimates

**These are illustrative planning estimates, not measured Godot
benchmarks.** They assume a relatively small 2D map, lightweight
character scenes, efficient pathfinding, a headless server and no major
existing performance problems.

  -----------------------------------------------------------------------
  Bot configuration    Estimated additional CPU      Estimated additional
                                                               server RAM
  ------------------- ------------------------- -------------------------
  10 internal Tier 1                     3--10%                  5--20 MB
  bots                                          

  30 internal Tier 1                     9--30%                 15--60 MB
  bots                                          

  10 internal Tier 2                     5--15%                  8--30 MB
  bots                                          

  30 internal Tier 2                    15--45%                 24--90 MB
  bots                                          

  10 external clients                    5--20%                 10--35 MB

  30 external clients                   15--60%                30--105 MB
  -----------------------------------------------------------------------

CPU percentages are estimated additional percentage points of one CPU's
capacity. External clients also consume CPU/RAM on the developer's PC,
which is not included here.

### Suggested bot update frequencies

  System                    Suggested starting frequency
  ------------------------- -----------------------------------------
  Movement and collisions   Existing physics tick rate
  Survival decisions        2--3 times per second
  Combat decisions          4--5 times per second while fighting
  Nearby object detection   1--2 times per second
  Path recalculation        When needed, rate-limited
  Trust changes             When events occur
  Grudge decay              On access or infrequently
  Chat                      Event-based with cooldown
  Saving                    Periodic and important lifecycle events

Thirty bots thinking three times per second produce 90 decision cycles
per second. If each evaluates 15 actions, that is 1,350 simple score
evaluations per second. The scoring itself should not be the main
bottleneck if kept simple; world searches, paths, physics and
synchronization may cost more.

### Likely bottleneck order

1.  Network synchronization, especially all-to-all position updates.
2.  Pathfinding, particularly simultaneous path requests.
3.  Physics and collisions, especially crowded resource locations.
4.  Save operations if every small change writes to disk.
5.  Memory if scenes/records leak or dead survivors are never cleaned
    up.
6.  Simple utility scoring, likely a lower priority if implemented
    efficiently.

For N players, all-to-all sender/recipient combinations are N × (N −
1): - 5 players: 20. - 10 players: 90. - 15 players: 210. - 20 players:
380. - 30 players: 870.

This is a mathematical illustration, not a measurement of the game's
current network traffic. Batching, visibility filtering and update
frequency affect actual traffic.

### Cheap early prototype

Spend approximately 4--8 hours (within the development estimate) on a
minimal prototype: - One bot walks to a destination. - It avoids
obstacles. - It collects one item. - It repeats. - It uses the actual
server movement/action pathway.

Test 0, 5, 10, 15, 20 and 30 bots. Run each initial scenario for 10--15
minutes, then run a longer several-hour test at the maximum stable
population.

Measure: - CPU: Linux `top` or `htop`. - Total RAM: `free -m`. - Process
memory: `ps`. - Script execution: Godot profiler. - Physics time: Godot
monitors. - Navigation: navigation monitors plus custom path-query
timing. - Network throughput: Linux network counters. - Tick duration:
server timing logs. - Save growth: `du`.

Official Godot performance documentation: - CPU optimization/profiling:
https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html -
Navigation optimization:
https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_optimizing_performance.html

Suggested conservative acceptance targets (engineering recommendations,
not official Godot limits): - Sustained CPU below approximately 70%. -
Total RAM below approximately 800--850 MB. - Tick duration consistently
within the tick budget. - 95th percentile tick duration preferably below
75% of the tick budget. - Memory growth stabilizes after initial
loading. - Zero item duplication. - Zero invalid action success. - Zero
unexpected disconnects during controlled tests.

## 13. Saving, XP and permadeath

For Tier 1, use temporary test accounts and isolated test saves.
Persistent progress is unnecessary for load testing.

For Tier 2, persist the same data as human players: hunger/thirst state
as appropriate, inventory, XP, stash ownership, sleep state, death
cooldown and survivor identity. Add bot-specific data: personality,
known locations, relationships and recent events.

At 30 survivors there can be up to 870 directed relationships. If a
compact relationship record is 32--64 bytes, raw relationship data is
about 27--54 KiB. Actual GDScript dictionaries, strings and serialized
files may use more. The larger risk is indefinite accumulation of dead
survivors, stashes and relationship entries.

### Recommended permadeath model

1.  Survivor dies under normal server rules.
2.  Save permitted XP retention (25-55%).
3.  Apply the normal death cooldown.
4.  Create a new survivor identity.
5.  Choose a random valid spawn.
6.  Retain the permitted XP only.

Distinguish the persistent bot account from the individual survivor
identity. Unless human rules explicitly allow inheritance, the new
survivor should not automatically inherit friendships, grudges or hidden
stash knowledge.

## 14. Should players know who is a bot?

For private playtesting, provide: - A clearly labelled debugging mode. -
Optionally, a consensual hidden-label mode for believability testing.

For a public server, recommend clearly identifying AI-controlled
survivors (for example, an AI indicator in the name or player list).
Players should not be misled into investing in a relationship with a bot
they believe is a human. Do not advertise a server as having 30 human
players if most are bots.

This is a design/transparency recommendation, not a Godot technical
requirement.

## 15. Preventing public-server abuse

  -----------------------------------------------------------------------
  Risk                                Recommended prevention
  ----------------------------------- -----------------------------------
  Bots fill every slot                Reserve capacity for humans

  Players farm bot XP                 Appropriate progression limits and
                                      monitoring

  Players manipulate generous bots    Gift limits and
                                      relationship-history checks

  Unlimited bot creation              Administrator-only population
                                      controls

  Item duplication                    Shared authoritative inventory
                                      validation

  Chat spam                           Message cooldowns and rate limits

  CPU overload                        Population caps and AI update
                                      budgets

  Logging out to escape combat        Enforce normal logout restrictions

  Endless stashes                     Ownership limits and normal cleanup

  Fake clients claim to be trusted    Server-controlled bot identities
  bots                                

  Malicious clients spam actions      Validate and rate-limit every
                                      request
  -----------------------------------------------------------------------

A dynamic population controller can target a population while reducing
bots as humans join. Example: maximum 30, target 20, 5 humans → at most
15 bots. Bots should not disappear instantly in front of players; retire
them through normal sleep/logout when safe. If overloaded, stop spawning
and gradually reduce bots.

## 16. Biggest risks and believability tests

### Main risks

1.  Gameplay code is tightly coupled to player input or network peer
    IDs.
2.  Bots become stuck on unreachable resources, crowded springs,
    obstacles or full inventory.
3.  Bots rapidly switch between competing goals.
4.  Bots behave identically because they share timers and weights.
5.  Internal bots accidentally cheat by seeing hidden world state.
6.  Performance collapses at higher populations.
7.  Bots distort the island economy by gathering continuously.

### Behavioural test scenarios

  -----------------------------------------------------------------------
  Scenario                            Expected behaviour
  ----------------------------------- -----------------------------------
  Bot becomes thirsty                 Prioritizes water

  Both inventory slots full           Resolves inventory before gathering

  Someone repeatedly gives food       Trust rises

  Trusted survivor attacked           May intervene

  Enemy approaches                    Becomes cautious or aggressive

  Bot starving                        Accepts greater risks

  Bot witnesses stash theft           Develops grudge

  Stash robbed without witnesses      Does not magically identify thief

  Bot losing fight                    Attempts to escape

  Enemy goes behind obstacle          Loses exact tracking information

  Bot dies                            Respects cooldown and XP rules

  Multiple bots seek same coconut     Only legitimate collection succeeds

  No food remains                     Explores, fishes, trades or becomes
                                      desperate
  -----------------------------------------------------------------------

Compare personalities in identical scenarios. Record sharing, stealing,
fights initiated, fleeing, deaths and survival time. These should differ
meaningfully by personality, without making every member of a
personality type identical.

For debugging, log the chosen action and reason, e.g.:

> Survivor 07: Steal food. Hunger critical, no known available food, low
> trust toward stash owner, greedy personality.

Human playtesting with one or two friends is still valuable. Ask whether
motivations are understandable, characters feel repetitive, friendships
feel meaningful, and betrayals seem fair rather than random.

## 17. Recommended roadmap

1.  **Inspect architecture:** identify reusable server actions, collect
    performance measurements, choose navigation.
2.  **One simple bot:** walk, gather, eat and drink using normal game
    rules.
3.  **Scale to 30 load-testing clients:** measure actual server capacity
    before expanding AI.
4.  **Complete survival and resource competition:** fishing, stashes,
    inventory, theft and gifts.
5.  **Combat and social intelligence:** fighting, fleeing, trust,
    grudges and personalities.
6.  **Persistence, balancing and security:** permadeath, chat, session
    management and public-server safeguards.

## 18. Questions to answer for a proper code audit

### Server and map

-   Exact Godot 4 version?
-   Current player cap?
-   Physics and network update rates?
-   Map size in pixels or tiles?
-   Number of palms, wrecks, stashes and other objects?
-   Approximate number of active nodes?
-   Idle CPU and RAM usage?
-   CPU/RAM with 2--5 real players?
-   Exact Oracle VM shape and CPU model?

### Code architecture

-   Are player actions implemented as reusable server functions?
-   Does every survivor require a network peer ID?
-   Does the server instantiate the full player scene?
-   Are movement and interactions separate from UI?
-   Does the server validate every inventory transfer?
-   Is navigation already implemented?
-   Are all player positions sent to all clients?
-   Are hidden stashes transmitted to every client?
-   How are accounts and survivors identified?
-   How and when are saves written?
-   Are there events/signals for gifts, attacks and theft?
-   Are all 13 actions already fully functional?

### Most useful files to inspect

-   `project.godot`
-   Player controller.
-   Dedicated server manager.
-   Multiplayer/RPC handlers.
-   Inventory system.
-   Stash system.
-   Resource interaction scripts.
-   Combat scripts.
-   Save manager.
-   Survivor spawning and death logic.
-   Main island scene and navigation setup.

A read-only code review of these files could determine which bot actions
can reuse existing functions, which systems need refactoring, and
whether the estimates are realistic.

## 19. Final recommendation

The combination of scarce resources, two inventory slots, hidden
stashes, persistent progression and permadeath is a strong foundation
for emergent social behaviour. Sophisticated machine learning is not
necessary.

  Decision                      Recommendation
  ----------------------------- ------------------------------------
  AI architecture               Utility AI + small state machine
  Initial load testing          External headless Godot clients
  Permanent island population   Internal server-side bots
  Decision frequency            2--3 Hz initially
  Vision                        Limited, with remembered locations
  Personalities                 Numerical weights
  Relationships                 Event-based trust scores
  Chat                          Fixed contextual messages
  Persistence                   Same rules as humans
  Public identification         Clearly identify bots
  Initial population test       5 simple bots, then scale to 30
  Paid AI services              None required
  Tier 1 likely time            15--35 hours
  Tier 2 likely time            70--130 cumulative hours

**Biggest unknown:** the existing server architecture. If coconut
picking, drinking, fishing, stealing, combat and inventory transfers are
already clean, reusable authoritative functions, this project becomes
considerably easier. If they are tightly coupled to client input, UI or
network peer identities, integration effort could be several times
larger.

------------------------------------------------------------------------

## Research/source notes

The report uses a mixture of: - **Official documentation:** Godot
headless/dedicated-server, navigation and profiling references. -
**Developer talks/papers:** GDC and developer material on Halo, Halo
Infinite, Spore, F.E.A.R. and Guild Wars 2 AI. - **Engineering
estimates:** development hours, CPU/RAM ranges, trust values, update
frequencies and acceptance targets. These are explicitly estimates and
have not been measured on the project.

The estimates should be revisited after source-code inspection and a
small prototype on the actual Oracle server.
