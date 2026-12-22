
local Catalog = {}

local function SupportsMenuSystem( value )

	return value == true || value == 1 || value == "true" || value == "1"

end

function Catalog.Load()

	local list = {}
	local seen = {}
	local source = engine.GetGamemodes()

	for id, gamemode in pairs( source ) do
		if ( gamemode.name && !seen[ gamemode.name ] && SupportsMenuSystem( gamemode.menusystem ) ) then
			seen[ gamemode.name ] = true
			local title = gamemode.title
			if ( !isstring( title ) || title == "" ) then title = gamemode.name end

			table.insert( list, {
				name = gamemode.name,
				title = title
			} )
		end
	end

	table.sort( list, function( a, b ) return a.name < b.name end )

	GModMenu.Store.SetGamemodes( list )
	GModMenu.Store.SetGamemode( engine.ActiveGamemode() )

end

function Catalog.Select( name )

	if ( !name || name == "" ) then return end

	GModMenu.Store.SetGamemode( name )
	RunConsoleCommand( "gamemode", name )

end

GModMenu.GamemodeCatalog = Catalog
