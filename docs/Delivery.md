# GoldieDaCoPilot delivery checklist

[Design and acceptance criteria](Farm-Journal-Plan.md) · [Live checks](Validation.md) · [Loot safeguards](Safety.md)

Development checks may cover a local build before release. A check covers only the specific observation described. Open rows include partially implemented features. The first release still requires a successful recorded solo loop.

## Visual evidence
- [ ] Complete the [video and method register](Video-review.md) for every farm. Inspect full playback plus frame-by-frame transitions in the browser. Record gaps, timestamps and retests individually.

## Dungeon selection and gold maps

Record each new product request here before implementation. Separate research, simulation and live sign-off. Preserve superseded decisions under Retired. Keep personal client tasks outside this repository.

- [x] Simulate selection of all 36 entries in the [dungeon directory](Dungeons.md) across six pages. Entries include unverified leads.
- [ ] Check all dungeons and wings against the current Forever roster. Track multiple methods per dungeon, viable specs, prerequisites, immunities and evidence gaps. Recheck after changes.
- [ ] Require visual review of a full solo-farm video per method before enabling its guide. Record timestamps, detours, landmarks, exits and repeatability. A creator description alone is insufficient.
- [ ] Make every dungeon card open an illustrated map with the chosen method, encounter pins and a right-hand loot pane. No equipment ratings, BiS or spec filtering.
- [x] Simulate opening the ZF map from the Journal and directory, all 14 pins, next and previous encounter and returning to the originating page.
- [ ] Verify native terrain, fallback sketch, pin placement, rare patrol areas, legibility, hover, keyboard dismissal, repeated clicks and both return paths in WoW.
- [ ] Drive the highlighted path and live arrow from the same validated coordinates. Show direction, entrance, wall jump, detours and return path. The first overview is approximate.
- [ ] Number only farm stops. Red circle and slash for skipped bosses, distinct optional rare markers. Keep all encounters inspectable. Never advance the guide for a skipped boss.
- [ ] Verify ZF route instructions for patrol timing, stealth bypass or clearing blockers, graveyard, pyramid skip, final loot, exit, resets, Gadgetzan vendor and return.
- [ ] Test without any other addon installed. Use only native game data and Goldie for navigation, sightings, alerts, history, bag protections and tracking. Only auction quotes may use external addons.
- [ ] Verify that older records and exclusions survive migration without re-enabling sale of uncertain items.

## Optional encounters and farm economics

