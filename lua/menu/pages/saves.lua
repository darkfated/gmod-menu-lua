
local PANEL = GModMenuCreateListPage( {
	railClass = "GModMenuSavesRail",
	catalogClass = "GModMenuSavesCatalog",
	detailsClass = "GModMenuSavesDetails",
	railRole = "SaveRail",
	catalogRole = "SaveCatalog",
	detailsRole = "SaveDetails",
	browser = GModMenuSavesBrowser,
	getVisible = GModMenuSavesBrowser.GetVisible,
	getCategory = function() return GModMenuStore.SaveCategory end,
	getSelected = function() return GModMenuStore.SaveSelected end,
	setSelected = GModMenuStore.SetSelectedSave,
	setDetails = function( panel, save ) panel:SetSave( save ) end,
	onStart = function( id ) GModMenuSavesBrowser.Load( id ) end,
	onChanged = true,
	refreshOnInit = true
} )

vgui.Register( "GModMenuSavesPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "saves", "GModMenuSavesPage" )
