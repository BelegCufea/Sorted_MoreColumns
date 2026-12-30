local Addon = select(2, ...)

local Config = Addon:NewModule("Config")
Addon.Config = Config

local AddonTitle = "Sorted" .. C_AddOns.GetAddOnMetadata(..., "Title")

local options = {
	name = AddonTitle,
	type = "group",
	args = {
		EquipmentSetsText = {
			type = "toggle",
			order = 10,
			name = "Equipment Sets as text",
			desc = "Show equipment sets as text instead icon.",
            width = "full",
			get = function(info) return Addon.db.profile.EquipmentSets.showText end,
			set = function(info, value)
				Addon.db.profile.EquipmentSets.showText = value
			end,
		},
		TSMPriceSource = {
			type = "select",
			order = 20,
			name = "TSM Price Source",
			desc = "Predefined price sources for item value calculation.",
			width = "double",
			values = function() return Addon.TSM.GetAvailablePriceSources() end,
			get = function(info)
				return Addon.db.profile.TSM.priceSource
			end,
			set = function(info, value)
				Addon.db.profile.TSM.priceSource = value
				Addon.RefreshColumns(Addon.TSM.columnKey, Addon.TSMVendor.columnKey, Addon.TSMProfit.columnKey)
			end,
		},
		TSMVendorBlue = {
			type = "range",
			order = 25,
			name = "Auction vs Vendor: blue up to",
			desc = "Items whose TSM price is between 1x and this multiple of the vendor price are shown blue (barely above vendor). Below 1x is red (vendor it).",
			width = "full",
			min = 1,
			max = 20,
			softMax = 5,
			step = 0.1,
			get = function(info)
				return Addon.db.profile.TSMVendor.blueMax
			end,
			set = function(info, value)
				Addon.db.profile.TSMVendor.blueMax = value
				Addon.RefreshColumns(Addon.TSMVendor.columnKey, Addon.TSMProfit.columnKey)
			end,
		},
		TSMVendorYellow = {
			type = "range",
			order = 26,
			name = "Auction vs Vendor: yellow up to",
			desc = "Items between the blue threshold and this multiple of the vendor price are shown yellow (marginal). At or above it they are green (auction it).",
			width = "full",
			min = 1,
			max = 20,
			softMax = 5,
			step = 0.1,
			get = function(info)
				return Addon.db.profile.TSMVendor.yellowMax
			end,
			set = function(info, value)
				Addon.db.profile.TSMVendor.yellowMax = value
				Addon.RefreshColumns(Addon.TSMVendor.columnKey, Addon.TSMProfit.columnKey)
			end,
		},
		TSMProfitCut = {
			type = "range",
			order = 27,
			name = "Auction Profit: AH cut %",
			desc = "Share of the sale price the auction house keeps (5% in retail). Auction Profit = (TSM price minus this cut, minus vendor price) x stack size.",
			width = "full",
			min = 0,
			max = 50,
			softMax = 20,
			step = 0.5,
			get = function(info)
				return Addon.db.profile.TSMProfit.cut
			end,
			set = function(info, value)
				Addon.db.profile.TSMProfit.cut = value
				Addon.RefreshColumns(Addon.TSMProfit.columnKey)
			end,
		},
		TSMProfitAHxColors = {
			type = "toggle",
			order = 28,
			name = "Auction Profit: use Auction vs Vendor colors",
			desc = "Color a positive Auction Profit like the Auction vs Vendor column (blue / yellow / green by the thresholds above). When off, profit is green. A loss is always red.",
			width = "full",
			get = function(info)
				return Addon.db.profile.TSMProfit.ahxColors
			end,
			set = function(info, value)
				Addon.db.profile.TSMProfit.ahxColors = value
				Addon.RefreshColumns(Addon.TSMProfit.columnKey)
			end,
		},
		TSMProtectMinProfit = {
			type = "range",
			order = 29,
			-- Only when Sorted has the option (see Plugins/TSMProtect.lua)
			hidden = function() return not Addon.TSMProtect end,
			name = "Prevent Selling Auction Items: least profit (silver)",
			desc = "Sorted asks before selling an item to a vendor only when the stack would earn at least this much more on the auction house, after the AH cut. Turn the question on in Sorted's settings, under Sell Protection.",
			width = "full",
			min = 0,
			max = 100000,
			softMax = 500,
			step = 1,
			get = function(info)
				return Addon.db.profile.TSMProtect.minProfit / 100
			end,
			set = function(info, value)
				Addon.db.profile.TSMProtect.minProfit = value * 100
			end,
		},
		UpgradeLevelNumChars = {
			type = "range",
			order = 30,
			name = "Upgrade level characters",
			desc = "How many characters from upgrade tier is shown (e.g. for 3 it will return Vet from Veteran).",
			width = "full",
			min = 0,
			max = 999,
			step = 1,
			get = function(info)
				return Addon.db.profile.UpgradeLevel.numChars
			end,
			set = function(info, value)
				Addon.db.profile.UpgradeLevel.numChars = value
			end,
		},
	},
}

function Config:OnEnable()
	LibStub("AceConfigRegistry-3.0"):RegisterOptionsTable(AddonTitle, options)
	LibStub("AceConfigDialog-3.0"):AddToBlizOptions(AddonTitle)
end