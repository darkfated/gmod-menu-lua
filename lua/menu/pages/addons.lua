
local Addons = GModMenuStore.Addons

local PANEL = GModMenuCreateListPage( {
	eventPrefix = "Addon",
	navItems = {
		{ key = "addons.subscribed", value = "subscribed" },
		{ key = "addons.enabled_only", value = "enabled" },
		{ key = "addons.disabled_only", value = "disabled" },
		{ key = "addons.downloaded_ugc", value = "ugc" }
	},
	catalogClass = "GModMenuAddonsCatalog",
	detailsClass = "GModMenuAddonsDetails",
	railRole = "AddonRail",
	catalogRole = "AddonCatalog",
	detailsRole = "AddonDetails",
	browser = GModMenuAddonsBrowser,
	getVisible = GModMenuAddonsBrowser.GetVisible,
	getCategory = function() return Addons.Category end,
	setCategory = GModMenuAddonsBrowser.SetCategory,
	getSelected = function() return Addons.Selected end,
	setSelected = Addons.SetSelected,
	setDetails = function( panel, addon ) panel:SetAddon( addon ) end
} )

vgui.Register( "GModMenuAddonsPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "addons", "GModMenuAddonsPage" )
