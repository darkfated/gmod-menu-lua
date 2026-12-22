
local State = {
	Source = "internet",
	List = {},
	Selected = nil,
	Players = {},
	PlayersAddress = "",
	Gamemode = "",
	Search = "",
	Sort = "rank",
	GamemodeSort = "players",
	Refreshing = false,
	Filters = {
		PlayerMin = 0,
		PlayerMax = 0,
		MaxPing = 0,
		HideFull = false,
		HideEmpty = false,
		HidePassword = false,
		HideOutdated = false,
		Flags = { rp = false, pvp = false, pve = false, other = false, none = false },
		Countries = {}
	}
}

function State.SetSource( source, list, gamemode, selected, refreshing )

	local changed = State.Source != source
	State.Source = source
	State.Gamemode = gamemode or ""
	State.Selected = selected
	State.Refreshing = refreshing
	State.PlayersAddress = ""
	State.Players = {}
	State.SetList( list )
	if ( changed ) then GModMenu.Events.Broadcast( "ServerSourceChanged", source ) end

end

function State.SetList( list )

	State.List = list or {}
	GModMenu.Events.Broadcast( "ServersChanged", State.List )

end

function State.SetSelected( address )

	State.Selected = address
	GModMenu.Events.Broadcast( "ServerSelectionChanged", State.Selected )

end

function State.SetPlayers( address, list )

	State.PlayersAddress = address or ""
	State.Players = list or {}
	GModMenu.Events.Broadcast( "ServerPlayersChanged", State.PlayersAddress, State.Players )

end

function State.SetGamemode( value )

	State.Gamemode = value or ""
	GModMenu.Events.Broadcast( "ServerViewChanged" )

end

function State.SetSearch( value )

	State.Search = value or ""
	GModMenu.Events.Broadcast( "ServerViewChanged" )

end

function State.SetSort( value )

	State.Sort = value or "rank"
	GModMenu.Events.Broadcast( "ServerViewChanged" )

end

function State.SetGamemodeSort( value )

	State.GamemodeSort = value or "players"
	GModMenu.Events.Broadcast( "ServerViewChanged" )

end

function State.SetFilters( filters )

	local value = table.Copy( State.Filters )
	for key, field in pairs( filters ) do
		if ( key == "Flags" ) then
			value.Flags = table.Copy( field )
		elseif ( key == "Countries" ) then
			value.Countries = table.Copy( field )
		else
			value[ key ] = field
		end
	end
	State.Filters = value
	GModMenu.Events.Broadcast( "ServerViewChanged" )

end

function State.SetRefreshing( value )

	value = value == true
	if ( State.Refreshing == value ) then return end
	State.Refreshing = value
	GModMenu.Events.Broadcast( "ServerViewChanged" )

end

function State.Find( address )

	if ( !address ) then return end
	for id, server in ipairs( State.List ) do
		if ( server.address == address ) then return server end
	end

end

GModMenu.Store.Servers = State
