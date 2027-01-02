# Auction decisions

Goldie reads optional prices for tracked loot. Goldie prepares eligible listings at the auction house. Click **Post** to submit each one. The Sale list is separate from Shopping and from the merchant queue.

## Farm auction queue

Opening the auction house prepares a 12-hour listing from tracked loot. **Skip** leaves that stack alone for this visit. Close the queue to dismiss it. Check the price before clicking. WoW requires input for [items](https://warcraft.wiki.gg/wiki/API%3AC_AuctionHouse.PostItem) and [commodities](https://warcraft.wiki.gg/wiki/API%3AC_AuctionHouse.PostCommodity). A price change requires another click. The client may also ask for confirmation.

The proposal uses the lowest accepted provider quote rounded down to whole silver. It is a suggestion from your available prices. Refresh provider data before posting. Goldie skips stale signals, a spread above 20%, uncertain quantities and listings that fail to beat vendor after the assumed 5% cut. Deposits can reduce actual returns. For commodities, the tracked stack must be the entire carried quantity. Felwood requires an empty starting balance of Essence and matching personal loot. Other inventory stays outside the queue.

At a mailbox, Goldie counts matching sale, expiry and cancellation mail. For a possible relist it needs an observed owned auction, a corresponding expired attachment and a distinct returned stack. Recheck the item before approving a return. A cancellation, merged stack, partial return or missing evidence requires manual handling. Goldie leaves mail collection to you.

## Felwood receipts

Use `/gdcfarm waterprice <unpaid count> <gold each>` to record a reported selling price before payment arrives. Repeating this replaces the outstanding estimate. Open **Earnings** after collecting sale money. Goldie proposes identifiable Essence payouts after subtracting the returned deposit. Verify the cumulative quantity and net gold for the timed farm only. **Save sale totals** replaces previous totals, so repeating the save cannot duplicate a payment. A receipt may be missing if mail was already collected, taken in bulk or the wallet changed by a different amount. Enter your own totals in that case. Partial payments reduce the outstanding quantity by the newly paid count. Entering zero in both fields clears paid totals and the reported estimate. The Journal reprices only unsold drops. A reported selling price is provisional until you record the payout.

## Getting prices

Enable any supported provider for your character, update its data on your realm and reopen **Sale list** under Supplies and Loot. Check `/gdcfarm loot` before visiting a merchant. Use `/gdcfarm vendor review` to inspect eligible items before selling.

| Optional provider | Setup | Prices read |
| --- | --- | --- |
| TradeSkillMaster | Update the realm prices and check that the item has AuctionDB data. | Minimum buyout and market value, using the provider's item string when available |
| Auctioneer | Enable Auc-Advanced and run an auction scan. | Market value for the bag item's link |
| Naowh Forever | Refresh its auction data if you use its market module. | Auction price and available decision baseline by item ID |

One source is enough. Goldie does not install a provider, initiate scans or require an external database for navigation.

## How to read the result

Hover a tracked item in **Drop history** to see each bag slot separately. **Sale list** shows just auction candidates and price checks. `/gdcfarm loot` prints the same stack decisions. Protected copies can show a vendor value without being eligible for sale. Untracked bag matches alone do not authorize sales.

- **AH net** uses the lowest usable per-item quote, subtracts 5% and rounds down to whole copper before multiplying by the farmed quantity. The estimate excludes deposits lost on unsuccessful listings. Compare current prices before you post.
- **ZF quick sales** requires at least 1g extra per ordinary stack. Rare quality and above use the positive-profit rule. **Any AH profit** requires net proceeds strictly above vendor value. A tie is never an auction recommendation. The Journal shows a single item, so a full stack can qualify even when one item would fall short.
- **Check** means no usable quote or a refresh is needed. In quick mode, spare ordinary cloth without a quote can still go to the vendor. An expired quote or previous auction decision blocks that fallback. Protected items remain protected.
- **Held** items with prices on opposite sides of the vendor or quick-sale threshold stay out of both automatic sales and auction recommendations. Refresh the feeds and compare again. Historical matches require verification. Mixed stacks show only the tracked quantity and cannot be sold automatically.

When Naowh Forever supplies a scan time, Goldie accepts prices up to and including 24 hours old. Older, invalid or future timestamps trigger **Check** even if another source agrees. Refresh the scan before selling. Felwood uses its fallback estimate while a quote needs a refresh.

Some providers return a number without a scan date. This includes Naowh's fallback to other pricing addons. Its decision baseline reports a sample count, which says nothing about the last scan time. Goldie records when each unchanged price was first observed for the character and item variant. After seven days without a change, or when the clock moves behind that observation, Goldie asks for a price check. Reopening the window or reloading cannot renew the observation. A genuinely unchanged price can trigger this safeguard even after a fresh scan. A newly observed price may already be old at its source. Always check the provider's own scan time. No previous quote is substituted when a provider disappears.

Future integrations should report realm, item variant, units, fees and scan time before being used for sale decisions. Additional auction-house types with different fees need separate comparisons.

## When the auction trip pays

Zul'Farrak starts in vendor-first mode. Spare Silk, Mageweave and Runecloth stay protected for Tailoring, unavailable profession data or First Aid below 240, 260 and 300 respectively. These are conservative selling rules. A player may switch from Silk to Mageweave earlier while [leveling First Aid](https://www.icy-veins.com/wow-forever/first-aid). Right-click a history entry to protect all copies regardless of skill.

For a trip serving several stacks, sum their expected proceeds after the 5% cut, subtract the instant vendor payout, unrecovered deposits and extra travel costs. Divide that extra gold by the vendor loop's gold per hour and multiply by 3,600. This gives the maximum extra farming seconds worth spending. Count only time that displaces farming. A trip during otherwise unavoidable reset downtime may cost fewer farming seconds.

At the [gear-only forecast](Forecast-audit.md) of 54.10g per hour, one stack clearing the 1g margin buys **66.5 seconds**. Losing 10 silver in deposits leaves 0.90g, or **59.9 seconds**. Three stacks earning 1g extra each cover **199.6 seconds** together. If a player earns 75g per hour instead, 1g buys **48 seconds**. An unsold listing earns nothing. These examples assume the indicated sales occur.

The 1g threshold remains provisional. No measured Gadgetzan vendor-versus-auction round trip has been recorded. Compare matched batches from the end of the farm until ready to re-enter, including travel, posting, relisting and time waiting for resets. Track sale receipts and lost deposits separately. Use the median extra farming time and realized additional profit before changing the default.
