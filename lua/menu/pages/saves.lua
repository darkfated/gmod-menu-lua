
local subCategories = {
	{ key = "saves.scenes", value = "scenes" },
	{ key = "saves.machines", value = "machines" },
	{ key = "saves.buildings", value = "buildings" },
	{ key = "saves.courses", value = "courses" },
	{ key = "saves.others", value = "others" }
}

local PANEL = GModMenuCreateListPage( {
	eventPrefix = "Save",
	navItems = {
		{ key = "saves.local", value = "local" },
		{ key = "saves.subscribed_ugc", value = "subscribed_ugc", subItems = subCategories },
		{ key = "saves.trending", value = "trending", subItems = subCategories },
		{ key = "saves.popular", value = "popular", subItems = subCategories },
		{ key = "saves.latest", value = "latest", subItems = subCategories },
		{ key = "saves.favorite", value = "favorite", subItems = subCategories },
		{ key = "saves.mine", value = "mine", subItems = subCategories },
		{ key = "saves.followed", value = "followed", subItems = subCategories },
		{ key = "saves.friends", value = "friends", subItems = subCategories }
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
	getTag = function() return GModMenuStore.SaveTag end,
	setTag = GModMenuSavesBrowser.SetTag,
	getSelected = function() return GModMenuStore.SaveSelected end,
	setSelected = GModMenuStore.SetSelectedSave,
	onSelectSubNav = function( item, sub )

		GModMenuStore.SetSaveCategoryAndTag( item.value, sub.value )
		GModMenuStore.SetSelectedSave( nil )
		GModMenuSavesBrowser.Refresh()

	end,
	setDetails = function( panel, save ) panel:SetSave( save ) end,
	onStart = function( id ) GModMenuSavesBrowser.Load( id ) end,
	onChanged = true,
	refreshOnInit = true
} )

vgui.Register( "GModMenuSavesPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "saves", "GModMenuSavesPage" )
