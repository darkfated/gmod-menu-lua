
local PANEL = GModMenuCreateListPage( {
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
	setDetails = function( panel, addon ) panel:SetAddon( addon ) end
} )

vgui.Register( "GModMenuAddonsPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "addons", "GModMenuAddonsPage" )
