# Reset accounting and Journal indicators

G032 and G069 can be replayed offline with `python tests/reset_audit.py` using the existing Lua test dependency. This runs the shipped encounter watcher, world-transition handler, chat watcher, run accounting and Journal light refresh against a controlled clock. Frames, instance identity, messages and tooltip rendering are simulated. The replay does not issue game commands.

## What passed

- Seven failed encounter cases, including both Chief checkpoints, leave the run open, preserve the objective and consume no reset. A successful boss encounter advances the encounter state without consuming a reset.
- Death, resurrection, leaving, re-entry and a UI reload retain the run identity, stage and split. The two-hour inactivity rule starts a separate accounting record without charging a reset.
- A failed, unrelated, restricted or in-instance message spends no slot. An exact English Zul'Farrak success message outside the instance closes the open record. Another copy one second later produces no additional notification or slot use. An incomplete run stays out of finished earnings.
- The simulated clock exercises zero through seven saved resets. All 880 indicator samples match an independent expiry calculation. A spent light has a 10 × 3 shape, a light with at most five minutes remaining has a 10 × 6 shape and an available light has a 10 × 10 shape. The five-slot display uses the latest five confirmations when more exist. At exact expiry, one slot becomes available.
- The Journal tooltip identifies the local estimate, including with empty history, and explains that earlier resets or other instance limits may still prevent entry.

## Live checks still needed

Observe the red and yellow shapes and countdowns at game scale, including the five-minute and zero transitions. Compare a failed boss pull, corpse return and separate successful manual instance reset against actual game messages. A locally empty history cannot establish server eligibility. The local five-slot, one-hour model does not prove the server's lockout rules, the effect of prior or other-instance entries, or the precise time the server will permit entry.
