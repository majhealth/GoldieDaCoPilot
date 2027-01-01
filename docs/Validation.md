# Beta checks

Install the Python dependencies with `python -m pip install -r tests/requirements.txt`, then run `python tests/build.py`. The build checks the two archived files against source, scans for forbidden API and secret patterns, and runs simulated game and UI tests.

## Appearance and navigation · beta 42

- In WoW, verified all four style previews. Applied Modern to all and Royal to Guide alone. The preview gained gold trim while the menu retained its flat edges. All showed mixed styles. Restored Expedition with Journal colors and verified the Settings round trip.
- In WoW, verified palette changes on open panels, repeat opens for Shopping, Pack targets, Bag space, Preview and Run ledger, history paging through First, guide zoom and the absence of calibration in the wall-jump preview.
- Simulations exercise each style globally and individually across the five module choices, all four palettes and all nine classes. Preview navigation covers nine stages in both directions.
- Still needed in WoW — mixed-style reload, every window and style combination, small displays, live wall calibration, encounter cues and a merchant session. No real sales were part of these checks.

## Live test plan

Use the [Farm Journal plan](Farm-Journal-Plan.md) for the screen-by-screen visual and usability checks alongside these functional tests.

- Test alerts with other addons enabled, disabled and absent. Verify no external state changes, then preview, drag, reload, reset and exercise every cue channel. Verify each encounter against the Farm Journal plan.
- Verify identical route suitability information across player classes, Shopping, Sale list and Drop history. Check matching bag counts before and after reload.
- Run the route, compare stage splits with elapsed time, check a missed and successful jump, then confirm the exit and manual reset. Check normal boss mods.
- Test review mode before a merchant. Cancel a batch and verify that no items moved. Check mixed bags, missing stacks and protected gear. Test automatic sales separately with expendable drops and compare actual wallet changes to recorded sales.

- Report a bug opens a preselected GitHub link even with sharing off. Verify copy, paste, Escape, Done, reopening, and restored game input. Check the issue form without submitting.
