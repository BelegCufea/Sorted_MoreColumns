# v1.4.0 (30.12.2026)

## New
- Prevent Selling Auction Items: Sorted asks before selling an item to a vendor that is worth more on the auction house. Pick the Auction vs Vendor colors it asks for in Sorted's settings, under Sell Protection (off by default), and the least profit in this addon's options (default 1 silver). Needs TradeSkillMaster. The public version of Sorted doesn't support this yet: with it, the option isn't shown and items sell as usual

# v1.3.0 (21.12.2026)

## Misc
- Licensed under GPLv3 (`LICENCE`); the Ace3 licence ships in `Libs/Ace3-LICENSE.txt`

# v1.2.1 (21.12.2026)

## Fix
- Auction, Auction vs Vendor and Auction Profit columns stay blank for soulbound and warbound items, which can't be sold on the auction house

## Misc
- Updated Ace3 library
- Bumped TOC (12.1.7, 1.60.1)

# v1.2.0 (28.11.2026)

## New
- Auction Profit column: how much more you get for the stack on the auction house than from a vendor, (TSM price - AH cut - vendor price) x stack size. A loss is red; a profit is colored like Auction vs Vendor by default, or plain green
- Options for the AH cut used by Auction Profit (default 5%) and whether it uses the Auction vs Vendor colors (default on)

# v1.1.0 (15.11.2026)

## New
- Auction vs Vendor column: the TSM price as a multiple of the vendor price (e.g. 3.8, capped at >99). Red = vendor it, blue = barely above vendor, yellow = marginal, green = auction it, "AH" = no vendor value. The blue and yellow thresholds are configurable (defaults 1.5 and 2.5)

## Fix
- Changing the thresholds or the TSM price source redraws the affected columns right away
- Equipment set locations are read with `EquipmentManager_GetLocationData`

## Misc
- Updated for WoW 12.0 and WoW: Forever

# Earlier versions

Untagged: Total, Sum of every character, Equipment Sets, Auction (TSM) and Upgrade level columns, with fixes for later game patches.
