# Release process

[Current schedule](Releases.md) · [Category checklist](Delivery.md)

## Intake

Keep one authoritative checkbox per outcome in Delivery.md. Give new items the next unused G number. Never recycle or renumber existing IDs. Merge duplicate requests and keep the original evidence. For a new requirement related to frozen work, link it to the existing ID but schedule the additional outcome independently. Baseline covers checks already completed when the plan began. These internal IDs are independent of older private audit row numbers.

At every request check scope, dependencies, capacity and the schedule. Assign new work to a later planned release only if it fits. Otherwise append a numbered release in releases.json with a deliverable and observable exit test. Update the specialist registers for any new evidence. Regenerate with `python tests/releases.py --write` and check with `python tests/releases.py`. If nothing changes, verify the existing assignment. Never edit generated Releases.md by hand.

Follow the [continuity rule](../AGENTS.md#work-continuity) during intake. A new request does not interrupt the current phase. Resume at the first unfinished gate and continue independent checks while dependencies are pending.

## Acceptance for every release

Apply the [stopping rule](Delivery.md#acceptance-and-stopping-rule) to every checklist row. State the minimum observable outcome before iteration. Once satisfied, record the result and move on. A blocked live check remains open while other tasks proceed. Use the same benchmark protocol for each new dungeon with its own test locations and local reference baseline.

## Cadence and scope

The first sprint starts January 1, 2027. Target a candidate every two weeks. The beta sequence through 0.2.0-beta.52 is frozen. Later versions are forecasts. The active candidate is the first priority. Work on independent research while a live check is blocked, but leave changes for other versions out of the candidate. Keep experiments isolated. Treat cross-dungeon audit tasks as applying to the playable methods at the scope freeze. New methods repeat those tests in their own releases.

Each active or frozen version has a manifest of IDs and acceptance text fingerprints. Status and evidence may change. Do not regenerate frozen fingerprints to pass a check. Freeze each planned version before starting it by recording its reviewed ID and description hashes using the same UTF-8 SHA-256 calculation as tests/releases.py. Record an explicit owner-approved scope change separately if required.

## Sprint sequence

1. Review dependencies, the previous tested package and unresolved defects. For the first beta, review existing local work against the last public build and isolate later changes before packaging.
2. Implement one interaction at a time. Run stored tests and inspect it in WoW using computer use before adding another interacting change. Record build, UI scale, control, expected and observed results in [Validation](Validation.md). Keep private screenshots out of Git.
3. Repeat the previous path after each change, including saved settings and reopen behavior. Run the complete test suite and clean package checks. Never equate simulation with live sign-off.
4. Log each defect immediately with the affected version, G number, reproduction, impact, owner and retest result. A failure of a committed requirement blocks that release. Fix it under its existing gate. Schedule unrelated enhancements later.
5. Hold a candidate if checks fail. Record the delay, cause, revised estimate and dependency impact in the timeline before revising a forecast. Never close an item to meet a date. Require the full observed farm loop and explicit publication approval for CurseForge.
6. Once verified, record release evidence and the actual date in the phase evidence field. Mark the version Released, activate the next frozen version and regenerate the schedule together. No automatic deployment or publication.

## Coverage milestone

[Playable coverage](Farm-coverage.md) is a completion requirement across releases. The beta.64 date is a planning review until the number of qualifying routes is known. Insert separately numbered delivery sprints before that checkpoint and revise its forecast before it freezes. Do not claim the entire catalog is supported on a calendar date alone.

## Forecast changes

The owner moved public v1 after full dungeon coverage. The previous single-dungeon launch is now a package check at beta.52 with the same date and locked tasks. The remaining milestones through beta.64 are internal candidates. Keep all 34 dungeons and wings in research. Show only worthwhile farms with evidence and working guides. Video must cover entry through the final objective. Design and test exits independently. A slower variant stays out. Neither a directory entry nor a forecast date is a launch approval. Public v1 has no fixed date.

## Regression log

- **0.2.0-beta.46 · G006** · Maintainer. Simulated twelve terrain tiles with one zero file ID. Eleven tiles were drawn and the incomplete terrain was labeled usable. Require zero terrain tiles and a labeled route sketch for malformed maps. Fixed by validating all file IDs before drawing. Nine simulated clients passed, including missing, incomplete, wrong, erroring and zero-ID maps. Live verification remains open.

- **0.2.0-beta.46 · G087** · The guide numbered the wall jump and exit as bosses, shifting the last four labels. Simulation passed all nine stages against seven map stops. In-game check pending beyond the first stop.

- **0.2.0-beta.46 · G028** · After a solo UI reload the active run lost about twelve seconds relative to the instance clock. Fixed. Simulation covers repeat reloads and normal re-entry. The first live retest preserved the original offset within two seconds.

## Current blockers

- **0.2.0-beta.46 · G006** · Open. Installation resolved. Both installed files matched after backup and WoW reloaded. Live fallback lacked landmarks and the bug report button overlapped pricing. Live footer and landmark labels verified. The sketch failed visual review. Gold and blue paths, separated pyramid pins and the first preview leg are visible after reload. Native minimap tiles now render in the guide and Journal. Check rare patrols, skipped encounters, wall and return track against actual traversal. The schematic offsets are insufficient for verified locations.
- **0.2.0-beta.46 · G010** · Closed. The isolated client check passed. Movement and recovery remain separate under G007.
- **0.2.0-beta.46 · G007** · Developer replay passed. See [terrace passage](Route-audit.md#terrace-passage) for approach, rejoin and exit evidence. Physical traversal and complete-loop testing remain separate.
## Resolved migration regression

- **0.2.0-beta.46 · G011** · Fixed the false Keep classification for old bag flags. Tested old stack review, fresh copies and explicit exclusions. After reload, the original exclusion remained and nine affected historical stacks retained manual review. No live items were sold.
