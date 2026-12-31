# Zul'Farrak Solo

A solo farming guide for the English World of Warcraft Forever client. Beta 0.1.0-beta.35 targets interface 16001. The route takes the wall jump and skips the pyramid event.

On the approach to the first cave, the default full Balance sequence adds two Wraths between shifts. Guard and custom sequences keep their original timing. The mana reminder below the controls estimates the cost of another cycle plus a heal and form return. It cannot prevent spending that mana. An estimated pack count includes visible enemies in combat when solo threat data is unavailable. The AoE tile is a suggestion and requires a click outside the scripted cave opener.

### Put ZF Solo on your bar

**/zfsspread on** temporarily assigns **4** in numbered solo Balance. Hover an enemy already fighting you, press 4 for Moonfire, then press again after the global cooldown for Insect Swarm if learned. Finish the pair before moving the cursor. Four seconds without pressing 4 resets to Moonfire. The combat check applies to the player. Hovering an idle enemy can pull it. **/zfsspread off** restores 4. The card shows your target and hover timers where available.\n\nIn numbered Steady mode on the Balance entrance route, a new target restarts the DoTs and postpones scheduled Rejuvenation. Use 2 for manual healing on fast swaps. Guard keeps recovery on its own cadence.

Use **/zfs123 on** outside combat for temporary solo ZF keys with the guide and sequence active. **1** runs the rotation, **2** uses the trained emergency action (direct self-Regrowth for non-Bear druids who know it), and **3** uses the available pack spell. These replace the regular number shortcuts while active. **/zfs123 off** restores them outside combat. Leaving solo ZF or hiding the guide releases overrides after combat.

Outside combat, use **/zfsbar** or the pickup button in **/zfskey**. Drop the character macro onto an empty slot that stays visible across forms. Look for the badge on the sword while solo in ZF. Click it or use the addon shortcut for rotation. Hold Shift for emergency actions or Ctrl for an approved health item. The button mirrors the secure actions on recognized Ellesmere and standard bars. A slot key that executes only the underlying nested macro can fail on some clients. Check modifier conflicts first. The normal key remains available. **/zfsbar off** restores the original prompt labels. If the slot has no detectable binding, prompts use the active addon shortcut or BAR. The backtick key to the left of 1 is supported. Ctrl is only available with a usable approved health item.

With the recommended Steady or Guard sequence, choose your first target manually. **Priority** checks for named enemies between attacks near the Antu'sul cave and on the Zum'rah stage. The normal key alternates rotation and targeting passes. At the cave, look for Ward on the tile before pulling. Watch for Find ward, then Finish ward. If the target frame does not switch, select the ward manually. Priority tries Greater Healing Ward before Servant of Antu'sul and then the boss on target loss. The game can return a corpse or fail to find a unit. Nearest-enemy fallback can select an unengaged mob. **Replace** only seeks after losing a valid target. **Off** leaves selection to you. Cycle these choices under **/zfskey** outside combat.

Emergency prompts take precedence. The addon reads visible units for prompts. Combat commands use preset names and secure conditions. Enemy count and health do not rewrite the next protected action. The action-bar highlight needs a recognized standard button and a matching macro. If you change the client's action-on-key-down setting, rename the previous macro and pick up a fresh copy.


