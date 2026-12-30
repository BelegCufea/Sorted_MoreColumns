local Addon = select(2, ...)
local Sorted = LibStub("Sorted.")

-- Asks before selling an item to a vendor that is worth more on the auction house.
-- Adds an option to Sorted's settings (Sell Protection) with the Auction vs Vendor (AHx) colours to ask for.
-- Needs a Sorted with AddSellProtection, and TradeSkillMaster for the prices.

if not Sorted.AddSellProtection or not _G.TSM_API then
    return
end

-- Tells Config.lua to show the least profit
Addon.TSMProtect = {}

local TSMVendor = Addon.TSMVendor
local TSMProfit = Addon.TSMProfit

-- The option's values: the lowest colour that asks
local BLUE, YELLOW, GREEN = 1, 2, 3
local LEVELS = {
    [TSMVendor.COLOR_LOW] = BLUE,
    [TSMVendor.COLOR_MARGINAL] = YELLOW,
    [TSMVendor.COLOR_AUCTION] = GREEN,
}

local blue = TSMVendor.COLOR_LOW:WrapTextInColorCode("Blue")
local yellow = TSMVendor.COLOR_MARGINAL:WrapTextInColorCode("Yellow")
local green = TSMVendor.COLOR_AUCTION:WrapTextInColorCode("Green")
local choices = {
    { value = 0, name = "Off" },
    { value = GREEN, name = green },
    { value = YELLOW, name = yellow .. ", " .. green },
    { value = BLUE, name = blue .. ", " .. yellow .. ", " .. green },
}

-- Built each time it is shown, to name the current least profit
local tooltip = function()
    local minProfit = Addon.db.profile.TSMProtect.minProfit
    return "Prevent Selling Auction Items:\n|cffffffffAsks before selling items worth more on the auction house,\n"
        .. "by their Auction vs Vendor color.\n\n"
        .. (minProfit > 0 and string.format("Only asks when the stack earns at least\n%g silver more there.\n\n", minProfit / 100) or "")
        .. "|cffffee00The color thresholds and the least profit to ask for\n"
        .. "are in the options of Sorted - More Columns."
end

Sorted:AddSellProtection("protectAuction", "Prevent Selling Auction Items", tooltip, function(data, value)
    -- The columns may be hidden or filled before the prices or settings changed
    TSMProfit.Update(data)
    local ratio = data.mc_tsmProfitRatio
    -- (math.huge: no vendor value, so a vendor won't take it anyway)
    if not ratio or ratio == math.huge then
        return nil
    end
    local color = TSMVendor.GetColor(ratio)
    if (LEVELS[color] or 0) < value or data.mc_tsmProfitStack <= 0
        or data.mc_tsmProfitStack < Addon.db.profile.TSMProtect.minProfit then
        return nil
    end
    return "Auction price is " .. color:WrapTextInColorCode(TSMVendor.Format(ratio) .. "x") .. " the vendor price"
end, choices)
