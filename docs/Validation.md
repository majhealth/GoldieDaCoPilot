# Beta checks

Install the Python dependencies with `python -m pip install -r tests/requirements.txt`, then run `python tests/build.py`. The build checks the two archived files against source, scans for forbidden API and secret patterns, and runs simulated game and UI tests.

## Live test plan

- Open the menu and preview a warning. Check readability at your UI scale.
- Enter solo, enable enemy nameplates and compare a visible heal, ward and hazard with the banner. Confirm normal keys work and warnings clear.
- Miss the wall once and verify stage 4 stays active. Land, pause, reach stage 5 and check the next run after reloading.
- Compare the ledger with wallet changes and one confirmed reset. Verify a reload creates no duplicate entry.
- Set `/goldatlas vendor review` before visiting a merchant. Then uncheck a stack, cancel and verify inventory. Test stale stacks independently before approving a real sale.

- Check `/goldatlas spec` after a talent swap. Check both Feral roles, early ward reminders and threshold warnings with a safe pull. Verify auto-sale separately with expendable tracked drops only.
