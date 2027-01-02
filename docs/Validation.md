# Beta checks

## Combined regression

G006 / G007, build 573c3be. The tested ZIP matched the installed addon files. A stationary reload inside the entrance restored Shopping, five green indicators, the running timer and the Antu'sul preview. The close terrain view, direction and player arrow then returned without a camera adjustment. No character movement, fight or vendor interaction. The [filmed return and terrace replay](Route-audit.md#filmed-pool-return) cover different evidence from this stationary check. Outstanding checks include Dustwraith and patrol coverage, the missing terrace span, rare detours and moving guidance beyond the entrance.

The parallel pass tested [recorded wall re-entry](Route-audit.md#recorded-motion-replay), rare hints, three LBRS objective sets, group handling and corrected community snapshots for 27 specs. All passed offline. [Sandarr and Zerillis](Rare-evidence.md#visual-checks) have video evidence. The method register remains gated on full evidence. No public data was imported.

G006 / G097 follow-up. Reload in WoW restored the entrance guide, terrain and Shopping. Clicking Sandarr showed Pool exit route, Bloodsand Belt, Sandarr's shoulder item and Troll Temper in the loot pane. The active guide remained on Antu'sul. Gold numbers and cyan R badges now sit alongside silhouettes. Check the tight grouping at the pool on small screens separately. No patrol observed.

G007 follow-up. Simulated camera motion with expired bearings clears direction and rejoin dots while retaining the camera marker. New readings restore the connector. This test does not establish live movement accuracy.

After reload at the entrance, the guide and shopping panel returned. The Journal displayed seven gold stops, four red skips and three cyan rare areas. Selecting Zerillis left the guide on the cave. This was a stationary check with other addons enabled. The 576 projection cases and 1,460 movement checks exercise rendering and guidance, not independent floor measurements.

In WoW at the entrance, the first Journal open after reload showed the farm card alone. Community Upload opened separately with sharing off, no eligible records and no configured destination. Shopping remained visible. The gear estimate was 54.1 gold per hour before costs. Personal fields remained empty.

G101 passed. Preview retained the entrance arrow while inspecting the wall approach. Map switched from the jump illustration to terrain. Return to live restored the original first objective and follow view. The replay checked all nine stages, preserved splits and learned jump state, rejected stale positions and closed on combat. The original illustration shows the mounted arc to the seam, dismount and hop onto the wall.

### G100 wall illustration

The [filmed sequence](Route.md) at 3m22 to 3m29 and [Warrior view](https://www.youtube.com/watch?v=NBk53EO7ozQ&t=113s) establish the high block, intermediate seam and upper wall as separate surfaces. The built-in drawing marks Start on the right block and uses separate arrows to the dismount point and flat wall. No video assets are required. The in-game preview check above covers presentation and map access. The recorded approach replay in tests/check.py feeds the last eight observed positions through the guide with no saved jump. It stays on the map through the first six, shows the diagram for the final two, honors dismissal and reopening, clears on stage five and hides again after retreat. This verifies the teaching aid by replay. A new on-site flight, failed takeoff and landing verification remain under G048.

Automated tests cover 1,460 route samples, nine classes with and without simulated addons, late adds and wards, single-source rare loot, price conflicts, moved stacks and wallet races. The reporting tests cover numeric batches, opt-out, duplicate receipts and the separate thresholds for spec evidence and income. No live fight, completed loop, sale, form submission or public release occurred in this pass. G006 and G007 still require rare patrol and full moving-route evidence.

## Running the tests

Install the Python dependencies with `python -m pip install -r tests/requirements.txt`, then run `python tests/build.py`. The build checks the two archived files against source, scans for forbidden API and secret patterns, and runs simulated game and UI tests.

## Solo evidence and navigation

- G104. Verified the ZF evidence legend and 27 spec cells in WoW before the additional Affliction and Enhancement evidence. The two new checks and synthetic community overrides passed simulation. The final directory entry point and strategy cycling passed in simulation. All 36 entries, four access and gathering choices, returns, unknowns, contradictory data and the red blocker state are covered. No blocker is currently supported by evidence.
- G007. The interpolated replay checks 1,460 rendered guide updates including the exit. It changes heading and covers both zooms and input modes. This tests rendering and route math with supplied fixes. It cannot independently prove map geometry or raw camera acquisition while moving.
- G012. A dead target plus a separate living rare nameplate now records the corpse and selects the living sighting without changing the objective.

## Duplicate equipment regression

G016 and G053, simulated merchant. Equipping a tracked pair removed its receipt. A second, separately looted pair sold when a fully equipped set used a distinct copy. A second inactive set, an unknown set state, a matching item identity and a manual all-copy exclusion each blocked the sale. Login outside ZF with a tracked pair equipped removed its sale record before a gear swap. History reported a worn pair plus one bag match. A real duplicate sale remains unverified.

## Phase one control and route review

- G010, simulation. Each of the nine UI scenarios runs in separate Lua environments with and without simulated boss, timer, map and journal addons during instance events. Group suppression, returning to solo, warnings and repeated layout calls passed both ways. No price provider is required for the standalone pass. The subsequent isolated live pass used only Goldie and the native UI. Inactive addon files stayed on disk.

- G006, live at the entrance. The first pass used graveyard, fork and fountain leads. The later live pass confirmed the revised pool, exit and pre-Theka search areas for Dustwraith, Sandarr and Zerillis respectively. Each changed the loot pane while Antu'sul remained active in the separate guide. Escape dismissed the Journal and tooltip while Shopping and the guide stayed open. The first hover placement obscured nearby markers. After the fix and reload, opening the illustrated card and selecting Zerillis displayed the tooltip above the map. All stops, the return route and loot remained visible. The tooltip temporarily covers the map subtitle. Search areas remain leads, with no rare sighting confirmed.
- G006, simulation. Fourteen hit boxes fit inside the map without intersecting. The three rare tooltips distinguish a search suggestion from a sighting.

- Live, stationary at the ZF entrance. The guide minimized to a compact control and reopened at Antu'sul. Position reacquired after restoring. The gear opened Journal. The camera cycled from close to wide to north-up overview and back. The timer continued. No Bag Space control remained on the guide.
- Live, same session. Check supplies opened Supplies & Loot with Bag space available. Shopping stayed open alongside the guide. Its minus left a compact restore button. Closing the Journal left both independent controls available. Supplies reopened at the same location.
- Simulated only. Zoning with supplies open and minimized, restoring after combat, and missing or partial terrain. The Journal overlay test checks every segment endpoint against the overview projection, exit styling, absence of extra connectors and the selected name for each of seven intended stops. Complete and incomplete minimap tile sets are covered. Alternate world art must never suppress the route.
- Live after the shared projection update. Shopping with a shortage stayed open at its existing position across reload inside ZF. Map & loot displayed native terrain, gold segments, cyan exit, all seven farm pins, four skip markers and three rare markers. Antu'sul was first in both views. The first cyan exit covered the gold line in the ravine.
- G006 live retest, beta.46 at the entrance, 3413 × 1440 capture, unchanged client scale (numeric scale unrecorded). An incorrect line constructor left multiple pages visible. After correcting its arguments and reloading, the gear opened only the Journal, Map & loot showed gold edges around the outlined cyan return path and exit cues. Selecting Ruuzlu showed the terrace tooltip, stop 4 and two vendor items without advancing the live guide. The simulator now rejects the bad constructor signature.
- G087 route consistency passed. The in-game pin checks below complement automated comparisons of all nine preview and active headings, seven ordered objectives, every Journal segment and thirteen reversed exit legs. All three simulated rare sightings at each of nine stages cleared without changing the underlying path, stage or split. This verifies route consistency only. Physical rejoin and terrain accuracy remain separate field checks.
- G006 terrain recovery. A simulated tile failure hid all four follow tiles at both zoom levels. Restoring it recovered all four and the six-tile overview on redraw. Live reload at the entrance restored close follow, the ravine terrain, arrows, first objective and shopping shortage. The actual client did not experience a tile failure.
- G007 and G010. Simulated the transitions from the high block to the terrace, paired bosses, pool and south ravine for both coordinate sources. Detached pins use landmark cues instead of rejoin instructions. The live reload at the entrance retained the timer, close view, shopping and first objective. Later landmarks have no live traversal result. Player-facing installation, merchant and release documents now describe only the current optional auction integrations.
- Still open. Real entry and exit, stocked panel across reload, accurate marker placement and detour rejoin, movement and standalone-client checks. Other addons were active during the entrance observations.

## Map accuracy

For G007 and G098, record the game build, method, route revision, video timestamps and evidence for each segment. Never treat agreement with another addon as ground truth.

1. Calibrate scale, orientation, origin and vertical units from live landmarks. Reserve an independent complete traversal for validation. Never score calibration samples against themselves.
2. Check the entrance, forks, boss areas, both sides of skips, takeoff, landing, detours, return and exit. Compare the map and arrow with the same live position and facing. Record horizontal and vertical error in yards, maximum error, floor, and any incorrect turn. Mark roaming enemies as patrol areas.
3. Define the allowed error from the traversable width and measured landing clearance before the test. Require the entire uncertainty range to fit the safe surface. Reject wrong floors, wall crossings, shortcuts across voids and paths that only work in one camera orientation. Review turns and jumps frame by frame.
4. Repeat with zoom and rotation changed. Test missing, stale and restored coordinates. Suppress precision cues without reliable data. Leave the affected segment unverified until independently reproduced. Revalidate after geometry changes.

## Interactive map review

For G098, compare the same dungeon locations at matching UI scales in separate passes. Use DungeonNav as a visual benchmark only. Build Goldie independently using original or licensed materials and record provenance. Repeat the Goldie pass with other addons off.

| Scene | What a first-time player should see |
| --- | --- |
| Entrance | Recognizable terrain, current floor, start and next turn. The path stays visible over the ground. |
| Boss approach | The next boss stands out. Hover reveals its name and click opens loot without moving the camera. |
| Pyramid | Separate optional and skipped encounters. Show the jump approach, landing and height change without obscuring the ledge. |
| Return | The exit and travel direction remain clear where paths overlap, including without color. |

Record time to identify each destination, wrong turns, extra clicks and obscured markers for both views. Check small and wide displays, pan, zoom, orbit, reset and theme changes. Require no hidden objectives, no misleading connections through walls and a documented usability improvement before visual sign-off. Keep third-party screenshots out of the package.

## Beta 46 candidate

- Live outside ZF. The game used the route sketch. Landmark labels appeared and the bug report control stopped overlapping the price note. The shared projection now shows the gold route and blue exit separately. Repeated Zerillis selection and the Sandfury Executioner skip pin showed the correct tooltip and loot. Return reopened the Journal and Preview displayed the first leg alongside it. Terrain, elevations, patrol bounds and alignment still need in-instance verification.
- Migration. After reload, the original exclusion remained and nine affected historical stacks retained manual review. No live items were sold.
- The old bag flag only recorded addon presence. Comparing the prior Keep list with the migrated one isolated nine false additions. The repair reported nine corrections. Vice Grips showed Vendor at 98s 70c, matching the in-game tooltip. No merchant transaction.
- Simulated a review-only old copy and a fresh eligible copy together. Verified that a renewed explicit exclusion survives reconciliation. Old ambiguous Keep entries require independent evidence before manual reconciliation.

## Live interaction audit · beta 43

| Surface | Observed in WoW |
| --- | --- |
| Saved appearance | Reload preserved Frost, Modern menu and alerts, Royal guide and ledger, Classic shopping. Reapplied Expedition and Journal colors after testing. |
| Warnings | Dragged preview, changed text, size, sound and pulse, checked smaller text with fading red tint and timed dismissal. Returned to large text, sound, no pulse. Reload retained moved location. Reset position dismissed preview. |
| Navigation | Traversed preview through Exit and back to the first stage. Checked both zoom levels and guide Menu. No automatic calibration or progress claimed. |
| Report a bug | Checked the selected GitHub template URL by copying and pasting back into the same field. Done and Escape dismissed the popup. Escape left the Journal and ledger visible. |
| Pack targets | Opening from the floating list previously put controls under the Journal. Repeated the same sequence after fixing docking. Increased all mana goals, confirmed a stocked rank disappeared from shortages, restored goals. Exercised Health, Stones and Bandages including paging. |
| Supply variants | After a second reload, Shopping stayed hidden until reopened. Checked distinct Base, +1 and +2 labels in both panels and the +1 item tooltip. Returned all three goals to zero. |
| Guide tools | Twice opening Bag space from the guide replaced the ledger beside Earnings. Menu preserved the page. Bag-space vendor value agreed with preview. |
| Sales | Tested Off, Automatic and Review first away from a merchant. Restored Review first. Five eligible stacks in preview. Unchecking two retained three at the expected total on repeat open. Cancelled, protected a historical item, reopened and verified four eligible stacks. Restored the original rule. No actual sale. |
| Earnings | One open and four partial attempts in the ledger, zero completed in both views. No real full-loop result available. |

Simulation adds a narrow paired display, both adjustments on 37 supply entries, merchant reopen after deselection, adjusted duration and exclusion of partial records. Live merchant, combat and small-screen tests remain open.

## Appearance and navigation · beta 42

- In WoW, verified all four style previews. Applied Modern to all and Royal to Guide alone. The preview gained gold trim while the menu retained its flat edges. All showed mixed styles. Restored Expedition with Journal colors and verified the Settings round trip.
- In WoW, verified palette changes on open panels, repeat opens for Shopping, Pack targets, Bag space, Preview and Run ledger, history paging through First, guide zoom and the absence of calibration in the wall-jump preview.
- Simulations exercise each style globally and individually across the five module choices, all four palettes and all nine classes. Preview navigation covers nine stages in both directions.
- Still needed in WoW — every window and style combination, small displays, live wall calibration, encounter cues and a merchant session. No real sales were part of these checks.

## Live test plan

Use the [Farm Journal plan](Farm-Journal-Plan.md) for the screen-by-screen visual and usability checks alongside these functional tests.

- Test alerts with other addons enabled, disabled and absent. Verify no external state changes, then preview, drag, reload, reset and exercise every cue channel. Verify each encounter against the Farm Journal plan.
- Verify identical route suitability information across player classes, Shopping, Sale list and Drop history. Check matching bag counts before and after reload.
- Run the route, compare stage splits with elapsed time, check a missed and successful jump, then confirm the exit and manual reset. Check normal boss mods.
- Test review mode before a merchant. Cancel a batch and verify that no items moved. Check mixed bags, missing stacks and protected gear. Test automatic sales separately with expendable drops and compare actual wallet changes to recorded sales.

- Report a bug opens a preselected GitHub link even with sharing off. Verify copy, paste, Escape, Done, reopening, and restored game input. Check the issue form without submitting.

### Class reports

Opened the report in WoW and clicked the nine class rows in order. All 27 spec labels fit. Inspected the Druid details and the final Warrior unknown state. Beta 45 supersedes the initial two examples with all nine classes. Automated tests count 12 reported working farms by spec, two limited attempts and 13 unknowns. No solo clear inferred from a menu test.

### Beta 46 entrance checks

G008 and G087. Clicked all fourteen pins in WoW. Seven farm stops, four crossed-out skips and three rare markers. Selecting optional or skipped encounters left the first objective intact. Simulated selections verify each detail. The wall jump and exit now have no boss number. Later objectives still need a field run.

G010. The client reported instance 209 but no position, facing or best map at the portal. The guide correctly omitted its player pointer. Simulated coordinate recovery passes. Other addons were present during this check.

G028. At the entrance, Goldie and an independent tracker showed 3:07 and 3:19 before reload, then 3:41 and 3:51. The old deficit did not grow. The first objective, five reset lights and third-party trackers remained visible.

After a second in-instance reload the Sandstalker Ankleguards still showed Keep list and Dune Hacker showed Vendor. No sales, resets or objective changes. This check covers the entrance only.

G006 and G007. The client rendered native minimap tiles under both the entrance route and the full Journal map. The entrance corridor follows the ravine visually. Returned to the Journal and separately to the directory with the selection intact. This is a north-up 2D overview. Dashes mark incomplete connections. Fixed marker offsets for skipped encounters and rares are schematic and still need survey. No live arrow or jump validation inferred.

Terrain references use native TanarisInstance file IDs from the [WoW community listfile](https://github.com/wowdev/wow-listfile). No game texture files are packaged. Tests simulate six visible tiles and failure of one required tile.

## Beta 46 native marker test

Forever 1.60.1, ZF entrance, instance 209. UnitPosition supplied the instance but no coordinates. GetPlayerFacing and navigation distance were unavailable. Of 16 native marker observations, 12 passed edge filtering. Replay estimated approximately north 1216, west 842. Angular residual is not positional accuracy in yards. Measuring the actual edge inset fixed a failed solve on the wide display. Turning the camera changed the live guide from right 19 degrees to left 26 and back to right 19. This checks camera response only.

The standalone development build uses its own bearing solver and a rounded selection of game TaxiNodes facts (1.60.1.71091, cross-checked against the ForeverDungeonRoutes export). DungeonNav served as a behavior reference. No original maps, source files or runtime provider are required from it. Try `/gdcfarm locate` while stationary outside combat in a party instance. Existing map pins take priority. The preview is the fallback when observations are insufficient.

Automated checks include synthetic positions, recorded observations, stale and wrong-instance rejection, existing pins and quest restoration. Still open: measured translation, character facing, vertical and floor accuracy, jump calibration, other instances, and testing with only Goldie loaded. Estimates are excluded from saved jump and route calibration.

### Follow mode and gate correction

The former guide used an external position feed. The standalone sampler now feeds the existing route renderer, projecting terrain and route together with camera heading up and the marker low on screen. This is a tilted 2D projection, without height geometry. The zoom control cycles from close to far, overview and back. Do not draw direct connectors across unverified gaps.

[Approach footage](https://www.youtube.com/watch?v=oU_XcqlYT1o&t=177s) reviewed near 2:57, 2:59–3:00, 3:02 and 3:22. Follow the scarabs around the hillside to the barred entrance, pass the pot on its right, then climb the slab to the high block between wall and rock. Route geometry uses a simplified recorded approach. The sparse stretch on the bend and final takeoff need independent comparison. The reference establishes landmark order only. Do not infer crossing or elevation from a 2D trace. Check camera rotations, loss of position, existing gate overrides and preview versus follow without requiring a manual survey.

Live stationary check at ZF entrance: close, Far, Map, GPS returned to close on the same stage. The entrance matched the south ravine on the reference display. No preview oscillation seen in these samples. Movement, gate accuracy, elevation and a successful landing remain unverified. Idle time during development is not representative of run performance.

### G007 entrance camera regression

The original portal-facing reload stayed in preview. Changing pitch restored follow. Left camera sweeps showed the arrow at both endpoints. Side-edge measurements disagreed with the top-edge model and remain excluded. The synthetic entrance sweep covers 24 headings at five pitches. Mixed bearings plus a display-only rear-bearing fallback on the recorded entrance plane passed 120 of 120. Tests reject the fallback on a different map and a displaced location, exclude it from locator reads for recording, and change camera zoom mid-sample. A failed or stale measurement cannot verify movement. Sustained right drag and held keyboard turns require live input beyond the available left drag.

Live retest after the 120-angle suite passed still showed preview at a shallow portal-facing reload. Turning the camera inward and down restored the arrow and close terrain while stationary. Keep G007 open. The Journal showed the cyan line from the pool to the entrance and closed on Escape. This checks rendering only. A second navigation addon was active, so shared pin contention remains a hypothesis. Compare the same view in isolation before attributing the failure.

### G007 directional selection

44 game flight markers feed scans of at most 28. Select front and rear markers across both sides of the current camera. While steering, sample both rear quadrants first and cap angular extrapolation at 45 ms. Retry the original sequence after an unsuccessful directional scan. Tests cover unique pin selection, acquisition without a prior heading, preserving the initial nine samples, and 120 simulated views each with fixed and adaptive references. Geometry validation currently covers the entrance plane only. Additional area POIs and floor data need independent validation.

A stationary portal-facing scan yielded 13 rear bearings. With the entrance height constraint their solution fell about 26 yards from the initial reference, beyond the old 12-yard radius. The new guard checks distance to the first corridor segment instead. The fixture reproduces that view and rejects a lateral displacement of 40 yards. No capture routine is included in the release.

The live shallow reload acquired the arrow and short dotted connector at the same entrance position. The reverse camera sweep showed the arrow facing into the dungeon. No movement or sustained right drag was performed. The selection weights were subsequently tuned in simulation.

The camera benchmark uses 24 headings, five pitches and five deterministic marker perturbations on the first corridor with a prior pose. With the same tuned selector, the 28 / 44 / 71 candidate pools all solved 600 views. Mean pin counts were 10.9 / 9.7 / 9.7 and mean horizontal errors in yards were 0.272 / 0.203 / 0.223. The optional third input is the game's flight table exported for build 1.60.1.71091. These are stationary simulations, not measured live errors or evidence of superiority over another tracker. Keep the 44-point set for this build. More diverse map pin types and independently verified height surfaces are still open.

Live check after tuning showed the close follow map and marker at the entrance after reload. The temporary sample cleanup runs at login once saved variables are available.

### Journal recovery and camera reversal

In ZF, temporarily simulate one missing tile on the first Journal open. The fallback showed the route and cyan return, with the south ravine hint. Selected Gahz'rilla, returned, then clicked the farm illustration. The full terrain and pool-to-portal hint returned with stop seven and its loot selected. Escape left the guide on Antu'sul. Removed the fault injection, installed the release build and reloaded.

A stationary camera reverse sweep caused a transient rejoin prompt. The updated build requests a second consistent reading for large stationary changes. Repeated the sweep in WoW after reload. The arrow remained on the path in the outward, return and settled samples. No movement, right drag or patrol coverage inferred.

### G010 standalone client and restoration

Live in Zul'Farrak with only Goldie enabled and loaded among third-party addons. A private test wrapper counted the active modules and restored their prior character-specific states. No other addons were uninstalled. Checked terrain, timer, the guide gear, map selection and Return, Zerillis loot, vendor values, run ledger, drop history, the Healing Wave alert preview, and Shopping. Without pricing providers the sale list displayed Check for missing estimates. No sales made.

Stock bars obscured the default Shopping header and repeated observations of the same forward reference produced an impossible stationary jump. Retested with the new default offset and bearing confirmation. The header was clear on the stock layout and the marker stayed beside the entrance for the sampled left and reverse turns. On restoration, the in-game state comparison reported zero changes. Removed the private wrapper from the live install. Retain the separate moving, rare encounter and merchant checks.
