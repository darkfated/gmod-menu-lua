
local PANEL = GModMenuCreateListPage( {
	railClass = "GModMenuDupesRail",
	catalogClass = "GModMenuDupesCatalog",
	detailsClass = "GModMenuDupesDetails",
	railRole = "DupeRail",
	catalogRole = "DupeCatalog",
	detailsRole = "DupeDetails",
	browser = GModMenuDupesBrowser,
	getVisible = GModMenuDupesBrowser.GetVisible,
	getCategory = function() return GModMenuStore.DupeCategory end,
	getSelected = function() return GModMenuStore.DupeSelected end,
	setSelected = GModMenuStore.SetSelectedDupe,
	setDetails = function( panel, dupe ) panel:SetDupe( dupe ) end,
	onStart = function( id ) GModMenuDupesBrowser.Deploy( id ) end,
	onChanged = true,
	refreshOnInit = true
} )

vgui.Register( "GModMenuDupesPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "dupes", "GModMenuDupesPage" )
