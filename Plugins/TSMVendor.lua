local Addon = select(2, ...)
local Sorted = LibStub("Sorted.")

-- Compares the TSM price (configured price source) with the vendor sell price
-- and shows the ratio as a coloured multiplier (e.g. 3.8 = AH pays 3.8 times the vendor price):
--   red    = below 1                    -> vendor it
--   blue   = 1 .. blue threshold        -> barely above vendor (AH cut/deposit/effort likely not worth it)
--   yellow = blue .. yellow threshold   -> marginal
--   green  = yellow threshold and above -> auction it
--   "AH"   = item has no vendor value, only sellable on the auction house

local Sorted_Column = "MC_TSMVendor"
local Sorted_Name = "Auction vs Vendor"
local Sorted_Sort = "AHx"

local TSM_API = _G.TSM_API

local COLOR_VENDOR = CreateColor(1, 0.3, 0.3)
local COLOR_LOW = CreateColor(0.35, 0.65, 1)
local COLOR_MARGINAL = CreateColor(1, 0.85, 0.2)
local COLOR_AUCTION = CreateColor(0.3, 1, 0.3)

local NO_VENDOR = math.huge

local private = {}

private.OnUpdate = function(data)
    if not data then
        return
    end
    data.mc_tsmRatio = nil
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
    if vendorPrice and vendorPrice > 0 then
        data.mc_tsmRatio = tsmPrice / vendorPrice
    else
        data.mc_tsmRatio = NO_VENDOR
    end
end

private.Format = function(ratio)
    if ratio == NO_VENDOR then
        return "AH"
    elseif ratio >= 99.5 then
        return ">99"
    elseif ratio >= 9.95 then
        return string.format("%d", math.floor(ratio + 0.5))
    else
        return string.format("%.1f", ratio)
    end
end

private.GetColor = function(ratio)
    local settings = Addon.db.profile.TSMVendor
    local blueMax = settings.blueMax
    local yellowMax = math.max(settings.yellowMax, blueMax)
    if ratio < 1 then
        return COLOR_VENDOR
    elseif ratio < blueMax then
        return COLOR_LOW
    elseif ratio < yellowMax then
        return COLOR_MARGINAL
    else
        return COLOR_AUCTION
    end
end

local CreateElement = function(f)
    f.tsmRatioString = f:CreateFontString(nil, "OVERLAY", "SortedFont")
    f.tsmRatioString:SetPoint("RIGHT", -2, 0)
    f.tsmRatioString:SetPoint("LEFT", 2, 0)
    f.tsmRatioString:SetJustifyH("RIGHT")
end

local UpdateElement = function(f, data)
    private.OnUpdate(data)
    local ratio = data.mc_tsmRatio
    if not ratio then
        f.tsmRatioString:SetText("")
        return
    end

    f.tsmRatioString:SetText(private.Format(ratio))
    if data.filtered then
        f.tsmRatioString:SetTextColor(Sorted.Color.GREY:GetRGB())
    else
        f.tsmRatioString:SetTextColor(private.GetColor(ratio):GetRGB())
    end
end

local Sort = function(asc, data1, data2)
    if data1.mc_tsmRatio == data2.mc_tsmRatio then
        return Sorted.DefaultItemSort(data1, data2)
    end
    if not data1.mc_tsmRatio then
        return asc
    elseif not data2.mc_tsmRatio then
        return not asc
    end
    if asc then
        return data1.mc_tsmRatio < data2.mc_tsmRatio
    else
        return data1.mc_tsmRatio > data2.mc_tsmRatio
    end
end

local PreSort = function(itemData)
    private.OnUpdate(itemData)
end

Sorted:AddItemColumn(Sorted_Column, Sorted_Name, 48, CreateElement, UpdateElement)
Sorted:AddSortMethod(Sorted_Column, Sorted_Sort, Sort, false)
Sorted:AddDataToItem(Sorted_Column, PreSort)

Addon.TSMVendor = {
    columnKey = Sorted_Column,
    -- ratio = TSM price / vendor price (math.huge when the item has no vendor value)
    GetColor = private.GetColor,
    Format = private.Format,
    COLOR_LOW = COLOR_LOW,
    COLOR_MARGINAL = COLOR_MARGINAL,
    COLOR_AUCTION = COLOR_AUCTION,
}
