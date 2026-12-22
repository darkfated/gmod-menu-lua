
local PANEL = GModMenu.CreateListPage( {
	navItems = {
		{ key = "addons.subscribed", value = "subscribed" },
		{ key = "addons.enabled_only", value = "enabled" },
		{ key = "addons.disabled_only", value = "disabled" },
		{ key = "addons.downloaded_ugc", value = "ugc" }
	},
	catalogClass = "GModMenuAddonsCatalog",
	detailsClass = "GModMenuAddonsDetails",
	browser = GModMenu.AddonsBrowser,
	setDetails = function( panel, addon ) panel:SetAddon( addon ) end
} )

vgui.Register( "GModMenuAddonsPage", PANEL, "GModMenuBasePage" )
GModMenu.Pages.Register( "addons", "GModMenuAddonsPage" )
