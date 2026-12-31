# Loot and vendor controls

**Automatic sales are enabled by default.** To check every batch, use `/gdcfarm vendor review` before visiting a merchant. Use `/gdcfarm vendor off` to pause and `/gdcfarm vendor auto` to resume. Holding Shift when the merchant opens skips the automatic pass. Independent sellers have their own rules.

GoldieDaCoPilot matches solo ZF loot receipts to bag item identities. At the merchant it checks identity, quantity, binding and value again. It skips missing, changed, equipped, locked, quest, refundable, protected and mixed inventory. A tracked stack that grows through verified farm receipts can span runs. GoldieDaCoPilot attributes the proceeds by quantity. Unverified changes can drop that stack from tracking. Vendor records expire after seven days.

## ZF auction list

The watchlist protects unpriced BoEs, materials, uncommon or better items and selected supplies. **Check** means the price is unknown. A quote must beat vendor after an assumed 5% fee to earn an AH recommendation. Conflicting estimates across that threshold block automatic sale. A known lower or equal net value permits vendor sale of eligible tracked items. Deposits and expiry risk are excluded.

Other eligible items default to vendor, including bound-on-pickup equipment through rare quality. Check for upgrades before visiting a merchant. A missing quote cannot protect an ordinary item outside the list. GoldieDaCoPilot respects recognized equipment sets, Ellesmere protections and Naowh locks. It cannot read every bag addon.

The [Forever ZF loot tables](https://wowgoldfarms.com/farm/dungeons/zul-farrak/) and [recorded auctionable drops](https://bootybaybroker.com/forever/dungeons/zulfarrak) inform these rules. Realm prices vary. Only ZF currently has a route and sale policy.

## Historical records

History can read the current character's ZF drops through Naowh Forever Dungeon Journal when enabled. Duplicate journal records are combined. The older journal can omit common items and stack quantities. Once per record, GoldieDaCoPilot can recover one matching bag copy of bound pickup gear through rare quality within seven days. It checks the item link including modifiers, rejects duplicate or equipped copies and applies normal protections. The journal lacks the original unique identifier, so an identical replacement already in bags at first import can match. GoldieDaCoPilot ties the result to the current copy and never transfers it to another. Use review mode if unsure. Historical unbound matches require verification and cannot auto-sell from history alone.
