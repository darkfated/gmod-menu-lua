
local Catalog = {}

function Catalog.Load()

	local list = {}
	local files = file.Find( "resource/localization/*.png", "MOD" )

	for id, name in ipairs( files ) do
		table.insert( list, name:StripExtension() )
	end

	if ( !table.HasValue( list, "en" ) ) then table.insert( list, "en" ) end

	table.sort( list )

	GModMenu.Store.SetLanguages( list )

end

function Catalog.ApplyActive( lang )

	if ( !lang || lang == "" ) then return end
	GModMenu.Store.SetLanguage( lang )

end

function Catalog.Select( lang )

	if ( !lang || lang == "" ) then return end

	Catalog.ApplyActive( lang )
	RunConsoleCommand( "gmod_language", lang )

end

GModMenu.LanguageCatalog = Catalog
