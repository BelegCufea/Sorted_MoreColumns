local Addon = select(2, ...)
local Sorted = LibStub("Sorted.")

-- How much more (or less) you get by selling the stack on the auction house instead of a vendor:
--   profit = (TSM price * (1 - AH cut) - vendor price) * stack size
-- The AH cut is 5% of the sale price by default (configurable). The deposit is ignored,
-- because it is refunded when the item sells.
--   colour: a loss (vendor pays more) is always red; a profit is coloured like the
--   Auction vs Vendor (AHx) column by default, or plain green with that option off

local Sorted_Column = "MC_TSMProfit"
local Sorted_Name = "Auction Profit"
local Sorted_Sort = "AH+"

local TSM_API = _G.TSM_API

local COLOR_LOSS = CreateColor(1, 0.3, 0.3)
local COLOR_PROFIT = CreateColor(0.3, 1, 0.3)

local private = {}

private.OnUpdate = function(data)
    if not data then
        return
    end
    data.mc_tsmProfit = nil
    data.mc_tsmProfitRatio = nil
    data.mc_tsmProfitStack = nil
    -- Soulbound (and warbound) items can't be auctioned: leave them blank
    if not data.link or data.bound or not TSM_API or not TSM_API.GetCustomPriceValue then
        return
    end

    local tsmItemString = TSM_API.ToItemString(data.link)
    if not tsmItemString then
        return
    end
    local tsmPrice = TSM_API.GetCustomPriceValue(Addon.db.profile.TSM.priceSource, tsmItemString)
    if not tsmPrice or tsmPrice <= 0 then
        return
    end

    local vendorPrice = (not data.hasNoValue) and data.value or 0
    vendorPrice = vendorPrice or 0
    local cut = Addon.db.profile.TSMProfit.cut / 100
    local count = data.combinedCount or data.count or 1
    local unitProfit = tsmPrice * (1 - cut) - vendorPrice
    data.mc_tsmProfit = math.floor(unitProfit * count)
    -- This one stack only, for TSMProtect: a vendor buys one stack at a time, even with stacks combined
    data.mc_tsmProfitStack = math.floor(unitProfit * (data.count or 1))
    data.mc_tsmProfitRatio = vendorPrice > 0 and tsmPrice / vendorPrice or math.huge
end

private.GetColor = function(data)
    if data.mc_tsmProfit < 0 then
        return COLOR_LOSS
    end
    if Addon.db.profile.TSMProfit.ahxColors and Addon.TSMVendor and Addon.TSMVendor.GetColor then
        return Addon.TSMVendor.GetColor(data.mc_tsmProfitRatio)
    end
    return COLOR_PROFIT
end

local CreateElement = function(f)
    f.profitIcon = f:CreateTexture()
    f.profitIcon:SetPoint("RIGHT", -2, 0)
    f.profitString = f:CreateFontString(nil, "OVERLAY", "SortedFont")
    f.profitString:SetPoint("RIGHT", f.profitIcon, "LEFT", -2, 0)
    f.profitString:SetPoint("LEFT", 2, 0)
    f.profitString:SetJustifyH("RIGHT")
end

local UpdateElement = function(f, data)
    private.OnUpdate(data)
    local profit = data.mc_tsmProfit
    if not profit or profit == 0 then
        f.profitString:SetText("")
        f.profitIcon:SetTexture("")
        return
    end

    local amount = math.abs(profit)
    f.profitIcon:SetTexture(Sorted.GetValueIcon(amount))
    f.profitString:SetText((profit < 0 and "-" or "") .. Sorted.FormatValueStringNoIcon(amount))
    if data.filtered then
        f.profitString:SetTextColor(Sorted.Color.GREY:GetRGB())
        f.profitIcon:SetDesaturated(true)
        f.profitIcon:SetVertexColor(Sorted.Color.LIGHT_GREY:GetRGB())
    else
        f.profitString:SetTextColor(private.GetColor(data):GetRGB())
        f.profitIcon:SetDesaturated(false)
        f.profitIcon:SetVertexColor(Sorted.Color.WHITE:GetRGB())
    end
end

local Sort = function(asc, data1, data2)
    if data1.mc_tsmProfit == data2.mc_tsmProfit then
        return Sorted.DefaultItemSort(data1, data2)
    end
    if not data1.mc_tsmProfit then
        return asc
    elseif not data2.mc_tsmProfit then
        return not asc
    end
    if asc then
        return data1.mc_tsmProfit < data2.mc_tsmProfit
    else
        return data1.mc_tsmProfit > data2.mc_tsmProfit
    end
end

local PreSort = function(itemData)
    private.OnUpdate(itemData)
end

Sorted:AddItemColumn(Sorted_Column, Sorted_Name, 64, CreateElement, UpdateElement)
Sorted:AddSortMethod(Sorted_Column, Sorted_Sort, Sort, false)
Sorted:AddDataToItem(Sorted_Column, PreSort)

Addon.TSMProfit = {
    columnKey = Sorted_Column,
    -- Fills data.mc_tsmProfit, mc_tsmProfitRatio and mc_tsmProfitStack (nil without an auction price)
    Update = private.OnUpdate,
}
