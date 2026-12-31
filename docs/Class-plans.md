# Rotation Studio

## One-key combat

Choose **Sequence** under **/zfskey** outside combat. **/zfsseq** prints the active plan, binding and estimated cycle cost. This setting follows the character. It applies to recommended plans while solo with the ZF guide open. Legacy modes and saved custom chains keep their original controls. Use the studio to edit a base attack chain. Once customized it no longer receives scheduled additions.

* **/zfsseq steady** is the default. Select one live hostile, start unshifted, then tap the configured key. The game runs the opener and advances the native combat sequence. Outside named priority checks, for Balance and Restoration with **Hostile mouseover** enabled, hover a living hostile during combat and tap once for Moonfire. Move clear immediately to resume. The extra Moonfire is followed by a null step so the main sequence can continue. Give the hover sequence four seconds of inactivity to reset. The return shift may take one press first. The emergency binding stays separate. Other specs and support tiles keep a fixed key. Use /zfskey to choose Priority, Replace or Off. See the README for action-bar setup.
* **/zfsseq guard** adds Regrowth after scheduled Rejuvenation for eligible Druids and Evasion on engagement for Rogues. Other plans retain Steady behavior. Regrowth requires standing still. Guard can consume a long cooldown early or spend mana even at full health.
* **/zfsseq off** restores the previous attack and hover behavior. Hover instructions below apply only with the sequencer off or a custom or legacy plan. Direct clicks are always available.

### Antu'sul pack opener

On stage 1 the guide arms the opener before combat near the cave, within about 36 yards of its estimated endpoint. Check the label below the tiles before pulling. A nearby trash pull can also trigger it. The opener attempts one successful cast per combat, then the regular sequence continues. A failed opener can retry. The key does not select a spell from the live count. The count controls recommendations only. If positions are unavailable or the label is absent, the AoE tile remains available for learned spells. A sustained channel blocks further normal-key casts until the channel ends.

| Class | Default pack action by specialization |
| --- | --- |
| Druid | Balance and Restoration use Hurricane at your feet. Bear uses Swipe. Cat focuses one target. |
| Hunter | Beast Mastery and Marksmanship use Multi-Shot or Volley. Survival uses the melee chain. |
| Mage | Frost prefers Blizzard, Fire prefers Flamestrike and Arcane prefers Arcane Explosion. |
| Paladin | All three use Consecration if learned. |
| Priest | Holy and Discipline use Holy Nova if learned. Shadow stays in form and focuses one target. |
| Rogue | All three check for Blade Flurry. Otherwise use the normal builder and finisher chain. |
| Shaman | All three use Chain Lightning if learned. |
| Warlock | All three use Rain of Fire at your feet if learned. |
| Warrior | Fury prefers Whirlwind, Arms prefers Cleave and Protection prefers Thunder Clap. Check stance and rage. |

Any missing pack spell with no learned alternative leaves the normal chain in place. Watch for nearby unengaged enemies. Custom plans retain their saved sequences.

### Emergency keys

For Steady and Guard, use **/zfsseq** to verify the keys before a pull. A red prompt means hold Shift and tap the indicated key. Let the spell finish. Repeat direct healing only if needed. An amber Ctrl prompt recommends an approved Healthstone first, otherwise an approved healing potion. The priority is fixed before combat. A missing supply or conflicting shortcut leaves that chord unassigned by this addon. Native bindings may still fire.

