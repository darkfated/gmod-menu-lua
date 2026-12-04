
local PANEL = GModMenuCreateListPage( {
	navItems = {
		{ key = "dupes.local", value = "local" },
		{ key = "dupes.subscribed_ugc", value = "subscribed_ugc" },
		{ key = "dupes.trending", value = "trending" },
		{ key = "dupes.popular", value = "popular" },
		{ key = "dupes.latest", value = "latest" },
		{ key = "dupes.favorite", value = "favorite" },
		{ key = "dupes.mine", value = "mine" },
		{ key = "dupes.followed", value = "followed" },
		{ key = "dupes.friends", value = "friends" }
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
	getSelected = function() return GModMenuStore.DupeSelected end,
	setSelected = GModMenuStore.SetSelectedDupe,
	setDetails = function( panel, dupe ) panel:SetDupe( dupe ) end,
	onStart = function( id ) GModMenuDupesBrowser.Deploy( id ) end,
	onChanged = true,
	refreshOnInit = true
} )

vgui.Register( "GModMenuDupesPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "dupes", "GModMenuDupesPage" )
