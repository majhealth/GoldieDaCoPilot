# GoldieDaCoPilot release schedule

[Category checklist](Delivery.md) · [Release process](Release-process.md) · [Video register](Video-review.md)

Targets use two-week sprints. Dates are forecasts, not publication approvals. Each release depends on the previous candidate passing its checks. A missed gate holds the build. Record delays explicitly instead of silently moving dates.

| Version | Target | Deliverable | Scope | Checked |
| --- | --- | --- | --- | --- |
| 0.2.0-beta.46 | 2027-01-14 | ZF map and standalone client | Released | 7/7 |
| 0.2.0-beta.47 | 2027-01-28 | Navigation and wall jump | Active | 3/5 |
| 0.2.0-beta.48 | 2027-02-11 | Encounters and rare detours | Frozen | 3/8 |
| 0.2.0-beta.49 | 2027-02-25 | Loot and merchant safety | Frozen | 4/8 |
| 0.2.0-beta.50 | 2027-03-11 | Complete loop and earnings | Frozen | 1/5 |
| 0.2.0-beta.51 | 2027-03-25 | Interface and upgrade checks | Frozen | 2/10 |
| 0.2.0-beta.52 | 2027-04-08 | Package and support readiness | Frozen | 0/3 |
| 0.2.0-beta.53 | 2027-04-22 | Farm browser and route versions | Planned | 7/18 |
| 0.2.0-beta.54 | 2027-05-06 | Travel and bag planning | Planned | 1/3 |
| 0.2.0-beta.55 | 2027-05-20 | Dire Maul and Maraudon evidence | Planned | 0/2 |
| 0.2.0-beta.56 | 2027-06-03 | Dire Maul North · Tribute | Planned | 0/2 |
| 0.2.0-beta.57 | 2027-06-17 | Dire Maul East · Lashers | Planned | 0/1 |
| 0.2.0-beta.58 | 2027-07-01 | Maraudon · Princess loop | Planned | 0/1 |
| 0.2.0-beta.59 | 2027-07-15 | Lower Blackrock Spire and sale options | Planned | 0/4 |
| 0.2.0-beta.60 | 2027-07-29 | LBRS · Targeted farming | Planned | 0/1 |
| 0.2.0-beta.61 | 2027-08-12 | Community submission pilot | Planned | 3/9 |
| 0.2.0-beta.62 | 2027-08-26 | Community comparisons and optional support | Planned | 2/5 |
| 0.2.0-beta.63 | 2027-09-09 | Remaining farm evidence and comparison | Planned | 0/3 |
| 0.2.0-beta.64 | 2027-09-23 | Playable farm coverage sign-off | Planned | 0/2 |
| 1.0 | After dungeon review | Curated dungeon farms and public release | Planned | 0/1 |
| 1.1 | After dungeon v1 | Open-world farm research | Planned | 0/1 |

**Current priority** · 0.2.0-beta.47

Already verified before scheduling · G002, G005, G023, G024, G025, G026, G027, G031, G035, G036, G038, G039, G040, G043, G044, G050, G051, G052, G057, G061, G090

## 0.2.0-beta.46 · ZF map and standalone client

Verify terrain, pins and fallback against the ZF reference. Check saved exclusions before approaching a vendor. Test without optional addons and after reload.

