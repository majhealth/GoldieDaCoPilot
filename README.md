# Zul'Farrak Solo

A solo farming guide for the English World of Warcraft Forever client. Beta 0.1.0-beta.15 targets interface 16001. The route takes the wall jump and skips the pyramid event.

[Wiki](https://github.com/majhealth/ZF-Solo-Farm/wiki) · [Guide](docs/Home.md) · [Rogue testing](docs/Rogue-testing.md) · [Beta ZIP](https://github.com/majhealth/ZF-Solo-Farm/releases/download/v0.1.0-beta.15/ZulFarrakSolo-0.1.0-beta.15.zip)

## Install

Extract the ZulFarrakSolo folder under _forever_/Interface/AddOns. Check that ZulFarrakSolo.toc sits directly inside that folder. Enable the addon and reload. If your client does not find the new folder, restart WoW.

Install **Dungeon Maps Navigation** (folder DungeonNav, tested with 2.9.8) separately for position, terrain, route drawing, wall calibration and kill-based stage advancement. A missing dependency prompts at login. You can still use the fight controls and ledger without it. No personal UI pack or third-party code is bundled.

## Rotation Studio

Open **/zfsflow** to edit [28 solo profiles](docs/Class-plans.md), arrange learned attacks and set recovery cues. Check your detected plan with **/zfscheck**.

## First run

1. Type **/zfskey** outside combat. Click **Change key** to capture a free letter, digit or F1–F12. Escape cancels. F6 is the initial choice. The temporary binding requires the solo guide in ZF. If your key is occupied, choose another.
2. Open **Choose consumables**. Check each permitted rank separately. All items start unchecked. The number beside an item is the amount carried. Use + and - to set its packing target. Shift changes it by five. Set zero to mute that item. A packing target never enables use. Enabling a rank for the first time suggests three potions, five bandages or one stone unless you already set its target.
3. Use the shopping list outside instances. Left-click the ZF minimap icon to reopen it, right-click for all commands or middle-click for the ledger. In ZF, an amber line flags shortages out of combat. No chat or sound reminder. Only eligible checked mana potions compete on vendor price. Recheck bandage skill, item requirements, shared cooldowns and stock before a pull. Protected item choices refresh outside combat.
4. The detected class and trained spells determine the choices. Click a setting to cycle forward, right click to reverse. Check your choices after learning spells. Rogue and warrior profiles can use bandages and healing potions. Warlocks can use a Healthstone. Pet heals heal the pet. Some options are defensive abilities without healing.
5. For the [pre-pull sequence](docs/Class-plans.md#pre-pull-healing), start unshifted and out of combat. Target the enemy, keep the cursor away from enemies and support tiles and tap your key. Hover Sustain, Rescue or Mana and tap the same key for that action. The glow is a recommendation. The secure button cannot change spells from health, mana or cast percentage alone. Rescue does not cancel casts. With [Return On](docs/Class-plans.md#returning-to-form-after-a-heal), move off the healing tile when ready and press the main key to shift back in combat. Health affects the cue only. Repeated presses include a channel guard. The normal spell queue, cooldowns and target restrictions still apply. The Druid sequence resets on target or combat change. Adjust the pack threshold in **/zfsflow**. Hover AoE and tap your key for the learned pack spell. Ground effects center on yourself. Hostile mouseover is initially on for caster Druids. Hover a living hostile in combat to cast Moonfire without switching targets. It applies to any hostile unit. Move off all units and tiles for the normal rotation. Disable it in controls if you prefer.
6. Follow the stage cues. Combat instructions use the selected stage, visible units and readable casts. Confirm your target yourself. Use Back or Next to correct the stage. At stage 4, line up on the block, press Mark, jump, then press Save on the terrace and Landed to continue. The initial block bearing is approximate. The route uses sparse waypoints and some direct bearings. It does not detect obstacles.
7. Click the header timer for **Run ledger**. After leaving, reset through WoW. Successful English ZF reset messages separate runs. Reloads and immediate re-entry without a reset resume the prior run. The header counts remaining entries out of five in a rolling hour. It merges per-character ForeverAIO records and enabled Naowh tracker entries for ZF, de-duplicating matching times. The counter is an estimate, not a server query. Missed resets, previous sessions and long absences can cause discrepancies. It never resets an instance for you.
8. At the merchant, click **Review ZF loot**. Uncheck anything to keep, then confirm. This addon never sells on merchant open. Other junk sellers may act independently. The list rechecks stack identity, quantity, price and eligibility. Items merged into old stacks are excluded. With no compatible Ellesmere bag protection data the fallback is grey items only. With the bag integration additional low-value goods and eligible bound gear can appear. Cancel to sell nothing.

## Commands

| Command | Purpose |
| --- | --- |
| /zfs | Show or hide the guide. Preview outside the instance |
| /zfskey | Class controls, key capture and pack list |
| /zfs stats | Last five runs, observed entries and confirmed resets |
| /zfs 4 | Jump to the wall step |
| /zfs mark or /zfs save | Capture or confirm a takeoff |
| /zfs resetui | Restore the guide position |
| /zfs clean or /zfs full | Hide only duplicate ForeverAIO dungeon panels while the solo guide is open or restore them |
| /zfs off | Pause local tracking until re-entry or manual restart |
| /zfsvendor preview | Sample checklist with sales disabled |
| /zfsvendor list or /zfsvendor sales | Eligibility or confirmed sale history |
| /zfsvendor off or /zfsvendor on | Disable or re-enable the review button |

Cash reflects wallet changes observed inside plus tracked proceeds confirmed by this addon outside. The hourly rate uses active time inside. The loot estimate is excluded from cash. Consumable replacement cost, repairs outside, sale proceeds from unrelated addons and AH prices are not reconciled. Treat it as cash flow, not net profit.

## Validation

[Per-profile results and live test checklist](docs/Validation.md) · [Repeatable tests](tests)

Run `python tests/build.py` after installing the test requirements. The addon itself needs no Python installation. Use **/zfscosts** out of combat to inspect your active build.

## References

[Dungeon mechanics](https://mobalytics.gg/wow-forever/dungeons/zul-farrak-dungeon-guide) · [Antu'sul](https://azeroth.wiki/forever/dungeons/zul-farrak/antu-sul) · [Hourly reset change](https://www.icy-veins.com/wow-forever/news/hourly-dungeon-reset-limit-halved-class-fixes-quest-improvements-wow-forever-hotfixes-november-20th//)

## Druid controls in combat

**Repeated attack presses do not trigger low-health recovery. Do not rely on F6 alone to survive.** Recommended Balance and Restoration plans with pre-pull enabled use Wrath to pull when available, then start the combat sequence with Moonfire. Custom sequences retain their opener.

With the default Balance plan and both spells learned, keep your primary target selected. Hover one engaged add for two successful key presses (Moonfire then Insect Swarm), then move to the next. The pair shares a sequence across mouseovers. Four idle seconds reset it to Moonfire. Move clear to continue attacking the primary target. Disable Hostile hover in the editor if you prefer normal targeting. Restoration uses Moonfire alone on hover.

Click Sustain or Rescue, or hover the tile and press your key. Both target you. Wait for the global cooldown and stand still for cast-time heals. Check mana before leaving form. Rescue no longer spends defensive cooldowns before the heal. Use those separately. Health warnings cannot select a spell for you or move your pointer.
