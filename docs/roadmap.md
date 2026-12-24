# Roadmap

> Source: the roadmap page in the project (last full edit 2026-12-14; statuses may be behind). Status words: done / now / next / later. Step lines: [x] finished, [ ] open. Owners: B=Biscu, C=Claude, F=Friends, A=Art tools, O=Outside help.

## Current state (2026-12-24)

The state of every current decision is in [decisions.md](decisions.md) ("Where things stand"). In short:

| Work | State |
|---|---|
| Action points, materials, fire, drawing, tying, bridges, Sector 1, debug menu | built, on `main` |
| B wheel, ground blueprints, table menu, big trees, chicken and crab | built, draft PRs 40 to 43, waiting for Biscu to play |
| Seeing sounds on screen | built, draft PR 45, on its own branch |
| Sector 1 plants and tall grass; bots; friendly play | being built |
| Night; eight skills; boar, then parrot and monkey | planned |
| Weapons and armour; more items | planned, not approved |
| Camps that give points, rest bonus, newcomer head start, upkeep, bully penalty | planned |
| Sound recordings | parked |

The older [live roadmap page](https://claude.ai/artifact/3Crne8bpiE4e3Lo4u2AouK) may be behind this. The milestone detail below is from 2026-12-14 and is history: several of its steps have since been built or replaced.

## Pillars (draft, not yet approved by Biscu)

- **Too little to share**: Food and water never quite cover everyone. Every item matters, and every choice costs someone something.
- **People are the content**: Alliances, trades, theft and betrayal make the stories. The island is the stage, not the story.
- **Time is exposure**: Every action takes visible time and can be interrupted. Doing something useful means being vulnerable.
- **The island lives without you**: The world keeps running for days. You come back to news: hunger, a robbed stash, a new alliance.
- **Knowledge spreads hand to hand**: Skills and tech are discovered by someone and passed on by teaching or watching, or kept secret.

## Not this game

- Not a crafting-tree game: few items, each with weight.
- Not a text RPG: live movement and real-time moments.
- Not cute: grounded people in a hard place.
- Not a grind: progress comes from people and knowledge, not repeating chores.
- Not won by spending money.

## Milestones

### M0 Foundation

Goal: A playable first version exists, so ideas can be tested instead of argued about.

Gate: v1 runs on Biscu's PC and friends can play it; Code is safe in a GitHub repo; A one-page design exists

- **Set up the engine** [done] (BC): Install the free game engine the game is built in, and create the empty project folder everything lives in.
  - [x] Install Godot 4.7.2 standard (GDScript)
  - [x] Create the project at D:\Monkey Island with the Compatibility renderer
- **Build the v1 prototype** [done] (C): The first playable version: a tiny island with needs, loot, stashes, fighting and chat, using simple shapes in place of real art. It exists so ideas can be tested by playing, not guessed.
  - [x] Island with wreck, 5 palms and a spring, drawn in code
  - [x] WASD movement, hunger and thirst, health, fainting
  - [x] Two hand slots, eat and drink, wreck loot, coconuts, spring sips
  - [x] Timed actions with bars, attack that interrupts, stash anyone can rob
  - [x] Proximity chat bubbles, sleeping bodies, autosave, time dial
  - [x] Play it and give feedback
- **Store and share the game** [done] (BC): The code is saved online in a private GitHub repo, so nothing is lost if your PC breaks, and there is a Windows zip friends can run without installing Godot.
  - [x] Private repo Biscu404/monkey-island
  - [x] Standalone Windows export zip so friends need no Godot
- **Write the design one-pager** [done] (C): DESIGN.md says how the game works right now and marks every rule that was only a guess. PLAY.md lists the controls.
  - [x] DESIGN.md with guesses marked
  - [x] PLAY.md with controls

### M1 Online world

Goal: Friends open the game, press Play and land on the same island from their own homes. The free Oracle server has been running it 24/7 since 14 Dec.

Gate: 3 friends join from home on 3 different days without Biscu's help; The island survives a server restart with nothing lost; Movement feels smooth enough that nobody complains about lag

- **Finish and merge the dedicated server** [now] (BC): Before this, one player hosted and others typed an IP. The dedicated server is a separate program that always holds the one island, so friends just press Play. It is built; it needs testing on your PC before it becomes the main version.
  - [x] Finish the server-authoritative build and run the self-test
  - [ ] Run the server plus 2 clients on your PC from the branch build
  - [ ] Check join, leave, sleep and wake with the same name
  - [ ] Say it's good, or list what is wrong
  - [ ] Merge into main and make a new Windows build
- **Put the server on Oracle Always Free** [done] (BC): Done on 14 Dec 2026. The island now runs 24/7 on a free Oracle machine in Frankfurt, and the game zip connects to it by itself when you press Play.
  - [x] Create an Oracle Cloud account (Always Free tier)
  - [x] Pick the home region
  - [x] Create the virtual machine
  - [x] Download and keep the SSH key safe
  - [x] Open UDP port 24565 in Oracle's network settings and the server firewall
  - [x] Make a Linux headless export of the game server
  - [x] Make the server start by itself and restart if it crashes
  - [x] Point the game's Play button at the Oracle server
- **Oracle follow-ups** [now] (BC): Small things left from the server setup: a safer password and protecting the free machine from being taken back when idle. The auto-connect code (PR 2) is already merged.
  - [ ] Change the Oracle account password
  - [ ] Decide: upgrade to Pay As You Go to stop idle reclaim
  - [ ] If you upgrade, set a budget alert of €1
  - [ ] Optional later: move to an Ampere A1 machine
  - [x] Merge PR 2
- **Catch up hunger and thirst when the server was off** [next] (BC): If the server is switched off for a night, the island pauses. When it starts again, the game should decide whether time passed for the survivors. This makes the world feel alive without punishing people for your PC being off.
  - [ ] Decide: drain while off, drain with a cap, or freeze
  - [ ] Save the real time with each save
  - [ ] On start, work out time passed and apply drain up to the cap
  - [ ] Add the cap as a dial in tune.gd and a self-test case
  - [ ] Test: stop the server for an hour, restart, check bars
- **Smooth movement over the internet** [next] (BC): Over the internet every message takes a moment, so movement can look jumpy. Your own character will move instantly and be corrected quietly by the server, and other players will glide smoothly between updates.
  - [ ] Your own player moves at once on your screen (prediction), corrected by the server
  - [ ] Other players glide between updates (interpolation)
  - [ ] Add a fake lag setting to test at home
  - [ ] Play with a friend over the internet and compare before and after
  - [ ] Tune buffer and correction numbers
- **Backups and crash safety** [next] (C): The island's save is the most valuable thing in the game. Keep several older saves in case one breaks, restart the server by itself if it crashes, and keep a log so problems can be traced.
  - [ ] Keep the last 10 saves, rotated
  - [ ] Restart the server automatically if it crashes
  - [ ] Set up nightly backups of the island save on the Oracle server
  - [ ] Write a log file with errors and joins
  - [ ] Test: kill the server mid-game, check nothing is lost
- **Block mismatched game versions** [next] (C): If a friend runs an old copy of the game, odd bugs happen. The server will check the version and show "please update" instead.
  - [ ] Client sends its version on join
  - [ ] Server refuses old versions with a clear "please update" message
- **Friend joining pack** [next] (BC): A short, simple guide so a friend can go from "download" to "on the island" without needing your help.
  - [ ] One page: download, unzip, run, type name, press Play
  - [ ] Share the zip by Google Drive or a private itch.io page
  - [ ] Make a Discord channel for the game
  - [ ] Ask one friend to join from their home

### M2 Fun check

Goal: Find out if the core loop (scarcity plus other people) is fun before building more on top of it.

Gate: At least 4 friends play 2 or more sessions each; Most answer yes or maybe to "would you come back tomorrow"; Every v1 mechanic gets a keep, change or cut decision; Pillars approved by Biscu

- **Approve the vision and pillars** [next] (BC): Pillars are the 3 to 5 things the game is really about. Every future idea gets checked against them. This is the director's main tool against drifting away from the idea.
  - [ ] Read the draft pillars on this page
  - [ ] Edit, cut or add (3 to 5 in total)
  - [ ] Write them into DESIGN.md and this page
- **Add play logs to the server** [next] (C): The server writes down what happens (who fainted and why, what got stolen, how much food was left each day), so after a playtest we can see what really happened instead of guessing.
  - [ ] Log deaths and faints with the cause
  - [ ] Log thefts from stashes, gifts, hits and interrupted actions
  - [ ] Log food and water left on the island each world day
  - [ ] Write one CSV file per day
- **Prepare the first playtest** [next] (BC): Organise the first proper test with friends: a date, who comes, what we want to learn, and a short form to fill in afterwards.
  - [ ] Pick a date and invite 4 to 6 friends
  - [ ] Draft the 5-question form
  - [ ] Make it a Google Form
  - [ ] Set up a Discord voice channel
  - [ ] Write the 1 or 2 things this test must answer
- **Session 1: fast test at x60 (45 minutes)** [next] (BF): Everyone plays together for 45 minutes with time sped up 60 times, so a whole island day passes in under half an hour. It checks whether the game makes sense and is fun moment to moment.
  - [ ] Brief for 2 minutes: controls only
  - [ ] Play
  - [ ] Note every confused, funny or quiet moment with the time
  - [ ] Fill in the form
- **Session 2: long run at x10 or x1 (a few days)** [next] (BF): A fresh island that runs for several days while friends drop in whenever they like. It tests the real game: coming back to news, trust, theft and running out of food.
  - [ ] Start a fresh island and tell friends to drop in whenever
  - [ ] Play over the days
  - [ ] Note who comes back without a reminder
  - [ ] Form at the end
- **Review and decide** [next] (BC): Turn the notes, forms and logs into decisions: what to fix, what to tune, what to cut and what to keep for later.
  - [ ] Summarise logs and forms into one page
  - [ ] Sort each issue: fix, tune, cut or park
  - [ ] Record decisions in the decision log
  - [ ] Fix the top 3 issues and retune numbers
  - [ ] Quick replay to check the fixes

### M3 Social survival

Goal: Alliances, theft and betrayal are readable and meaningful, and nobody feels cheated by a rule.

Gate: In a playtest, at least one alliance forms and one theft or betrayal happens that players talk about afterwards; Players can tell what others are doing from a distance; No one quits because a rule felt unfair

- **Make timed actions readable to others** [later] (BC): When someone is picking coconuts or searching the wreck, others should be able to see and hear what they are doing from a distance, so they can decide whether to help, wait or attack.
  - [ ] Show an icon of the action above the player (picking, searching, drinking)
  - [ ] Play a short sound others can hear nearby
  - [ ] Check you can read it from across the screen
- **Simple combat, version 2** [later] (BC): Fighting stays simple but fair: a short wait between hits so button-mashing doesn't win, visible health, and clear rules for what happens when someone faints.
  - [ ] Attack cooldown so spam doesn't win
  - [ ] Show health on hit
  - [ ] Decide: can someone take items from a fainted player?
  - [ ] Apply the faint rules and tune damage
  - [ ] Fight test: 2 v 1 and 1 v 1
- **Stash news** [later] (C): When you wake up you see what was taken from your stash while you were away. Theft becomes a story and a reason to come back, not a silent loss.
  - [ ] When you wake, show what was taken from your stash while you slept
  - [ ] Mark whose stash it is when you stand next to it
- **Give items to another player** [later] (C): A short action to hand an item to someone next to you, so trading and sharing are real choices.
  - [ ] Short timed give action to a player next to you
  - [ ] Both see a message
- **Watch alliances first, then decide on tools** [later] (BF): Don't build an "alliance system" yet. See how friends team up on their own, then add only the smallest helper they actually need.
  - [ ] Don't build an alliance system yet: watch what players do
  - [ ] If needed, pick the smallest helper (for example shared stash permission)
- **Chat polish** [later] (C): Show how far your voice carries before you type, and keep a short log of what you heard, so you don't miss things.
  - [ ] Show the hearing range when typing
  - [ ] Small log of what you heard
- **Basic admin and anti-grief** [later] (C): Tools to remove a troublemaker, and a few seconds of safety right after waking, so nobody is hit before they can react.
  - [ ] Kick and ban from the server console
  - [ ] A few seconds of protection after waking or respawning
- **Social playtest** [later] (BF): A long run focused on alliances, theft and betrayal.
  - [ ] Long run with 5 or more players
  - [ ] Review and decide as in M2

### M4 Skills and discovery

Goal: Knowledge becomes something people trade, teach, hide and lose.

Gate: A skill spreads from its discoverer to at least 2 others by teaching or watching; Players say knowing a skill changed their choices; Skills still fade if not used, and that feels fair

- **Skill rules on paper** [later] (BC): Write the skill rules before coding them: which skills exist, how levels work, how fast watching and teaching help, and how fast unused skills fade.
  - [ ] Pick the first 3 skills (fishing, fruit gathering, hunting)
  - [ ] Write levels, progress bar, watching (~5% per action), teaching (~25% per session, up to own level minus 1), fading
  - [ ] Put every number in tune.gd
- **Fishing, end to end** [later] (C): Build the first skill completely, from finding it to catching fish, before starting any other skill. It proves the whole skill system works.
  - [ ] Fishing spots on the shore
  - [ ] Timed fishing action with chance by level
  - [ ] Fish item that spoils fast
  - [ ] First catch discovers the skill
- **Watching and teaching** [later] (C): People learn by standing near someone using a skill (slow) or by a timed teaching session together (faster, but both are exposed while doing it).
  - [ ] Progress from watching someone nearby
  - [ ] Teaching as a timed action for both players, interruptible
- **Skill fading** [later] (C): Skills slowly drop if you don't use them, so no one keeps everything forever and the strongest group can't lock in an advantage.
  - [ ] Progress drops slowly when a skill is not used
- **Skills panel** [later] (C): A simple screen showing what you know and how close you are to the next level.
  - [ ] Simple panel with each known skill, level and bar
- **Fruit gathering and hunting** [later] (C): Reuse the fishing system for two more skills, so different players become useful to each other.
  - [ ] Reuse the system for 2 more skills
- **Skills playtest** [later] (BF): A long run to see if knowledge really spreads and changes how people act.
  - [ ] Long run
  - [ ] Review and decide

### M5 Living island

Goal: The island changes over days and every core system is in and connected. Placeholder art is fine.

Gate: Every core system exists: needs, stash, combat, chat, skills, seasons, live tech, joining late; A full week at x1 with friends finishes with no game-breaking bug; From here on, new features need a reason and a cut elsewhere

- **Seasons** [later] (BC): Food supply changes over time: plenty after the crash, normal later, and short harsh periods that are announced before they hit.
  - [ ] Bounty, Normal and Harsh supply levels as dials
  - [ ] Announce season changes in game
  - [ ] Pick the Normal level (70-80% or 80-90%) from playtests
- **Admin console** [later] (C): Commands you can type into the server while it runs: speed up time, give items, make announcements, kick players, unlock tech and reset the island.
  - [ ] Commands: time speed, spawn item, announce, kick, unlock tech, reset
- **Live tech drops** [later] (BC): Your idea: you unlock new tech like fish traps or a water mill while the game is running, and players discover it in the moment.
  - [ ] Unlock tech while the game runs from the console
  - [ ] First tech: fish trap (build, passive catch, can be robbed)
  - [ ] Second tech: water mill or rain catcher
  - [ ] Plan when to drop each one
- **Late joiner catch-up** [later] (C): A friend who joins on day 5 gets a small crate of supplies, so they aren't hopeless next to people who have been there from the start.
  - [ ] Supply crate near a new player who joins after day N
- **How a world ends** [later] (BC): Every island needs an ending (a rescue plane, the last survivor, or a set number of days), then a summary screen and a fresh island. Endings make a run feel like a story.
  - [ ] Choose: rescue plane, last survivor, or fixed season length
  - [ ] End screen with the story of the island, then a fresh island
- **Day and night (light only)** [later] (C): Nights get darker and you see less, which makes them tenser. It changes only the lighting at first.
  - [ ] Darker nights with smaller view range
- **Anti-snowball check** [later] (BC): Use the logs to check whether one group ends up holding everything. If it does, tune the rules that are meant to stop it.
  - [ ] From logs, measure how much the biggest group holds
  - [ ] Tune group food needs and spot depletion if one group dominates
- **Alpha week** [later] (BF): The first full week with every system in. The art is still placeholder. It checks that everything works together over real time.
  - [ ] One week at x1
  - [ ] Review and decide

### M6 Look and sound

Goal: The game looks and sounds like the intended mood: grounded, slightly faded, detailed, never cute.

Gate: One corner of the island (wreck, beach, forest edge) at final quality; In a blind compare, friends prefer the new screenshot over v1; Runs smoothly on the weakest friend's PC

- **Art bible** [later] (BCA): A one-page style guide so every piece of art matches: reference pictures, a fixed palette, tile size, camera angle and shading rules, all built on your feedback (faded colours, detailed, not cute).
  - [ ] Collect 15 to 20 reference images
  - [ ] Draft palette, tile size (16 or 32 px), camera angle, light direction, character size
  - [ ] Approve
- **Art pipeline test** [later] (CA): Make sure one tile can go from the drawing tool into Godot cleanly before any real art is made.
  - [ ] Pick a pixel tool (Aseprite, or free LibreSprite)
  - [ ] Import one test tile into a Godot TileMap
- **Ground tiles** [later] (AO): The island's ground: sand, grass, darker grass under trees, rock and water, with smooth edges between them.
  - [ ] Sand, grass, dark grass under canopy, rock, shallow and deep water
  - [ ] Edges between them
- **Props** [later] (AO): Trees, wreck parts, the spring, stashes and crates in the new style.
  - [ ] Palms, jungle trees, wreck parts, spring, stash, crate
- **Characters** [later] (AO): The survivors: walking in 4 directions, standing, working, fainted and sleeping, with colour variants so players are easy to tell apart.
  - [ ] Walk in 4 directions, idle, action, faint, sleep
  - [ ] Colour variants so players are easy to tell apart
- **Item icons and HUD** [later] (AC): Icons for every item, plus the bars, hand slots and menus redrawn in the new style.
  - [ ] Icons for every item
  - [ ] Bars, hand slots, action bar, bubbles, menu in the new style
- **Sound** [later] (CA): Waves, jungle, footsteps, action sounds and hits from free packs, quieter the further away they are.
  - [ ] Waves and jungle loop, footsteps, action sounds, hits, UI clicks from CC0 packs
  - [ ] Wire them in with distance falloff
- **Build the slice and compare** [later] (BF): Make one corner of the island look and sound finished, then show friends it next to v1 without saying which is new. If they prefer the new one, the style works.
  - [ ] Assemble the one corner
  - [ ] Blind compare against v1
  - [ ] Decide: go to full art pass, or adjust the bible
- **Full art pass** [later] (ACO): Apply the approved style to the whole island.
  - [ ] Apply the style to the whole island

### M7 The long season

Goal: Stable and clear for someone who wasn't there when it was made. No new features.

Gate: A 2-week run with 6 to 10 players and no data loss; A new player understands what to do within 3 minutes without Biscu; No known crash; The game has its new name

- **Feature lock** [later] (B): From here on no new features, only fixes and tuning, so the game can become stable.
  - [ ] Freeze the feature list; only fixes and tuning from now
- **First-minute hints** [later] (C): Short tips the first time something happens (getting hungry, seeing a stash, being hit), so new players learn without you explaining.
  - [ ] Short hints the first time you get hungry, see a stash, get hit
- **Settings menu** [later] (C): Volume, window mode and key changes: things players expect in any real game.
  - [ ] Volume, window mode, key rebinding
- **Rename the game** [later] (BC): "Monkey Island" belongs to LucasArts/Disney, so the game needs its own name before anything goes public.
  - [ ] Make a shortlist of names
  - [ ] Check each on Steam, itch.io and trademark search
  - [ ] Pick one
  - [ ] Logo and title screen
- **Credits and licences** [later] (C): A credits screen with the Godot licence notice and credits for any free assets used. Free packs often require this.
  - [ ] Credits screen with Godot MIT notice and asset credits
- **Bug bash and balance pass** [later] (BCF): A last two-week run to find every crash and tune the final numbers.
  - [ ] Two-week run
  - [ ] Fix every crash and data loss bug
  - [ ] Final balance from logs

### M8 Launch

Goal: Share the game beyond the first group of friends.

Gate: itch.io page live (private or public, Biscu's choice); Server always on; A place for feedback (Discord)

- **itch.io page** [later] (BC): A page where people download the game, private (only people with the link) at first.
  - [ ] Write the description
  - [ ] Take screenshots and a short GIF
  - [ ] Create the page, private at first
- **Go public or not** [later] (B): Decide whether to open the game to strangers or keep it for friends.
  - [ ] Decide after friends' feedback
- **Steam (later, optional)** [later] (BC): Steam reaches far more players but costs a $100 fee and takes 30% of sales.
  - [ ] Pay the $100 Steam Direct fee
  - [ ] Steamworks setup and store page checklist (Valve takes 30%)
  - [ ] Store page live well before release
- **After launch: live island** [later] (BC): Keep the island alive with new tech, seasons and fixes, and tell players what changed.
  - [ ] Plan tech drops and seasons
  - [ ] Patch notes for every update

## Decision log

- Early Dec | Game idea: plane-crash survivors on an island, scarce food and water, alliances and stealing | Biscu's concept; players loved spending limited resources in Tank Turn Tactics
- Early Dec | Hybrid pacing: persistent world, needs tick over hours, live movement | Must feel like a proper game, not a text RPG
- Early Dec | 2D top-down, Godot 4 with GDScript, server-authoritative | Small team, free engine, fair multiplayer
- Early Dec | PC first with WASD, touch-friendly later | Player comfort first
- Early Dec | Audience: Biscu and friends for now | Test small, invite-only
- Early Dec | Text proximity chat bubbles, no voice | Simple, and fits rumours and secrets
- Early Dec | Sleeping bodies protected; stashes never safe | Offline players don't die, but nothing is safe
- Early Dec | Skills by levels; basic skills open to all, specialised ones gated; teaching is a timed action | Knowledge as a resource
- Early Dec | Fast test mode: one time-scale dial | Test hours of play in minutes
- 5 Dec | Exactly 2 plain hand slots, no stacking, rest in stashes | Keep it as simple as possible
- 6 Dec | Godot 4.7.2 installed, project at D:\Monkey Island | Start building
- 6 Dec | v1 built and playable | Playable from day one
- 13 Dec | Real multiplayer: press Play, same world (not IP Host/Join or Tailscale) | Biscu wants friends to just play
- 13 Dec | Server will run on Oracle Always Free; playit.gg dropped; no server setup right now | Free, always on, keeps the Godot server as it is
- 13 Dec | Stay with Godot, not Unity | Already working; no reason to switch
- 14 Dec | Server live 24/7 on Oracle Always Free (VM.Standard.E2.1.Micro, Frankfurt); game auto-connects on Play (PR 2) | Ampere A1 was out of capacity; the small free machine is enough for now
- 14 Dec | Work moves to game mechanics | Server is online, so the game itself is next
- 13 Dec | Art direction: less cartoonish, slightly faded colours, more detail, not cute (act later) | v1 art was only a test
- 13 Dec | Rename before any public release | "Monkey Island" is a LucasArts/Disney trademark

- [Personal map trial](personal-map.md) — finer hand-drawn directions for Fellowship while navigation still depends on memory. Test 512 × 320, local zoom and an authorised palette at the original ink cost per area.

## Open questions

- Can players walk through props? | Yes, no collisions | M3
- How many stashes per player? | One each, 6 items | M3
- Do sleeping players get hungry? | No | M2
- What happens when you faint? | Drop what you hold, wake at the wreck with half food and water | M2
- Can you take items from a fainted player? | Not decided | M3
- Do cans and bottles spoil? | No, only coconuts (3 world days) | M2
- Do sleeping players count towards daily supply? | No | M2
- Does hunger drain while the server is off? | Not decided | M1
- Normal season supply level? | 0.85 in v1 (70-80% vs 80-90% discussed) | M5
- How does a world end? | Not decided | M5
- Tile size for real art? | Not decided (16 or 32 px) | M6

## Risks (risk | likelihood | impact | early sign | answer)

- Building too long without playtests (the trap of building too long without playing) | H | H | A month with no friend session | A playtest at every gate; weekly rhythm; this page
- Feature creep, drifting from the idea | H | H | Tasks that don't name a pillar | Feature questions in Working rules; parking lot
- Too few friends play at the same time | M | H | Fewer than 3 players online on a test day | Schedule sessions; long runs that allow drop-in play; keep it fun with 3
- Friends stop coming back | M | H | Return rate falls under half | Stash news on waking; return nudges; fix top complaints first
- Oracle free machine reclaimed when idle | M | H | "Out of capacity" when creating it; idle notice emails | Decide on Pay As You Go with a €1 budget alert; nightly backups; the PC can run the server in an emergency
- Losing the island save | L | H | Corrupt or missing save | 10 rotated saves; nightly off-machine backup
- One alliance dominates | M | M | Biggest group holds most of the food | Group needs, depleting spots, skill fading, measured in logs
- Griefing or theft that feels unfair | M | M | A player quits angry | Stash news, protection after waking, admin kick
- Networking lag spoils movement | M | M | Complaints about rubber-banding | Prediction and interpolation in M1; fake-lag testing
- Art takes over the schedule | M | M | Weeks on sprites before gameplay is proven | Art only from M6 except the art bible; free packs first
- Trademark trouble with the name | H | H | Any public page using the name | Rename in M7, before anything public
- Solo burnout | M | H | Weeks with no progress or joy | Small weekly goals; celebrate passed gates; cut scope rather than push

## Skills list

- Game direction and design | All | Leads | Drafts options, writes docs | Friends' feedback
- GDScript gameplay code | M0 to M7 | Tests and reviews | Writes most of it | —
- Multiplayer networking | M1, then ongoing | Tests with friends | Writes it | —
- Server setup (Oracle, Linux) | M1 | Account and console clicks | Writes guides, commands and scripts | Oracle Always Free
- Balancing numbers | M2 to M7 | Decides | Reads logs, suggests | Friends play
- Playtest running and community | M2 onward | Leads | Forms and summaries | Friends
- UI and UX | M3 to M7 | Judges feel | Builds it | —
- Pixel art and tiles | M6 | Picks the style, approves | Pipeline, palette checks, simple placeholders | Aseprite or LibreSprite, free packs, or a paid pixel artist
- Character animation | M6 | Approves | Wires into Godot | Free packs or a paid artist
- Sound effects and ambience | M6 | Approves | Wires in, distance falloff | CC0 packs (Kenney, Freesound CC0)
- Music | Optional | Chooses | — | CC0 music or a composer
- Writing (names, hints, story) | M5 to M7 | Leads tone | Drafts | —
- QA and bug finding | Every gate | Runs sessions | Self-tests, fixes | Friends
- Naming, store pages, legal basics | M7 to M8 | Decides | Checks names, drafts pages and credits | —