
local Servers = GModMenu.Store.Servers

local Browser = {}

local sources = {
	internet = "internet",
	favorite = "favorite",
	history = "history",
	lan = "lan"
}

local categories = {
	rp = true,
	pvp = true,
	pve = true,
	other = true,
	none = true
}

local tabs = {}
local active
local favoriteChanges = {}
local flushPending = false
local mapHasBackground = {}
local regionFlagCache = {}
local cache = {}

local function TrackServer( tab, server, delta )

	local raw = server.gamemode
	local group = tab.groups[ raw ]
	if ( !group ) then
		group = { servers = {}, count = 0, players = 0, weights = {} }
		tab.groups[ raw ] = group
	end

	group.servers[ server.address ] = delta > 0 && server || nil
	group.count = group.count + delta
	group.players = group.players + delta * server.players
	group.title = nil
	if ( group.count == 0 ) then tab.groups[ raw ] = nil end

	local desc = string.Trim( server.desc )
	if ( desc != "" && desc != raw ) then
		local weight = ( group.weights[ desc ] or 0 ) + delta * math.Clamp( server.players, 1, 10 )
		group.weights[ desc ] = weight > 0 && weight || nil
	end

	local flag = server.flag
	if ( flag != "" ) then
		local count = ( tab.flags[ flag ] or 0 ) + delta
		tab.flags[ flag ] = count > 0 && count || nil
	end

	if ( tab != active ) then return end
	cache.stats = nil
	if ( cache.group == group ) then cache.visible = nil end

end

local function FlushServers()

	timer.Remove( "GModMenuServerFlush" )
	flushPending = false
	if ( !active ) then return end
	Servers.SetList( active.list )

end

local function QueueFlush()

	if ( flushPending || !active ) then return end
	flushPending = true
	timer.Create( "GModMenuServerFlush", 0.25, 1, FlushServers )

end

local function Number( value )

	return tonumber( value ) or 0

end

local function HasMapBackground( map )

	if ( map == "" ) then return false end

	local cached = mapHasBackground[ map ]
	if ( cached != nil ) then return cached end

	cached = file.Exists( "maps/" .. map .. ".bkg", "GAME" )
	mapHasBackground[ map ] = cached
	return cached

end

local function Rank( server )

	local t = GModMenu.Theme.Servers
	local value = server.ping
	if ( server.players == 0 ) then value = value + t.RankEmpty end
	if ( server.pass || server.version_c < 0 ) then value = value + t.RankPassword end
	if ( server.isAnon ) then value = value + t.RankAnonymous end
	if ( server.players >= 4 ) then value = value - 10 end
	if ( server.players >= 8 ) then value = value - 14 end
	if ( server.players >= 16 ) then value = value - 16 end
	if ( server.players >= 32 ) then value = value - 10 end
	if ( server.players >= 64 ) then value = value - 10 end
	return math.max( 0, value )

end

local function BuildServer( ping, name, desc, map, players, maxplayers, botplayers, pass, lastplayed, address, gm, workshopid, isAnon, netVersion, luaVersion, loc, gmcat )

	local bots = math.max( 0, Number( botplayers ) )
	local humanPlayers = math.max( 0, Number( players ) - bots )
	local slots = math.max( humanPlayers, Number( maxplayers ) - bots )
	if ( slots <= 1 ) then return nil end

	local category = gmcat or ""
	if ( !categories[ category ] ) then category = "" end

	local flag = string.lower( loc or "" )
	if ( !string.match( flag, "^[a-z]+$" ) ) then flag = "" end
	if ( flag == "eu" ) then flag = "europeanunion" end

	local currentVersion = Number( VERSION )
	local version = Number( netVersion )
	local versionState = 0
	if ( version > currentVersion && currentVersion > 0 ) then versionState = 1 end
	if ( version < currentVersion && currentVersion > 0 ) then versionState = -1 end

	address = tostring( address or "" )
	name = string.Trim( tostring( name or "" ) )
	if ( name == "" ) then name = address end

	desc = tostring( desc or "" )
	map = tostring( map or "" )
	gm = tostring( gm or "" )
	if ( gm == "" ) then gm = desc end
	workshopid = tostring( workshopid or "" )

	local server = {
		address = address,
		name = name,
		desc = desc,
		map = map,
		gamemode = gm,
		ping = Number( ping ),
		players = humanPlayers,
		maxplayers = slots,
		botplayers = bots,
		pass = pass == true,
		lastplayed = Number( lastplayed ),
		flag = flag,
		category = category,
		workshopid = workshopid,
		isAnon = isAnon == true,
		version = version,
		version_c = versionState,
		favorite = serverlist.IsServerFavorite( address ),
		hasmap = HasMapBackground( map )
	}
	server.rank = Rank( server )
	return server