2027-01-01 · Internal development milestone. [Map areas](Rare-evidence.md#january-1-map-review), [live checks](Validation.md) and [route replay](Route-audit.md). No public package published. Full patrol paths are outside the map markers.

- **G006** · Checked · Verify native terrain, fallback sketch, pin placement, rare patrol areas, legibility, hover, keyboard dismissal, repeated clicks and both return paths in WoW.
- **G007** · Checked · Drive the highlighted path and live arrow from the same validated coordinates. Show direction, entrance, wall jump, detours and return path. The first overview is approximate.
- **G008** · Checked · Number only farm stops. Red circle and slash for skipped bosses, distinct optional rare markers. Keep all encounters inspectable. Never advance the guide for a skipped boss.
- **G010** · Checked · Test without any other addon installed. Use only native game data and Goldie for navigation, sightings, alerts, history, bag protections and tracking. Only auction quotes may use external addons.
- **G011** · Checked · Verify that older records and exclusions survive migration without re-enabling sale of uncertain items.
- **G028** · Checked · Verify route progress, exclusions and third-party behavior across a reload inside a solo run.
- **G087** · Checked · Verify that the same numbered route appears on the dungeon card detail, preview and live guide. Confirm the planned objective list excludes skipped bosses even though their pins remain inspectable. Test optional detours without changing the baseline path.

## 0.2.0-beta.47 · Navigation and wall jump

Follow the nine stages. Compare a missed jump with a successful replay after reload. Recheck map alignment.

- **G009** · Checked · Verify ZF route instructions for patrol timing, stealth bypass or clearing blockers, graveyard, pyramid skip, final loot, exit, resets, Gadgetzan vendor and return.
- **G048** · Open · Observe a failed jump and successful automatic takeoff, facing, approach and landing capture. Reload and replay the improved path. Verify manual fallback and undo.
- **G066** · Checked · Automatically sample the approach and path without clicks, learn only from confirmed landings, persist per route and offer undo. Reject deaths, resets, failed jumps, gaps, stale coordinates and wrong-instance data.
- **G067** · Open · Verify a movable, resizable, collapsible guide with a continuous racing line, readable turns, arrow, distance, next landmark, pause, resume, back and next. Show uncertainty if precise position is unavailable. Walk all nine ZF stages in order, skipping the pyramid. Verify turns, recovery, rare detours and missing navigation data.
- **G068** · Checked · Test preview versus live controls. Only show manual jump calibration during the relevant live stage. No global stage shortcuts or combat buttons.

## 0.2.0-beta.48 · Encounters and rare detours

Test warnings, interrupted casts and surviving adds. Confirm rare loot is attributed once and the route resumes.

- **G012** · Open · Identify farm-relevant rares for each route. Check Sandarr, Dustwraith and Zerillis against footage. Detect live sightings with native events, avoid duplicate and corpse alerts.
- **G013** · Checked · Explain each worthwhile detour, encounter hazards, loot and how to rejoin the route. Preserve progress if skipped. Verify timing during higher priority alerts.
- **G014** · Checked · Attribute sightings, kills, time, drops and receipts to the correct rare and run. Count each item once. Check prior records and leave unknown sources unattributed.
- **G041** · Open · Verify live dismissal, priority, duplicate prevention and normal third-party behavior during a run.
- **G042** · Open · Audit each boss, trash group, patrol, optional rare and aftermath. Include Antu’sul wards, heals, servants and overlapping late adds, Theka scarabs, Zum’rah undead, the paired chiefs and their adds, Velratha and Gahz’rilla. Verify locked casts, dead targets, failed pulls and recoveries. Repeat for every new route.
- **G070** · Open · Test Healing Wave, healing and slowing wards, late double spawns, surviving adds after boss death, loot timing and safe departure. Never let a stage change erase a continuing hazard.
- **G071** · Checked · For each supported encounter store triggers, negative cases, priorities and recovery tests. Check death, missed casts, duplicates and overlapping warnings. Keep warnings class-neutral and player actions manual.
- **G072** · Open · Validate large actionable text, size, independent sound and gentle flash toggles, movable preview, reset and no idle panel. Check disabled combinations, click-through during combat and saved placement.

## 0.2.0-beta.49 · Loot and merchant safety

Compare bag, review and merchant states. Test synthetic sales first. Authorize real transactions separately. Match receipts and keep exclusions.

- **G015** · Open · Audit every boss and rare drop, common trash and valuable world drops. Check item IDs, binding, icons, tooltips, value loading and missing data against live Forever.
- **G016** · Checked · Show vendor value, net AH estimate and recommended disposition per item. Explain fee, margin, stack size and conflicting or missing data. Match the bag sale list and merchant rules.
- **G017** · Open · Keep ZF vendor-first for speed. Test selling spare cloth versus listing costs, profession needs, exclusions and material AH wins. Evaluate the provisional one-gold stack margin against actual trip time.
- **G053** · Open · Complete the drop catalog and exclusion UI. Check history against current bags, distinguish existing, mixed, equipped, set, locked, quest and missing items. Validate cloth profession thresholds, materials, BoEs, bound gear and greys.
- **G054** · Checked · Verify auction candidates against vendor net, stale, conflicting and missing quotes from supported providers. Keep a separate sale list. Review provider setup and future AH options. Document optional TSM, Auctioneer and other supported price sources. Only recommend AH when proceeds exceed vendor after fees and farm-specific margins. No automated posting.
- **G055** · Open · Exercise auto, review, deselect, cancel, skip and off at a merchant. Match actual itemized receipts and wallet changes, including another seller removing stacks first.
- **G079** · Checked · Reproduce historical drop recovery with a synthetic five-drop case. Explain eligibility per stack before and after reload. Verify missing, merged, protected or previously sold items cannot sell again.
- **G080** · Checked · Verify the default for new users is automatic eligible sales on merchant open. Preserve existing Off and Review choices. Check exclusions before first drop, manual overrides, stack totals, per-item receipts and interrupted transactions.

## 0.2.0-beta.50 · Complete loop and earnings

Observe a full run, exit, reset, vendor return and repeat entry. Reconcile splits, actual cash and pending value.

- **G032** · Open · Verify spent and near-expiry shapes, rolling countdowns and uncertainty live. Simulations cover the five-minute boundary. Keep server limits distinct from the local estimate.
- **G049** · Open · Finish, loot, exit, manually reset, re-enter and repeat. Confirm death, corpse return, zoning, reload and failed resets do not spend slots. Verify batch timing, route to vendor and return. Check the next expiry and advisory lights across batches. Reconcile total time with stages and off-route time.
- **G056** · Checked · Reconcile run history, deaths, objective splits, averages, cash, costs, delayed receipts, unsold potential and complete trip net per hour. Distinguish partial runs, dungeon time and full travel, selling and downtime.
- **G069** · Open · Distinguish encounter evade/reset from manual instance reset. Confirm actual rolling limits, existing lockouts, re-entry and unknown history. Track each expiration and never infer a fresh instance from death.
- **G073** · Open · Watch a full run in game and compare the event log to actual path, encounters, loot, time and costs. Repeat after fixes, one boss at a time.

## 0.2.0-beta.51 · Interface and upgrade checks

Exercise every control in WoW at multiple scales. Recheck after a clean install and upgrade with a second tester.

- **G029** · Open · Check every style on the Journal, settings, report dialog, minimap, preview and live guide, shopping, sale list, history, targets, bags, merchant review, ledger and encounter alerts.
- **G030** · Open · Verify hover, pressed and selected states, legibility, scaling and repeat clicks in WoW. Keep reset states, warning visibility and item quality readable in every palette.
- **G033** · Open · Replace repeated prose with icons, status and hover details. Improve artwork and contrast. Simplify the floating shortage panel. Apply the same warm styling to ledgers, settings, sales, navigation and dialogs.
- **G037** · Open · Test every button, focus, Escape, saved positions, display scales, overlaps and a first-time user without coaching. Check clean install, missing dependencies, migrations, grouped state, errors and performance. Record live before and after results per control and style. Include ultrawide and small screens, light and dark locations, keyboard focus, empty data, long text and tooltip collisions. Ask a fresh tester to identify the next action.
- **G074** · Checked · Check every open action twice, including the minimap, menus, shopping, pack targets, sale list, ledger, guide, bag space and review. Preserve selection, unchecked items and parent view. Close only on explicit dismissal. Escape closes the top layer first.
- **G075** · Open · Test all four illustrated style cards under Settings, Apply to All, each individual module, mixed selection and separate color controls. Compare previews with real frame art, borders, buttons and textures across reloads.
- **G076** · Checked · Review a clean installation and an upgrade with no personal setup. Remove obsolete shortcuts, bindings, migration helpers and commands without losing history. Retest public defaults across classes, specs and characters. Check for residual targeting, attack buttons, protected combat bindings and external addon changes. Preserve manual combat and mechanic warnings.
- **G078** · Open · Verify shopping outside the instance, hide and reopen, quiet per-item shortages, distinct consumable ranks, item goals and mallet ownership versus quest status. No automatic consumption. Verify zero mutes a reminder, distinguish stored and unfinished mallets, and show quest hints. Repeat with another player.
- **G085** · Open · Audit each release for character, account, profession, realm, UI scale and class assumptions. Detect capabilities on login and reload, refresh on bag, profession, spec and zone changes, and expose meaningful overrides. Class reports must not change player settings or gate access.
- **G088** · Open · Check the outside shopping reminder, minimap access, commands and vendor policy on a character without healing or mana abilities. Respect manual item goals. Confirm the first-use experience with an independent Rogue tester.

## 0.2.0-beta.52 · Package and support readiness

Test packaging, privacy, issue links and recorded loops. This is an internal beta checkpoint.

- **G058** · Open · Initialize the native GitHub wiki and verify its home, Tips, bug form and guide links before making it the primary destination. No separate project website.
- **G065** · Open · Verify public issue link copy and reporting from Settings and CurseForge, wiki, command list, migration notes, dependency labels and independent tester handoff. Check release permissions, privacy, secrets, ZIP contents and clean upgrade. Hold CurseForge publication for live sign-off. Check name availability, source links, the Issues template and copying a link while sharing is off. Have an independent tester install the clean ZIP.
- **G077** · Open · Review repository, issue and release permissions and scan public files and package for secrets and personal information. Separate untrusted reports from builds, publishing privileges and private infrastructure.

## 0.2.0-beta.53 · Farm browser and route versions

Test search, return state, version changes, shared class evidence and map availability. Verify 3D terrain, camera controls, portrait picking and continuous entrance-to-exit navigation in WoW. Unsupported methods stay research-only.

- **G003** · Checked · Check all dungeons and wings against the current Forever roster. Track multiple methods per dungeon, viable specs, prerequisites, immunities and evidence gaps. Recheck after changes.
- **G004** · Open · Make every dungeon card open an illustrated map with the chosen method, encounter pins and a right-hand loot pane. No equipment ratings, BiS or spec filtering.
- **G097** · Open · Replace G008 number and letter pins on every farm map with recognizable boss and rare portraits or icons. Show the full encounter name on hover, retain a distinct rare frame and red slash for skips, and show route order in details. Verify hover, click-to-loot, missing artwork, tight clusters and small UI scales in WoW without other addons.
- **G098** · Open · Build a standalone interactive 3D map of the actual dungeon for each supported method, starting with Zul'Farrak. Use verified geometry and elevation with pan, zoom, orbit and reset. Trace entrance, traversable turns, height changes, wall jump, each farm boss, optional rares and the exit from the same route data as G007. Integrate G097 hover and loot selection. Validate against footage and live movement including stacked floors, occlusion and the return trip. A schematic or flat image cannot pass. Use DungeonNav only as a visual reference. Compare the two views in WoW at matching scales using the [map review](Validation.md#interactive-map-review). Pass the [independent accuracy check](Validation.md#map-accuracy) for each route revision before marking it verified.
- **G034** · Open · Add the searchable two-column catalog, sorting, persistent selection, preview, start, resume, missing requirements and recovery. ZF and Felwood have selectable guides. Hide research-only entries. Preserve search, sort, scroll and route on return. Explain how to meet prerequisites and resume without resetting.
- **G104** · Checked · Test the ZF evidence display for all 27 specs. Default to ?, green check after a reviewed solo completion video or accepted G108 community clear identifies the spec and method, red X only for demonstrated impossibility under stated conditions. A failed attempt stays unknown. Apply this rule through G045 to every future method.
- **G109** · Open · Require the best supported full-loop net gold per hour for the same objective and feasible access conditions before adding a playable route. Compare travel, skips, reset, gathering, selling and consumables. Keep slower or unproven options research-only. No extra ZF pyramid route. Reassess after balance changes.
- **G105** · Open · Let players inspect efficient strategies for different access conditions per farm with separate class, profession, access, objective, loot and evidence requirements. Never block browsing because of current build.
- **G045** · Open · Repeat the class and spec search before enabling each new farm. Collect timestamped Forever clears, failures and timed evidence by route. Show all supported classes and specs equally with conditions and unknowns. Establish whether stealth is necessary. Avoid personal build prescriptions.
- **G113** · Open · Load qualifying guides from a shared method catalog. Link each method to video review, access and route data. Reuse the same navigation, encounter and sale interfaces without applying another dungeon’s rules.
- **G114** · Open · Filter Journal listings by playable method and documented value for the time, effort, costs and access required. Keep weak and unconfirmed farms in research only. Check mixed strategies and empty pages.
- **G111** · Checked · Present GoldieDaCoPilot as a solo gold farming companion across GitHub, player docs, in-game metadata and distribution materials. Distinguish playable farms from the roadmap.
- **G110** · Checked · Retire the obsolete Goldie repository and rename the active repository to GoldieDaCoPilot. Verify repository identity, branches, remote, issue links and distribution links after migration.
- **G100** · Checked · Evaluate the wall-step visual and test the selected teaching aid against footage. At the high block, show a compact original perspective diagram with a marked start, an arc into the seam, a dismount cue and a second arrow up onto the flat wall. Distinguish the intermediate gap from the final landing. Keep the route accessible. Evaluate a short replay only with suitable rights and client support. Verify legibility, dismissal and cleanup on stage changes.
- **G101** · Checked · Inspect later stages while a run is active. Show the current reliable position relative to the selected section, return to live follow and verify no changes to splits, navigation, learned route or objective.
- **G102** · Open · Verify Supplies & Loot stays where placed across entry, exit, reload and combat. Repeat expanded, minimized and deliberately hidden, including a manually opened fully stocked list. Live shortage reload passed. Actual zoning remains open.
- **G103** · Open · Recheck installed guide controls across themes and scales. Verify the header gear, reversible minus, upper-left camera, navigation-only footer, stage-specific jump controls and Bag space confined to Supplies & Loot in menus. Check close or minimize icons and tooltips on every secondary window. Entrance spot checks passed.
- **G086** · Checked · Track route changes by version. Preserve old records and distinguish a different method from a different class using the same path. Never label a class by a wall jump or assume stealth is mandatory.

## 0.2.0-beta.54 · Travel and bag planning

Test travel from different locations, unavailable transport, vendor return and bag pressure without automatic movement or deletion.

- **G099** · Open · Use independently written positioning math and sourced game facts. Keep third-party code and proprietary datasets out of the package. Extend the G007 standalone locator to every dungeon and wing. Verify position, facing, floor, accuracy, transitions and recovery per dungeon in WoW. Respect existing tracking and other addons, never show a stale fix, and separate location availability from route support.
- **G047** · Open · Compute feasible travel from current location to the correct entrance, including faction, transport, cooldowns, diversions and unavailable map data.
- **G081** · Checked · Offer bag-space comparisons without deleting items. Rank low-value items by actual space freed and retained earnings. Avoid suggesting equipped, protected or uncertain gear.

## 0.2.0-beta.55 · Dire Maul and Maraudon evidence

Review full Lasher, Tribute and Princess footage. Deliver evidence and eligibility decisions. No unsupported guide launches.

- **G022** · Open · Validate Dire Maul East Lashers against Nature immunity, North Tribute against guard skips and the 100 g/h claim, and Maraudon against distinct boss routes. Keep all claims separate from community averages.
- **G117** · Open · Model every listed method from planned kill counts, loot probabilities, quantities, coin, sale prices, costs and full cycle times. Check creator recaps and loot frames including the five-run ZF video. Show an estimate on first install with personal history separate.

## 0.2.0-beta.56 · Dire Maul North · Tribute

Guide the guard skips, door requirements, King Gordok, spared NPCs, tribute chest, loot, exit, reset and vendor return. Test recovery after a missed skip. Compare measured net results against the 100 g/h claim. Require entry through final loot on video, an independently tested exit and a successful repeat loop. Document exclusion if no worthwhile route qualifies.

- **G116** · Open · Compare Mol'dar's location, key receipt, courtyard key, access costs, chest penalty and time against the G092 bypass. Publish a break-even test per access method.
- **G092** · Open · Deliver a validated Dire Maul North Tribute guide with guard-preserving door bypass and guard-kill key fallback. Verify rogue, blacksmith and engineer access, skipped and required kills, chest differences, collection, exit and reset for each.

## 0.2.0-beta.57 · Dire Maul East · Lashers

Show the garden approach, pack order, safe pull areas, elite avoidance, optional herbs and no-boss exit. Verify Nature immunity and applicable damage types. Do not assume Hurricane works or rule out all Druid methods. Require entry through final loot on video, an independently tested exit and a successful repeat loop. Document exclusion if no worthwhile route qualifies.

- **G093** · Open · Deliver a validated Dire Maul East Lasher guide with garden pulls, damage immunities, viable classes and a no-boss exit. Compare pack-only and Herbalism earnings by access. Apply G109 to both Dire Maul wings. Document losing options with linked comparison evidence instead of shipping them.

## 0.2.0-beta.58 · Maraudon · Princess loop

Validate access with and without the Scepter, optional stops, exit and repeat time. Test class and spec suitability without assuming universal access. Schedule distinct validated variants independently. Require entry through final loot on video, an independently tested exit and a successful repeat loop. Document exclusion if no worthwhile route qualifies.

- **G095** · Open · Deliver validated Maraudon solo variants with separate paths, requirements and returns.

## 0.2.0-beta.59 · Lower Blackrock Spire and sale options

Validate the boss subset, binding and permitted trades. Compare vendor-only economics. No automated sales to players.

- **G018** · Open · Support optional direct buyer sales for freely tradable items. Explain finding a buyer, price agreement, eligibility, fallback if unsold, and separate manual receipts. Never send chat or trade automatically.
- **G019** · Open · Verify LBRS boss subset against full video before selecting stops. Compare short routes, including the proposed three-boss loop, with vendor-only results.
- **G020** · Open · Check [Heart of Wyrmthalak](https://efficient.games/wowf/items/id22321) binding, current trading rules and eligibility before recommending any arranged sale. Keep [reported buyer value](https://www.youtube.com/watch?v=mIpG0Vy2Go8) separate from the unverified 150 g/h claim. No AH listing for bound gear.
- **G021** · Open · Benchmark complete vendor-only and optional sale loops separately. Never book an estimate, drop or promised payment as received cash.

## 0.2.0-beta.60 · LBRS · Targeted farming

Verify the profitable boss subset and skip markings. Compare the two-boss, proposed three-boss and Wyrmthalak-only approaches. Deliver the first validated route and separately schedule other qualified variants. Verify Heart of Wyrmthalak eligibility, buyer conditions, vendor-only fallback and receipts. Keep price per drop separate from gold per hour. Require entry through final loot on video, an independently tested exit and a successful repeat loop. Document exclusion if no worthwhile route qualifies.

- **G094** · Open · Deliver validated LBRS target routes with skipped bosses, trinket eligibility, ordinary vendor returns and optional buyer economics. Compare class and spec dependent boss subsets, access and skips before assigning routes.

## 0.2.0-beta.61 · Community submission pilot

Use synthetic batches first. Check opt-out, selection, duplicates and privacy before any collection.

- **G120** · Open · Prepare eligible farm auctions on AH open and refresh competitive prices before posting. Require hardware input for each post. Verify seller invoices, failed posts, partial sales, expired returns, automatic requeue, manual overrides, no duplicate attribution and realized Felwood earnings. Supersede the G054 posting exclusion for this follow-up.
- **G062** · Open · Add [Community Upload](Farm-Journal-Plan.md#community-upload-menu) to the menu. Verify the three numbered steps with two independent select-and-copy controls, browser switching, bookmarking, preserved focus and batch, disabled sharing, missing form and empty history. Never imply a click copied or submitted data.
- **G063** · Open · Export runs with one automatically calculated, preselected batch. Verify Ctrl+C in WoW, Ctrl+V into one Google Forms paragraph and Submit. No per-run entry, data in URLs, file upload, companion or self-hosting. Keep a bookmarkable link separate from the batch.
- **G064** · Open · Test the form with synthetic records. Disable email collection and public results. Restrict the linked Sheet to maintainers. Validate duplicates, invalid fields, excessive submissions and outliers before publishing any aggregates.
- **G119** · Checked · Extend G084 with opt-in numeric per-loop loot counts and actual receipts. Validate and deduplicate before using them in route averages. Never export bag contents or player names.
- **G083** · Open · Verify that opting out stops new sharing records and hides comparisons without gaps. Keep personal history, never backfill private runs and allow clearing pending records. Verify copy, paste, cancel and repeat sharing.
- **G107** · Checked · Export the actual class and specialization for every opted-in completed solo method, including ? and red X. Capture at run time. Exclude missing or changed specs, group attempts, skipped objectives and duplicate receipts from evidence. Keep the G084 numeric format.
- **G084** · Open · Include only numeric route, version, class, spec, elapsed seconds, signed net copper and a random per-loop duplicate key. Preview before copying. Explain that pasting data into Google Forms exposes it to Google. Test multi-run batches and repeat submissions. Require explicit Submit. Bundle dated aggregates.
- **G089** · Checked · Keep reporting and tips independent of community sharing. Evaluate Google Forms and a private Sheet against the [no-hosting proposal](Farm-Journal-Plan.md#hosted-form-proposal). Never request game files or grant public spreadsheet access.

## 0.2.0-beta.62 · Community comparisons and optional support

Check baselines, estimates, empty states and opt-out. Check external support links separately from participation.

- **G059** · Open · Add Buy me a coffee to the external Tips section using a verified public PayPal link. Keep account details private and all features free.
- **G060** · Open · Configure and preview the [CurseForge donation option](https://support.curseforge.com/support/solutions/articles/9000199552) before launch.
- **G118** · Checked · Replace estimates per route and version only after enough reviewed community loops. Aggregate total net over total time, refresh dated data every release and test small samples, corrections, privacy and stale snapshots. Keep the one-clear spec rule separate.
- **G082** · Open · Show personal and broad community net gold per hour side by side for the same method, version and complete timing basis. Test percentage, filters, sample size, stale data, empty and zero baselines. Show signed differences, freshness and optional class and spec filters. Keep creator figures separate.
- **G108** · Checked · Promote ? or red X to a green check on one accepted community solo completion for that exact method, version, class and spec. Show the community source separately from video. Verify rejection, correction, repeated imports and isolation across variants. Distribute reviewed results in addon releases.

## 0.2.0-beta.63 · Remaining farm evidence and comparison

Reconcile all method records and video gaps. Keep unproven opportunities open. Schedule each qualified playable route in its own subsequent release.

- **G001** · Open · Complete the [video and method register](Video-review.md) for every farm. Inspect full playback plus frame-by-frame transitions in the browser. Record gaps, timestamps and retests individually. Require visual coverage from entry through the final objective and loot. Check detours, landmarks and repeatability. Exit footage is optional. Design and test the return separately and count its time. Creator descriptions alone are insufficient.
- **G046** · Open · Compare ZF, Dire Maul East Lashers, North Tribute, Maraudon variants, LBRS and further candidates. Include prerequisites, alternatives, per-route loot rules, timing and realistic income.
- **G096** · Open · Continue the [34-entry discovery pass](Dungeons.md#discovery-pass--january-1-2027). Research every current dungeon and wing beyond the named farms. Search for alternate objectives, boss subsets, profession routes and rare farms. Record sources and negative findings per dungeon. Repeat on new patches. Add every new lead to the coverage and video registers, then schedule every qualified method for playable delivery under G091.

## 0.2.0-beta.64 · Playable farm coverage sign-off

Before freezing this release, schedule each outstanding video-qualified method in a separate preceding delivery sprint. Reforecast this planned checkpoint explicitly. No credit for listing a farm without a playable, tested release.

- **G106** · Open · After developer verification, record optional player and guild playtesting across classes separately. No player run or manual coordinate gathering required for development. Use online footage, replay and automated tests before handoff.
- **G091** · Open · Reconcile the [farm coverage register](Farm-coverage.md) against the current Forever roster and reviewed videos. For every qualifying solo method require a playable guide, independent in-game validation and a released version. Research alone cannot complete this requirement. Track newly discovered methods in subsequent versions.

## 1.0 · Curated dungeon farms and public release

Review all dungeons. Ship only confirmed, worthwhile farms with tested guides and complete loop accounting.

- **G112** · Open · Review the entire dungeon roster. Release only worthwhile, confirmed solo gold farms. Require a tested guide for each qualifying method and log exclusions for missing evidence or poor returns.

## 1.1 · Open-world farm research

Start after dungeon v1. Compare high-yield open-world loops and document evidence before adding guides.

- **G115** · Open · After the dungeon farms ship, research high net gold per hour open-world routes. Compare travel, competition, respawns and realized sales before recommending any.

## Baseline regression assignments

Each prior result is retained. Its follow-up must pass independently in the listed release.

| Verified baseline | Next check | Release |
| --- | --- | --- |
| G002 · Simulate selection of all 36 entries in the [dungeon directory](Dungeons.md) across six pages. Entries include unverified leads. | G003 | 0.2.0-beta.53 |
| G005 · Simulate opening the ZF map from the Journal and directory, all 14 pins, next and previous encounter and returning to the originating page. | G006 | 0.2.0-beta.46 |
| G023 · Verify four independent color palettes in WoW. Colors alone do not count as styles. | G075 | 0.2.0-beta.51 |
| G024 · Reopen Shopping list from Menu repeatedly without closing either. Repeat Preview, Pack targets, Bag space and Run ledger. Remove the global wall-jump shortcut and keep live calibration out of preview. | G074 | 0.2.0-beta.51 |
| G025 · Provide four distinct styles with illustrated previews of actual frame art, buttons, trim and indicators under Settings > Appearance. Identify the active style. | G075 | 0.2.0-beta.51 |
| G026 · Apply to All in one click. Allow separate styles for Journal and settings, guide, supplies and sales, ledger and alerts. Show mixed choices clearly. | G075 | 0.2.0-beta.51 |
| G027 · Verify mixed styles, palette, moved alert, toggles, review mode, shopping goal and ledger history across a live UI reload. | G075 | 0.2.0-beta.51 |
| G031 · Inspect the illustrated ZF card, supplies, earnings, settings and alert preview in WoW. Verify the minimap shortcut, five green diamonds, five Ready rows on hover and removal of both redundant labels. | G032 | 0.2.0-beta.50 |
| G035 · Test Report a bug selection, copy/paste, Escape, Done and reopen with ledger visible. No issue submitted. | G065 | 0.2.0-beta.52 |
| G036 · Reproduce and fix the Shopping → Set pack targets overlap. Test narrow paired layout in simulation. | G037 | 0.2.0-beta.51 |
| G038 · Remove boss-mod suppression, run-panel hiding, scanner repositioning and class-based interrupt suggestions from the implementation. Verify class-neutral Healing Wave in simulations. | G041 | 0.2.0-beta.48 |
| G039 · Preview movable large text, hear sound, drag and reset in game. No idle warning panel. | G072 | 0.2.0-beta.48 |
| G040 · Test independent controls, soft tint, timed dismissal, saved placement and reset in preview in WoW. | G072 | 0.2.0-beta.48 |
| G043 · Add [creator reports and chapter references](Route-evidence.md) for ZF and initial research leads for four more farms. Keep unrelated routes separate. | G001 | 0.2.0-beta.63 |
| G044 · Search by class and spec for ZF. Display functional reports, limited attempts and unknowns for every spec. The ZF report review is complete. Further farm research belongs to G045. | G045 | 0.2.0-beta.53 |
| G050 · Exercise plus/minus controls on both pages of supplies in WoW, verify shortages and restore goals. Test all 37 individual values in simulations. | G078 | 0.2.0-beta.51 |
| G051 · Test actual bag preview, repeated opens, deselection, Cancel and history protection without making sales. | G055 | 0.2.0-beta.49 |
| G052 · Use the same completion and elapsed-time rules for both averages. Test partial records and adjusted times. | G056 | 0.2.0-beta.50 |
| G057 · Publish the [repository player home](Home.md), Tips section and direct GitHub Issues link. Keep reporting independent of funding. | G058 | 0.2.0-beta.52 |
| G061 · Review the proposed gold-by-mail option against [Blizzard policy](https://us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534/1). No explicit gold exception found. Keep donation prompts out of the game. | G060 | 0.2.0-beta.62 |
| G090 · Assign every checklist item to a version or verified baseline. Maintain a release timeline, fixed scope, dependencies, computer-use tests and regression checks. Update the plan on every request and prioritize finishing the next release. | G065 | 0.2.0-beta.52 |
## Dungeon review by wing

Each count represents methods. Draft replays test landmark order only. They can overlap video reviews and do not enable navigation. A video lead earns no confirmation. A beta guide may precede final evidence. Release requires a verified method with delivery links.

| Dungeon or wing | Candidates | Excluded | Draft replays | Video confirmed | Beta guides | Released |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Alcaz Prison | 2 | 0 | 0 | 0 | 0 | 0 |
| Blackfathom Deeps | 1 | 0 | 0 | 0 | 0 | 0 |
| Blackmaw Hold | 1 | 0 | 0 | 0 | 0 | 0 |
| Blackrock Depths | 2 | 0 | 0 | 0 | 0 | 0 |
| City of Dalaran | 1 | 0 | 0 | 0 | 0 | 0 |
| Dire Maul East | 3 | 0 | 2 | 0 | 0 | 0 |
| Dire Maul North | 3 | 0 | 2 | 0 | 0 | 0 |
| Dire Maul West | 1 | 0 | 0 | 0 | 0 | 0 |
| Excavation Site: Wetlands | 0 | 1 | 0 | 0 | 0 | 0 |
| Gnomeregan | 2 | 0 | 0 | 0 | 0 | 0 |
| Krol'dok Stronghold | 2 | 0 | 0 | 0 | 0 | 0 |
| Lower Blackrock Spire | 3 | 0 | 2 | 0 | 0 | 0 |
| Maraudon | 2 | 0 | 2 | 0 | 0 | 0 |
| Ragefire Chasm | 1 | 0 | 0 | 0 | 0 | 0 |
| Razorfen Downs | 1 | 0 | 0 | 0 | 0 | 0 |
| Razorfen Kraul | 2 | 0 | 0 | 0 | 0 | 0 |
| Ruins of Lordaeron | 1 | 0 | 0 | 0 | 0 | 0 |
| Scarlet Monastery Armory | 1 | 0 | 0 | 0 | 0 | 0 |
| Scarlet Monastery Cathedral | 1 | 0 | 0 | 0 | 0 | 0 |
| Scarlet Monastery Graveyard | 1 | 0 | 0 | 0 | 0 | 0 |
| Scarlet Monastery Library | 1 | 0 | 0 | 0 | 0 | 0 |
| Scholomance | 1 | 0 | 0 | 0 | 0 | 0 |
| Shadowfang Keep | 1 | 0 | 0 | 0 | 0 | 0 |
| Shaper's Terrace | 2 | 0 | 0 | 0 | 0 | 0 |
| Stratholme | 3 | 0 | 0 | 0 | 0 | 0 |
| Sunken Temple | 1 | 0 | 0 | 0 | 0 | 0 |
| The Deadmines | 1 | 0 | 0 | 0 | 0 | 0 |
| The Drowned City | 1 | 0 | 0 | 0 | 0 | 0 |
| The Hall of Thanes | 0 | 1 | 0 | 0 | 0 | 0 |
| The Stockade | 1 | 0 | 0 | 0 | 0 | 0 |
| Uldaman | 1 | 0 | 0 | 0 | 0 | 0 |
| Upper Blackrock Spire | 0 | 1 | 0 | 0 | 0 | 0 |
| Wailing Caverns | 2 | 0 | 0 | 0 | 0 | 0 |
| Zul'Farrak | 2 | 0 | 0 | 1 | 1 | 0 |
| **Total** | 48 | 3 | 8 | 1 | 1 | 0 |
