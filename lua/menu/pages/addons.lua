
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
	getCategory = function() return GModMenuStore.AddonCategory end,
	setCategory = GModMenuAddonsBrowser.SetCategory,
	getSelected = function() return GModMenuStore.AddonSelected end,
	setSelected = GModMenuStore.SetSelectedAddon,
	setDetails = function( panel, addon ) panel:SetAddon( addon ) end
} )

vgui.Register( "GModMenuAddonsPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "addons", "GModMenuAddonsPage" )