end

local function IsBlocked( server )

	local rule = IsServerBlacklisted( server.address, server.name, server.desc, server.gamemode, server.map )
	if ( !rule ) then return false end

	Msg( "Ignoring server '", server.name, "' @ ", server.address, " - ", rule, " is blacklisted\n" )
	return true

end

function Browser.SetBlacklist( rules )

	GModMenu.LoadServerBlacklist( rules )

	-- The manifest can arrive after the server query has started.
	for _, tab in pairs( tabs ) do
		local list = {}
		for _, server in ipairs( tab.list ) do
			if ( IsBlocked( server ) ) then
				TrackServer( tab, server, -1 )
			else
				table.insert( list, server )
			end
		end
		if ( #list == #tab.list ) then continue end
		tab.list = list
		tab.index = {}
		for id, server in ipairs( list ) do tab.index[ server.address ] = id end
		if ( tab == active ) then FlushServers() end
	end

end

local function ApplyServer( tab, server )

	if ( !server ) then return end
	local address = server.address
	local id = tab.index[ address ]
	if ( id ) then TrackServer( tab, tab.list[ id ], -1 ) end
	if ( favoriteChanges[ address ] != nil ) then server.favorite = favoriteChanges[ address ] end

	if ( ( tab == tabs.favorite && favoriteChanges[ address ] == false ) || IsBlocked( server ) ) then
		if ( !id ) then return end
		table.remove( tab.list, id )
		tab.index[ address ] = nil
		for i = id, #tab.list do tab.index[ tab.list[ i ].address ] = i end
	else
		id = id or #tab.list + 1
		tab.list[ id ] = server
		tab.index[ address ] = id
		TrackServer( tab, server, 1 )
	end
	if ( tab == active ) then QueueFlush() end

end

local function Poll()

	local tab = active
	if ( !tab ) then return end

	local address = Servers.Selected
	if ( Servers.Gamemode == "" || !address || address == "" ) then return end

	Browser.RequestPlayers( address )
	serverlist.PingServer( address, function( ... )

		if ( tab != active || Servers.Selected != address || !tab.index[ address ] ) then return end
		local server = BuildServer( ... )
		if ( !server || server.address != address ) then return end
		ApplyServer( tab, server )

	end )

end

function Browser.Stop()

	if ( active ) then active.refreshing = false end
	if ( flushPending ) then FlushServers() end
	Servers.SetRefreshing( false )

end

function Browser.Close()

	active = nil
	tabs = {}
	favoriteChanges = {}
	cache = {}
	mapHasBackground = {}
	regionFlagCache = {}
	flushPending = false
	if ( timer.Exists( "GModMenuServerPoll" ) ) then timer.Remove( "GModMenuServerPoll" ) end
	if ( timer.Exists( "GModMenuServerFlush" ) ) then timer.Remove( "GModMenuServerFlush" ) end
	Servers.SetRefreshing( false )

end

local function Activate( source, tab )

	timer.Remove( "GModMenuServerFlush" )
	flushPending = false
	cache = {}
	active = tab
	tabs[ source ] = tab
	Servers.SetSource( source, tab.list, tab.gamemode, tab.selected, tab.refreshing )
	timer.Create( "GModMenuServerPoll", GModMenu.Theme.Servers.PollInterval, 0, Poll )

end

local function StartQuery( source, gamemode )

	local tab = { list = {}, index = {}, groups = {}, flags = {}, refreshing = true, gamemode = gamemode }
	Activate( source, tab )

	serverlist.Query( {
		Callback = function( ... )

			if ( tabs[ source ] != tab || !tab.refreshing ) then return false end
			ApplyServer( tab, BuildServer( ... ) )
			return true

		end,
		CallbackFailed = function( address )

			if ( tabs[ source ] != tab || !tab.refreshing ) then return false end
			ApplyServer( tab, {
				address = tostring( address or "" ),
				name = language.FormatPhrase( "server_noresponse", tostring( address or "" ) ),
				desc = language.GetPhrase( "server_gamemode_unreachable" ),
				map = "",
				gamemode = language.GetPhrase( "server_gamemode_unreachable" ),
				ping = 2000,
				players = 0,
				maxplayers = 2,
				botplayers = 0,
				pass = false,
				lastplayed = 0,
				flag = "",
				category = "",
				workshopid = "",
				isAnon = false,
				version = 0,
				version_c = -1,
				favorite = serverlist.IsServerFavorite( tostring( address or "" ) ),
				hasmap = false,
				rank = 2000
			} )
			return true

		end,
		Finished = function()

			if ( tabs[ source ] != tab || !tab.refreshing ) then return end
			tab.refreshing = false
			if ( tab != active ) then return end
			if ( flushPending ) then FlushServers() end
			Servers.SetRefreshing( false )

		end,
		Type = sources[ source ],
		GameDir = "garrysmod",
		AppID = 4000
	} )

end

function Browser.Refresh()

	StartQuery( Servers.Source, Servers.Gamemode )

end

function Browser.SetSource( source )

	if ( !sources[ source ] || source == Servers.Source ) then return end
	if ( active ) then
		active.gamemode = Servers.Gamemode
		active.selected = Servers.Selected
	end

	if ( tabs[ source ] ) then
		Activate( source, tabs[ source ] )
	else
		StartQuery( source )
	end

end

function Browser.RequestPlayers( address )

	if ( !address || address == "" ) then return end
	local tab = active
	if ( !tab ) then return end
	serverlist.PlayerList( address, function( players )

		if ( tab != active ) then return end
		if ( Servers.Selected != address ) then return end

		local rows = {}
		for key, player in pairs( players or {} ) do
			table.insert( rows, {
				name = tostring( player.name or key ),
				score = Number( player.score ),
				time = Number( player.time )
			} )
		end
		table.sort( rows, function( a, b )

			if ( a.score != b.score ) then return a.score > b.score end
			return a.name < b.name

		end )
		Servers.SetPlayers( address, rows )

	end )

end

function Browser.ToggleFavorite( address )

	local server = Servers.Find( address )
	if ( !server ) then return end

	local favorite = !server.favorite
	if ( favorite ) then
		serverlist.AddServerToFavorites( address )
	else
		serverlist.RemoveServerFromFavorites( address )
	end

	favoriteChanges[ address ] = favorite
	for source, tab in pairs( tabs ) do
		local current = tab.list[ tab.index[ address ] ]
		if ( !current && source != "favorite" ) then continue end
		ApplyServer( tab, table.Copy( current or server ) )
	end
	FlushServers()

end

function Browser.Join( address, password )

	if ( !address || address == "" ) then return end
	if ( password && password != "" ) then RunConsoleCommand( "password", password ) end
	Browser.Stop()
	JoinServer( address )

end

local function Matches( server, search )

	local filters = Servers.Filters

	if ( search != "" ) then
		local haystack = string.lower( server.name .. " " .. server.map .. " " .. server.address .. " " .. server.gamemode .. " " .. server.desc )
		if ( !string.find( haystack, search, 1, true ) ) then return false end
	end

	if ( filters.PlayerMin > 0 && server.players < filters.PlayerMin ) then return false end
	if ( filters.PlayerMax > 0 && server.players > filters.PlayerMax ) then return false end
	if ( filters.MaxPing > 0 && server.ping > filters.MaxPing ) then return false end
	if ( filters.HideFull && server.players >= server.maxplayers ) then return false end
	if ( filters.HideEmpty && server.players < 1 ) then return false end
	if ( filters.HidePassword && server.pass ) then return false end
	if ( filters.HideOutdated && server.version_c < 0 ) then return false end
	if ( filters.Flags[ server.category ] ) then return false end

	local countries = filters.Countries
	local flag = server.flag or ""
	if ( flag != "" && countries[ flag ] == false ) then return false end

	return true

end

local function SortValue( server )

	local sort = Servers.Sort
	if ( sort == "ping" ) then return server.ping end
	if ( sort == "players" ) then return -server.players end
	if ( sort == "name" ) then return server.name end
	if ( sort == "map" ) then return server.map end
	return server.rank

end

function Browser.GetVisibleServers()

	local raw = Servers.Gamemode == "__unknown__" && "" || Servers.Gamemode
	local group = active && active.groups[ raw ]
	if ( !group ) then return {} end
	local search = string.lower( Servers.Search )
	if ( cache.visible && cache.search == search && cache.filters == Servers.Filters &&
		cache.sort == Servers.Sort && cache.group == group ) then return cache.visible end

	local list = {}
	for address, server in pairs( group.servers ) do
		if ( Matches( server, search ) ) then table.insert( list, server ) end
	end

	table.sort( list, function( a, b )

		local left = SortValue( a )
		local right = SortValue( b )
		if ( left == right ) then return a.address < b.address end
		return left < right

	end )

	cache.visible = list
	cache.search = search
	cache.filters = Servers.Filters
	cache.sort = Servers.Sort
	cache.group = group
	return list

end

local function GamemodeTitles()

	local titles = {}
	local source = engine.GetGamemodes()
	for id, gamemode in pairs( source ) do
		local name = gamemode and gamemode.name
		local title = gamemode and gamemode.title
		if ( !isstring( title ) || title == "" ) then title = name end
		if ( isstring( name ) && name != "" ) then titles[ name ] = title end
	end
	for id, gamemode in ipairs( GModMenu.Store.Gamemodes ) do
		if ( isstring( gamemode.name ) && gamemode.name != "" && titles[ gamemode.name ] == nil ) then
			local title = gamemode.title
			if ( !isstring( title ) || title == "" ) then title = gamemode.name end
			titles[ gamemode.name ] = title
		end
	end

	return titles

end

function Browser.GetGamemodeTitle( name )

	local raw = tostring( name or "" )
	if ( raw == "" ) then return "" end

	if ( !cache.titles || cache.gamemodes != GModMenu.Store.Gamemodes ) then
		cache.gamemodes = GModMenu.Store.Gamemodes
		cache.titles = GamemodeTitles()
	end

	if ( cache.titles[ raw ] ) then return cache.titles[ raw ] end
	local group = active && active.groups[ raw ]
	if ( !group ) then return raw end
	if ( group.title ) then return group.title end

	local best, bestWeight = raw, 0
	for title, weight in pairs( group.weights ) do
		if ( weight > bestWeight || ( weight == bestWeight && title < best ) ) then
			best = title
			bestWeight = weight
		end
	end
	group.title = best
	return best

end

function Browser.GamemodeStats()

	local sort = Servers.GamemodeSort
	local unknown = language.GetPhrase( "server_gamemode_unreachable" )
	if ( cache.stats && cache.statsSort == sort && cache.unknown == unknown &&
		cache.statsGamemodes == GModMenu.Store.Gamemodes ) then return cache.stats end

	local list = {}
	if ( !active ) then return list end
	for raw, group in pairs( active.groups ) do
		table.insert( list, {
			name = raw != "" && raw || "__unknown__",
			raw = raw,
			title = raw != "" && Browser.GetGamemodeTitle( raw ) || unknown,
			count = group.count,
			players = group.players
		} )
	end
	table.sort( list, function( a, b )

		if ( sort == "servers" ) then
			if ( a.count != b.count ) then return a.count > b.count end
			if ( a.players != b.players ) then return a.players > b.players end
		else
			if ( a.players != b.players ) then return a.players > b.players end
			if ( a.count != b.count ) then return a.count > b.count end
		end
		if ( a.title != b.title ) then return a.title < b.title end
		return a.name < b.name

	end )

	cache.stats = list
	cache.statsSort = sort
	cache.statsGamemodes = GModMenu.Store.Gamemodes
	cache.unknown = unknown
	return list

end

function Browser.HasRegionFlag( flag )

	flag = string.lower( tostring( flag or "" ) )
	if ( flag == "" ) then return false end

	local cached = regionFlagCache[ flag ]
	if ( cached != nil ) then return cached end

	cached = file.Exists( "materials/flags16/" .. flag .. ".png", "MOD" )
	regionFlagCache[ flag ] = cached
	return cached

end

function Browser.GetRegionCodes()

	local codes = {}
	if ( !active ) then return codes end
	for flag in pairs( active.flags ) do
		if ( Browser.HasRegionFlag( flag ) ) then table.insert( codes, flag ) end
	end

	table.sort( codes )
	return codes

end

function Browser.IsRefreshing()

	return Servers.Refreshing

end

GModMenu.ServerBrowser = Browser
