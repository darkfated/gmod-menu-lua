local Events = {}

local names = {
	ProblemsChanged = "GModMenu.ProblemsChanged",
	GamemodesChanged = "GModMenu.GamemodesChanged",
	GamemodeChanged = "GModMenu.GamemodeChanged",
	LanguagesChanged = "GModMenu.LanguagesChanged",
	LanguageChanged = "GModMenu.LanguageChanged",
	GamesChanged = "GModMenu.GamesChanged",
	KinectChanged = "GModMenu.KinectChanged",
	NewsChanged = "GModMenu.NewsChanged",
	MapsChanged = "GModMenu.MapsChanged",
	MapChanged = "GModMenu.MapChanged",
	ServerSettingsChanged = "GModMenu.ServerSettingsChanged",
	InGameChanged = "GModMenu.InGameChanged",
	ServersChanged = "GModMenu.ServersChanged",
	ServerSelectionChanged = "GModMenu.ServerSelectionChanged",
	ServerPlayersChanged = "GModMenu.ServerPlayersChanged",
	ServerSourceChanged = "GModMenu.ServerSourceChanged",
	ServerViewChanged = "GModMenu.ServerViewChanged",
	AddonsChanged = "GModMenu.AddonsChanged",
	AddonViewChanged = "GModMenu.AddonViewChanged",
	AddonSelectionChanged = "GModMenu.AddonSelectionChanged",
	AddonIconChanged = "GModMenu.AddonIconChanged",
	DupesChanged = "GModMenu.DupesChanged",
	DupeViewChanged = "GModMenu.DupeViewChanged",
	DupeSelectionChanged = "GModMenu.DupeSelectionChanged",
	DupeIconChanged = "GModMenu.DupeIconChanged",
	SavesChanged = "GModMenu.SavesChanged",
	SaveViewChanged = "GModMenu.SaveViewChanged",
	SaveSelectionChanged = "GModMenu.SaveSelectionChanged",
	SaveIconChanged = "GModMenu.SaveIconChanged",
	ScreenResized = "GModMenu.ScreenResized",
	PageChanged = "GModMenu.PageChanged"
}

local listeners = {}

local function ResolveName( key )

	local name = names[ key ]
	if ( !name ) then error( "GModMenuEvents: unknown event " .. tostring( key ) ) end
	return name

end

function Events.Listen( key, identifier, callback )

	local name = ResolveName( key )
	listeners[ name ] = listeners[ name ] or {}
	listeners[ name ][ identifier ] = callback

end

function Events.Broadcast( key, ... )

	local name = ResolveName( key )
	local group = listeners[ name ]
	if ( !group ) then return end

	for identifier, callback in pairs( group ) do callback( ... ) end

end

Events.Names = names

GModMenuEvents = Events
