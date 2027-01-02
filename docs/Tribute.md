# Dire Maul North Tribute

G092 and G116 cover two unpublished routes. Both finish at the Tribute chest. The three ways to spare Mol'dar share one path. The key detour has different loot and time costs. The Journal has no live entry for either method yet.

## Before entering

Arrange access through the outer gate with the Crescent Key. Bring the Gordok Ogre Suit for the captain. Frost Oil and a Thorium Widget let you repair the trap by Knot. Choose the inner-door strategy before passing the first guard. The [Forever North guide](https://www.icy-veins.com/wow-forever/dire-maul-north-guide/) distinguishes the entrance, courtyard and inner door.

| Inner door | Evidence required | Mode |
| --- | --- | --- |
| Pick Lock | A usable lockpicking skill and a successful opening | pick |
| [Large Seaforium Charge](https://www.wowhead.com/forever/item=4398) | Usable charge in bags, use at door, successful opening | charge |
| [Truesilver Skeleton Key](https://www.wowhead.com/forever/item=15871) | Usable skeleton key in bags, use at door, successful opening | smith |
| [Gordok Inner Door Key](https://www.wowhead.com/forever/item=18268) | Mol'dar kill, actual key receipt and successful opening with the key | guard |

An obscured interaction cannot establish a profession. The draft uses explicit evidence of usability. Owning a reagent or having the profession alone cannot select the route.

The draft checks tool availability until the selected method is used at the inner door. Using the last charge or key changes the instruction to wait for the opening. An empty bag after that use cannot cancel the route. Mixing tools before the opening leaves the access method unverified. At the next entry after a confirmed reset, check supplies again.

The [Forever Tribute rules](https://www.icy-veins.com/wow-forever/dire-maul-north-guide/) describe a chest penalty on aggro. Record an unexpected pull of Kreeg, Fengus, Slip'kik or Kromcrush separately from the modeled run. The same applies to Mol'dar on bypass. The guard variant expects his pull but still requires both the kill and key pickup. A repeated zone-in or evade cannot clear an earlier penalty. Only a confirmed instance reset starts fresh. These checks classify the attempt for comparison and do not predict the exact contents of any chest.

## Route

1. In the first courtyard, leave Mol'dar alone if using a bypass. Otherwise defeat him and check for item 18268 before proceeding. Avoid Stomper Kreeg. Pulling Mol'dar can reduce the chest by one rare even if the fight resets.
2. Head west. When Fengus walks away from the middle, take the [Gordok Courtyard Key](https://www.wowhead.com/forever/item=18266) from his chest. Leave through the northwest courtyard gate. Both routes use this key.
3. Watch the hallway for the Wandering Eye. It can call additional enemies. In the next room, wait for Slip'kik to move away. Repair the trap beside Knot and let the patrol reach it, or cross through a clear gap.
4. Pass the warlock camp and climb the ramp to the wooden door. Use the chosen tool and confirm passage. Wear the suit and speak to Kromcrush. Wait for him to leave.
5. At the arena pillar, defeat King Gordok while keeping Cho'Rush alive. Loot the King, speak to Mizzle and collect the chest. Record actual contents separately from expected drops.
6. Proposed return via the inner doorway, ramp, Knot, courtyard gate and entrance. Confirm the reset after zoning out. Check this return against walkable terrain before enabling navigation.

The [Hunter walkthrough](https://conquestcapped.com/guides/wow-forever/hunter-tribute-run/) describes the courtyard and patrols. The [sampled Hunter run](https://www.youtube.com/watch?v=yU4u788jDMg&t=299s) shows the charge cast and passage. The [Mol'dar clip](https://www.youtube.com/watch?v=jFklwgfWpBQ) covers only part of the detour. Neither proves all branches.

## Balance footage

The [first door](https://www.youtube.com/watch?v=8lZNAKZF9CI&t=359s) shows a Gordok Courtyard Door tooltip and an opening bar at 5:59.22. The hall is visible through it at 6:04.52. That interaction gives no evidence of how the inner lock opened.

At 7:20 the ramp rises toward a group on the landing. The Warlock appears at 7:44 and a Reaver is in combat at 8:55. At [9:10.14](https://www.youtube.com/watch?v=8lZNAKZF9CI&t=550s) a dead Reaver is targeted beside the wooden doors with a torch on the right. At 9:12.16 the character has crossed the threshold. The chat receipt visible at 9:38 names a Large Seaforium Charge and the Gordok Inner Door. This supports the engineering branch. It gives no receipt for Mol'dar's key, chest contents or net profit.

## Hunter footage

The [closed door at 4:59.74](https://www.youtube.com/watch?v=yU4u788jDMg&t=299s) has a Large Seaforium Charge cast bar. At 5:04.74 the Hunter is through the open doors. A cast start alone cannot establish success. After spending the tool, wait for passage before advancing or using another. This supports the charge variant only.

In the [chest sequence](https://www.youtube.com/watch?v=yU4u788jDMg&t=956s), 15:56.60 shows Morning Glory Dew (18), Major Healing Potion (5), Ogre Toothpick Shooter and Carrion Scorpid Helm. At 15:57.91 the chest is open beside Mizzle and Counterattack Lodestone is visible. This is a partial list across frames, not a complete receipt. Do not add the listed items again to the session summary.

The visible session panel near the chest reports 2h 28m 21s, 76s 95c cash and 226g 49s 05c in item value. Together that is 227g 26s, about 91.92g/h gross at displayed precision. The tracker displays 91g 91s 50c per hour. No verified sale, consumable deduction, or evidence that all earlier resets used this route. Keep these numbers out of the initial estimate and community aggregate.

## Comparison and test scope

Use the [earnings assumptions](Earnings.md#north-access-decision). At 15 minutes for bypass and 17 minutes via Mol'dar, a consumable costing less than about 3.09g favors bypass. The modeled rates are 67g/h for picking, 66g/h at 25s per charge and 54.65g/h for the key detour. The result changes with the actual tool cost and elapsed times. Guard access assumes a successful key pickup and no additional losses.

Run `python tests/dmn.py` with the project Lua test environment. This replays synthetic observations, including incomplete and out-of-order receipts, depleted tools, mixed methods, unexpected pulls and consecutive attempts. It checks that the guide stays private, tests a five-run cap and compares tool costs on either side of break-even. No class, skill or inventory is modified. Live capability detection, other door interactions, patrol timing, complete chest contents, full videos, alternate floors, observed gold per hour and return navigation remain open.
