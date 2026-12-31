# Profile validation for 0.1.0-beta.36

**28 offline passes across nine classes. Live sign-off is pending for every profile.** Cat and Bear share the Feral tree. Each row runs the addon in a fresh Lua 5.1 runtime with synthetic player data. The 9,242 assertions include 4,364 tree-routing checks. The two shared suites also passed, including 2,128 synthetic spellbook subsets.

Balance self-cast drill outside combat on Ellesmere passed with the revised button. Sword click cast Rejuvenation, Backtick entered Moonkin, Shift + Backtick cast Regrowth and the sword returned to Moonkin. The opener also produced a cooldown warning. In beta.29, a three-enemy entrance pull confirmed replacement after both deaths, both DoTs on each successive target, ten Starfires, five Rejuvenations and five form returns. Three mana failures prompted the beta.30 changes. Beta.31 number mode cleared a Blood Drinker, Witch Doctor and Shadowcaster. The guide tracked four through one, including a summoned unit. Hurricane and self-Rejuvenation worked. Regrowth only landed before combat and Moonkin failed twice before mana recovery. Beta.33 adds direct Regrowth on 2 and separate request and success prompts. Beta.34 restarts DoTs on target swaps in numbered Steady Balance entrance pulls. The beta.34 live retest confirmed a mid-fight self-Regrowth followed by Moonkin and damage. Only 1 and 2 were used. The first DoTs expired 8 seconds before the first kill and the third target had a 13-second Moonfire gap. Thorns expired after the first hit.

### Balance entrance comparison

| Build | Enemies | Seconds | Effective damage | DPS | Logged mana cost | Damage per mana | Recovery |
|---|---|---:|---:|---:|---:|---:|---|
| beta.31 | Blood Drinker, Witch Doctor, Shadowcaster | 110.88 | 23,758 | 214 | 11,667 | 2.04 | Mana potion and Innervate |
| beta.34 | Three Blood Drinkers | 77.65 | 21,084 | 272 | 9,210 | 2.29 | Neither |
| beta.35 | Three Blood Drinkers | 94.14 | 21,539 | 229 | 10,257 | 2.10 | Innervate |

Timing starts on the first damage event and ends on the last death. Damage excludes overkill. Mana sums the cost field on successful player casts, including preparation, before regeneration. The client meter showed 266 DPS for the second pull using its own timing. The different enemy mix, cooldown use, and buff uptime prevent attributing the whole gain to the rotation. Minimum observed health fell from 79% to 27%.

Beta.35 had Moonfire on three targets for 4.1 seconds. Two mid-fight Regrowth casts landed but a mana failure also occurred. The combat log does not identify which key applied each spell.

For beta.36, check the higher rescue banner, the low-mana spread warning, the earlier 55% rescue prompt, Thorns expiry reminder, key 3 Hurricane, key 4 hover pair, and both DoT timers on three engaged targets. Compare mana spent, uptime, and minimum health against another three Blood Drinkers. Boss ward priority remains unverified.

Main.lua SHA-256 `3c4ccfede4e057c07cfd350dc2bfdad3228e0ffd89fa5bd2b44f5eca1432059b`

