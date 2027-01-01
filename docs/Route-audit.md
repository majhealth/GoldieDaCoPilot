# Zul'Farrak route audit

Run `python tests/route_audit.py` from the repository root with the normal Lua test dependency. This offline G007 regression checks the shipped path against fixed observations. No client or external addon is needed.

## Evidence and limits

- The [Warrior chronology](Video-review.md#warrior-boss-loop) establishes the order from the cave through the terrace and pool to final loot. [Approach footage](Route.md#learning-the-wall-skip) establishes the gate, slab and high block sequence. Footage cannot locate a vertex precisely.
- The recorded route revision supplies the numerical bounds around the western bend and the high block. The [exit review](Validation.md) supports the southeast departure and northeast turn. The estimated intermediate exit vertices remain provisional. Review geometry changes against footage before changing the test.
- [Entrance observations](Validation.md#g007-directional-selection) come from three recorded bearing solutions reproduced in [check.py](../tests/check.py), including the standalone shoulder sample. These are position estimates at different places. Their distances from the route centerline do not measure absolute location error.
- The independent Python projection checks both zooms, heading handedness, forward direction, native coordinate inversion and map scale. An independently computed point-to-segment distance compares the rendered bends and the underlying path in both directions at intervals of at most two yards. Three negative controls remove the western bend, remove the southern exit bend or invent a crossing over the wall.

## Last offline result

The test passed all 576 projections and rejected all three shortcuts. The largest sampled curve displacement was 0.97 yards against a 1.5-yard limit. The entrance offsets were 0.79, 9.52 and 14.82 yards against a 20-yard corridor check. Shifting each sample east by 40 yards placed it beyond the 25-yard recovery window.

The live movement, jump landing, rare patrols, collision geometry and floor elevation checks remain open. These tests can catch regressions shared by every view, including an early turn or mirrored camera. They cannot certify that the route is traversable in game.
