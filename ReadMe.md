# Sorted - More Columns Plugin

Add more columns to [Sorted.](https://www.curseforge.com/wow/addons/sorted) addon.

## Features

* Total number of items - in bags, bank or equipped
* Total number of items of every character - in bags, bank or equipped
* Equipment Sets - show icon/name of equipment set item belongs to
* TradeSkillMaster - shows auction prices from [TradeSkillMaster](https://www.curseforge.com/wow/addons/tradeskill-master)
* Auction vs Vendor - TSM price as a multiple of the vendor price (e.g. 3.8, capped at >99): red = vendor it, blue = barely above vendor, yellow = marginal, green = auction it, "AH" = no vendor value
* Auction Profit - how much more you get for the stack on the AH than from a vendor: (TSM price - AH cut - vendor price) x stack size; red (negative) = vendor it; a profit is colored like Auction vs Vendor by default, or plain green
* Upgrade level - shows upgrade level of equipment
* Prevent Selling Auction Items - asks before selling an item to a vendor that is worth more on the AH, for the Auction vs Vendor colors you pick. The public version of Sorted doesn't support this yet: with it, the option isn't shown and items sell as usual

## Configuration

Locate the 'Sorted - More Columns Plugin' section within the Options -> Addon section
* Choose price source for TSM
* Set the Auction vs Vendor blue and yellow thresholds (defaults 1.5 and 2.5)
* Set the AH cut used by Auction Profit (default 5%) and whether it uses the Auction vs Vendor colors (default on)
* Set the least profit for Prevent Selling Auction Items (default 1 silver); the option itself is in Sorted's settings, under Sell Protection. Both are shown only if Sorted supports it and TradeSkillMaster is loaded
* Toggle icon/text for Equipment Sets

## Issues

If you encounter any problems, please [open an issue on Github](https://github.com/BelegCufea/Sorted_MoreColumns/issues).

## Licence

Licensed under the [GNU General Public License v3.0](LICENCE).

Not covered by this licence:
* The embedded [Ace3](https://github.com/WoWUIDev/Ace3) libraries in `Libs/`, under their own BSD-style licence ([Libs/Ace3-LICENSE.txt](Libs/Ace3-LICENSE.txt))
* `Textures/EquipmentManager.tga`, World of Warcraft artwork owned by Blizzard Entertainment
* The value column layout in `Plugins/TSM.lua` follows the vendor price column of [Sorted](https://www.curseforge.com/wow/addons/sorted) by Daft Vader