| Profile order | Shift warning threshold | Emergency plan, filtered by spellbook |
|---|---|---|
| Balance, Restoration, Cat, Bear | 45, 41, 42, 28% | Leave form, try Nature’s Swiftness, then cycle Regrowth, Rejuvenation, Regrowth. Healing Touch substitutes if Regrowth is missing. Bear stays armored with Frenzied Regeneration and Barkskin. |
| Combat, Assassination, Subtlety | 17, 16, 15% | Stop attacks, Vanish, Evasion, Sprint. Stop pressing on escape. |
| Beast Mastery, Marksmanship, Survival | 18, 19, 17% | Stop attacks, recall pet, Feign Death, Deterrence. Hold attacks after escape. |
| Frost, Arcane, Fire | 26, 27, 25% | Ice Barrier then Ice Block. Mana Shield only when both are missing. Wait through immunity. |
| Shadow, Discipline, Holy | 43, 38, 40% | Leave Shadowform. Try Power Word: Shield, then Flash Heal, Renew, Flash Heal. Heal substitutes when needed. |
| Elemental, Enhancement, Restoration | 43, 44, 39% | Nature’s Swiftness then alternate Lesser Healing Wave and Healing Wave. Restoration starts with Healing Wave. |
| Retribution, Protection, Holy | 34, 32, 30% | Divine Shield or trained Divine Protection, then Flash of Light and Holy Light. |
| Fury, Arms, Protection | 28, 29, 32% | Last Stand, Defensive Stance for Shield Wall with shield and/or Disarm, Enraged Regeneration if learned. Hamstring fallback. Check your stance afterward. |
| Affliction, Demonology, Destruction | 36, 35, 37% | Shadow Ward for shadow damage then Drain Life on a living enemy. Fear effects are excluded to reduce extra pulls. |

The key attempts cooldowns in the order shown. Off-global abilities can fire together. Repeatable healing uses a separate native sequence that resets after seven idle seconds or a combat transition. Keep tapping while the warning is red. Stay still for cast-time heals. Do not keep pressing after the prompt changes. Pressing Shift manually still runs the macro at full health.

Class thresholds are starting points independent of clickable tiles. Ctrl remains a separate approved supply action. For profiles without a scheduled heal, Ctrl warnings start at the sustain setting capped at 70% and at least five points above emergency. After an observed save, the green resume prompt appears above the threshold for up to five seconds. A cooldown-only plan can run out of defenses while danger remains. Check health before resuming. Never resume attacks just because Vanish, Ice Block or Feign Death succeeded.

Cooldown checks ignore the short global cooldown. Hidden data can leave a prompt active. A spell with no cooldown may remain recommended even if mana, range, form, a missing reagent, or a blocked target prevents it. Use the actual cast bar and health display. Only learned abilities are included, so some characters may have one step or none. The emergency chain does not select enemies or spend supplies.

**There is no health-based emergency cast.** If the next step is damage, F6 can still attack at critical health. Treat red as a warning to intervene immediately. Healing, shifts and cooldowns require separate presses. A failed cast can hold a sequence at that step. Avoid moving during cast-time spells. Do not rely on a health warning to cancel another cast. No sequence spends consumables or automatically pulls another enemy.

| Class | What changes from the base recommendations below |
|---|---|
| Druid | Balance uses Moonfire, Insect Swarm if learned, Wrath, two trained Starfires and Wrath on all stages. Rejuvenation and a return shift follow. See [route details](Route.md). Restoration uses Rejuvenation after six attacks. Cat schedules Rejuvenation with a trained return form and sufficient attack steps. Bear stays armored in both modes. |
| Rogue | Builds and spends combo points. Guard tries Evasion once per combat when available and shortens the Combat finisher by one builder. |
| Mage | Uses trained Barrier on prep when enabled. No forced Mana Shield or Ice Block. |
| Hunter | Keeps the pet and weapon actions of the base build. No forced threat reset or pet heal in the player recovery slot. |
| Priest | Holy and Discipline use Renew after six attacks when learned. Shadow retains Shadowform and uses pre-pull support. |
| Shaman | Adds Lesser Healing Wave or trained Healing Wave after the attack chain. Caster plans extend to five attacks where possible. |
| Paladin | Adds Flash of Light when learned. Check seals and Judgement availability. |
| Warrior | Keeps the stance and gear dependent attacks. Fury can use Bloodthirst. No scheduled potion or Shield Wall. |
| Warlock | Uses trained Drain Life, replacing a trailing Shadow Bolt when possible. The channel guard prevents repeated presses from cancelling it. |

