# G117 forecast audit

Run `python tests/economy.py` with the project's Lua test environment. The test checks one beta guide and eight unpublished variants. It compares Goldie's calculations with independently summed copper values, expected NPC groups and item counts, checks repeated rows, and repeats each rate at three cycle lengths. All 27 cycle comparisons passed. The inputs come from the [earnings register](Earnings.md). This offline audit checks arithmetic only.

## Time sensitivity

Rates below assume successful loops. Each row uses its own all-in cycle time, capped at five starts per hour. The last column adds three minutes to every loop for travel, bag management or other delays. Include failed attempts in measured elapsed time. Do not add that overhead twice.

| Method | Basis | Minutes | Gold per loop | Gold/h | Gold/h with delay |
| --- | --- | ---: | ---: | ---: | ---: |
| Zul'Farrak boss loop | Gear | 12 | 10.8193 | 54.10 | 43.28 |
| North, charge bypass | Estimated net | 15 | 16.5000 | 66.00 | 55.00 |
| North, Mol'dar | Estimated net | 17 | 15.4849 | 54.65 | 46.45 |
| East, Lashers | Three vendor items | 12 | 6.5166 | 32.58 | 26.07 |
| East, Lashers and herbs | Three vendor items | 12 | 6.5166 | 32.58 | 26.07 |
| Maraudon, Princess | Boss estimate | 12 | 3.5000 | 17.50 | 14.00 |
| Maraudon, three bosses and herbs | Boss estimates | 12 | 8.1500 | 40.75 | 32.60 |
| Lower Spire, Wyrmthalak | Vendor items | 12 | 3.0848 | 15.42 | 12.34 |
| Lower Spire, two bosses | Vendor items | 12 | 3.6914 | 18.46 | 14.77 |

Only the North rows subtract a cost allowance. The other rows exclude operating costs. Comparing them as net earnings would be misleading. A one-gold expense per cycle reduces a five-cycle rate by 5g/h. The same expense reduces the 15-minute North rate by 4g/h.

## What could change the result

- **Zul'Farrak.** Twenty-three equipment rows omit coin, cloth, extra enemies, chests, rares and enchanting. Reaching 80g/h at five cycles would require an additional 5.18g per cycle after expenses. The closing wallet alone cannot verify that difference. Capture the opening balance, per-loop loot, actual sales and costs over the same five runs.
- **North.** The King and Tribute chest use gross estimates. The key route models ten Mol'dar equipment drops. Losing a further 3g chest slot reduces the key route by about 10.59g/h at 17 minutes. A failed key attempt adds unmodeled time. Verify successful pickups, actual guard engagement and chest contents on each [door approach](Tribute.md).
- **East.** Keeping 70 kills and the observed frequencies, the lower and upper stack sizes give 22.69 to 42.47g/h. At midpoint quantities, ten fewer kills remove 4.65g/h. Gathering must add more than 1.63g per loop after fees to compensate for stretching a 12-minute route to 15 minutes. Verify actual pack sizes, herb counts and realized proceeds. These scenarios are sensitivity tests, not confidence intervals.
- **Maraudon.** The model uses per-boss totals without individual probability rows. Confirm those totals from actual drops, recovery costs and route-specific receipts. The long route has no herb revenue yet. With 8.15g from bosses it matches the short route's 17.50g/h at roughly 27m57s per loop.
- **Lower Spire.** Zigris adds 0.6066g per cycle in the vendor model. Against Wyrmthalak alone at the entry cap, the longer loop must finish within roughly 14m22s to match that rate. Moving both potion stacks from the assumed midpoint of three to one or five changes the two-boss result to 18.08 or 18.83g/h. Verify stack distributions, alternate sales and skip times. A buyer payment for the Heart must replace its vendor credit, never add to it.

Before comparing routes for release, collect complete entry-to-loot evidence and measured net receipts including exit, reset, selling and return time. Separate methods and versions, record unsuccessful attempts, and retain creator claims as separate context. No draft earns guide approval from these checks.
