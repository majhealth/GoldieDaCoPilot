# Loot and vendor controls

**Automatic sales are enabled by default.** To check every batch, use `/gdcfarm vendor review` before visiting a merchant. Use `/gdcfarm vendor off` to pause and `/gdcfarm vendor auto` to resume. Holding Shift when the merchant opens skips the automatic pass. Independent sellers have their own rules.

GoldieDaCoPilot matches solo farm loot receipts to bag item identities. At the merchant it checks identity, quantity, binding and value again. It skips missing, changed, equipped, locked, quest, refundable, protected and mixed inventory. A tracked stack that grows through verified farm receipts can span runs. GoldieDaCoPilot attributes the proceeds by quantity. Unverified changes can drop that stack from tracking. Vendor records expire after seven days.

## Rare drops

The run total counts an item once. When a native loot slot identifies one ZF rare and the exact quantity matches, Goldie can also show where the drop came from. A verified sale on a later visit credits that original run. The rare subtotal is part of those earnings. A stack mixed with unrelated loot loses the source tag. Old records without a source stay unattributed.

## ZF auction list

The watchlist protects unpriced BoEs, materials, uncommon or better items and selected supplies. **Check** means the price is unknown. A quote must beat vendor after an assumed 5% fee to earn an AH recommendation. Conflicting estimates across that threshold block automatic sale. A known lower or equal net value permits vendor sale of eligible tracked items. Deposits and expiry risk are excluded.

Other eligible items default to vendor, including bound-on-pickup equipment through rare quality. Check for upgrades before visiting a merchant. A missing quote cannot protect an ordinary item outside the list. Goldie checks recognized equipment sets and its own Keep rules. Mark exclusions directly in Goldie. Other bag addons’ rules do not transfer.

The [Forever ZF loot tables](https://wowgoldfarms.com/farm/dungeons/zul-farrak/) and [recorded auctionable drops](https://bootybaybroker.com/forever/dungeons/zulfarrak) inform these rules. Realm prices vary. Only ZF currently has a route and sale policy.

## Historical records

Goldie retains previously imported records. A historical name or bag match alone cannot authorize an automatic sale. Recovered stacks and uncertain older protections require manual review. Explicit Keep choices persist. Fresh drops follow the normal rules.

## Personal exclusions

Equipping a drop retires only that physical copy from sale tracking. A newly looted duplicate follows normal checks. When a saved equipment set contains the same item, Goldie requires every matching set to be active with a different copy confirmed in the matching slot. An inactive or uncertain set blocks sale. “Worn +1” means one matching item in bags in addition to the equipped copy. It does not guarantee eligibility.

“Keep all copies” is a manual exclusion covering current and future drops. Right-click the item in Drop history to toggle that rule. Use `/gdcfarm vendor keep 4338` to protect Mageweave and `/gdcfarm vendor allow 4338` to resume ordinary checks. This never forces a sale. Silk, Mageweave and Runecloth are held for tailors, incomplete profession data and First Aid below conservative skill thresholds of 240, 260 and 300 respectively. Otherwise normal pricing rules apply. History marks matching equipped items as Worn. A name match does not prove that two copies are identical.

Goldie leaves other addons alone. In Settings, Guide alerts enables Goldie warnings for supported encounters. Alerts off silences Goldie encounter warnings. The old clean and full commands control Goldie only. In Alert options, test the sound and movable text outside combat. A single red pulse is optional and off by default. Route suitability is under review.
Right-click a Drop history row to toggle protection for its item ID. The Keep label shows active exclusions.
