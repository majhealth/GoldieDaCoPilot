# Community checks before a release

Run `python tests/community.py`, `python tests/earnings.py`, `python tests/check.py` and `python tests/ui.py` with Lua 5.1 through Lupa. The tests use synthetic data and an in-memory replacement of the reviewed evidence. No network, client clipboard or live account is involved.

| Item | Automated evidence | Separate release check |
|---|---|---|
| G083 | Off by default, no backfill, disabled form link, clear local receipts, preserve earnings, no comparison in private mode, select and cancel, repeat selection | Use both copy controls in the client. Switch windows, paste and cancel in the browser. Verify the original payload and personal ledger survive. |
| G084 | Signed copper, 27 class and spec combinations, one stable key per run, duplicate and conflict checks, a 50-run selection, rejection of oversized and truncated text | Check the actual clipboard, Google notice, signed-out access, deliberate Submit and private response store with synthetic rows only. |
| G108 | One reviewed clear promotes either unknown or blocked. Corrections and withdrawals replace previous counts. Class, spec, method and version remain isolated. Both community and video sources appear when both apply. | Inspect the prepared release with reviewed data. A successful form submission alone cannot promote a class. |
| G118 | Fewer than 30 loops or five batches keeps the estimate. A qualifying cohort uses total net copper times 0.36 divided by total seconds. Private, future, mismatched or over-90-day results fall back to estimates. Removing a receipt can retract a published rate. | Rebuild the aggregate for each release, verify latest included receipt time and sample size, and inspect the release archive. Keep records and form answers outside the repository. |

## Review and replacement

1. Keep the responder form and its private response store separate from the release workspace. Group rows from one answer under one batch number. Distinct batches cannot establish distinct player identities.
2. Use `parse_batch` in `tests/earnings.py` on the original numeric answer with a batch number and original receipt timestamp in Unix seconds. Reject malformed text before review. Review questionable values separately. A syntactically valid submission alone does not verify gameplay.
3. Prepare the entire approved set outside the repository. Keep original receipt dates when processing corrections. Remove withdrawn entries. The compiler takes a complete replacement and never appends to the installed aggregate.
4. In an isolated release checkout, run `python tests/earnings.py <private-reviewed-json> <release-unix-seconds>`. This rewrites the two aggregate blocks of Main.lua. The only allowed method at present is the Zul’Farrak boss loop version 1. Inspect the resulting diff for aggregate rates and per-spec counts only. Check the timestamps, rerun all four test suites, and inspect the package before distribution.
5. When there are no reviewed runs, leave the aggregate tables empty. Never ship the synthetic test rows as community results.

Community Upload uses one numeric block. Selecting a field never submits it. Clearing local records does not withdraw data already submitted. A form URL and player-facing release still need independent verification.
