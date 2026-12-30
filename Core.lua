local ADDON_NAME = ...;
local Addon = LibStub("AceAddon-3.0"):NewAddon(select(2, ...), ADDON_NAME, "AceConsole-3.0");

local AddonDB_Defaults = {
  profile = {
    EquipmentSets = { showText = false, },
    TSM = { priceSource = "DBMarket", },
    TSMVendor = { blueMax = 1.5, yellowMax = 2.5, },
    TSMProfit = { cut = 5, ahxColors = true, },
    TSMProtect = { minProfit = 1000, }, -- copper (10 silver)
    UpgradeLevel = { numChars = 1, }
  },
}

-- Redraw the given Sorted columns (e.g. after a setting changed)
function Addon.RefreshColumns(...)
	local Sorted = LibStub("Sorted.", true)
	if not Sorted or not Sorted.UpdateColumn then return end
	for i = 1, select("#", ...) do
		pcall(Sorted.UpdateColumn, (select(i, ...)))
	end
end

function Addon:OnInitialize()
	Addon.db = LibStub("AceDB-3.0"):New(ADDON_NAME .. "DB", AddonDB_Defaults, true) -- set true to prefer 'Default' profile as default
end