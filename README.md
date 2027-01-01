# GoldieDaCoPilot

Plan a solo Zul'Farrak run, learn the wall skip and compare what you earned across runs. This beta supports the nine-stage Zul'Farrak route in WoW Forever.

## Before you enter

Open **/gdcfarm menu** or use the minimap icon. Set supply targets by item rank and check the Mallet of Zul'Farrak reminder. Hide the list when you're ready.

## Inside the dungeon

Follow the route through the graveyard and over the wall to skip the pyramid. Install **Dungeon Maps Navigation (DungeonNav)** separately for position guidance and recording successful jumps. You can correct a missed landing manually.

The menu offers one optional solo spec for your class. All routes work with any build. GoldieDaCoPilot records checkpoints, wall crossings and rare sightings. Full mode keeps boss alerts. Guide alerts show local warnings for selected ZF casts, adds and visible healing wards. They depend on readable enemy events and nameplates. Quiet mode pauses DBM only while the solo ZF guide is visible. Use /gdcfarm full to restore alerts.

### Interrupt cues

With the solo guide open in quiet mode, target a casting enemy. A teal outline marks a ready interrupt. Amber indicates conditional control such as a stun, which can fail on immune enemies. The cue uses your current spellbook, form, resource availability, range and cooldown. It clears when the target or cast changes. The game must expose the cast and spell checks. Macros must resolve to a spell for button highlighting on Blizzard or Ellesmere bars. Your bindings and actions stay under your control.

## After a run

- **/gdcfarm stats** compares recent cash, tracked sales, stage splits and potential gold per hour. The five dots estimate reset availability.
- **/gdcfarm history** shows recorded ZF drops and how many matching items are in your bags. Older records can come from Naowh Forever Dungeon Journal.
- **/gdcfarm sales** opens the Sale list beside the shopping list. Check auction candidates and estimated proceeds. GoldieDaCoPilot never posts auctions.
- **/gdcfarm loot** lists tracked items and their current disposition.

**Automatic sales are on by default.** Opening a merchant sells eligible tracked ZF loot after checking auction prices and protections. This includes bound gear through rare quality and can include upgrades. Use `/gdcfarm vendor review` before a merchant to require confirmation or `/gdcfarm vendor off` to pause. Hold Shift when opening a merchant to skip that visit.

[Player guide](docs/Home.md) · [Loot rules](docs/Safety.md) · [Validation](docs/Validation.md) · [Changes](CHANGELOG.md)

## Pricing and history prerequisites

Use **TradeSkillMaster** with realm data or **Auctioneer (Auc-Advanced)** with a scan for AH comparisons. Naowh Forever can supply fallback prices. Only one price source is needed. The route and bound vendor checks work independently. **Naowh Forever Dungeon Journal** enables historical recovery. Unique recent soulbound gear from that journal can now sell automatically. Check **/gdcfarm loot** before visiting a merchant.

If a legacy timer included time from another session, use `/gdcfarm trim RUN SECONDS` with the run number and verified extra seconds. This replaces the adjustment and preserves measured splits, money and raw time. Set seconds to zero to undo.

## Help and feedback

[Source code](https://github.com/majhealth/ZF-Solo-Farm) · [Search issues](https://github.com/majhealth/ZF-Solo-Farm/issues) · [Report a bug](https://github.com/majhealth/ZF-Solo-Farm/issues/new?template=bug_report.md)

In game, open **/gdcfarm menu → Report a bug** and press Ctrl+C to copy the link. Include your addon version, route, steps, expected behavior and what happened. Reports are public. Remove names, chat and private details. Never attach your saved variables.
