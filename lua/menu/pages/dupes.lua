
local subCategories = {
	{ key = "dupes.posed", value = "posed" },
	{ key = "dupes.scenes", value = "scenes" },
	{ key = "dupes.machines", value = "machines" },
	{ key = "dupes.vehicles", value = "vehicles" },
	{ key = "dupes.buildings", value = "buildings" },
	{ key = "dupes.others", value = "others" }
}

local PANEL = GModMenu.CreateListPage( {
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
	browser = GModMenu.DupesBrowser,
	setDetails = function( panel, dupe ) panel:SetDupe( dupe ) end,
	onStart = function( id ) GModMenu.DupesBrowser.Deploy( id ) end,
	onChanged = true,
	refreshOnOpen = true
} )

vgui.Register( "GModMenuDupesPage", PANEL, "GModMenuBasePage" )
GModMenu.Pages.Register( "dupes", "GModMenuDupesPage" )
