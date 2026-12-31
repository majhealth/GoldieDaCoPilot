# Player controls

You handle movement, targeting, healing and attacks. Alerts rely on readable casts, targets and visible nameplates. English names are used for some checks. A silent banner does not mean the pull is safe.

Automatic sales are enabled by default for tracked solo ZF greys and bound-on-pickup equipment below epic quality. This can include upgrades. Atlas checks new item identities against loot receipts and skips missing stacks, quest items, excluded bags and recognized equipment sets. It respects detected Ellesmere protections and Naowh bag locks. Unknown addons may have protections Atlas cannot read. Use `/goldatlas vendor review` before visiting a merchant for manual confirmation or `/goldatlas vendor off` to pause. Hold Shift when opening a merchant to skip one automatic pass. Check other addons for independent junk sales. Keep backups of character data and redact chat, player names and account paths before sharing reports.

When the client restricts spell details, the banner may show a general cast reminder. A Witch Doctor reminder means one was visible before combat and can refer to a nearby pack.

## Quiet ZF

Atlas pauses DBM during solo ZF tracking, disables active BigWigs modules for map 209 when supported and closes the current Naowh Journal run panel. DungeonNav stays loaded for positioning. Other trackers and unknown versions may still display. Use `/goldatlas quiet off` to restore normal alerts, or `/goldatlas quiet on` to resume suppression. Leaving, joining a group or using `/goldatlas off` releases suppression. Hiding the guide keeps tracking active. Changes are temporary. A timer already stopped may not resume mid-fight.

Antu'sul ward reminders use estimated encounter time. Servant checks depend on readable boss health. Watch the boss frame at 75% and 25%. A further servant appeared about six seconds after the 25% summon in observed fights. This is an estimate. Look for an actual target before switching.

For Balance, cast Wrath followed by two Starfires while Eclipse is available. Switch to active healing wards first and servants second. The configurable 55% recovery and 35% emergency cues are reminders for every class in solo ZF when the client supports readable health or display curves. The separate health banner uses WoW’s rendering API when numbers are restricted. A mid-fight yell prompts a servant check even when the speaker is unknown. Always monitor your health and enemy nameplates. The guide never targets or casts for you.


Atlas checks the active talent tree, specialization and known spells. It rechecks after changes and during idle time in the dungeon. Feral tanks have their own profile. Ambiguous builds can use `/goldatlas spec` and select a numbered override. Use `/goldatlas spec auto` to resume detection. Named spells are suggestions. Check cooldowns, resources and stance yourself. The last pull records cue titles and the rendering method. A submitted health curve cannot prove the warning was visible.