| Profile | Offline | Checks | Live | Next in-game check |
|---|---|---:|---|---|
| Druid Balance | PASS | 388 | PENDING | Check Eclipse charges, interrupted Starfire and returning to Moonkin once Regrowth ticks. |
| Druid Restoration | PASS | 352 | PENDING | Check HoT expiry, mana cost and staying in caster form after Rescue. |
| Druid Feral Cat | PASS | 331 | PENDING | Miss a builder, change target and check energy, combo points and re-entry after healing. |
| Druid Feral Bear | PASS | 342 | PENDING | Check the Bear selection after a respec and rage available for Frenzied Regeneration. |
| Rogue Combat | PASS | 335 | PENDING | Verify energy after Slice and Dice and use Blade Flurry once per cooldown. |
| Rogue Assassination | PASS | 316 | PENDING | Test two daggers, a non-dagger swap, poison uptime and excess combo points. |
| Rogue Subtlety | PASS | 318 | PENDING | Open from stealth manually and check combo points after switching targets. |
| Mage Frost | PASS | 322 | PENDING | Verify Barrier cooldown after prep, Blizzard channel and safe Ice Block exit. |
| Mage Arcane | PASS | 318 | PENDING | Check Mana Shield drain, Missile Barrage and repeated presses during Missiles. |
| Mage Fire | PASS | 327 | PENDING | Spend Hot Streak manually and check Flamestrike placement near patrols. |
| Hunter Beast Mastery | PASS | 323 | PENDING | Check pet path, pet death, Auto Shot and minimum range. |
| Hunter Marksmanship | PASS | 333 | PENDING | Check Aimed Shot timing and shared cooldowns after Multi-Shot. |
| Hunter Survival | PASS | 315 | PENDING | Use the melee build and test Strider Kick after switching from ranged attacks. |
| Priest Shadow | PASS | 323 | PENDING | Test Weakened Soul, Mind Flay channels and leaving Shadowform to heal. |
| Priest Discipline | PASS | 328 | PENDING | Verify re-shield timing and fallback to Flash Heal during Weakened Soul. |
| Priest Holy | PASS | 337 | PENDING | Check Renew expiry, Flash Heal and Holy Nova radius. |
| Shaman Elemental | PASS | 326 | PENDING | Check shared shock cooldown before interrupting and avoid extra Chain Lightning pulls. |
| Shaman Enhancement | PASS | 335 | PENDING | Check imbues, shock cooldowns and manual Maelstrom spending. |
| Shaman Restoration | PASS | 328 | PENDING | Check mana remaining after damage and fast healing under pushback. |
| Paladin Retribution | PASS | 327 | PENDING | Check the seal before Judgement and Forbearance before Divine Shield. |
| Paladin Protection | PASS | 336 | PENDING | Test shield removal, resealing and Holy Shield charges. |
| Paladin Holy | PASS | 325 | PENDING | Check Holy Shock availability for healing and the seal before Judgement. |
| Warrior Fury | PASS | 328 | PENDING | Check rage starvation and stance requirements for Whirlwind. Shout mitigates, it does not heal. |
| Warrior Arms | PASS | 319 | PENDING | Confirm queued Cleave and rage for Mortal Strike. Shout is mitigation. |
| Warrior Protection | PASS | 318 | PENDING | Check shield swap, Defensive Stance and rage before Shield Wall. |
| Warlock Affliction | PASS | 327 | PENDING | Check Wrack and Drain Life channels plus healthstone availability. |
| Warlock Demonology | PASS | 336 | PENDING | Send the demon manually, then test pet loss and threat transfer. |
| Warlock Destruction | PASS | 329 | PENDING | Check Immolate expiry before Conflagrate and avoid fear pulls with Death Coil. |

## Reproduce

From a clean checkout with Python 3.11 or newer, use a virtual environment and run

```sh
python -m pip install -r tests/requirements.txt
python tests/validate.py --only "Druid Balance"
python tests/validate.py --report results.json
python tests/build.py
```

The build checks ZIP contents byte for byte, runs all profiles and both shared suites, and writes a game-only ZIP and JSON report to dist on success. Check the exit code before using an artifact. Use the matching release tag to reproduce this table.

## What these results establish

* The suite fingerprints all three sets of talent definition IDs from Forever build 70938. It injects each of the 467 IDs into profiles using the corresponding tree position to verify dispatch. These synthetic combinations test mapping logic. They cannot establish that every build is legal or simulate the individual effect of each talent. Unknown ranks that could tie the result must trigger fallback.
* The fixtures supply known costs for two loadouts, alternate spell IDs, free casts, hidden values, ongoing drains and aura changes. They check the addon's response. Actual discounts depend on the client. See [class plans](Class-plans.md).
* A simulated button check verifies macro text and state. It cannot execute a protected cast, reproduce server timing or establish optimal DPS. The shared suites simulate merchant, route, ledger and editor behavior.

## Live acceptance

