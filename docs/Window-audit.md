# G074 window interactions

Run `python tests/window_audit.py` with Lupa available. The replay loads the complete addon into the shared UI fixture, chains show and hide scripts and visits every entry in a simulated Escape sweep. It sends no game input. Actual keyboard focus, draw order, clipping, other addon interaction and physical Escape behavior still need a client pass.

| Repeated action | Expected result |
|---|---|
| Left minimap click outside, right click, menu command, shopping gear | Journal stays open on the chosen tab. |
| Shopping, Sale list and Drop history | The requested list stays visible alongside Supplies & loot. |
| Pack targets from shopping or the Journal | Stones page two remains selected when reopened. |
| Report a bug over pack targets | Consecutive dismissals close the report, targets and Journal in that order. Shopping stays open. |
| Bag space and vendor preview | Escape leaves the Supplies & loot tab visible. Reopening preview retains one unchecked and one checked bound drop. No merchant or sale API is provided. |
| Run ledger, middle minimap click and stats command | Ledger remains open when invoked twice. Dismissing it preserves the parent Earnings tab when present. |
| Guide preview from the Journal | Next selects the second stage. Opening the guide again retains that selection. Escape dismisses preview before Journal. |
| Left minimap click inside the dungeon and Preview on the guide | Opening twice preserves the read-only stage selection while the current live stage stays unchanged. Escape closes the preview and leaves guidance visible. |

Goldie registers one entry in the special-frame list. Its target follows each window’s show and hide callbacks. An unrelated registration remains in place. A hidden placeholder receives no dismissal when the stack is empty. The persistent live guide and shopping panel keep their own minimize controls.
