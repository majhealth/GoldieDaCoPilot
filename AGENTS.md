# GoldieDaCoPilot project instructions

## Work continuity

Every follow-up, including a spoken correction or status question, preserves all unfinished work by default. Capture the new request immediately, answer it, and continue the previous work in the same session without waiting for another prompt. Stop, pause or replace the affected work only on explicit direction. Apply corrections to the affected part and retain the rest.

Run independent work concurrently when practical. Serialize shared edits, deployments and live input. If one step is blocked, record the precise dependency, advance other authorized work, and return when it clears. Preserve frozen scope and maintain a resumable next step for any unfinished gate. Only describe a background task as running when its execution is verified.

## Mandatory checklist rule

Apply this on every turn, including voice follow-ups, corrections, tests and defects discovered during work.

1. Before research, editing or testing, read the relevant section of docs/Delivery.md and immediately add or update every requested outcome. Split independent outcomes. For repeat questions or status checks, match the existing entry and update evidence if anything changed. Honor stop and pause instructions immediately.
2. Keep personal setup, private identifiers, raw prompts, account information and session logistics out of Git and release packages. Track personal requests in the private checklist. Record an idea as proposed until authorized.
3. On each update, reconcile related entries across the checklist, plan and specialist registers. Merge duplicate work into one authoritative item. Preserve every distinct acceptance condition, source, failure, blocker and prior result. Link related items instead of copying them. Add issues discovered during review immediately. Move superseded requirements to Retired with the replacement decision. Flag unresolved conflicts.
4. At every intake, follow docs/Release-process.md. Keep each existing G number stable. Assign new work to a later planned release, update the timeline immediately and prioritize the active version. Never expand a frozen release or silently move its date. Log release-blocking regressions separately against the failed gate.
5. Run python tests/releases.py --write after checklist edits, inspect the resulting schedule and run python tests/releases.py before handoff. Keep the timeline, checklist and scope locks together in Git.
6. Before reporting completion, reconcile each part of the prompt with the saved checklist. Mark only the scope actually verified. Separate simulation, visual inspection and live player testing. Keep unverified outcomes open and reopen regressions. Report any failure to save or sync.
