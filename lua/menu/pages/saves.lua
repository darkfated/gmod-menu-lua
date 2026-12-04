
local PANEL = GModMenuCreateListPage( {
	navItems = {
		{ key = "saves.local", value = "local" },
		{ key = "saves.subscribed_ugc", value = "subscribed_ugc" },
		{ key = "saves.trending", value = "trending" },
		{ key = "saves.popular", value = "popular" },
		{ key = "saves.latest", value = "latest" },
		{ key = "saves.favorite", value = "favorite" },
		{ key = "saves.mine", value = "mine" },
		{ key = "saves.followed", value = "followed" },
		{ key = "saves.friends", value = "friends" }
	},
	catalogClass = "GModMenuSavesCatalog",
	detailsClass = "GModMenuSavesDetails",
	railRole = "SaveRail",
	catalogRole = "SaveCatalog",
	detailsRole = "SaveDetails",
	browser = GModMenuSavesBrowser,
	getVisible = GModMenuSavesBrowser.GetVisible,
	getCategory = function() return GModMenuStore.SaveCategory end,
	setCategory = GModMenuSavesBrowser.SetCategory,
	getSelected = function() return GModMenuStore.SaveSelected end,
	setSelected = GModMenuStore.SetSelectedSave,
	setDetails = function( panel, save ) panel:SetSave( save ) end,
	onStart = function( id ) GModMenuSavesBrowser.Load( id ) end,
	onChanged = true,
	refreshOnInit = true
} )

vgui.Register( "GModMenuSavesPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "saves", "GModMenuSavesPage" )
