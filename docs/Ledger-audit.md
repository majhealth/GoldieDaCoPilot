# G056 ledger reconciliation

`python tests/ledger_audit.py` runs the addon in Lua 5.1 with a simulated wallet, inventory, clock, character and event stream. The test injects objective transitions into the existing stage function. It never launches WoW or sends an actual merchant command to a game client.

## Worked example

Eight 60-second objective splits produce 480 seconds of dungeon time. A return after death keeps the initial run open, excluding 40 seconds spent outside. The replay records two distinct deaths, rejects repeated death events and ignores a later death outside the instance. A duplicated reset message spends one slot. A second attempt includes a five-second UI reload while dead and closes as partial. Its first split includes the reload, and its duplicate death notification adds no death.

| Component | Copper | Treatment |
| --- | ---: | --- |
| Inside wallet gains | 20,000 | Two gains of 10,000. A 2,000 increase while outside is excluded. |
| Other settled sales | 15,000 | Recorded once with the account command. Repeating the same totals replaces them. |
| Costs | −5,000 | Deduct once. Negative net results are allowed. |
| Pending vendor goods | 2,000 | Two items at 1,000 each. Move from potential to settled sales after bag and wallet confirmation. |
| Unsold auction goods | 14,250 | Three items at 5,000 each after the 5% cut. |
| Unpriced auction item | 0 | Counted as unpriced. No speculative value. |

The outside accounting command adds 120 seconds covering the example's full outside time, including those 40 seconds. Total time becomes 600 seconds. Before the merchant payment, 3g settled earns 18g per hour. After payment, 3.2g earns 19.2g per hour. Potential stays 4.625g throughout, displayed as 27.8g per hour. Unknown run IDs do not receive proceeds.

The suite separately verifies that average times include only completed, matching route versions. A missing split contributes no sample. A skipped, partial, still-open or previous-version attempt cannot improve the finished average. The five most recent attempts still show their individual status.

## Limits

These are synthetic timings. Outside travel, selling, repairs, downtime and auction settlements require the player's recorded totals through `/gdcfarm account`. Do not add the same time or receipt twice. The replay confirms accounting with these inputs. It cannot establish real trip times, successful auction sales, screen readability or precise live event delivery. The [merchant tests](../tests/check.py) cover split stacks, inventory moves and unrelated wallet changes.
