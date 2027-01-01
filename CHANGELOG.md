# GoldieDaCoPilot 0.2.0-beta.46

- Add a dungeon directory and a first interactive ZF farm map with 14 encounters. Mark optional rares and skipped encounters. Show item values without counting them as receipts.
- Remove navigation, scanner, loot history and bag dependencies. Expand ZF directions and add quick-sale margin settings.

## 0.2.0-beta.45

- Cover all nine classes in the ZF report. Distinguish functional farms from partial attempts and keep the pyramid skip in route details.

## 0.2.0-beta.44

- Compare reported ZF routes by class and spec without filtering by the current character. Separate wall-route reports from other clears and unknowns.
- Limit new Healthstone goals to one per unique variant and make preview quality colors independent of the hyperlink format.

## 0.2.0-beta.43

- Use the same completed runs and logged time for the Journal and ledger averages. Label recent attempts separately.
- Preview eligible bag stacks without selling. Reopening preserves unchecked stacks. Improve rare-item contrast and distinguish Healthstone variants on both supply panels.
- Dock tools consistently from every entry point and scale paired panels to fit narrow displays. Align history quantities and highlight the selected supplies tab.

## 0.2.0-beta.42

- Add Settings > Appearance with four frame styles, previews, per-module styles, Apply to All and independent color choices.
- Keep the Journal open when browsing tools. Reopening a destination preserves it. Remove duplicate settings shortcuts and restrict wall calibration to live runs.

## 0.2.0-beta.41

- Leave RareScanner in place. Show encounter warnings without class-specific ability recommendations or button overlays.

## 0.2.0-beta.40

- Leave other addons untouched and retire personal build suggestions.

## 0.2.0-beta.39

- Preview and drag guide alerts. Configure warning text, size, sound and a single optional red pulse.

## 0.2.0-beta.38

- Use generic encounter labels and describe support limits.

## 0.2.0-beta.37

- Warm brass controls, highlighted choices and a panoramic route card.

## 0.2.0-beta.36

- Open the Farm Journal from the minimap outside ZF. Review personal results and switch vendor and guide modes in Settings.

## 0.2.0-beta.35

- Added Report a bug in the menu with a selectable GitHub link.

## 0.2.0-beta.34

- Recognize interrupt macros reported by spell ID as well as by macro index.

## 0.2.0-beta.33

- Update the terrace guide during combat when DungeonNav confirms Ruuzlu's death. Warn about late Sandfury adds and cleanup after the Chief.

## 0.2.0-beta.32

- Allow up to 30 seconds to dismount in the gap after a mounted jump. Keep the landing height and fresh position checks.

## 0.2.0-beta.31

- Aim at the active manual pin while calibrating instead of directing the player back to an older saved launch point.

## 0.2.0-beta.30

- Show incoming heals even when the target is out of interrupt range. Keep the active skill cue above nearby alerts and reserve stuns for higher priority casts.

## 0.2.0-beta.29

- Resume automatic wall detection on remount after saving a manual takeoff. Preserve the manual calibration on retries.

## 0.2.0-beta.28

- Route local notifications into the visible guide and record warning counts against the active run.

## 0.2.0-beta.27

- Draw the return through the scarab passage after a wipe on the graveyard or wall stages.

## 0.2.0-beta.26

- Correct stale run timers with /gdcfarm trim RUN SECONDS. The original time, splits and amounts stay intact. Use zero to undo.

## 0.2.0-beta.25

- Warn about surviving undead after Zum'rah dies. Save control cooldowns for heals and avoid prompting an unavailable interrupt on another enemy.

## 0.2.0-beta.24

- Check the current enemy cast against learned, ready, in-range stops. Highlight visible Ellesmere or Blizzard buttons. Teal marks interrupts and amber marks conditional control.

## 0.2.0-beta.23

- Repeat visible Ward of Zum'rah warnings and give interrupt notices priority over reminders.

## 0.2.0-beta.22

- Show a labeled route preview without a player marker while waiting for a reliable fix.
- Add Fevered Plague and Plague Cloud cast warnings.

## 0.2.0-beta.21

- Pause the map at its last known position during combat so missing position data cannot obscure an alert.
- Recognize delayed upgrades after later checkpoints when the first split was missing and every drop belongs to this visit.

## 0.2.0-beta.20

- Preserve first-boss drops while correcting legacy timers after looting. Leave older or undated drops untouched.

## 0.2.0-beta.19

- Recognize Antu'sul's Healing Ward (11899) and Flash Heal (17843) from live Forever encounters.

## 0.2.0-beta.18

