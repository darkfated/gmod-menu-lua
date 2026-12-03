
local PANEL = GModMenuCreateListPage( {
	railClass = "GModMenuAddonRail",
	catalogClass = "GModMenuAddonsCatalog",
	detailsClass = "GModMenuAddonsDetails",
	railRole = "AddonRail",
	catalogRole = "AddonCatalog",
	detailsRole = "AddonDetails",
	browser = GModMenuAddonsBrowser,
	getVisible = GModMenuAddonsBrowser.GetVisible,
	getCategory = function() return GModMenuStore.AddonCategory end,
	getSelected = function() return GModMenuStore.AddonSelected end,
	setSelected = GModMenuStore.SetSelectedAddon,
	setDetails = function( panel, addon ) panel:SetAddon( addon ) end
} )

vgui.Register( "GModMenuAddonsPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "addons", "GModMenuAddonsPage" )
