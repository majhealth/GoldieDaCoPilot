# GoldieDaCoPilot

GoldieDaCoPilot helps solo players plan and repeat gold farms in WoW Forever. Check supplies, follow the route, manage drops and compare net gold per hour across runs.

**Playable beta guides** include the Zul'Farrak boss loop and Felwood Toxic Horrors. The Farm Journal also has eight route previews. Use **Next** for the second page or search for the farm name.

| Dungeon | Routes to preview |
| --- | --- |
| Dire Maul East | Lasher packs, Lashers + herbs, Bosses + satyrs |
| Dire Maul North | Tribute, Key Tribute |
| Lower Blackrock Spire | Three bosses |
| Maraudon | Princess, Bosses + herbs |

Previews let you inspect the steps while live navigation and earnings are under review. Version 1 will feature confirmed solo farms worth repeating after travel, supplies, selling and resets.

## How a farm works

1. **Plan** — Browse the Farm Journal, check access requirements and stock your bags.
2. **Follow** — Use map guidance and encounter alerts while you control movement and combat.
3. **Sell** — Review drops, protect upgrades and compare vendor payouts with optional auction pricing.
4. **Repeat** — Track reset availability, split times and earnings in the ledger.

The roadmap includes Dire Maul North tribute, Dire Maul East Lasher packs, Maraudon’s Princess loop and targeted Lower Blackrock Spire bosses. A profession or door requirement can change which approach pays best. Community comparisons are planned. No run data is uploaded by this build.

## Beta walkthrough for Zul'Farrak

Open **/gdcfarm menu** or use the minimap icon. Set supply targets by item rank and check the Mallet of Zul'Farrak reminder. Hide the list when you're ready.

## Inside the dungeon

Follow the route through the graveyard and over the wall to skip the pyramid. Goldie uses game landmarks and camera estimates when available. Estimates cannot confirm a jump. Use Landed after reaching the wall if needed.

Goldie leaves other addons alone. In Settings, Guide alerts enables Goldie warnings for supported encounters. Alerts off silences Goldie encounter warnings. The old clean and full commands control Goldie only. In Alert options, test the sound and movable text outside combat. A single red pulse is optional and off by default. Route suitability is under review.

## After a run

- **/gdcfarm stats** compares recent cash, tracked sales, stage splits and potential gold per hour. The five dots estimate reset availability.
- **/gdcfarm history** shows recorded farm drops and how many matching items are in your bags. Older imported records are retained for review.
- **/gdcfarm sales** opens the Sale list beside the shopping list. Check auction candidates and estimated proceeds. At the auction house, check the proposed price and click **Post** for each eligible stack.
- **/gdcfarm loot** lists tracked items and their current disposition.

**Automatic sales are on by default.** Opening a merchant sells eligible tracked farm loot after checking auction prices and protections. This includes bound gear through rare quality and can include upgrades. Use `/gdcfarm vendor review` before a merchant to require confirmation or `/gdcfarm vendor off` to pause. Hold Shift when opening a merchant to skip that visit.

[Player guide](docs/Home.md) · [Loot rules](docs/Safety.md) · [Validation](docs/Validation.md) · [Changes](CHANGELOG.md)

## Optional pricing and local history

Use **TradeSkillMaster** with realm data or **Auctioneer (Auc-Advanced)** with a scan for AH comparisons. Naowh Forever can supply fallback prices. Only one price source is needed. The route and bound vendor checks work independently. Goldie tracks its own drops. Uncertain historical stacks require manual review. Check **/gdcfarm loot** before visiting a merchant.

## Help and feedback

[Player home](https://github.com/majhealth/GoldieDaCoPilot/blob/main/docs/Home.md) · [Source code](https://github.com/majhealth/GoldieDaCoPilot) · [Search issues](https://github.com/majhealth/GoldieDaCoPilot/issues) · [Report a bug](https://github.com/majhealth/GoldieDaCoPilot/issues/new?template=bug_report.md)

In game, open **/gdcfarm menu → Report a bug** and press Ctrl+C to copy the link. Include your addon version, route, steps, expected behavior and what happened. Reports are public. Remove names, chat and private details. Never attach your saved variables.