- Guide alerts flag selected ZF mechanics and repeat for a visible living healing ward. Full UI returns alerts to DBM.
- Quiet mode uses the Naowh Journal toggle to close its duplicate run panel. Recording continues.
- Separate stale sessions from reset counts. Include recorded overhead consistently in net rates.
- Repair a legacy empty first-stage time carryover when the saved split and entry times match. Retain the old duration for review.

## 0.2.0-beta.17

- The run ledger opens higher on taller screens. Drag it out of combat to save its position per character. Use /gdcfarm resetui to recenter the ledger and reset the guide layout.

## 0.2.0-beta.16

- Identify equipped historical matches, reserve profession cloth and support manual item exclusions.
- Account for extra time, expenses and outside sales by run. Rebaseline inventory after group changes.
- Quiet solo mode pauses DBM and restores it on exit. Full mode keeps alerts.

## 0.2.0-beta.15

- New display name and /gdcfarm command. Existing /goldatlas shortcuts, routes, vendor preferences and ledger stay in place.

# Solo Gold Atlas 0.2.0-beta.14

- Recover unique recent bound journal drops for vendor checks. Compare net auction proceeds with vendor prices using TSM, Auctioneer or Naowh Forever. Hold conflicting quotes for review.

# Solo Gold Atlas 0.2.0-beta.13

- Stop the Atlas position sampler when leaving ZF even when the zone ID has changed. Prevent it from cycling minimap pins outdoors.

# Solo Gold Atlas 0.2.0-beta.12

- Focus on routes, time splits, resets, bag space and earnings. Remove combat coaching and boss mod suppression. Keep an optional solo spec suggestion in the menu.
- Add a ZF auction whitelist, shopping window Sale list, drop history and optional Naowh journal import. Automatic sales now include eligible drops outside the AH list. Use `/goldatlas vendor review` for confirmation.
- Compare potential and realized income. Split confirmed sale proceeds between contributing runs.

# Solo Gold Atlas 0.2.0-beta.11

- Automatic merchant sales are enabled by default for eligible tracked solo ZF greys and bound-on-pickup equipment below epic quality. Use `/goldatlas vendor review` or `/goldatlas vendor off` before visiting a merchant to opt out.
- Detect nine classes and 28 guidance profiles, including Feral damage and tank. Add profile overrides and configurable health thresholds.
- Start Antu'sul ward checks earlier, retain enemy spell labels and prompt recovery before the next ward. Keep health cues available throughout solo ZF.
- Respect assigned bag items and equipment sets. Remove the requirement for a specific bag addon.

# Solo Gold Atlas 0.2.0-beta.10

- Include soft targets and instant enemy ability labels during Antu'sul. Announce readable minion summons directly and match ZF encounter completions by ID.

# Solo Gold Atlas 0.2.0-beta.9

- Warn about a possible extra servant roughly six seconds after the 25% summon.

# Solo Gold Atlas 0.2.0-beta.8

- Add separate health warnings using the game's display curves and a servant check after mid-fight yells.

# Solo Gold Atlas 0.2.0-beta.7

- Count confirmed ZF resets separately from entries. Show five status dots and individual ledger countdowns. Keep the same run through deaths and re-entry.

# Solo Gold Atlas 0.2.0-beta.6

- Show the Balance Eclipse rotation, ward and servant switches and self-heal reminders during Antu'sul.

# Solo Gold Atlas 0.2.0-beta.5

- Replace recurring servant timers with health checks when readable. Keep 75% and 25% visible in combat and flag the final 15% as a caution zone.

# Solo Gold Atlas 0.2.0-beta.4

- Quiet ZF temporarily pauses DBM, active BigWigs ZF modules and the Naowh run panel while Atlas tracks a solo run. Use `/goldatlas quiet off` to opt out.
- Show Antu'sul target priorities during combat and repeat servant checks.

# Solo Gold Atlas 0.2.0-beta.3

- Add opening reminders for Antu'sul and advance matching stages after a successful encounter.
- Keep unknown casts neutral and defer generic cast notices to visible DBM warnings.

# Solo Gold Atlas 0.2.0-beta.2

- Show a brief reminder when Witch Doctors were visible before combat. Cast warnings can now display a restricted spell label directly when the client allows it.
- Count displayed warning types per run. Hidden spell details stay out of the saved history.
- Preserve the inventory baseline when resuming a run and record wallet updates during combat.

# Solo Gold Atlas 0.2.0-beta.1

- Added a single encounter banner with interrupt, ward and movement warnings.
- Removed automated combat controls, action buttons, key overrides and the rotation editor.
- Consolidated route, pack targets, run history and loot review under `/goldatlas menu`.
- Kept the wall skip, optional rare sightings and per-character supply reminders.

The beta covers Zul'Farrak. Live warning timing and repeat jump detection still need field testing.
