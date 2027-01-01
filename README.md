# GoldieDaCoPilot

[Player home](docs/Home.md) · [Report a bug](https://github.com/majhealth/GoldieDaCoPilot/issues/new?template=bug_report.md) · [Tips](docs/Home.md#tips)

[Release schedule](docs/Releases.md) · [Delivery checklist](docs/Delivery.md) · [Farm Journal plan](docs/Farm-Journal-Plan.md)

GoldieDaCoPilot helps solo players plan and repeat gold farms in WoW Forever. Check supplies, follow the route, manage drops and compare net gold per hour across runs.

**Version 1 will include all 34 planned dungeons and wings.** The current beta has live guidance for Zul'Farrak. The remaining entries are in development or research. Each farm needs a verified route and a comparison of earnings after travel, supplies, selling and resets.

## How a farm works

1. **Plan** — Browse the Farm Journal, check access requirements and stock your bags.
2. **Follow** — Use map guidance and encounter alerts while you control movement and combat.
3. **Sell** — Review drops, protect upgrades and compare vendor payouts with optional auction pricing.
4. **Repeat** — Track reset availability, split times and earnings in the ledger.

## Planned dungeons and wings for v1

- Alcaz Prison
- Blackfathom Deeps
- Blackmaw Hold
- Blackrock Depths
- City of Dalaran
- Dire Maul East
- Dire Maul North
- Dire Maul West
- Excavation Site: Wetlands
- Gnomeregan
- Krol'dok Stronghold
- Lower Blackrock Spire
- Maraudon
- Ragefire Chasm
- Razorfen Downs
- Razorfen Kraul
- Ruins of Lordaeron
- Scarlet Monastery Armory
- Scarlet Monastery Cathedral
- Scarlet Monastery Graveyard
- Scarlet Monastery Library
- Scholomance
- Shadowfang Keep
- Shaper's Terrace
- Stratholme
- Sunken Temple
- The Deadmines
- The Drowned City
- The Hall of Thanes
- The Stockade
- Uldaman
- Upper Blackrock Spire
- Wailing Caverns
- Zul'Farrak

The roadmap includes Dire Maul North tribute, Dire Maul East Lasher packs, Maraudon’s Princess loop and targeted Lower Blackrock Spire bosses. A profession or door requirement can change which approach pays best. Community comparisons are planned. No run data is uploaded by this build.

[Dungeon directory](docs/Dungeons.md) · [Farm coverage](docs/Farm-coverage.md)

## Class reports

Choose **Farm Journal → Class reports**. Select a row for context. A green plus marks a reported working solo farm. A gold tilde marks a partial or slow attempt. A question mark means evidence is missing. Different farms may cover different bosses. [Sources and route differences](docs/Route-evidence.md) explain the distinctions.

## Appearance

Open **Settings → Appearance**. Choose **All** and click **Apply to All** under a preview, or select **Menu**, **Guide**, **Loot**, **Ledger** or **Alerts** first to change only that group. The color row applies across Goldie and preserves your frame choices. The default is Expedition with Journal colors.

## Beta walkthrough for Zul'Farrak

Open **/gdcfarm menu** or use the minimap icon. Set supply targets by item rank and check the Mallet of Zul'Farrak reminder. Hide the list when you're ready.

## Inside the dungeon

Follow the route through the graveyard and over the wall to skip the pyramid. Install **Dungeon Maps Navigation (DungeonNav)** separately for position guidance and recording successful jumps. You can correct a missed landing manually.

Goldie leaves other addons alone. In Settings, Guide alerts enables Goldie warnings for supported encounters. Alerts off silences Goldie encounter warnings. The old clean and full commands control Goldie only. In Alert options, test the sound and movable text outside combat. A single red pulse is optional and off by default. Route suitability is under review.

### Interrupt cues

Goldie names the enemy cast to interrupt when the game exposes a supported interruptible cast. You choose how to respond. Goldie does not inspect your class, highlight buttons or change targets.

## Preview vendor decisions

Open **Supplies & loot → Preview vendor list** away from a merchant. Uncheck rows to see the remaining total. Preview selections last only until you close the preview. To protect an item from future sales, right-click it in **Drop history**. Right-click again to restore normal checks. Use **Review first** for a fresh confirmation at the merchant.

## After a run

- **/gdcfarm stats** compares recent cash, tracked sales, stage splits and potential gold per hour. The five dots estimate reset availability.
- **/gdcfarm history** shows recorded farm drops and how many matching items are in your bags. Older records can come from Naowh Forever Dungeon Journal.
- **/gdcfarm sales** opens the Sale list beside the shopping list. Check auction candidates and estimated proceeds. GoldieDaCoPilot never posts auctions.
- **/gdcfarm loot** lists tracked items and their current disposition.

**Automatic sales are on by default.** Opening a merchant sells eligible tracked farm loot after checking auction prices and protections. This includes bound gear through rare quality and can include upgrades. Use `/gdcfarm vendor review` before a merchant to require confirmation or `/gdcfarm vendor off` to pause. Hold Shift when opening a merchant to skip that visit.

[Player guide](docs/Home.md) · [Loot rules](docs/Safety.md) · [Validation](docs/Validation.md) · [Changes](CHANGELOG.md)

## Pricing and history prerequisites

Use **TradeSkillMaster** with realm data or **Auctioneer (Auc-Advanced)** with a scan for AH comparisons. Naowh Forever can supply fallback prices. Only one price source is needed. The route and bound vendor checks work independently. **Naowh Forever Dungeon Journal** enables historical recovery. Unique recent soulbound gear from that journal can now sell automatically. Check **/gdcfarm loot** before visiting a merchant.

If a legacy timer included time from another session, use `/gdcfarm trim RUN SECONDS` with the run number and verified extra seconds. This replaces the adjustment and preserves measured splits, money and raw time. Set seconds to zero to undo.

## Help and feedback

[Source code](https://github.com/majhealth/GoldieDaCoPilot) · [Search issues](https://github.com/majhealth/GoldieDaCoPilot/issues) · [Report a bug](https://github.com/majhealth/GoldieDaCoPilot/issues/new?template=bug_report.md)

In game, open **/gdcfarm menu → Report a bug** and press Ctrl+C to copy the link. Include your addon version, route, steps, expected behavior and what happened. Reports are public. Remove names, chat and private details. Never attach your saved variables.