[Wiki](https://github.com/majhealth/ZF-Solo-Farm/wiki) · [Guide](docs/Home.md) · [Rogue testing](docs/Rogue-testing.md) · [Beta ZIP](https://github.com/majhealth/ZF-Solo-Farm/releases/download/v0.1.0-beta.21/ZulFarrakSolo-0.1.0-beta.21.zip)

## Install

Extract the ZulFarrakSolo folder under _forever_/Interface/AddOns. Check that ZulFarrakSolo.toc sits directly inside that folder. Enable the addon and reload. If your client does not find the new folder, restart WoW.

Install **Dungeon Maps Navigation** (folder DungeonNav, tested with 2.9.8) separately for position, terrain, route drawing, wall calibration and kill-based stage advancement. A missing dependency prompts at login. You can still use the fight controls and ledger without it. No personal UI pack or third-party code is bundled.

## Rotation Studio

Open **/zfsflow** to edit [28 solo profiles](docs/Class-plans.md), arrange learned attacks and set recovery cues. Check your detected plan with **/zfscheck**.

## First run

1. Type **/zfskey** outside combat. Click **Change key** to capture a free letter, digit or F1–F12. Escape cancels. F6 is the initial choice. The temporary binding requires the solo guide in ZF. If your key is occupied, choose another.
2. Open **Consumables**. Check each permitted rank separately. All items start unchecked. The number beside an item is the amount carried. Use + and - to set its packing target. Shift changes it by five. Set zero to mute that item. A packing target never enables use. Enabling a rank for the first time suggests three potions, five bandages or one stone unless you already set its target.
3. Use the shopping list outside instances. Left-click the ZF minimap icon to reopen it, right-click for all commands or middle-click for the ledger. In ZF, an amber line flags shortages out of combat. No chat or sound reminder. Only eligible checked mana potions compete on vendor price. Recheck bandage skill, item requirements, shared cooldowns and stock before a pull. Protected item choices refresh outside combat.
4. The detected class and trained spells determine the choices. Click a setting to cycle forward, right click to reverse. Check your choices after learning spells. Rogue and warrior profiles can use bandages and healing potions. Warlocks can use a Healthstone. Pet heals heal the pet. Some options are defensive abilities without healing.
5. Start unshifted with a live enemy selected. Tap F6 to advance the [one-key sequence](docs/Class-plans.md#one-key-combat). **Health warnings do not trigger emergency casts.** Steady schedules recovery for supported specs. Guard adds extra Druid healing or Rogue Evasion at a higher cost. Check **/zfsseq** before each new build. Off restores hover controls. Saved custom rotations remain separate.
6. **Shift + your key** attempts your learned emergency chain. Hold Shift and tap your key while the red prompt is visible. Stop on recovery, escape, immunity or exhausted defenses. Only return to ordinary attacks if safe. **Ctrl + your key** uses one approved Healthstone or healing potion. Check **/zfsseq** for conflicts, missing stock and the actual assignments. Alerts are local. Always check your health and resources before resuming attacks.

**Field ledger** opens from the route card or **/zfsbags**. Compare cash and recorded vendor sales with the separate estimate for unsold loot. The rate uses time in the last five tracked runs, including idle time inside. It excludes expenses and unsold loot. General bag slots turn amber at three or fewer free slots. Up to five grey stacks are listed cheapest first by total vendor value. Check each bag and slot again before manually discarding anything. The ledger cannot move, delete or sell items.
6. Follow the stage cues. Combat instructions use the selected stage, visible units and readable casts. Confirm your target yourself. Use Back or Next to correct the stage. Stage 4 records your mounted approach, detects a stable wall landing and advances automatically. Use /zfsundojump outside combat to revert the latest automatic save. The initial block bearing is approximate. The route uses sparse waypoints and some direct bearings. It does not detect obstacles.
7. Click the header timer for **Run ledger**. After leaving, reset through WoW. Successful English ZF reset messages separate runs. Reloads and immediate re-entry without a reset resume the prior run. The header counts remaining entries out of five in a rolling hour. It merges per-character ForeverAIO records and enabled Naowh tracker entries for ZF, de-duplicating matching times. The counter is an estimate, not a server query. Missed resets, previous sessions and long absences can cause discrepancies. It never resets an instance for you.
8. At the merchant, click **Review ZF loot**. Uncheck anything to keep, then confirm. This addon never sells on merchant open. Other junk sellers may act independently. The list rechecks stack identity, quantity, price and eligibility. Items merged into old stacks are excluded. With no compatible Ellesmere bag protection data the fallback is grey items only. With the bag integration additional low-value goods and eligible bound gear can appear. Cancel to sell nothing.

## Commands

| Command | Purpose |
| --- | --- |
| /zfs | Show or hide the guide. Preview outside the instance |
| /zfsbags | Open the read-only Field ledger outside combat |
| /zfsseq | Inspect the key and sequence. Append steady, guard or off outside combat |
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
