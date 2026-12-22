
local subCategories = {
	{ key = "dupes.posed", value = "posed" },
	{ key = "dupes.scenes", value = "scenes" },
	{ key = "dupes.machines", value = "machines" },
	{ key = "dupes.vehicles", value = "vehicles" },
	{ key = "dupes.buildings", value = "buildings" },
	{ key = "dupes.others", value = "others" }
}

local PANEL = GModMenuCreateListPage( {
	eventPrefix = "Dupe",
	refreshInGame = true,
	navItems = {
		{ key = "dupes.local", value = "local" },
		{ key = "dupes.subscribed_ugc", value = "subscribed_ugc", subItems = subCategories },
		{ key = "dupes.trending", value = "trending", subItems = subCategories },
		{ key = "dupes.popular", value = "popular", subItems = subCategories },
		{ key = "dupes.latest", value = "latest", subItems = subCategories },
		{ key = "dupes.favorite", value = "favorite", subItems = subCategories },
		{ key = "dupes.mine", value = "mine", subItems = subCategories },
		{ key = "dupes.followed", value = "followed", subItems = subCategories },
		{ key = "dupes.friends", value = "friends", subItems = subCategories }
	},
	catalogClass = "GModMenuDupesCatalog",
	detailsClass = "GModMenuDupesDetails",
	railRole = "DupeRail",
	catalogRole = "DupeCatalog",
	detailsRole = "DupeDetails",
	browser = GModMenuDupesBrowser,
	getVisible = GModMenuDupesBrowser.GetVisible,
	getCategory = function() return GModMenuStore.DupeCategory end,
	setCategory = GModMenuDupesBrowser.SetCategory,
	getTag = function() return GModMenuStore.DupeTag end,
	setTag = GModMenuDupesBrowser.SetTag,
	getSelected = function() return GModMenuStore.DupeSelected end,
	setSelected = GModMenuStore.SetSelectedDupe,
	onSelectSubNav = function( item, sub )

		GModMenuStore.SetDupeCategoryAndTag( item.value, sub.value )
		GModMenuStore.SetSelectedDupe( nil )
		GModMenuDupesBrowser.Refresh()

	end,
	setDetails = function( panel, dupe ) panel:SetDupe( dupe ) end,
	onStart = function( id ) GModMenuDupesBrowser.Deploy( id ) end,
	onChanged = true,
	refreshOnInit = true
} )

vgui.Register( "GModMenuDupesPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "dupes", "GModMenuDupesPage" )
