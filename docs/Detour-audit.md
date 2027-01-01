# Zul'Farrak detours and warning priority

Run `python tests/detour_audit.py` with the normal Lua test dependency. This offline G009 and G013 replay uses Goldie's route text, native unit recognition, rare observation, card text, alert timing and audio throttle. Unit visibility, combat, audio playback and time are simulated.

## Coverage

- The nine stage cards cover patrols, stealth and waiting for a gap, clearing blockers, the graveyard, jumping past the pyramid, both terrace bosses, the pool, final loot, exiting before resetting and returning after the Gadgetzan vendor stop.
- Each stage is tested with Sandarr Dunereaver, Dustwraith and Zerillis. The wall and first terrace stage preserve the landing or maneuver instruction. Other stages show the rare's hazard, conditional loot advice and the name of the route objective to resume.
- A sighting during an urgent warning is recorded. The detour can appear after the warning only if the unit remains visible. Skipping and reacquiring the same rare cannot trigger a second announcement in that run.
- An interrupt immediately after a rare gets its first sound. Repeated updates for that active cast remain throttled, and a muted player still hears nothing.
- A death observed during combat preserves the four simulated encounter seconds. Once safe, the original card returns without losing its stage, prior split, current split start or boss record.

## Findings

The first replay found early card replacements, missed interrupt audio and stale post-combat notes in all 21 eligible combinations. After correction all three counts were zero. The six protected combinations retained the maneuver instructions.

These checks exercise timing and text. They do not verify where an NPC patrols, whether its detour is profitable, or how text fits at client scale. A real sighting, loot attribution and the full sell-and-return loop remain separate live checks. See [rare evidence](Rare-evidence.md) and [route replay](Route-audit.md).
