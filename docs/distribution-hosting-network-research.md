# Beyond the Reef — Distribution, hosting and multiplayer networking

**Internal project:** Monkey Island  
**Research date:** 2026-12-24; consolidated 2026-12-26  
**Status:** Research and proposed workstreams; not an implementation approval.

## 1. Executive summary

Biscu wants to stop manually sending updated Windows game builds to every tester and improve multiplayer responsiveness without unnecessary monthly hosting costs.

Three independent workstreams were identified:

1. **Distribution:** investigate private itch.io distribution with automatic updates; consider Steam when the game approaches public release.
2. **Infrastructure:** investigate upgrading the current Oracle E2 Micro to an Always Free Ampere A1 Flex instance, subject to availability and current free-tier conditions.
3. **Networking:** instrument the game, diagnose input lag, and investigate local movement prediction, server reconciliation and remote entity interpolation.

The hosting and networking proposals are hypotheses to validate, not measured improvements. No server migration or deployment was authorized or performed in this research chat.

### Project source of truth

Read the latest GitHub main versions before acting:

- [Project README](https://github.com/Biscu404/monkey-island/blob/main/docs/README.md)
- [Working rules](https://github.com/Biscu404/monkey-island/blob/main/docs/working-rules.md)
- [Playbook](https://github.com/Biscu404/monkey-island/blob/main/docs/playbook.md), especially sections 3, 7 and 8
- [Hosting](https://github.com/Biscu404/monkey-island/blob/main/docs/hosting.md)
- [Server documentation](https://github.com/Biscu404/monkey-island/blob/main/server/README.md)
- [Game document](https://github.com/Biscu404/monkey-island/blob/main/docs/game-doc.md)
- [Decisions](https://github.com/Biscu404/monkey-island/blob/main/docs/decisions.md)

The project is a persistent, server-authoritative, 2D survival game made with Godot 4.8. The player experience goals are Fellowship and Challenge under scarcity. Distribution should lower the friction of joining playtests; networking improvements should make actions feel responsive and fair.

## 2. Distribution and automatic updates

### Steam / Steam Playtest

SteamPipe distributes builds and incremental binary patches. A developer uploads a build, tests it on an appropriate branch, and promotes an approved build to the default branch. The Steam client manages updates for installed copies subject to user download settings. Experimental branches can remain separate from the approved version.

Steam Playtest is designed for external tests without requiring a public release or Early Access sales. It uses a separate associated app ID, allows controlled access and can be marked playable/not playable. Valve may approve Playtest key requests on a case-by-case basis; keys can support testing before a public store page is live.

Costs and tradeoffs:

- Steam Direct: US$100 per new game app, with applicable taxes and formal developer onboarding. The fee is recoupable after US$1,000 adjusted gross revenue, under Valve's rules; it is not generally refundable.
- Steam Playtest is an additional feature without a separate Playtest fee.
- Developer onboarding involves agreements, identity, bank and tax information. Public release has additional review and timing requirements.
- Strong long-term distribution infrastructure, but unnecessary setup and expense if the immediate goal is simply alpha updates for friends.

Sources opened during research:

- [Steam Direct fee](https://partner.steamgames.com/doc/gettingstarted/appfee)
- [Testing on Steam](https://partner.steamgames.com/doc/store/testing)
- [Steam Playtest](https://partner.steamgames.com/doc/features/playtest)
- [Updating a game build](https://partner.steamgames.com/doc/sdk/updating)
- [SteamPipe uploading](https://partner.steamgames.com/doc/sdk/uploading)
- [Steam download and update settings](https://help.steampowered.com/en/faqs/view/71AB-698D-57EB-178C)
- [Steam onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding)

### itch.io — preferred alpha candidate

itch.io provides free project pages and file hosting. Its access controls can support restricted playtesting. The desktop itch app checks for updates at startup and periodically (the documentation said every 30 minutes at the time of research). When a single appropriate build is available, the app can install updates automatically. The Butler upload tool supports incremental patches, reducing repeat download sizes relative to whole-file redistribution. Browser-only manual downloads do not receive the same automatic application updates.

Advantages: no platform listing fee, low development effort, existing update/patch infrastructure and access controls. Tradeoffs: players need the itch desktop application for automatic updates, and uploader configuration and restrictions must be verified before use. Account/publisher eligibility requirements apply, including legal parental/guardian consent where applicable. Publishing and access must be handled only through an authorized publisher and in compliance with platform terms.

The page should remain restricted to authorized testers rather than constitute a public release. The user identified itch.io as the preferred direction and requested access through ChatGPT's internal browser. The itch.io sign-in page was opened and browser control was handed over for manual login/security verification; successful authentication and project creation were not verified in this chat. No password should be shared in chat.

Sources:

- [Limited releases and playtests](https://itch.io/docs/creators/limited-releases)
- [How itch app updates work](https://itch.io/docs/itch/integrating/updates.html)
- [Creator FAQ](https://itch.io/docs/creators/faq)
- [Terms of service and publisher eligibility](https://itch.io/docs/legal/terms)

### Custom launcher

An original update launcher is another possible future solution. It could provide branded presentation, changelogs, release channels and server selection. However, the project would have to own updater implementation, secure download verification, interruption handling, recovery, rollback and ongoing maintenance. It is not recommended as the first alpha distribution solution.

### Comparison

| Feature | Steam | itch.io | Custom launcher |
|---|---|---|---|
| Platform entry cost | $100 per game app, plus applicable taxes | Free | Potentially free; development effort |
| Automatic updates | Yes, Steam client | Yes, itch app | Requires development |
| Private testing | Yes | Yes | Requires design and access controls |
| Incremental patches | Yes | Yes, Butler | Requires development |
| Development effort | Moderate | Low | High |
| Current alpha fit | Good | Preferred hypothesis | Probably unnecessary |
| Eventual public release fit | Strong | Good | Depends on project needs |

### Proposed release flow

Development → local verification → Biscu's playtest and approval → prepare approved Windows build → verify client/server compatibility → authorized distribution → testers receive updates.

Do not automatically promote every development commit. Keep experimental and approved builds separate if useful. Never replace the public download or sole local executable without approval. Preserve player identities and local settings across updates. Check the actual platform and export format before relying on patching or rollback.

## 3. Dedicated multiplayer hosting

Distribution and game hosting are separate systems. Steam/itch.io deliver the game client. A dedicated Godot server continues to own the persistent island, player state, world time and saved progress. Steam offers game-server APIs, not automatic free dedicated machine hosting. See [Steam Game Servers](https://partner.steamgames.com/doc/features/multiplayer/game_servers).

### Documented baseline as of the research date

According to `docs/hosting.md` and `server/README.md`, the live server was Oracle Cloud Always Free, Frankfurt, Ubuntu 24.04, shape VM.Standard.E2.1.Micro. It runs the headless Godot project and exposes the multiplayer UDP service. The documented host saves the island periodically and runs as a system service.

Oracle's official free-tier documentation listed the E2 Micro shape with 1/8 OCPU baseline (additional CPU resources may be available), 1 GB RAM and internet bandwidth up to 50 Mbps. This makes resource pressure worth investigating as more systems and players are added, but published hardware specifications alone do not prove a bottleneck.

### Candidates and historical advertised prices

| Candidate | Monthly cost | Advertised CPU | RAM | Notes |
|---|---:|---|---:|---|
| Oracle E2.1.Micro (baseline) | €0 | 1/8 OCPU with burst capability | 1 GB | Frankfurt; existing architecture |
| Oracle Ampere A1 Flex | €0 within allowance | Up to 2 OCPUs total | Up to 12 GB | ARM64; free-tier availability subject to capacity |
| OVHcloud VPS-1 | From €4.53 | 2 vCores | 4 GB | German advertised price incl. German VAT; 40 GB NVMe; weekly backup |
| NAV.ro Bronze | Approximately €5 | 2 vCPUs | 2 GB | Romanian infrastructure; 40 GB NVMe; IPv4 included |
| Hetzner CX23 | Approximately €6 | 2 vCPUs | 4 GB | 40 GB NVMe; Germany candidate; verify region, IPv4, availability and tax |

These are advertised figures from December 2026 research, not quotations or performance benchmarks. CPU units are not directly comparable between providers. Recheck current prices, tax, availability and charges before any commitment. Google Cloud's documented free e2-micro VM regions were in the US, making it a less compelling baseline for European testers.

Oracle Ampere A1 is the preferred free investigation: at the time of research the official allowance was 1,500 OCPU-hours and 9,000 GB-hours per month, equivalent to approximately 2 OCPUs and 12 GB RAM for an always-on VM, rather than older figures seen in historical discussions. Oracle may reclaim idle Always Free instances and free capacity can be unavailable in the tenancy's home region. Confirm current conditions and any charges; do not make unsupported promises about availability or reclaim protection.

Sources:

- [Oracle Always Free resource specifications](https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier_topic-Always_Free_Resources.htm)
- [OVHcloud Germany VPS](https://www.ovhcloud.com/de/vps/vps-deutschland/)
- [NAV.ro VPS](https://www.nav.ro/vps-hosting)
- [Hetzner price adjustments June 2026](https://www.hetzner.com/pressroom/standardization-and-price-adjustment-of-our-server-products/)
- [Hetzner CX23 price snapshot, secondary source](https://compute.info/seller/hetzner/cx23/)
- [Google Cloud Free Tier](https://docs.cloud.google.com/free/docs/free-cloud-features)

### Migration considerations

- Verify ARM64 Godot headless export and dependencies; inspect the existing setup/deployment scripts.
- Preserve world saves, configuration, administrative data and player identity data.
- Compare the same game build and world workload on each candidate. Measure CPU utilization/contention, memory, server frame time, snapshot consistency, network latency, jitter and packet loss.
- Keep the existing server available until the candidate is verified. Plan backups, recovery and rollback.
- The usual client connection experience should remain press-Play into the same persistent world.
- Do not create billable resources, delete the existing machine or redeploy without explicit approval.

## 4. Network investigation and optimization

### Preliminary source inspection

The December 24 GitHub main inspection identified:

- [scripts/tune.gd](https://github.com/Biscu404/monkey-island/blob/main/scripts/tune.gd): `SNAPSHOT_HZ := 20.0` (nominal 50 ms snapshot spacing); `PROTOCOL := 31` in the inspected code.
- [scripts/world.gd](https://github.com/Biscu404/monkey-island/blob/main/scripts/world.gd): the client sends movement direction/aim using `srv_input.rpc_id(1, ...)`, including changes and timed refreshes; server input RPC validation limits movement direction.
- Rendering smooths displayed positions toward authoritative snapshot positions using interpolation-like exponential smoothing (`lerp`). The inspected path treats the local player through that displayed-position loop alongside other players.
- No full local movement prediction and reconciliation was apparent in the inspected movement path. This is a preliminary source-based finding, not a complete code audit or proof of the live server's exact behavior.
- The hosting documentation reported protocol 12 on the live server. That differed from the inspected main client protocol 31. Recheck both before distributing or deploying any current build; neither figure should be assumed current indefinitely.

### Potential sources of lag

| Cause | Possible symptom | How to investigate |
|---|---|---|
| Network round-trip latency | Own movement/actions start late | Measure in-game RTT and compare tester regions |
| Jitter | Variable responsiveness or remote stutter | Record latency and snapshot arrival intervals |
| Packet loss | Missed input, delayed corrections | Measure peer loss and sequence gaps where available |
| Server CPU or tick pressure | Multiple players experience slow or irregular state updates | Profile server simulation frame time and actual snapshot interval |
| No local prediction | Locally controlled movement waits for server response | Compare offline, local and remote play; inspect movement path |
| Excessive smoothing | Sluggish starts, stops and turn response | Measure input-to-motion and correction behavior |
| Client rendering issues | Choppy movement even offline | Measure FPS and frame-time distribution |
| Bandwidth/RPC behavior | Congestion or delayed snapshots | Measure traffic by message type and inspect reliable/unreliable channels |

### Established approach: server-authoritative prediction and interpolation

The project playbook already endorses the server as the sole authority. Gabriel Gambetta's multiplayer networking series describes the established approach:

1. **Client-side prediction:** apply local movement feedback immediately while transmitting inputs to the server.
2. **Server reconciliation:** use server-confirmed state and input acknowledgements to correct/replay outstanding local inputs. Correction must preserve valid collision and movement behavior and avoid unnecessary visible jumps.
3. **Entity interpolation:** render remote players between known authoritative states using a suitable buffer. Remote interpolation may introduce deliberate delay for smoothness; it should not be confused with local player prediction.
4. **Traffic and simulation profiling:** establish actual bottlenecks before increasing snapshot rates or changing reliability policies.

Without prediction, input feedback can include the network round trip, snapshot scheduling, processing and rendering/smoothing delays. A more expensive server cannot automatically remove this architecture-level delay. Conversely, prediction cannot remove the underlying network latency or guarantee immediate authoritative interactions.

Sources:

- [Client-server game architecture](https://www.gabrielgambetta.com/client-server-game-architecture.html)
- [Client-side prediction and server reconciliation](https://www.gabrielgambetta.com/client-side-prediction-server-reconciliation.html)
- [Entity interpolation](https://www.gabrielgambetta.com/entity-interpolation.html)
- [Godot high-level multiplayer](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html)
- [Godot dedicated server export](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_dedicated_servers.html)

### Diagnostics and benchmark plan

Investigate a developer/admin-only diagnostic view with low overhead. Determine what Godot and ENet expose directly and what needs custom instrumentation:

- RTT, jitter and packet loss.
- Client FPS and frame time (including spikes).
- Server simulation frame time and actual snapshot frequency.
- Snapshot arrival intervals, sequence gaps and message traffic.
- CPU/RAM consumption under representative world workloads.
- Input-to-visible-motion time and position correction frequency/magnitude.

Test offline/local multiplayer and remote dedicated-server play; repeat under controlled emulated latency, jitter and loss. Compare movement starts, stops, rapid direction changes, walking/running around obstacles, combat/interactions and reconnects. Increase player counts and world complexity stepwise; include animals, resources and bots where applicable. Record test build, server configuration, scenario and results. Any numerical thresholds selected for experiments are test dials until sourced or validated.

## 5. Prioritized roadmap

| Priority | Work | Indicative additional cost |
|---|---|---|
| 1 | Private automatic distribution research and approved workflow | €0 platform fee |
| 2 | Network/server/client diagnostics and baseline measurements | €0 additional hosting assumed |
| 3 | Oracle Ampere A1 feasibility and migration plan | €0 if available within free tier |
| 4 | Test local prediction, then reconciliation/interpolation as justified | Development effort |
| 5 | Controlled comparison with inexpensive European/Romanian VPS if needed | Roughly €5–6/month advertised |
| 6 | Evaluate Steam distribution nearer public release | $100 per game app + taxes |

These are recommendations, not approvals. Research tasks can be independent, but diagnostics should precede claims that a host or network change fixed lag. Do not mix multiple network changes into a single unmeasurable experiment.

## 6. Open decisions

- Where are the testers located (Romania, elsewhere in Europe or worldwide)?
- Is the reported lag own-character input delay, remote-character stutter/teleport, or both?
- Does the same delay occur locally/offline?
- Which client/server version actually runs during each test?
- Is an eligible Ampere A1 instance available in Frankfurt, and does it run the current Godot version correctly?
- What is the preferred private test distribution policy and approved release channel?
- What measurable improvement and regression checks will justify any networking change?

## 7. Handoff prompts for three separate chats

Each is a standalone planning prompt. Read fresh sources and current project docs before action. The planning/approval process remains mandatory.

### Prompt 1 — Private distribution and automatic updates

```text
# Monkey Island / Beyond the Reef — Private Game Distribution & Automatic Updates

Goal: eliminate manually sending builds to every playtester. Support Fellowship by making playtests easy to join.

Before work, read the latest GitHub main docs/README.md, docs/working-rules.md, docs/playbook.md, docs/hosting.md and server/README.md. Follow all project rules.

Research official itch.io documentation for restricted visibility, private testing, application auto-updates, Butler/incremental patches, versioning and rollback. Ensure publisher eligibility and authorized account handling are respected; never request passwords in chat. Inspect the existing Windows export/build process. Propose a simple release flow: development, checks, Biscu approval, approved Windows build, version/changelog, compatibility check, distribution and automatic updates. Investigate separate experimental/approved channels and preservation of local settings and player identity data. Explain responsibilities and opportunities for later automation.

Constraints: free distribution is preferred; no public release; no source code, credentials or private developer files in distribution packages; preserve the sole executable policy; never publish unapproved builds; no server redeploy without approval. The project is internally called Monkey Island; Beyond the Reef is the later working title and must be reconfirmed before publication.

Sources: https://itch.io/docs/creators/limited-releases ; https://itch.io/docs/itch/integrating/updates.html ; https://itch.io/docs/creators/faq ; https://itch.io/docs/legal/terms

Deliver: recommended architecture, release workflow, required decisions/configuration, risks/solutions, verification checklist and complete implementation prompt for approval. Remain in planning; no publication or implementation before approval.
```

### Prompt 2 — Oracle Ampere A1 investigation

```text
# Monkey Island — Server Infrastructure 01: Oracle Ampere A1

Goal: investigate better persistent multiplayer server capacity and reliability while targeting zero monthly hosting costs. Support Fellowship and Challenge through reliable, responsive gameplay.

Read current GitHub main docs/README.md, docs/working-rules.md, docs/playbook.md, docs/hosting.md, docs/roadmap.md and server/README.md. Inspect server setup and deployment scripts. The documented baseline was Oracle Frankfurt E2.1.Micro, Ubuntu 24.04, headless Godot, 1 GB RAM and limited baseline CPU. Verify current state.

1. Verify current official Oracle A1 Always Free allowances, CPU/RAM, home-region capacity, ARM64 compatibility, storage/networking/public IP, idle reclamation, possible charges and account requirements. Do not assume older limits are current.
2. Investigate ARM64 compatibility of Godot, exports, setup/deployment scripts, dependencies, service configuration, UDP, world saves, player/administrative data and client/server protocol.
3. Design a controlled E2-versus-A1 comparison: CPU contention, RAM, simulation timing, snapshots, RTT, jitter, loss, player count, animals/resources/bots. Distinguish compute improvements from network latency improvements.
4. Present retain-current, migrate-to-A1, and inexpensive European VPS options. Prepare preservation, migration, backup and rollback plans.

Constraints: no billable resources, deletion, migration or live redeploy without explicit approval. Preserve the island, avoid unnecessary architectural rewrites, protect credentials and do not claim unmeasured performance gains.

Official starting source: https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier_topic-Always_Free_Resources.htm

Deliver verified specifications, comparisons, compatibility assessment, benchmarks, risks, migration/rollback plans, recommendation and complete implementation prompt. Research/planning only.
```

### Prompt 3 — Network Foundation 01

```text
# Monkey Island — Network Foundation 01: Responsiveness and Multiplayer Performance

Goal: investigate and reduce input lag, movement delays, stutter and synchronization issues while retaining the server-authoritative architecture. Support Fellowship and Challenge.

Read current GitHub main docs/README.md, docs/working-rules.md, docs/playbook.md (especially section 8), docs/game-doc.md, docs/hosting.md, docs/decisions.md and server/README.md. Inspect scripts/world.gd, scripts/tune.gd and all networking, movement, snapshots, smoothing, server simulation and protocol handling. Preliminary December 24 inspection found nominal 20 Hz snapshots and no apparent full local prediction in the movement path. Independently verify latest code and live version; do not assume the provider causes the lag.

Phase 1: explain exact input transmission, server movement, authoritative positions, local/remote rendering, smoothing, RPC reliability, collisions and reconnects. Identify evidence-backed possible problems and distinguish hypotheses.

Phase 2: propose low-overhead admin/developer diagnostics: RTT, jitter, packet loss, FPS/frame time, server simulation frame time, actual snapshot rate/intervals, traffic, CPU/RAM and position corrections. Identify direct Godot/ENet metrics versus custom instrumentation.

Phase 3: research client prediction, server reconciliation, remote entity interpolation, input/snapshot traffic optimization and simulation performance. Use actual reputable references. Do not increase snapshot frequency blindly.

Phase 4: design repeatable offline/local/dedicated multiplayer tests, emulated latency/jitter/loss, increasing players, obstacles, rapid turns, running/stopping, combat/interactions and reconnects. Record baselines and compare changes separately. Mark test values as hypotheses or test parameters unless sourced.

Constraints: server remains authority for movement validity, collisions, inventory and combat; preserve existing game mechanics, speeds and artistic animation direction; avoid unnecessary rewrites; keep compatibility where possible and bump protocol when required; one improvement at a time; no live redeploy without approval.

Sources: https://www.gabrielgambetta.com/client-server-game-architecture.html ; https://www.gabrielgambetta.com/client-side-prediction-server-reconciliation.html ; https://www.gabrielgambetta.com/entity-interpolation.html ; https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html ; https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_dedicated_servers.html

Deliver: architecture audit, evidence-backed potential problems, diagnostic plan, 2–3 options per major problem, tradeoffs, prioritized roadmap, Pyramid review of open decisions, and full build prompt for the first improvement. Implementation requires separate approval. For any approved code change, run python tools/check.py and show PASS; ask before replacing the sole executable. Never redeploy the live server without approval.
```

## 8. Delivery and limitations

The project rules require approved prompts before builds, no server redeploy without permission, no public-download replacement without approval, and `python tools/check.py` PASS for code changes. Biscu tests only the sole `D:\Monkey Island\build\MonkeyIsland.exe`, which must not be overwritten without permission. This document is a research archive only; it does not change code, the executable, the distribution page or hosting configuration.

The research was based on published documentation and preliminary repository inspection, not live benchmarking. Hosting prices and free-tier allowances may have changed; reverify. The title Beyond the Reef came from the later project discussion; this chat originally used Monkey Island as the internal name.
