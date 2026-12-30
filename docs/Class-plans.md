# Rotation Studio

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

- The default pack cue starts at four visible engaged enemies and clears at three. Existing custom thresholds are preserved. Spread Moonfire on smaller pulls. Balance can continue Wrath and paired Starfires. Urgent wards, dangerous casts and priority servants take precedence.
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
