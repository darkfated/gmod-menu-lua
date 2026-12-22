
local State = {
	Maps = {},
	Map = "gm_flatgrass",
	MapCategory = "Sandbox",
	MaxPlayers = 1,
	Settings = {
		hostname = "",
		sv_lan = false,
		p2p_enabled = false,
		p2p_friendsonly = false,
		settings = {}
	}
}

function State.SetMaps( list )

	State.Maps = list or {}
	GModMenu.Events.Broadcast( "MapsChanged", State.Maps )

end

function State.SetMapSelection( map, category )

	State.Map = map or "gm_flatgrass"
	State.MapCategory = category or State.MapCategory
	GModMenu.Events.Broadcast( "MapChanged", State.Map, State.MapCategory )

end

function State.SetMaxPlayers( count )

	State.MaxPlayers = math.max( 1, math.floor( count or 1 ) )
	cookie.Set( "MaxPlayers", tostring( State.MaxPlayers ) )

end

function State.SetSettings( settings, silent )

	State.Settings = settings or {}
	if ( !silent ) then GModMenu.Events.Broadcast( "ServerSettingsChanged", State.Settings ) end

end

GModMenu.Store.NewGame = State