Before each profile test record the client build, talent group, gear, form and any active procs. Compare /zfscosts to the current spellbook and observed power spent on an isolated cast, allowing for regeneration, refunds and procs. Repeat after a talent or rank change and when a temporary discount expires. Check the exact shift and recovery boundary, low resource behavior, a dead target, a live pack, and the row-specific test above. Verify a saved custom plan survives spec swaps and re-entry. Record discrepancies and leave the profile pending until reproduced and resolved.

## Druid field results and limitations

**Failed survival test. Repeated attack presses continued through low health.** The Restoration pull ended in death. The game rejected the final Regrowth attempt during movement. The visual cues worked in combat at 67% (Sustain) and 25% (Rescue). They do not switch spells. Two live enemies showed an unknown count. Do not assume pack detection works on restricted units.

Balance (36/0/15) cast Moonfire, Insect Swarm, Wrath and Starfire, self-healed with Regrowth and returned to Moonkin. After removing competing cooldowns, Rescue cast Healing Touch from Moonkin for 755 mana. Restoration (11/0/40) used Rejuvenation, Moonfire and Wrath. Regrowth succeeded while stationary via hover and from Cat with mana available. A low-mana attempt left form without healing.

Still pending are the paired hover on three enemies, revised Wrath pull, and central manual recovery warnings. No automatic target selection or health-based spell changes.

## Beta 17 checks

On a live Balance character inside ZF, the refreshed guide displayed scheduled Rejuvenation and Shift+F6 Regrowth at 45%. A stationary Shift+F6 cast with no enemy selected produced the Regrowth aura and a matching 26-second HoT indicator. The ledger opened and showed free space and no eligible stacks. An earlier isolated sequence test verified Rejuvenation and a return to Moonkin. These are component checks, not a full combat pass.

The automated checks cover occupied bindings, approved stock, simulated cast confirmation, supply depletion, a long spell cooldown, restricted player health with step curves, dead players, and sorting and excluding grey stacks. In-combat warnings on the live client, real item use, actual cooldown behavior, real loot rows and sustained pulls still need field tests.

## Beta 18 emergency chains

All 28 synthetic profiles check spell order, missing spells, guarded key length, global cooldown versus a longer cooldown, successful later actions and exhaustion. Tests add optional spells to exercise each branch and remove them afterward. Simulated casts do not prove the game will execute the macro. Check /zfsseq first. Test the Druid Shift key stationary with no target, then on a single isolated pull. Verify actual healing, resource use and the resume cue before testing packs. No live sign-off for this build.

## Beta 19 route

Checked all nine stages across 28 simulated profiles. The Balance loop retains paired Starfires. Each profile also checks the cave opener or single-target fallback in Steady and Guard, unchanged emergency bindings and disarming on stage two. Checked the live-target boss cue, ward priority and restored general route notes. No live combat or exact jump calibration was performed on this build.

## Beta 20 navigation

Simulated a pinned gate, measured approach and mounted launch, dismount, landing confirmation, post-landing cue, return via a saved track, current-facing correction, retry and discontinuous position data. Actual terrain, locator accuracy and dismount timing remain unverified on a live character.

## Beta 21 automatic learning

A simulated mounted track advances without any button clicks after a dismount, second hop and stable elevated landing. The tests cover replay, undo, falling short, remounting, stale or missing altitude, repeated timestamps, interrupted tracking, combat and an existing manual calibration. The timing and elevation thresholds are estimates pending a live crossing.

## Beta 28 targeting and action bars

Each profile exercises the secure pre-click snippet, the state driver, modifier dispatch, fallback on missing targets, macro reuse and collision handling. A small target-command model assumes that an absent exact match leaves the current target in place. It checks living wards, dead wards, dead servants, channel protection and the initial pull. These tests cannot reproduce client target range, server cast timing, restricted execution, overlapping bindings or third-party action bars.

For live testing, use an isolated enemy first. Verify the slot in both forms. Confirm the emergency modifier reaches a self spell. At the cave, record the current target before the ward spawns. Keep the cursor off enemies and avoid manually changing targets unless needed for safety. Confirm the target frame switches to the living ward, then a living servant or the boss after its death. A combat-log hit alone cannot establish automatic targeting.
