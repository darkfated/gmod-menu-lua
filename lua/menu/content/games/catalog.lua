local Catalog = {}

local function ToBool( value )

	if ( value == 1 || value == true || value == "1" || value == "true" ) then return true end

	return false

end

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
				mounted = ToBool( game.mounted ),
				installed = ToBool( game.installed ),
				owned = ToBool( game.owned )
			} )
		end
	end

	table.sort( list, function( a, b )
		if ( a.installed != b.installed ) then return a.installed end
		if ( a.owned != b.owned ) then return a.owned end

		return a.title < b.title
	end )

	GModMenuStore.SetGames( list )

end

function Catalog.SetMounted( game, mounted )

	if ( !game || !game.depot ) then return end

	GModMenuStore.SetGameMounted( game, mounted )
	engine.SetMounted( game.depot, mounted )

end

GModMenuGameCatalog = Catalog
