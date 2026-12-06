
local Store = {
	Version = "0",
	Branch = "",
	ProblemCount = 0,
	ProblemSeverity = 0,
	Gamemode = "",
	Gamemodes = {},
	Languages = {},
	Language = "en",
	Games = {},
	InGame = false,
	ServerSource = "internet",
	Servers = {},
	ServerSelected = nil,
	ServerPlayers = {},
	ServerPlayersAddress = "",
	ServerGamemode = "",
	ServerSearch = "",
	ServerSort = "rank",
	ServerGamemodeSort = "players",
	ServerRefreshing = false,
	ServerFilters = {
		PlayerMin = 0,
		PlayerMax = 0,
		MaxPing = 0,
		HideFull = false,
		HideEmpty = false,
		HidePassword = false,
		HideOutdated = false,
		Flags = { rp = false, pvp = false, pve = false, other = false, none = false },
		Countries = {}
	},
	Maps = {},
	Map = "gm_flatgrass",
	MapCategory = "Sandbox",
	MaxPlayers = 1,
	ServerSettings = {
		hostname = "",
		sv_lan = false,
		p2p_enabled = false,
		p2p_friendsonly = false,
		settings = {}
	},
	Addons = {},
	AddonCategory = "subscribed",
	AddonSearch = "",
	AddonSort = "added",
	AddonSelected = nil,
	Dupes = {},
	DupeCategory = "local",
	DupeTag = "",
	DupePage = 1,
	DupePageSize = 24,
	DupeTotal = 0,
	DupeLoading = false,
	DupeSelected = nil,
	Saves = {},
	SaveCategory = "local",
	SaveTag = "",
	SavePage = 1,
	SavePageSize = 24,
	SaveTotal = 0,
	SaveLoading = false,
	SaveSelected = nil,
	NewsList = {},
	CurrentNews = nil,
	KinectAvailable = false,
	Kinect = {
		show_color = false,
		color = "bottomleft",
		color_size = "medium"
	}
}

function Store.SetVersion( value )

	Store.Version = value or "0"

end

function Store.SetBranch( value )

	Store.Branch = value or ""

end

function Store.SetProblems( count, severity )

	Store.ProblemCount = count or 0
	Store.ProblemSeverity = severity or 0
	GModMenuEvents.Broadcast( "ProblemsChanged", Store.ProblemCount, Store.ProblemSeverity )

end

function Store.SetGamemodes( list )

	Store.Gamemodes = list or {}
	GModMenuEvents.Broadcast( "GamemodesChanged", Store.Gamemodes )

end

function Store.SetGamemode( name )

	Store.Gamemode = name or ""
	GModMenuEvents.Broadcast( "GamemodeChanged", Store.Gamemode )

end

function Store.SetLanguages( list )

	Store.Languages = list or {}
	GModMenuEvents.Broadcast( "LanguagesChanged", Store.Languages )

end

function Store.SetLanguage( value )

	Store.Language = value or "en"
	GModMenuEvents.Broadcast( "LanguageChanged", Store.Language )

end

function Store.SetGames( list )

	Store.Games = list or {}
	GModMenuEvents.Broadcast( "GamesChanged", Store.Games )

end

function Store.SetGameMounted( game, mounted )

	if ( !game ) then return end

	game.mounted = mounted == true
	GModMenuEvents.Broadcast( "GamesChanged", Store.Games )

end

function Store.SetKinectAvailable( value )

	Store.KinectAvailable = value == true
	GModMenuEvents.Broadcast( "KinectChanged", Store.KinectAvailable )

end

function Store.SetKinectOption( key, value )

	if ( !key ) then return end
	Store.Kinect[ key ] = value

end

function Store.SetMaps( list )

	Store.Maps = list or {}
	GModMenuEvents.Broadcast( "MapsChanged", Store.Maps )

end

function Store.SetMapSelection( map, category )

	Store.Map = map or "gm_flatgrass"
	Store.MapCategory = category or Store.MapCategory
	GModMenuEvents.Broadcast( "MapChanged", Store.Map, Store.MapCategory )

end

function Store.SetMaxPlayers( count )

	Store.MaxPlayers = math.max( 1, math.floor( count or 1 ) )
	cookie.Set( "MaxPlayers", tostring( Store.MaxPlayers ) )

end

function Store.SetServerSettings( settings, silent )

	Store.ServerSettings = settings or {}
	if ( !silent ) then GModMenuEvents.Broadcast( "ServerSettingsChanged", Store.ServerSettings ) end

end

function Store.SetNews( list )

	Store.NewsList = list or {}
	Store.CurrentNews = Store.NewsList[ 1 ]
	GModMenuEvents.Broadcast( "NewsChanged", Store.NewsList, Store.CurrentNews )

end

function Store.SetInGame( value )

	Store.InGame = value == true
	GModMenuEvents.Broadcast( "InGameChanged", Store.InGame )

end

function Store.SetServerSource( value )

	Store.ServerSource = value or "internet"
	GModMenuEvents.Broadcast( "ServerSourceChanged", Store.ServerSource )

end

function Store.SetServers( list )

	Store.Servers = list or {}
	GModMenuEvents.Broadcast( "ServersChanged", Store.Servers )

end

function Store.SetSelectedServer( address )

	Store.ServerSelected = address
	GModMenuEvents.Broadcast( "ServerSelectionChanged", Store.ServerSelected )

end

function Store.SetServerPlayers( address, list )

	Store.ServerPlayersAddress = address or ""
	Store.ServerPlayers = list or {}
	GModMenuEvents.Broadcast( "ServerPlayersChanged", Store.ServerPlayersAddress, Store.ServerPlayers )

end

