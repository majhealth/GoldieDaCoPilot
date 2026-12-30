# Profile validation for 0.1.0-beta.15

**28 offline passes across nine classes. Live sign-off is pending for every profile.** Cat and Bear share the Feral tree. Each row runs the addon in a fresh Lua 5.1 runtime with synthetic player data. The 6,479 assertions include 4,364 tree-routing checks. The two shared suites also passed, including 2,128 synthetic spellbook subsets.

Main.lua SHA-256 `9635e32d18b64057901cb85c52c2fe1fcf4fea6a588846e5462de544851ff611`

| Profile | Offline | Checks | Live | Next in-game check |
|---|---|---:|---|---|
| Druid Balance | PASS | 243 | PENDING | Check Eclipse charges, interrupted Starfire and returning to Moonkin once Regrowth ticks. |
| Druid Restoration | PASS | 234 | PENDING | Check HoT expiry, mana cost and staying in caster form after Rescue. |
| Druid Feral Cat | PASS | 243 | PENDING | Miss a builder, change target and check energy, combo points and re-entry after healing. |
| Druid Feral Bear | PASS | 246 | PENDING | Check the Bear selection after a respec and rage available for Frenzied Regeneration. |
| Rogue Combat | PASS | 236 | PENDING | Verify energy after Slice and Dice and use Blade Flurry once per cooldown. |
| Rogue Assassination | PASS | 223 | PENDING | Test two daggers, a non-dagger swap, poison uptime and excess combo points. |
| Rogue Subtlety | PASS | 225 | PENDING | Open from stealth manually and check combo points after switching targets. |
| Mage Frost | PASS | 229 | PENDING | Verify Barrier cooldown after prep, Blizzard channel and safe Ice Block exit. |
| Mage Arcane | PASS | 225 | PENDING | Check Mana Shield drain, Missile Barrage and repeated presses during Missiles. |
| Mage Fire | PASS | 234 | PENDING | Spend Hot Streak manually and check Flamestrike placement near patrols. |
| Hunter Beast Mastery | PASS | 228 | PENDING | Check pet path, pet death, Auto Shot and minimum range. |
| Hunter Marksmanship | PASS | 238 | PENDING | Check Aimed Shot timing and shared cooldowns after Multi-Shot. |
| Hunter Survival | PASS | 226 | PENDING | Use the melee build and test Strider Kick after switching from ranged attacks. |
| Priest Shadow | PASS | 234 | PENDING | Test Weakened Soul, Mind Flay channels and leaving Shadowform to heal. |
| Priest Discipline | PASS | 228 | PENDING | Verify re-shield timing and fallback to Flash Heal during Weakened Soul. |
| Priest Holy | PASS | 237 | PENDING | Check Renew expiry, Flash Heal and Holy Nova radius. |
| Shaman Elemental | PASS | 226 | PENDING | Check shared shock cooldown before interrupting and avoid extra Chain Lightning pulls. |
| Shaman Enhancement | PASS | 235 | PENDING | Check imbues, shock cooldowns and manual Maelstrom spending. |
| Shaman Restoration | PASS | 228 | PENDING | Check mana remaining after damage and fast healing under pushback. |
| Paladin Retribution | PASS | 227 | PENDING | Check the seal before Judgement and Forbearance before Divine Shield. |
| Paladin Protection | PASS | 236 | PENDING | Test shield removal, resealing and Holy Shield charges. |
| Paladin Holy | PASS | 225 | PENDING | Check Holy Shock availability for healing and the seal before Judgement. |
| Warrior Fury | PASS | 233 | PENDING | Check rage starvation and stance requirements for Whirlwind. Shout mitigates, it does not heal. |
| Warrior Arms | PASS | 224 | PENDING | Confirm queued Cleave and rage for Mortal Strike. Shout is mitigation. |
| Warrior Protection | PASS | 224 | PENDING | Check shield swap, Defensive Stance and rage before Shield Wall. |
| Warlock Affliction | PASS | 227 | PENDING | Check Wrack and Drain Life channels plus healthstone availability. |
| Warlock Demonology | PASS | 236 | PENDING | Send the demon manually, then test pet loss and threat transfer. |
| Warlock Destruction | PASS | 229 | PENDING | Check Immolate expiry before Conflagrate and avoid fear pulls with Death Coil. |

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
