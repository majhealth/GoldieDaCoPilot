# GoldieDaCoPilot delivery checklist

[Design and acceptance criteria](Farm-Journal-Plan.md) · [Live checks](Validation.md) · [Loot safeguards](Safety.md)

A check covers only the specific observation described. Open rows include partially implemented features. The first release still requires a successful recorded solo loop.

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
- [x] Remove boss-mod suppression, run-panel hiding, scanner repositioning and class-based interrupt suggestions from the implementation. Retain read-only sightings and guide positioning through DungeonNav. Verify class-neutral Healing Wave in simulations.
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

## Sharing and distribution
- [ ] Compare personal and community rates and signed difference per versioned farm. Include sample size, freshness, optional class/spec filters and no-data states. Keep external examples separate.
- [ ] Implement optional minimal export, opt-out hiding comparisons, no private backfill, clear export, copyable link and file location. Preserve local tracking. No companion software.
- [ ] Validate browser parsing, preview, explicit upload, isolated validation, duplicate and abuse controls, aggregation and bundled snapshots before enabling collection. No raw files on home systems.
- [ ] Verify public issue link copy and reporting from Settings and CurseForge, wiki, command list, migration notes, dependency labels and independent tester handoff. Check release permissions, privacy, secrets, ZIP contents and clean upgrade. Hold CurseForge publication for live sign-off.

## Retired
Combat automation, targeting, rotation controls and editor, automated consumables, personalized talent or ability coaching, suppression of other addons, mandatory GoldFlux, pyramid routing and old branding are out of scope. Preserve existing save data. Encounter warnings and comparative route research remain active.
