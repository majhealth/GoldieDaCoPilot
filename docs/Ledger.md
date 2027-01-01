# Loot, cash and lockouts

Drag the ledger out of combat to move it. Each character saves its own position. Use `/gdcfarm resetui` to reset both the ledger and guide positions.

Click the timer or use `/gdcfarm stats` to see the latest five runs. Cash is the observed wallet change inside. Sold is tracked proceeds confirmed through this addon. The hourly rate uses active time inside. Potential includes current eligible unsold vendor stock and estimated net auction proceeds for the latest run. Prices come from TSM, Auctioneer or Naowh Forever. Recovered gear sales without a known run stay in the sales log and are excluded from individual run totals. The lower of the listing and reference estimates is used when both are available. Unpriced auction items add zero. Posting deposits and actual auction payouts are not tracked. Repairs, consumable replacement, downtime, third-party vendor sales and AH settlement may be missing. Treat the rate as a comparison between runs.

The five dots estimate ZF resets for this character. A successful English ZF reset message starts one hour on a single slot. Red means more than five minutes, yellow means five minutes or less and green means available. Click the timer or use `/gdcfarm stats` for individual countdowns. The earliest expiry appears first. Each slot refreshes independently.

Entering, dying, releasing, reloading, leaving or returning does not consume a reset. A confirmed reset closes a run. A different DungeonNav instance copy also starts a separate ledger entry. If a matching copy is unavailable, a gap of two hours or more since the last observation starts a new session. Neither fallback spends a reset. A missed reset can still combine short visits. Other trackers' entry timestamps do not count as resets. The [Forever hotfix](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-18-2026/2403040) gives the five-per-hour limit. Exact server availability can differ. Follow game warnings.

## Times

Splits measure active dungeon time from one route checkpoint to the next. Reloads and time outside pause or preserve elapsed time. A numeric stage jump does not earn a split. Stage averages include only recorded legs. Overall mean time includes reset runs reaching Exit without a recorded numeric skip. Rates use active dungeon time.

## Outside expenses and sales

For example, `/gdcfarm account 12 5000 15000 1800` records 50 silver in costs, 1.5 gold in outside receipts and 30 minutes of extra time for run 12. Repeat the command with corrected totals to replace them. Use zeroes to clear. Only enter extra expenses (repairs, used supplies, lost deposits), net auction receipts and other sales missing from tracked cash. Never add a tracked vendor sale again. Rates use combined time. The potential figure includes bag estimates and is not settled income.
