# G076 installation and upgrade checks

Run `python tests/install_audit.py` with the test dependencies installed. Follow with `python tests/check.py`, `python tests/encounters.py` and `python tests/ui.py` for the detailed merchant, warning and interface cases. The audit uses synthetic saves and the shared game API fixture. It never reads a player's files or changes a game installation.

## Results

The audit passed 109 fresh Lua 5.1 sessions. Each of the nine classes and three talent trees gets four sessions. The final session covers an incomplete merchant save.

| Session | Checks |
| --- | --- |
| New character | Empty history, no shared data, no inherited jump or bag rules, public vendor defaults, visible and audible mechanic warning. Opting into a synthetic new run identifies the selected class and tree. |
| Upgrade | Preserve recorded drops, cash, sales, splits, resets, jump, panel choices, vendor exclusions and pack targets. Move old supply targets out of fight settings. Restrict uncertain old bag flags to manual review. |
| Another character | Start with no saved preferences, prices or history inherited from the previous session. |
| Reload with a different tree | Transfer only a snapshot of the character save to a fresh runtime. Compare the entire saved table after login and repeated world entry. |
| Incomplete save | A saved exclusion and paused sales previously caused login to fail when the inventory and sales tables were missing. Both now initialize without discarding choices. Existing supply targets take priority over retired fight settings. |

The source folder contains only the manifest and Main.lua. The manifest uses per-character storage and optional providers. The public command is `/gdcfarm`. The documented `/goldatlas` alias remains for upgrades. No `/zfs` command, binding files, macro installer or separate migration helper ships. The audit checks for combat automation and client mutations, rejects secure frame templates and watches for changes to unrelated addon globals. It leaves existing player-created macros and bindings alone.

This is an offline regression result. It cannot certify a specific user's installed folder, previous versions with an unrelated storage format, real client event timing or interactions with every third-party addon.