- [ ] Identify farm-relevant rares for each route. Check Sandarr, Dustwraith and Zerillis against footage. Detect live sightings with native events, avoid duplicate and corpse alerts.
- [ ] Explain each worthwhile detour, encounter hazards, loot and how to rejoin the route. Preserve progress if skipped. Verify timing during higher priority alerts.
- [ ] Attribute sightings, kills, time, drops and receipts to the correct rare and run. Count each item once. Check prior records and leave unknown sources unattributed.
- [ ] Audit every boss and rare drop, common trash and valuable world drops. Check item IDs, binding, icons, tooltips, value loading and missing data against live Forever.
- [ ] Show vendor value, net AH estimate and recommended disposition per item. Explain fee, margin, stack size and conflicting or missing data. Match the bag sale list and merchant rules.
- [ ] Keep ZF vendor-first for speed. Test selling spare cloth versus listing costs, profession needs, exclusions and material AH wins. Evaluate the provisional one-gold stack margin against actual trip time.
- [ ] Support optional direct buyer sales for freely tradable items. Explain finding a buyer, price agreement, eligibility, fallback if unsold, and separate manual receipts. Never send chat or trade automatically.
- [ ] Verify LBRS boss subset against full video before selecting stops. Compare short routes, including the proposed three-boss loop, with vendor-only results.
- [ ] Check [Heart of Wyrmthalak](https://efficient.games/wowf/items/id22321) binding, current trading rules and eligibility before recommending any arranged sale. Keep [reported buyer value](https://www.youtube.com/watch?v=mIpG0Vy2Go8) separate from the unverified 150 g/h claim. No AH listing for bound gear.
- [ ] Benchmark complete vendor-only and optional sale loops separately. Never book an estimate, drop or promised payment as received cash.
- [ ] Validate Dire Maul East Lashers against Nature immunity, North Tribute against guard skips and the 100 g/h claim, and Maraudon against distinct boss routes. Keep all claims separate from community averages.

## Settings and Appearance
- [x] Verify four independent color palettes in WoW. Colors alone do not count as styles.
- [x] Reopen Shopping list from Menu repeatedly without closing either. Repeat Preview, Pack targets, Bag space and Run ledger. Remove the global wall-jump shortcut and keep live calibration out of preview.
- [x] Provide four distinct styles with illustrated previews of actual frame art, buttons, trim and indicators under Settings > Appearance. Identify the active style.
- [x] Apply to All in one click. Allow separate styles for Journal and settings, guide, supplies and sales, ledger and alerts. Show mixed choices clearly.
- [x] Verify mixed styles, palette, moved alert, toggles, review mode, shopping goal and ledger history across a live UI reload.
- [ ] Verify route progress, exclusions and third-party behavior across a reload inside a solo run.
- [ ] Check every style on the Journal, settings, report dialog, minimap, preview and live guide, shopping, sale list, history, targets, bags, merchant review, ledger and encounter alerts.
- [ ] Verify hover, pressed and selected states, legibility, scaling and repeat clicks in WoW. Keep reset states, warning visibility and item quality readable in every palette.

## Journal and controls
- [x] Inspect the illustrated ZF card, supplies, earnings, settings and alert preview in WoW. Verify the minimap shortcut, five green diamonds, five Ready rows on hover and removal of both redundant labels.
- [ ] Verify spent and near-expiry shapes, rolling countdowns and uncertainty live. Simulations cover the five-minute boundary. Keep server limits distinct from the local estimate.
- [ ] Replace repeated prose with icons, status and hover details. Improve artwork and contrast. Simplify the floating shortage panel. Apply the same warm styling to ledgers, settings, sales, navigation and dialogs.
- [ ] Add the searchable two-column catalog, sorting, persistent selection, preview, start, resume, missing requirements and recovery. Only ZF has a guide today.
- [x] Test Report a bug selection, copy/paste, Escape, Done and reopen with ledger visible. No issue submitted.
- [x] Reproduce and fix the Shopping → Set pack targets overlap. Test narrow paired layout in simulation.
- [ ] Test every button, focus, Escape, saved positions, display scales, overlaps and a first-time user without coaching. Check clean install, missing dependencies, migrations, grouped state, errors and performance.

## Encounters
- [x] Remove boss-mod suppression, run-panel hiding, scanner repositioning and class-based interrupt suggestions from the implementation. Verify class-neutral Healing Wave in simulations.
- [x] Preview movable large text, hear sound, drag and reset in game. No idle warning panel.
- [x] Test independent controls, soft tint, timed dismissal, saved placement and reset in preview in WoW.
- [ ] Verify live dismissal, priority, duplicate prevention and normal third-party behavior during a run.
- [ ] Audit each boss, trash group, patrol, optional rare and aftermath. Include Antu’sul wards, heals, servants and overlapping late adds, Theka scarabs, Zum’rah undead, the paired chiefs and their adds, Velratha and Gahz’rilla. Verify locked casts, dead targets, failed pulls and recoveries. Repeat for every new route.

## Research and routing
- [x] Add [creator reports and chapter references](Route-evidence.md) for ZF and initial research leads for four more farms. Keep unrelated routes separate.
- [x] Search by class and spec for ZF. Display functional reports, limited attempts and unknowns for every spec. Repeat this review before adding each new farm.
- [ ] Collect timestamped Forever clears, failures and timed evidence by route. Show all supported classes and specs equally with conditions and unknowns. Establish whether stealth is necessary. Avoid personal build prescriptions.
- [ ] Compare ZF, Dire Maul East Lashers, North Tribute, Maraudon variants, LBRS and further candidates. Include prerequisites, alternatives, per-route loot rules, timing and realistic income.
- [ ] Compute feasible travel from current location to the correct entrance, including faction, transport, cooldowns, diversions and unavailable map data.
- [ ] Validate the nine ZF stages in order without the pyramid. Test movable map, continuous line, arrow, distance, recovery, rares and missing navigation data.
- [ ] Observe a failed jump and successful automatic takeoff, facing, approach and landing capture. Reload and replay the improved path. Verify manual fallback and undo.
- [ ] Finish, loot, exit, manually reset, re-enter and repeat. Confirm death, corpse return, zoning, reload and failed resets do not spend slots. Verify batch timing, route to vendor and return.

## Supplies, bags and earnings
- [x] Exercise plus/minus controls on both pages of supplies in WoW, verify shortages and restore goals. Test all 37 individual values in simulations.
- [x] Test actual bag preview, repeated opens, deselection, Cancel and history protection without making sales.
- [x] Use the same completion and elapsed-time rules for both averages. Test partial records and adjusted times.
- [ ] Test per-rank shopping goals, zero mute, show/hide, stored and unfinished mallets, quest hints and a second player’s setup. Cover bag pressure with value comparisons and manual decisions only.
- [ ] Complete the drop catalog and exclusion UI. Check history against current bags, distinguish existing, mixed, equipped, set, locked, quest and missing items. Validate cloth profession thresholds, materials, BoEs, bound gear and greys.
- [ ] Verify auction candidates against vendor net, stale, conflicting and missing quotes from supported providers. Keep a separate sale list. Review provider setup and future AH options.
- [ ] Exercise auto, review, deselect, cancel, skip and off at a merchant. Match actual itemized receipts and wallet changes, including another seller removing stacks first.
- [ ] Reconcile run history, deaths, objective splits, averages, cash, costs, delayed receipts, unsold potential and complete trip net per hour. Distinguish partial runs, dungeon time and full travel, selling and downtime.

## Optional creator support
- [x] Publish the [repository player home](Home.md), Tips section and direct GitHub Issues link. Keep reporting independent of funding.
- [ ] Initialize the native GitHub wiki and verify its home, Tips, bug form and guide links before making it the primary destination. No separate project website.
- [ ] Add Buy me a coffee to the external Tips section using a verified public PayPal link. Keep account details private and all features free.
- [ ] Configure and preview the [CurseForge donation option](https://support.curseforge.com/support/solutions/articles/9000199552) before launch.
- [x] Review the proposed gold-by-mail option against [Blizzard policy](https://us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534/1). No explicit gold exception found. Keep donation prompts out of the game.

## Sharing and distribution
- [ ] Compare personal and community rates and signed difference per versioned farm. Include sample size, freshness, optional class/spec filters and no-data states. Keep external examples separate.
- [ ] Add [Community Upload](Farm-Journal-Plan.md#community-upload-menu) to the menu. Verify the three numbered steps with two independent select-and-copy controls, browser switching, bookmarking, preserved focus and batch, disabled sharing, missing form and empty history. Never imply a click copied or submitted data.
- [ ] Export runs with one automatically calculated, preselected batch. Verify Ctrl+C in WoW, Ctrl+V into one Google Forms paragraph and Submit. No per-run entry, data in URLs, file upload, companion or self-hosting. Keep a bookmarkable link separate from the batch.
- [ ] Test the form with synthetic records. Disable email collection and public results. Restrict the linked Sheet to maintainers. Validate duplicates, invalid fields, excessive submissions and outliers before publishing any aggregates.
- [ ] Verify public issue link copy and reporting from Settings and CurseForge, wiki, command list, migration notes, dependency labels and independent tester handoff. Check release permissions, privacy, secrets, ZIP contents and clean upgrade. Hold CurseForge publication for live sign-off.

## Acceptance checks from the conversation review

The [Farm Journal plan](Farm-Journal-Plan.md) supplies the detailed acceptance criteria. A simulation, an in-game observation and a successful player run are separate results. Record defects and retest each one before closing its row.

### Guide and encounter behavior
- [ ] Automatically sample the approach and path without clicks, learn only from confirmed landings, persist per route and offer undo. Reject deaths, resets, failed jumps, gaps, stale coordinates and wrong-instance data.
- [ ] Verify a movable, resizable, collapsible guide with a continuous racing line, readable turns, arrow, distance, next landmark, pause, resume, back and next. Show uncertainty if precise position is unavailable.
- [ ] Test preview versus live controls. Only show manual jump calibration during the relevant live stage. No global stage shortcuts or combat buttons.
- [ ] Distinguish encounter evade/reset from manual instance reset. Confirm actual rolling limits, existing lockouts, re-entry and unknown history. Track each expiration and never infer a fresh instance from death.
- [ ] Test Healing Wave, healing and slowing wards, late double spawns, surviving adds after boss death, loot timing and safe departure. Never let a stage change erase a continuing hazard.
- [ ] For each supported encounter store triggers, negative cases, priorities and recovery tests. Check death, missed casts, duplicates and overlapping warnings. Keep warnings class-neutral and player actions manual.
- [ ] Validate large actionable text, size, independent sound and gentle flash toggles, movable preview, reset and no idle panel. Check disabled combinations, click-through during combat and saved placement.
- [ ] Watch a full run in game and compare the event log to actual path, encounters, loot, time and costs. Repeat after fixes, one boss at a time.

### User experience and distribution
- [ ] Check every open action twice, including the minimap, menus, shopping, pack targets, sale list, ledger, guide, bag space and review. Preserve selection, unchecked items and parent view. Close only on explicit dismissal. Escape closes the top layer first.
- [ ] Test all four illustrated style cards under Settings, Apply to All, each individual module, mixed selection and separate color controls. Compare previews with real frame art, borders, buttons and textures across reloads.
- [ ] Record live before and after results per control and style. Test smaller displays, ultrawide, light and dark areas, keyboard focus, no data, long text, tooltip and panel collisions. A fresh tester should identify the next step without coaching.
- [ ] Review a clean installation and an upgrade with no personal setup. Remove obsolete shortcuts, bindings, migration helpers and commands without losing history. Retest public defaults across classes, specs and characters.
- [ ] Confirm name availability, public source link, Issues template, Settings copy link with sharing disabled, CurseForge listing and wiki links. Check installation from a clean ZIP with an independent tester. Hold publishing for successful observed runs.
- [ ] Review repository, issue and release permissions and scan public files and package for secrets and personal information. Separate untrusted reports from builds, publishing privileges and private infrastructure.

### Money, supplies and community
- [ ] Verify shopping outside the instance, hide and reopen, quiet per-item shortages, distinct consumable ranks, item goals and mallet ownership versus quest status. No automatic consumption.
- [ ] Reproduce historical drop recovery with a synthetic five-drop case. Explain eligibility per stack before and after reload. Verify missing, merged, protected or previously sold items cannot sell again.
- [ ] Verify the default for new users is automatic eligible sales on merchant open. Preserve existing Off and Review choices. Check exclusions before first drop, manual overrides, stack totals, per-item receipts and interrupted transactions.
- [ ] Offer bag-space comparisons without deleting items. Rank low-value items by actual space freed and retained earnings. Avoid suggesting equipped, protected or uncertain gear.
- [ ] Document optional TSM, Auctioneer and other supported pricing sources with a no-price fallback. Verify AH recommendations only exceed vendor after fees and farm-specific thresholds. No automatic AH actions.
- [ ] Show personal and broad community net gold per hour side by side for the same method, version and complete timing basis. Test percentage, filters, sample size, stale data, empty and zero baselines.
- [ ] Verify that opting out stops new sharing records and hides comparisons without gaps. Keep personal history, never backfill private runs and allow clearing pending records. Verify copy, paste, cancel and repeat sharing.
- [ ] Include only numeric route, version, class, spec, elapsed seconds, signed net copper and a random per-loop duplicate key. Preview before copying. Explain that pasting data into Google Forms exposes it to Google. Test multi-run batches and repeat submissions. Require explicit Submit. Bundle dated aggregates.

## Product boundaries and repeatability

- [ ] Audit each release for character, account, profession, realm, UI scale and class assumptions. Detect capabilities on login and reload, refresh on bag, profession, spec and zone changes, and expose meaningful overrides. Class reports must not change player settings or gate access.
- [ ] Keep farm selection separate from the research directory. Preserve search, sort, scroll and route on return. Make missing prerequisites actionable and let the player resume a prior run without resetting it.
- [ ] Track route changes by version. Preserve old records and distinguish a different method from a different class using the same path. Never label a class by a wall jump or assume stealth is mandatory.
- [ ] Verify that the same numbered route appears on the dungeon card detail, preview and live guide. Confirm the planned objective list excludes skipped bosses even though their pins remain inspectable. Test optional detours without changing the baseline path.
- [ ] Verify no residual attack buttons, targeting, protected combat bindings, old slash commands, migration helpers or external addon modifications on fresh install and upgrade. Keep manual gameplay and general mechanic warnings.
- [ ] Check the outside shopping reminder, minimap access, commands and vendor policy on a character without healing or mana abilities. Respect manual item goals. Confirm the first-use experience with an independent Rogue tester.
- [ ] Verify reset availability during repeated batches, the next refresh, vendor trip and return. Compare actual elapsed time with the sum of recorded stages and off-route time. Keep the five local indicators advisory.
- [ ] Keep reporting and tips independent of community sharing. Evaluate Google Forms and a private Sheet against the [no-hosting proposal](Farm-Journal-Plan.md#hosted-form-proposal). Never request game files or grant public spreadsheet access.
- [ ] Maintain an evidence record for every new request. Update the relevant checklist before implementing it. Separate superseded requests, simulated checks, live observations and independently reproduced outcomes.

## Retired
Combat automation, targeting, rotation controls and editor, automated consumables, personalized talent or ability coaching, suppression of other addons, mandatory GoldFlux, pyramid routing and old branding are out of scope. Preserve existing save data. Encounter warnings and comparative route research remain active.
