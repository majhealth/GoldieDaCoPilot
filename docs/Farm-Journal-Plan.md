# GoldieDaCoPilot · Farm Journal plan

[Delivery checklist](Delivery.md) · Implementation in progress • First release gate: one complete Zul’Farrak loop

The directory opens class reports for the selected method. Use the [evidence rules](Route-evidence.md#evidence-policy) and preserve the selected variant on return. Verify by replay and video before optional cross-class player testing. No player needs to gather route points.

A first-time solo player should be able to choose a suitable farm, reach it, run it without a video, exit, sell and understand the return on their time. A repeat player should be able to resume in one click. Keep combat manual. No personal client settings, character names, class-specific bindings or combat automation in Goldie.

## Product decisions · supersede previous suppression and build recommendations

### Appearance

Settings opens four side-by-side cards with a miniature window and button rendered by the same drawing code as the live controls. Modern, Expedition, Royal and Classic change the frame treatment independently of color. All applies one style everywhere. Menu, Guide, Loot, Ledger and Alerts allow individual choices. Indicate mixed styles and the current choice. Preserve data, layout and behavior. Use original drawing code and the client's own interface textures with no dependency on another UI addon.

### Visual hierarchy

- Use five reset lights shared with the guide’s timing rules. Green means ready, amber means five minutes or less, red means occupied. Vary shape too. Hover for exact countdowns. Remove the duplicate journal subtitle.
- Prefer familiar icons and status marks with hover details across all pages. Keep short labels for unfamiliar actions and urgent instructions. Test without color, at smaller UI scales and with the timer changing while open.

### Independent encounter warnings

- Leave every other addon alone, including boss alerts, sounds, timers, maps and dungeon tracking. Never silence, hide, reconfigure or reactivate another addon. Preserve player choices even when another alert duplicates Goldie. Deduplicate only Goldie’s own events. Retain old commands as Goldie-only preferences.
- [x] Provide a text-only movable warning with no idle panel. Give text, size, sound and a single optional soft red tint independent controls. Default the tint off. Include out-of-combat preview, drag to save, reset, timed dismissal and click-through live warnings.
- [x] Inspect the preview outside ZF in WoW. Confirm the sample is readable, the sound plays, dragging works and reset dismisses it. Nine-class simulations cover the basic controls.
- [x] Verify preview pulse and persistence across reload in WoW.
- [ ] Test real combat timing in-game. Check overlapping casts, interrupted casts, simultaneous adds, deaths, stealth, re-entry, group changes and transitions. Keep urgent instructions visible first. Never strobe or replay the same cue every frame.
- [ ] For **every farm and every fight** inventory bosses, trash packs, patrols, optional encounters, rares, summons, post-kill threats and hazards. Record trigger, evidence, short action wording, priority, duration, dismissal, repeat rule and fallback when data is unavailable. Include an explicit no-warning decision for routine fights. Test each trigger and non-trigger with stored fixtures and observed runs before claiming coverage.
- [x] Use encounter actions such as “Interrupt Healing Wave” and “Destroy the healing ward”. Retire class-specific ability coaching. Do not prescribe rotations, talents or forms. Do not perform actions for players.

### Route suitability for everyone

- [ ] Each farm card should summarize fit and open a complete class-by-spec view for that exact route. Every player sees the same information regardless of their current class. Remove personalized recommendations. Let anyone start a route.
- [ ] Record demonstrated, conditional, untested and unsuitable results separately. Show requirements such as stealth, alternate skips, gear and consumables, source, build, date and repeatability. Unknown does not mean impossible. Distinguish a single clear from reliable gold farming.
- [ ] Research ZF wall jump for Rogue, Druid and alternatives. Test whether stealth is actually required. Investigate broad Maraudon viability separately for each route. Neither “only Rogue and Druid” nor “all classes” is established. Apply the same evidence standard to Dire Maul, LBRS and future farms.
- Keep opt-in aggregate class/spec comparisons separate from recommendations. No talent or identity exports.

### Visual direction and privacy

Use ExehnTV’s DungeonJournal as the primary visual reference. Use warm brown panels, brass borders, gold headings and a two-column gallery of illustrated routes as the catalog grows. Keep the route title readable over art. Match settings, alerts, supply and sales screens. Improve image sharpness and small text contrast.

Use an existing hosted form for voluntary numbers only. No player files, dedicated website, companion app or home infrastructure. Keep public reports separate from release credentials. This proposal enables no collection.

## 1 · Establish the reference and the route evidence

- [ ] Compare the installed Dungeon Journal home, selection, search, tabs and hover states in game. Use illustrated cards with a legible shaded title area, persistent selection and independent hover feedback. Use original or permitted game artwork and a fallback when missing. No Journal dependency for browsing.
- [ ] Borrow the next-instruction focus of navigation apps, the searchable categories of desktop settings and the aligned figures of a financial statement. Use one Goldie window, type scale, spacing, surfaces, scroll behavior, tab order, tooltips and button states throughout.
- [ ] Research WoW Forever videos, walkthroughs and measured runs. Record source link, date, patch, timestamps, route variant, entry through final loot, skips, mandatory items, gear assumptions, tested classes/specs, failures, timing scope and price assumptions. Separate demonstrated, plausible and unknown viability. Never promote a best run to a community average. Keep unconfirmed and low-return farms out of the Journal. Plan and test exit paths separately when footage ends after loot.
- [ ] Start with ZF wall jump, skipping the pyramid. Investigate Dire Maul East Lashers, Dire Maul North Tribute, Maraudon variants, Lower Blackrock Spire and other documented farms. Give each route its own version, checkpoints, recovery paths, loot policy and validation record. Only playable guides enter the selector.

## 2 · Build the screens around player decisions

| View | First thing to understand | Primary action and recovery |
| --- | --- | --- |
| Farm Journal | Which route suits me? Searchable left list and illustrated cards with aligned Your g/h, Community g/h and signed difference. Sort by rate or fit. | Select a card to preview. Keep search, selection and scroll on return. Clear empty searches in one click. |
| Route preview | Entrance, map, time, prerequisites, all researched class/spec options, evidence and risks. | Start guide or resume. Offer directions to missing supplies. |
| Supplies | What am I short of? Show item icon, name and quantity needed first. | Edit supply goals by rank. Keep Sales adjacent, collapse and reopen easily. |
| Guide | Where next? One prominent instruction with distance, continuous path, route stage and compact elapsed time. | Movable and collapsible. Recover a missed turn or landing, pause or resume. Keep the center clear. |
| Earnings | What did I earn and where did time go? | Expand a loop for runs, splits, deaths, drops, cash, attributed sales, expenses and unrealized estimates. |
| Sales | What will sell, what stays, and why? | Auto, review and off visibly distinct. Protect a drop, review eligible stacks and inspect actual receipts. |
| Settings | What changes when I click? Same sidebar, header, margins and controls as the Journal. | Group Guide, Alerts, Supplies, Selling, Display and Privacy. Plain labels, short consequence text, current value, scoped restore and undo. Keep advanced controls collapsed. |
| Share runs | What leaves my machine? | Show the form link separately. Export auto-selects the calculated batch for one copy and paste. Show how to cancel and opt out. |

Use one emphasized action per view. Secondary actions stay quiet. Use words and icons alongside color. Distinguish selected, hovered, pressed, disabled, active and unavailable. Keep critical information visible without hover. Avoid modals during movement. Back returns to the last selection. Escape closes the top layer first.

## 3 · Validate a complete farming cycle

- [ ] Route from the actual current position to the right entrance. Compare feasible walking, riding, known flight paths, boats, portals and available cooldowns by travel time. Account for faction, cost and unavailable connections. Recalculate after zoning or diversion. When position is unknown show a named landmark and manual recovery. Never spend or move automatically.
- [ ] Confirm the selected instance before advancing. Validate native position and facing, including the landmark fallback without coordinates. Only external AH quotes are optional. Check skips, rare detours, wards, encounter warnings, optional interrupt cues and automatic recording of successful jumps. Never replace a good path with a failed attempt. Verify that other addons remain untouched throughout.
- [ ] Guide from the last profitable objective to loot, exit, manual reset and re-entry. Track distinct instances separately from reset confirmations. Test deaths, reloads, failed resets and same-instance returns. Verify actual Forever limits before promising availability. Use five status lights with count, next expiry and uncertainty in the tooltip.
- [ ] After a batch, full bags or lockout, guide to an accessible vendor and back. Track only acquired quantities still present. Protect existing inventory, equipped or excluded items and uncertain matches. Recheck before sale, skip already sold items, compare net AH proceeds against vendor value, and explain missing prices. Cover materials, cloth needs, BoEs and bound drops. No automatic auction posting or deletion.
- [ ] Preserve existing routes, local history, protections and slash commands on upgrade. Simulate sales before any authorized live merchant test.

## 4 · Measure and share fairly

- [ ] Define a complete session from starting travel through the final vendor return, including resets, deaths, idle time and travel once. Distinguish individual dungeon splits from full-session results. Keep partial sessions visible locally and label exclusions. Attribute later sales once. Show cash and confirmed proceeds less tracked costs separately from unsold potential.
- [ ] Compare the same route, version and timing basis. Divide total realized net gold by total elapsed hours. Label this a time-weighted rate across submitted loops. Show sample count, freshness and optional class/spec filters. Difference = (personal / community − 1) × 100. Hide percentages for missing or nonpositive baselines. Show insufficient data instead of invented rates. Explain voluntary sampling.
### Community clear evidence

G107 and G108 extend the method-specific class reports. A badge never controls which runs can be submitted. An opted-in solo completion can overturn a prior blocker or unknown. Capture class and specialization during the run, before a later respec. Publish only reviewed counts keyed by route, version, class and spec. Corrections replace the aggregate on the next release. A form submission alone cannot change other players’ badges. No character names or raw submissions in the package.

## Community Upload menu

Place **Community Upload** in the main menu. Keep all three steps visible together. Emphasize one action at a time. Returning from the browser must preserve the prepared batch and position. Show no personal identifiers.

1. **Open the form** · Select link → Ctrl+C. Paste into the browser address bar and press Enter. Keep the form open. If already open, go straight to step 2.
2. **Copy your runs** · Return to Goldie. Select run data → Ctrl+C. Show the number of eligible runs and a preview of the fields. The player never types or calculates values.
3. **Paste and submit** · Switch to the form. Click its single field, press Ctrl+V and choose Submit. Check the confirmation in the browser.

Keep link and batch controls separate. Do not change focus on its own when the player returns. Display “Selected • Press Ctrl+C” after selection. Do not claim automatic copying, launch a browser, simulate keys or mark a run submitted on selection. Explain sharing off, no complete runs and form unavailable without creating dead links or empty submissions. Preserve local tracking and allow the player to close and resume.

### Hosted form proposal

**G089 evaluation.** A hosted paragraph field and a private response Sheet meet the no-server and single-paste requirements. The [Google response destination guide](https://support.google.com/docs/answer/2917686?hl=en) treats the Sheet as a separate resource. Audit access to both, including former collaborators. Keep editor access restricted, responder summaries off, and any public bug report or donation links separate from submissions. Do not share the Sheet link. Use [paragraph validation](https://support.google.com/docs/answer/3378864?hl=en) as a first filter and validate again offline. A numeric prefix is required before storage to avoid treating arbitrary text as a formula. Reject older test formats. Pasting may expose data to Google before submission. A player can cancel without affecting the local ledger. Publishing awaits the signed-out and synthetic checks in G064.

This replaces the earlier file-export and custom upload page proposal. No form is live.

1. Opt in to sharing. Leave personal tracking independent. When off, hide comparisons and stop generating records. Never backfill previously private runs. Allow clearing pending summaries and explain that clearing does not withdraw previous submissions.
2. For each completed loop generate a stable random duplicate key for that loop alone. Show the player the farm, route version, class, spec, elapsed seconds including downtime and realized net copper. Encode numeric fields only. Exclude character, account, realm, precise time, coordinates, inventory, chat and payment details.
3. **Export runs → Ctrl+C → paste once into the form → Submit.** Goldie calculates all values and groups every eligible completed loop into a single compact text block with semicolons between records. Show the run count and date range locally. Exclude private history, partial runs and identifiers. Focus a multiline edit box and select the entire block automatically. [Direct clipboard writing is protected in WoW Forever](https://warcraft.wiki.gg/wiki/API%3ACopyToClipboard). Never claim a copy or submission succeeded without evidence. Re-exporting a run must retain its original duplicate key.

   Use one required paragraph field on a bookmarked Google Form. Provide the plain form link in the GitHub player guide and a separate selectable link in Goldie before export so copying it cannot overwrite the run block. Keep player numbers out of URLs. No calculations, manual field entry, file browsing or per-run submissions. Validate multi-run paste, signed losses, long batches, line endings, interrupted retries and copy focus with synthetic data. Reject truncation explicitly.

4. Use a responder-only link with no email collection, attachments, public results or edit access. Verify the signed-out experience. Apply [response validation](https://support.google.com/docs/answer/3378864/set-rules-for-your-form) and keep the [linked Sheet](https://support.google.com/docs/answer/2917686?hl=en) private. Test cancellation, link changes, bogus input, repeated submissions and signed losses with synthetic data before launch.
5. Treat all submissions as unverified. Recheck field count, allowlisted numeric codes, valid class/spec combinations, bounds, duplicates and outliers before aggregation. Never execute submitted formulas or scripts. Quarantine suspicious batches. Anonymous forms cannot authenticate gameplay or ensure one submission per player. Suppress unreliable results. Publish only reviewed dated aggregates in addon updates. No home server, raw file processing or public Sheet.

## 5 · Computer-use sign-off for every iteration

Baseline observation: the current shopping panel showed one shortage with four similar controls. Test whether a player sees the shortage before the controls. The Journal tabs and alert preview were also inspected on an ultrawide display. Multi-scale and in-fight checks remain open.

- [ ] For each row in section 2 capture the live in-game view before and after changes. Record build, resolution, UI scale, state, expected result, observed result, defect and retest. Keep private screenshots out of releases.
- [ ] Functional pass: exercise every control, hover, scroll, back, close, reopen, resize, saved setting and reload. Test empty, populated, long translated names, large numbers, missing data, sharing off, no prices and missing integrations.
- [ ] Visual pass: test standard and ultrawide layouts at multiple scales, light sand and dark interiors. Check legibility, contrast, hit areas, clipping, tooltip placement, alignment, path gaps and overlap with minimap, chat, bars, meters, quests and nameplates. Keep essential cues visible without color.
- [ ] Usability pass: after five seconds identify the selected route, likely earnings and next step. Find vendor exclusions, disable sharing, resume the route and explain actual versus potential income without instructions. Record hesitation, wrong clicks and recovery. Repeat with a fresh tester before claiming human validation.
- [ ] Run automated regressions and the live checks in [Validation](Validation.md). Fix and repeat failures. Mark simulated, visually inspected and player-tested separately. Require a successful observed ZF loop and reconciled ledger before marking ZF verified. Repeat per new route. Review release privacy and packaging before CurseForge publication.

## Support

Keep Report a bug in Settings → Help, independent of community sharing. Use the same selectable link treatment as Share runs. Verify the public issue form from the game and CurseForge preview before release.
