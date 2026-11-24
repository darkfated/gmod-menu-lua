local Catalog = {}

local function SupportsMenuSystem( value )

	if ( value == true || value == 1 ) then return true end
	if ( isstring( value ) ) then return value == "true" || value == "1" end

	return false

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

	GModMenuStore.SetGamemodes( list )
	Catalog.ApplyActive( engine.ActiveGamemode() )

end

function Catalog.ApplyActive( name )

	local title = name

	for id, gamemode in ipairs( GModMenuStore.Gamemodes ) do
		if ( gamemode.name == name ) then
			title = gamemode.title
			break
		end
	end

	GModMenuStore.SetGamemode( name, title )

end

function Catalog.Select( name )

	if ( !name || name == "" ) then return end

	Catalog.ApplyActive( name )
	RunConsoleCommand( "gamemode", name )

end

GModMenuGamemodeCatalog = Catalog
