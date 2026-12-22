
local Catalog = {}

function Catalog.Load()

	local list = {}
	local seen = {}
	local source = engine.GetGames()

	for id, game in pairs( source ) do
		local key = game.depot or game.folder or id

		if ( !seen[ key ] ) then
			seen[ key ] = true
			table.insert( list, {
				depot = game.depot,
				folder = game.folder,
				title = game.title or game.folder or id,
				mounted = game.mounted == true,
				installed = game.installed == true,
				owned = game.owned == true
			} )
		end
	end

	table.sort( list, function( a, b )

		if ( a.installed != b.installed ) then return a.installed end
		if ( a.owned != b.owned ) then return a.owned end

		return a.title < b.title

	end )

	GModMenu.Store.SetGames( list )

end

function Catalog.SetMounted( game, mounted )

	if ( !game || !game.depot ) then return end

	GModMenu.Store.SetGameMounted( game, mounted )
	engine.SetMounted( game.depot, mounted )

end

GModMenu.GameCatalog = Catalog
