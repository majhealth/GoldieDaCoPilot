# Zul’Farrak boss loop encounter audit

G071 covers the current playable method. Run `python tests/encounter_audit.py` and `python tests/encounters.py` with Lua 5.1 through Lupa. The replays execute the addon's handlers using synthetic units and event timing. They verify responses to the configured IDs, not whether a given client or game build emits every event. Field observations and UI checks remain separate under G070 and G072.

| Encounter | Trigger and action | Negative case | Priority and recovery |
|---|---|---|---|
| Antu’sul | 595 or 8127 death. Interrupt Flash Heal, destroy healing wards and check late adds. | Idle servants, failed pull, duplicate completion | Active interrupt first, ward next, then surviving servants and broodlings. Scan living plates again after death and recovery. |
| Theka | 596 or 7272 death. Transformation 11089 calls out scarabs. | Duplicate transform, unrelated death | Keep the cast cue while active. Check scarabs after success, allow a fresh pull after failure. |
| Zum’rah | 597 or 7271 death. Ward 11086 and healing casts. | Dead ward, locked or expired cast | Poll the current target if start was missed. Clear the cast on target change. Check undead before loot. |
| Ruuzlu | 7797 death during terrace combat. | Other dead units and live Ruuzlu | Progress to Chief while combat continues. Do not infer Ruuzlu’s death from Chief’s health. |
| Chief Ukorz | 600 or 7267 death. At 35% health prepare for adds. | 36%, dead player, duplicate success even after panel cleanup | One threshold cue per pull. Re-arm after wipe. Sandfury adds remain relevant after Chief falls. |
| Velratha | 593 or 7795 death. Check the pool before the gong. | Failed or unrelated completion | Current interrupt takes precedence. Retry after failure and accept an observed death if the end event is absent. |
| Gahz’rilla | 594 or 7273 death. Slam 11902 warns about landing. | Duplicate Slam or failed completion | Clear enemies before loot. Retry after failure, recover from missed completion through unit death. |
| Sandarr, Dustwraith, Zerillis | Living native ID 10080, 10081 or 10082 | Combat, busy alert, jump or terrace approach | Defer each optional cue to a safe moment, announce once and resume the same stage after death. |

All six encounter IDs are tested against failed pulls, unrelated encounters, another instance, an inactive guide, player death, duplicates and recovery. All seven boss NPCs are checked for live, unrelated and repeated dead-unit observations. The spell replay exercises 13 start and six success mappings. Separate checks cover eight named targets, a missed start, a locked cast, camera-independent target changes and a ward overlapping an interrupt. No class APIs, key presses, casts or automated targeting are provided by the test harness.

The companion receipt replay in `tests/community.py` checks that successful completion alone cannot award a missing Ruuzlu kill. These tests do not certify a route completion, a live rare sighting or a player sale.