**Druid setup.** Keep Auto Self Cast, Auto Unshift and Return enabled. The addon reads those settings and leaves them unchanged. Without the needed settings or trained spells the scheduled heal may be omitted. Check **/zfsseq** before combat. A scheduled spell can land early or late and can refresh an active HoT. The addon never reads an aura to decide the next cast. Most healing cycles reset on combat changes or 15 seconds without a press. Combo builders and damage-only plans reset on target changes, combat changes or six idle seconds.

Check **/zfscosts** before the pull. Cycle mana includes one return shift when applicable. Add prep, opening damage and an emergency reserve for the first pull. Estimates use the current spell costs and exclude regeneration. Procs, missed casts and interruptions can change actual consumption. No budget can stop an already armed sequence spending mana in combat.

## Base plans and original hover controls

Open **/zfsflow** or **Class and key → Rotation studio** out of combat. Check the talent group and displayed spec before a pull. On zone entry and talent changes the addon evaluates active talent points, then spec name or learned signature abilities where available. Talent definition numbers follow Forever build 70938, cross-checked with CheapUpgrades and [WoWSims Forever](https://github.com/wowsims/forever). No additional talent addon is required. A tie, new game build or hybrid setup can produce an estimate. Previous and Next preview another profile. Apply saves an eligible plan for your group. Choose Cat or Bear for Feral.

**Custom rotations survive entry and respecs.** Only the recommendation refreshes. Missing custom steps are skipped without deleting them. If none can be used the attack stops. Defaults shows a preview. Applying Defaults deliberately replaces that spec’s edits. Spec edits are shared between groups using the same profile. The editor changes neither talents nor equipment.

1. Click a learned attack from the class palette to append it or drag it into the eight linked slots. Drag a step to move it. Right-click or drop on the removal target to remove. Only curated attacks are available.
2. Edit the three ordered conditions. Left-click increases a threshold or advances an action. Right-click reverses it. Rescue takes priority over sustain, then approved mana, then the damage chain. Set consumable permissions separately. A missing spell or item can change the available recovery choice. Check **/zfscheck** before pulling.
3. Apply before switching previews or opening supplies. **Defaults** previews the original chain using currently learned attacks. **Revert** reloads the saved version. Close or enter combat to discard unsaved changes. A chain exceeding the macro limit cannot be applied.
4. The conditions drive recommendations. Hover the chosen support tile and press your key. Normal presses use a fixed attack macro, which can wait on cooldowns, resources or a required form. Move the pointer clear of hostiles if hostile hover is enabled. Never assume the next press will heal automatically.

## Pre-pull healing

Open **/zfsflow** and check **Pre-pull**. Hover it to inspect the learned steps. Apply to save. Existing custom chains without a saved opener remain unchanged. Start **unshifted**, select a living enemy while out of combat and tap F6 or your chosen key once per action. Wait for each global cooldown. Starting in an existing form skips the unshifted heal and form change.

| Profile | Preparation before damage |
|---|---|
| Balance | Rejuvenation → Moonkin Form |
| Feral | Rejuvenation → Cat Form or the best trained Bear Form for the chosen profile |
| Restoration Druid | Rejuvenation, stay in caster form |
| Shadow | Renew → Power Word: Shield → Shadowform |
| Holy or Discipline Priest | Renew → Power Word: Shield |
| Mage | Ice Barrier when trained |
| Protection Paladin | Holy Shield with a shield equipped |

Preparation uses mana even at full health. It does not check existing buffs. A blocked spell or cooldown can allow a later action to fire instead. A long opener may use only the first attack to pull, then restart the damage chain upon entering combat. If combat begins early the guide switches to the combat action immediately. Check your form yourself if interrupted. Other profiles retain manual buffs and defenses. Legacy modes do not include the opener.

**Recovery stays separate.** Hover Sustain or Rescue and press your key. A Druid direct heal or Rejuvenation cancels the current form first. Priest Renew, Flash Heal and Greater Heal leave Shadowform first. This can cost you the form even if the heal fails. Use the main key to return to form after healing. Power Word: Shield and defensive items do not cancel form. Shield cooldowns or Weakened Soul can prevent an immediate second shield. Check the Rescue action instead. Neither support action interrupts an active channel. The addon never automatically selects a heal based on HP.

## Returning to form after a heal

**Return On** is the default for trained Moonkin, Cat, Bear (Dire Bear preferred) and Shadowform profiles. Restoration stays in caster form. This setting is separate from Pre-pull. Change it in **/zfsflow** and Apply. Use **/zfscheck** to verify the selected spell.

1. Keep a living enemy targeted. While healing, keep the pointer over Sustain or Rescue. The guide checks for active healing over time before repeating routine sustain.
2. When ready, move clear of the tiles and enemy mouseovers. The main tile reads Shift when the next normal key press attempts your form. Press the usual key, without a modifier. Wait for the form change and global cooldown, then continue pressing for damage.
3. The normal key uses combat, form and target conditions. Health controls the recommendation only. Moving off the heal tile early can shift you at low health. Any unshifted combat state qualifies, including an interrupted opener. If you lack mana the key continues to attempt the shift. Use an approved mana option or a regular action bar spell. An existing form is never toggled off by the return step. The damage sequence still obeys its usual timeout and target resets.

## Healing over time

With Rejuvenation or Regrowth selected for Sustain, either of your active Druid HoTs covers routine healing. With Renew selected, the guide watches your Renew. The Sustain tile shows seconds remaining on the longest detectable effect or **HoT up** if the duration is unavailable. You can resume damage while healing continues. For example, at 50% health with a 65% sustain threshold, a 30% rescue threshold and Regrowth ticking, move off the healing tile and press F6 to return to Moonkin with a living enemy targeted.

If the last tracked HoT expires or is removed and health is still low, Sustain is recommended again. Rescue remains the highest priority at critical health. No incoming healing amount is assumed. If aura data cannot be read, the normal health cues remain. This changes recommendations only. Hovering Sustain and pressing your key again can still refresh a heal. The pre-pull sequence is independent.

## Enemy count and the AoE tile

The combat header counts visible living enemies engaged with you or your pet. Keep hostile nameplates enabled. The count uses your target and up to 40 nameplate units. It excludes duplicate targets and recognized wards. Hidden units, restricted combat data and distance can make this estimate incomplete. **Seen** does not mean in range. Check for nearby patrols and crowd control before using area damage.

Open **/zfsflow** outside combat. Click the Pack row to raise the threshold or right-click to lower it (2–10). Apply to save for the spec. Your damage chain stays separate. Check **/zfscheck** for the learned pack ability. If none is available, kill the adds individually.

- The default pack cue starts at three visible engaged enemies and clears at two. Existing custom thresholds are preserved. Spread Moonfire on smaller pulls. Balance can continue Wrath and paired Starfires. Urgent wards, dangerous casts and priority servants take precedence.
- Group the enemies near you, hover **AoE**, and press your configured key. Hurricane, Blizzard, Flamestrike, Rain of Fire and Volley are aimed at your feet. The channel guard prevents the macro from breaking a channel. Move the pointer clear to resume the regular chain. Health and mana alerts still apply.
- Other profiles use learned attacks or cleave cooldowns. Blade Flurry strikes an additional enemy. Use it once when ready and return to normal attacks. Cooldowns, range, stance and forms remain player checks. The tile is manual and may be used below the threshold.

## Solo starting profiles

These are candidate sequences for solo pulls, without live DPS comparisons. Unlearned attacks are filtered out. The Restoration Druid default deliberately omits Insect Swarm even if trained. Manual abilities, equipment, pet care and encounter timing still matter. Legacy plans are available by cycling the button beside Rotation Studio.

| Class | Spec | Attack order | Sustain | Rescue | Manual decisions |
|---|---|---|---|---|---|
| Druid | Balance | Moonfire → Insect Swarm → Wrath → Starfire → Starfire → Wrath → Starfire → Starfire | 65% Regrowth | 30% Healing Touch | Eclipse pairs. Use Wrath for short pulls. Hover a live add for two successful casts, then move clear. |
| Druid | Restoration | Moonfire → Wrath → Wrath → Wrath → Wrath | 75% Rejuvenation | 40% Regrowth | Keep mana for healing. Refresh HoTs during movement. |
| Druid | Feral Cat | Claw → Claw → Claw → Claw → Ferocious Bite | 65% Barkskin | 35% Regrowth | Cat Form. Use Shred from behind. Leave form to heal if needed. |
| Druid | Feral Bear | Lacerate → Maul | 55% Frenzied Regeneration | 30% Barkskin | Bear Form. Reserve rage for recovery. Swipe only on safe packs. |
| Rogue | Combat | Sinister Strike → Slice and Dice → Sinister Strike → Sinister Strike → Sinister Strike → Sinister Strike → Eviscerate | 70% Evasion | 40% Healing potion | Use Kick on heals. Bandage only after creating space. |
| Rogue | Assassination | Mutilate → Slice and Dice → Mutilate → Mutilate → Eviscerate | 70% Evasion | 40% Healing potion | Check daggers and poisons. Spend early if combo points cap. |
| Rogue | Subtlety | Sinister Strike → Sinister Strike → Sinister Strike → Eviscerate | 75% Evasion | 45% Healing potion | Open from stealth manually. Use your resets before a second pull. |
| Mage | Frost | Frostbolt | 70% Ice Barrier | 35% Ice Block | Use Ice Lance on frozen targets. Create distance before dropping Ice Block. |
| Mage | Arcane | Arcane Blast → Arcane Blast → Arcane Blast → Arcane Missiles | 75% Mana Shield | 40% Ice Block | Watch mana. Use Missile Barrage when available. |
| Mage | Fire | Fireball | 75% Mana Shield | 40% Ice Block | Spend Hot Streak manually. Avoid spreading damage into extra packs. |
| Hunter | Beast Mastery | Serpent Sting → Arcane Shot → Arcane Shot → Arcane Shot | 70% Deterrence | 35% Healing potion | Mend Pet separately. Feign Death can end the encounter. |
| Hunter | Marksmanship | Serpent Sting → Aimed Shot → Arcane Shot → Aimed Shot | 75% Deterrence | 40% Healing potion | Keep range. Weave shots between Auto Shots. Feign can reset the pull. |
| Hunter | Survival | Raptor Strike → Strider Kick | 65% Deterrence | 35% Healing potion | Melee. Use Mongoose Bite when available. Trap before bandaging. |
| Priest | Shadow | Shadow Word: Pain → Mind Blast → Mind Flay → Mind Flay → Mind Flay | 70% Power Word: Shield | 35% Flash Heal | Protect channels. Leave Shadowform if necessary to heal. |
| Priest | Discipline | Shadow Word: Pain → Smite → Smite → Smite → Smite → Smite | 75% Power Word: Shield | 40% Flash Heal | Shield before pulling. Reserve mana for one emergency heal. |
| Priest | Holy | Holy Fire → Smite → Smite → Smite → Smite | 75% Renew | 40% Flash Heal | Open at range and refresh Renew while repositioning. |
| Shaman | Elemental | Flame Shock → Lightning Bolt → Lightning Bolt → Lightning Bolt → Lightning Bolt | 70% Healing Wave | 40% Lesser Healing Wave | Save Earth Shock for interrupts. Avoid chaining into patrols. |
| Shaman | Enhancement | Stormstrike → Earth Shock | 65% Healing Wave | 35% Lesser Healing Wave | Maintain weapon imbues. Use Maelstrom stacks before they cap. |
| Shaman | Restoration | Flame Shock → Lightning Bolt → Lightning Bolt → Lightning Bolt | 75% Healing Wave | 45% Lesser Healing Wave | Keep mana for a quick heal. Place totems away from patrols. |
| Paladin | Retribution | Holy Strike → Judgement | 65% Flash of Light | 30% Divine Shield | Maintain a seal and judge on cooldown. Heal while shielded. |
| Paladin | Protection | Judgement → Holy Strike | 60% Flash of Light | 30% Divine Shield | Maintain Holy Shield. Use Consecration only on isolated packs. |
| Paladin | Holy | Holy Shock → Judgement → Holy Strike | 75% Flash of Light | 40% Divine Shield | Remove Holy Shock from this chain if saving it for recovery. |
| Warrior | Fury | Bloodthirst | 65% Last Stand | 35% Healing potion | Spend excess rage on Heroic Strike. Keep a potion approved. |
| Warrior | Arms | Mortal Strike | 65% Last Stand | 35% Healing potion | Use Overpower after dodges. Save rage for Mortal Strike. |
| Warrior | Protection | Shield Slam → Sunder Armor | 60% Last Stand | 30% Shield Wall | Equip a shield. Prioritize Revenge when available. |
| Warlock | Affliction | Corruption → Bane of Agony → Siphon Life → Wrack → Wrack → Wrack | 75% Drain Life | 35% Healthstone | Use drains before tapping. Check Healthstone approval and stock. |
| Warlock | Demonology | Corruption → Bane of Agony → Shadow Bolt → Shadow Bolt → Shadow Bolt → Shadow Bolt | 70% Drain Life | 35% Healthstone | Keep the pet alive and send it first. Tap only when safe. |
| Warlock | Destruction | Immolate → Incinerate → Incinerate → Incinerate → Conflagrate | 75% Death Coil | 40% Healthstone | Keep Immolate up. Watch for fleeing targets pulling nearby packs. |

## Further reading

[WoWSims Forever](https://github.com/wowsims/forever) · [Druid](https://www.icy-veins.com/wow-forever/balance-druid-ranged-dps-pve-rotation-cooldowns-abilities) · [Rogue](https://www.icy-veins.com/wow-forever/combat-rogue-melee-dps-pve-rotation-cooldowns-abilities) · [Mage](https://www.icy-veins.com/wow-forever/frost-mage-ranged-dps-pve-rotation-cooldowns-abilities) · [Hunter](https://www.icy-veins.com/wow-forever/beast-mastery-hunter-leveling/) · [Paladin](https://www.icy-veins.com/wow-forever/retribution-paladin-melee-dps-pve-rotation-cooldowns-abilities) · [Priest](https://www.icy-veins.com/wow-forever/shadow-priest-ranged-dps-pve-rotation-cooldowns-abilities) · [Warlock](https://www.icy-veins.com/wow-forever/affliction-warlock-ranged-dps-pve-rotation-cooldowns-abilities) · [Warrior](https://www.icy-veins.com/wow-forever/fury-warrior-melee-dps-pve-rotation-cooldowns-abilities) · [Shaman](https://www.icy-veins.com/wow-forever/elemental-shaman-ranged-dps-pve-rotation-cooldowns-abilities)

## Resource decisions

Run **/zfscosts** outside combat after changing talents. Compare the spell ID and reported amount with the spell you actually cast. The addon reads [client power costs](https://warcraft.wiki.gg/wiki/API_C_Spell.GetSpellPowerCost) for learned ranks and overrides. It uses the reported mana amount and minimum rage or energy where available. It refreshes after talent, spellbook, form and aura changes and periodically during use. Applying a second percentage reduction would double count any discount already reported. Restricted or ongoing costs may be unavailable.

Before pulling, the estimate covers prep, the most expensive single mana attack in the chain and one recovery. During combat it budgets for one attack or the pack action, the more expensive of Sustain and Rescue, and a return shift when configured. It cannot know the exact current castsequence step. Wait or Conserve is advice. Pressing a key still uses its configured action. Emergency recovery takes priority even if a cost is unreadable.

Cat and Rogue display energy and combo points. Bear and Warrior display rage. Feral tracks mana separately for returning to form. Bear also reserves the reported minimum rage for Frenzied Regeneration. These floors cannot guarantee a finisher, a full channel or the next queued attack. Check the stance, resources, cooldown and target yourself.

Without Last Stand the Warrior plan can use Demoralizing Shout for mitigation. It restores no health. Shield Wall and Shield Slam need a shield. Assassination falls back to Sinister Strike without suitable daggers. After swapping gear check the resulting actions before pulling.