function Store.SetServerGamemode( value )

	Store.ServerGamemode = value or ""
	GModMenuEvents.Broadcast( "ServerViewChanged" )

end

function Store.SetServerSearch( value )

	Store.ServerSearch = value or ""
	GModMenuEvents.Broadcast( "ServerViewChanged" )

end

function Store.SetServerSort( value )

	Store.ServerSort = value or "rank"
	GModMenuEvents.Broadcast( "ServerViewChanged" )

end

function Store.SetServerGamemodeSort( value )

	Store.ServerGamemodeSort = value or "players"
	GModMenuEvents.Broadcast( "ServerViewChanged" )

end

function Store.SetServerFilters( filters )

	local value = table.Copy( Store.ServerFilters )
	for key, field in pairs( filters ) do
		if ( key == "Flags" ) then
			value.Flags = table.Copy( field )
		elseif ( key == "Countries" ) then
			value.Countries = table.Copy( field )
		else
			value[ key ] = field
		end
	end
	Store.ServerFilters = value
	GModMenuEvents.Broadcast( "ServerViewChanged" )

end

function Store.SetServerRefreshing( value )

	Store.ServerRefreshing = value == true
	GModMenuEvents.Broadcast( "ServerViewChanged" )

end

function Store.SetAddons( list )

	Store.Addons = list or {}
	GModMenuEvents.Broadcast( "AddonsChanged", Store.Addons )

end

function Store.SetAddonCategory( value )

	Store.AddonCategory = value or "subscribed"
	GModMenuEvents.Broadcast( "AddonViewChanged" )

end

function Store.SetAddonSearch( value )

	Store.AddonSearch = value or ""
	GModMenuEvents.Broadcast( "AddonViewChanged" )

end

function Store.SetAddonSort( value )

	Store.AddonSort = value or "added"
	GModMenuEvents.Broadcast( "AddonViewChanged" )

end

function Store.SetSelectedAddon( id )

	Store.AddonSelected = id
	GModMenuEvents.Broadcast( "AddonSelectionChanged", Store.AddonSelected )

end

function Store.SetDupes( list, total )

	Store.Dupes = list or {}
	Store.DupeTotal = math.max( 0, math.floor( tonumber( total ) or #Store.Dupes ) )
	GModMenuEvents.Broadcast( "DupesChanged", Store.Dupes )

end

function Store.SetDupeCategory( value )

	Store.DupeCategory = value or "local"
	Store.DupeTag = ""
	Store.DupePage = 1
	Store.DupeTotal = 0
	GModMenuEvents.Broadcast( "DupeViewChanged" )

end

function Store.SetDupeTag( value )

	Store.DupeTag = value or ""
	Store.DupePage = 1
	Store.DupeTotal = 0
	GModMenuEvents.Broadcast( "DupeViewChanged" )

end

function Store.SetDupeCategoryAndTag( category, tag )

	Store.DupeCategory = category or "local"
	Store.DupeTag = tag or ""
	Store.DupePage = 1
	Store.DupeTotal = 0
	GModMenuEvents.Broadcast( "DupeViewChanged" )

end

function Store.SetDupePage( value )

	Store.DupePage = math.max( 1, math.floor( tonumber( value ) or 1 ) )
	GModMenuEvents.Broadcast( "DupeViewChanged" )

end

function Store.SetDupePageSize( value )

	Store.DupePageSize = math.max( 1, math.floor( tonumber( value ) or 1 ) )
	GModMenuEvents.Broadcast( "DupeViewChanged" )

end

function Store.SetDupeLoading( value )

	Store.DupeLoading = value == true
	GModMenuEvents.Broadcast( "DupeViewChanged" )

end

function Store.SetSelectedDupe( id )

	Store.DupeSelected = id
	GModMenuEvents.Broadcast( "DupeSelectionChanged", Store.DupeSelected )

end

function Store.SetSaves( list, total )

	Store.Saves = list or {}
	Store.SaveTotal = math.max( 0, math.floor( tonumber( total ) or #Store.Saves ) )
	GModMenuEvents.Broadcast( "SavesChanged", Store.Saves )

end

function Store.SetSaveCategory( value )

	Store.SaveCategory = value or "local"
	Store.SaveTag = ""
	Store.SavePage = 1
	Store.SaveTotal = 0
	GModMenuEvents.Broadcast( "SaveViewChanged" )

end

function Store.SetSaveTag( value )

	Store.SaveTag = value or ""
	Store.SavePage = 1
	Store.SaveTotal = 0
	GModMenuEvents.Broadcast( "SaveViewChanged" )

end

function Store.SetSaveCategoryAndTag( category, tag )

	Store.SaveCategory = category or "local"
	Store.SaveTag = tag or ""
	Store.SavePage = 1
	Store.SaveTotal = 0
	GModMenuEvents.Broadcast( "SaveViewChanged" )

end

function Store.SetSavePage( value )

	Store.SavePage = math.max( 1, math.floor( tonumber( value ) or 1 ) )
	GModMenuEvents.Broadcast( "SaveViewChanged" )

end

function Store.SetSavePageSize( value )

	Store.SavePageSize = math.max( 1, math.floor( tonumber( value ) or 1 ) )
	GModMenuEvents.Broadcast( "SaveViewChanged" )

end

function Store.SetSaveLoading( value )

	Store.SaveLoading = value == true
	GModMenuEvents.Broadcast( "SaveViewChanged" )

end

function Store.SetSelectedSave( id )

	Store.SaveSelected = id
	GModMenuEvents.Broadcast( "SaveSelectionChanged", Store.SaveSelected )

end

function Store.FindServer( address )

	if ( !address ) then return end
	for id, server in ipairs( Store.Servers ) do
		if ( server.address == address ) then return server end
	end

end

GModMenuStore = Store
