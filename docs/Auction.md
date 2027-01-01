# Auction decisions

Goldie reads optional prices for tracked loot. You post items yourself. The Sale list is separate from Shopping and from the merchant queue.

## Getting prices

Enable any supported provider for your character, update its data on your realm and reopen **Sale list** under Supplies and Loot. Check `/gdcfarm loot` before visiting a merchant. Use `/gdcfarm vendor review` to inspect eligible items before selling.

| Optional provider | Setup | Prices read |
| --- | --- | --- |
| TradeSkillMaster | Update the realm prices and check that the item has AuctionDB data. | Minimum buyout and market value, using the provider's item string when available |
| Auctioneer | Enable Auc-Advanced and run an auction scan. | Market value for the bag item's link |
| Naowh Forever | Refresh its auction data if you use its market module. | Auction price and available decision baseline by item ID |

One source is enough. Goldie does not install a provider, initiate scans, post auctions or require an external database for navigation.

## How to read the result

- **AH net** uses the lowest usable per-item quote, subtracts 5% and rounds down to whole copper before multiplying by the farmed quantity. The estimate excludes deposits lost on unsuccessful listings. Compare current prices before you post.
- **ZF quick sales** requires at least 1g extra per ordinary stack. Rare quality and above use the positive-profit rule. **Any AH profit** requires net proceeds strictly above vendor value. A tie is never an auction recommendation. The Journal shows a single item, so a full stack can qualify even when one item would fall short.
- **Check** means no usable quote or a refresh is needed. In quick mode, spare ordinary cloth without a quote can still go to the vendor. An expired quote or previous auction decision blocks that fallback. Protected items remain protected.
- **Held** items with prices on opposite sides of the vendor or quick-sale threshold stay out of both automatic sales and auction recommendations. Refresh the feeds and compare again. Historical matches require verification. Mixed stacks show only the tracked quantity and cannot be sold automatically.

Some providers return a number without a scan date. Goldie records when each unchanged price was first observed for the character and item variant. After seven days without a change, or when the clock moves behind that observation, Goldie asks for a price check. Reopening the window or reloading cannot renew the observation. A genuinely unchanged price can trigger this safeguard even after a fresh scan. A newly observed price may already be old at its source. Always check the provider's own scan time. No previous quote is substituted when a provider disappears.

Future integrations should report realm, item variant, units, fees and scan time before being used for sale decisions. Additional auction-house types with different fees need separate comparisons.
