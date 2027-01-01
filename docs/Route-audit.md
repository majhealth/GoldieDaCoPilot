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

Twelve actual positions after the stage changed to the graveyard show a westward detour north of Theka. Guidance previously pointed back to the old stop 50.7 yards away. The detour applies only on stage three, within six yards of the recorded passage and more than twelve yards from the main route. The replay requires one handoff with westward guidance throughout. Ten more samples recorded with Velratha active check the return from the portal into the ravine. That trace ends before the fork. The terrace recording contains a gap of over 45 yards, and the data establishes neither a continuous wall crossing nor a rare-specific diversion. See the filmed passage below for the stage-five connection. The jump itself remains a manual maneuver.

## Last offline result

The test passed all 576 projections and rejected all three shortcuts. The largest sampled curve displacement was 0.97 yards against a 1.5-yard limit. The entrance offsets were 0.79, 9.52 and 14.82 yards against a 20-yard corridor check. Shifting each sample east by 40 yards placed it beyond the 25-yard recovery window.

The live movement, jump landing, rare patrols, collision geometry and floor elevation checks remain open. These tests can catch regressions shared by every view, including an early turn or mirrored camera. They cannot certify that the route is traversable in game.

## Filmed pool return

The [Feral run](https://www.youtube.com/watch?v=tymwgCdd77E&t=610s) shows Gahz'rilla at 10:10, departure at 10:15, riding southeast by 10:25 and flattening east at 10:35. The rider rounds the outcrop at 10:40-10:45, turns south by 10:50 and follows the ravine past the bridge to the sandy mouth by 11:20.

The replay registers 14 samples on the 200-pixel north-up minimap every five seconds from 615.5 to 680.5. Landmarks include the tilted pool corners, the wall above the rocks, the bridge and ravine shoulders. A common scale fitted to the pool and entrance gives 4.10 map units per pixel. At 10:45 the old line missed the fitted position by 31.2 yards. The revised bend misses by 2.0. The worst offset along the bend is 5.5 yards. The ravine retains the recorded path and differs by up to 25.1 yards from the minimap reconstruction.

The test runs the live steering function at every sample. Legs must advance or stay level. A rider within 12 yards gets a cue along the direction of travel, otherwise the arrow targets the nearest point on the line. These frames informed the bend, so the offsets measure fit to footage. They cannot establish in-game accuracy or frame timing.

## Terrace handoff

The terrace_audit.py suite checks 31 recorded stage-five positions with four position-source strategies plus four landing expiry cases and two departure cases. Switching to camera bearings used to leave the remount prompt over the arch cue. Both paths now clear the landing at 14 yards. All 130 checks pass. The recorded fragments end 45.59 yards apart. The intervening passage now follows the film.

## Terrace passage

[Outbound](https://www.youtube.com/watch?v=tymwgCdd77E&t=331s) at 331.75 seconds shows the wall landing. At 336.75 two Shadowhunters stand between braziers. At 341.75 the rider passes them, crosses the gate by 346.75 and heads southeast at 351.75 and 356.75. Stage five starts on the landing side. No path segment connects the lower block through the wall.

[Return](https://www.youtube.com/watch?v=tymwgCdd77E&t=506s) at 506.75 shows the yard, then northwest travel at 511.75, the lip at 516.75, the descent beside the brazier at 521.75, shoreline at 526.75 and pool steps at 531.75. Stage seven reverses the arch before descending.

The terrace suite adds 11 minimap observations in both tracking modes. The 192-pixel crop uses a local fit of 4.55 map units per pixel. The 18-yard outward and 14-yard return bounds check passage shape, not exact positions. Shared route tests reject missing turns and shortcuts. Developer acceptance covers recorded travel and these filmed transitions. It does not assert a complete in-game traversal.
