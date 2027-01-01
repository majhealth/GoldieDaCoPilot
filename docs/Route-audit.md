# Zul'Farrak route audit

Run `python tests/route_audit.py` from the repository root with the normal Lua test dependency. This offline G007 regression checks the shipped path against fixed observations. No client or external addon is needed.

## Evidence and limits

- The [Warrior chronology](Video-review.md#warrior-boss-loop) establishes the order from the cave through the terrace and pool to final loot. [Approach footage](Route.md#learning-the-wall-skip) establishes the gate, slab and high block sequence. Footage cannot locate a vertex precisely.
- The recorded route revision supplies the numerical bounds around the western bend and the high block. The [exit review](Validation.md) supports the southeast departure and northeast turn. The estimated intermediate exit vertices remain provisional. Review geometry changes against footage before changing the test.
- [Entrance observations](Validation.md#g007-directional-selection) come from three recorded bearing solutions reproduced in [check.py](../tests/check.py), including the standalone shoulder sample. These are position estimates at different places. Their distances from the route centerline do not measure absolute location error.
- The independent Python projection checks both zooms, heading handedness, forward direction, native coordinate inversion and map scale. An independently computed point-to-segment distance compares the rendered bends and the underlying path in both directions at intervals of at most two yards. Three negative controls remove the western bend, remove the southern exit bend or invent a crossing over the wall.

## Recorded motion replay

The test includes 92 rounded XY positions from a recorded return to the wall stage, sampled sparsely on straight sections and densely through the two handoffs. It calls the shipped recovery selector and nearest-point steering directly. A separate entry recording supplies 31 samples in reverse order from the fork to the portal. No player identifiers, timestamps or local saved variables are needed to replay the test.

Before the fix, five successive positions on the east shoulder dropped the scarab path and selected targets 423–441 yards away. Seven more samples left the scarab path too early, up to 49 yards off the wall approach. Recovery now recognizes a five-yard band around the recorded shoulder and hands off when the wall path is within the existing 12-yard rejoin distance. A point farther east must still fail. The exit check requires ordered legs, forward guidance or a perpendicular rejoin and a final target at the portal.

The replay passed all 123 positions. A separate check on the full local wall recording found a largest route offset of 32.34 yards across 210 samples. The shoulder data informs this fix, so this is a regression test, not an independent accuracy estimate. The recording has no exit-stage samples. The reverse check tests the shared ravine only and says nothing about riding from the pool to the fork. It also does not measure frame timing or steering under camera movement.

## Scarab detour and return to the fork

The next replay adds 66 cases, bringing the total to 189. The route selector and steering run against 22 positions recorded on the graveyard return, then against the same positions with Theka as the pending objective. This second pass is a counterfactual test. The tracker previously dropped Theka's recovery at the fork, pointing over 100 yards across the ruins. It now follows the known eastern bend up to the scarab turn. The stage-two assertion in [check.py](../tests/check.py) now requires that recovery at the fork. Stages five through eight still have no surveyed link across the ruins.

Twelve actual positions after the stage changed to the graveyard show a westward detour north of Theka. Guidance previously pointed back to the old stop 50.7 yards away. The detour applies only on stage three, within six yards of the recorded passage and more than twelve yards from the main route. The replay requires one handoff with westward guidance throughout. Ten more samples recorded with Velratha active check the return from the portal into the ravine. That trace ends before the fork. The terrace recording contains a gap of over 45 yards, and the data establishes neither a continuous wall crossing nor a rare-specific diversion. These gaps remain open.

## Last offline result

The test passed all 576 projections and rejected all three shortcuts. The largest sampled curve displacement was 0.97 yards against a 1.5-yard limit. The entrance offsets were 0.79, 9.52 and 14.82 yards against a 20-yard corridor check. Shifting each sample east by 40 yards placed it beyond the 25-yard recovery window.

The live movement, jump landing, rare patrols, collision geometry and floor elevation checks remain open. These tests can catch regressions shared by every view, including an early turn or mirrored camera. They cannot certify that the route is traversable in game.
