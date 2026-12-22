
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

local activeQuery = 0
local stopped = false
local indexByAddress = {}
local pendingServers = nil
local flushPending = false
local mapHasBackground = {}
local regionFlagCache = {}
local cache = {}

local function CopyList( source )

	local list = {}
	for id, server in ipairs( source ) do list[ id ] = server end
	return list

end

local function Publish( list )

	cache = {}
	Servers.SetList( list )

end

local function FlushServers()

	flushPending = false
	if ( !pendingServers ) then return end
	Publish( CopyList( pendingServers ) )

end

local function QueueFlush()

	if ( flushPending || !pendingServers ) then return end
	flushPending = true
	timer.Create( "GModMenuServerFlush", 0.25, 1, function()

		if ( stopped ) then
			flushPending = false
			return
		end
		FlushServers()

	end )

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
	local source = pendingServers or Servers.List
	local list = {}
	for _, server in ipairs( source ) do
		if ( !IsBlocked( server ) ) then table.insert( list, server ) end
	end
	if ( #list == #source ) then return end

	if ( pendingServers ) then
		pendingServers = list
		indexByAddress = {}
		for id, server in ipairs( list ) do indexByAddress[ server.address ] = id end
		timer.Remove( "GModMenuServerFlush" )
		FlushServers()
	else
		Publish( list )
	end

end

local function ApplyServer( server )

	if ( !server || !pendingServers ) then return end

	local id = indexByAddress[ server.address ]
	if ( IsBlocked( server ) ) then
		if ( !id ) then return end
		table.remove( pendingServers, id )
		indexByAddress[ server.address ] = nil
		for i = id, #pendingServers do indexByAddress[ pendingServers[ i ].address ] = i end
		QueueFlush()
		return
	end
	if ( id && pendingServers[ id ] ) then
		pendingServers[ id ] = server
	else
		table.insert( pendingServers, server )
		indexByAddress[ server.address ] = #pendingServers
	end
	QueueFlush()

end

local function Poll( query )

	if ( query != activeQuery || stopped ) then return end

	local address = Servers.Selected
	if ( Servers.Gamemode == "" || !address || address == "" ) then return end

	Browser.RequestPlayers( address )
	serverlist.PingServer( address, function( ... )

		if ( query != activeQuery || stopped ) then return end
		if ( Servers.Selected != address || !indexByAddress[ address ] ) then return end
		local server = BuildServer( ... )
		if ( !server || server.address != address ) then return end
		ApplyServer( server )

	end )

end

function Browser.Stop()

	activeQuery = activeQuery + 1
	stopped = true
	indexByAddress = {}
	pendingServers = nil
	cache = {}
	mapHasBackground = {}
	regionFlagCache = {}
	flushPending = false
	if ( timer.Exists( "GModMenuServerPoll" ) ) then timer.Remove( "GModMenuServerPoll" ) end
	if ( timer.Exists( "GModMenuServerFlush" ) ) then timer.Remove( "GModMenuServerFlush" ) end
	Servers.SetRefreshing( false )

end

function Browser.Refresh()

	Browser.Stop()

	local source = sources[ Servers.Source ] or sources.internet
	local query = activeQuery
	stopped = false
	indexByAddress = {}
	pendingServers = {}
	flushPending = false

	Publish( {} )
	if ( Servers.Selected ) then Servers.SetSelected( nil ) end
	Servers.SetPlayers( "", {} )
	Servers.SetRefreshing( true )

	timer.Create( "GModMenuServerPoll", GModMenu.Theme.Servers.PollInterval, 0, function()

		Poll( query )

	end )

	serverlist.Query( {
		Callback = function( ... )

			if ( query != activeQuery || stopped ) then return false end
			ApplyServer( BuildServer( ... ) )
			return true

		end,
		CallbackFailed = function( address )

			if ( query != activeQuery || stopped ) then return false end
			ApplyServer( {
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

			if ( query != activeQuery || stopped ) then return end
			if ( timer.Exists( "GModMenuServerFlush" ) ) then timer.Remove( "GModMenuServerFlush" ) end
			if ( flushPending ) then FlushServers() end
			Servers.SetRefreshing( false )

		end,
		Type = source,
		GameDir = "garrysmod",
		AppID = 4000
	} )

end

function Browser.SetSource( source )

	if ( !sources[ source ] ) then return end

	Servers.SetGamemode( "" )
	Servers.SetSource( source )
	Browser.Refresh()

end

function Browser.RequestPlayers( address )

	if ( !address || address == "" ) then return end
	local query = activeQuery
	serverlist.PlayerList( address, function( players )

		if ( query != activeQuery || stopped ) then return end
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

	local remove = Servers.Source == "favorite" && !favorite
	local list = CopyList( Servers.List )
	for id = #list, 1, -1 do
		if ( list[ id ].address == address ) then
			if ( remove ) then
				table.remove( list, id )
			else
				local updated = table.Copy( list[ id ] )
				updated.favorite = favorite
				list[ id ] = updated
			end
		end
	end
	if ( pendingServers ) then
		local pid = indexByAddress[ address ]
		if ( pid && pendingServers[ pid ] ) then
			if ( remove ) then
				table.remove( pendingServers, pid )
				indexByAddress = {}
				for id, item in ipairs( pendingServers ) do indexByAddress[ item.address ] = id end
			else
				local updated = table.Copy( pendingServers[ pid ] )
				updated.favorite = favorite
				pendingServers[ pid ] = updated
			end
		end
	end
	Publish( list )

end

function Browser.Join( address, password )

	if ( !address || address == "" ) then return end
	if ( password && password != "" ) then RunConsoleCommand( "password", password ) end
	Browser.Stop()
	JoinServer( address )

end

local function Matches( server, search )

	local filters = Servers.Filters

	if ( Servers.Gamemode != "" ) then
		if ( Servers.Gamemode == "__unknown__" ) then
			if ( server.gamemode != "" ) then return false end
		elseif ( server.gamemode != Servers.Gamemode ) then
			return false
		end
	end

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

	local search = string.lower( Servers.Search )
	if ( cache.visible && cache.search == search && cache.filters == Servers.Filters &&
		cache.sort == Servers.Sort && cache.gamemode == Servers.Gamemode ) then return cache.visible end

	local list = {}
	for id, server in ipairs( Servers.List ) do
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
	cache.gamemode = Servers.Gamemode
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

local function GamemodeTitleWeights()

	local weights = {}

	for id, server in ipairs( Servers.List ) do
		local raw = tostring( server.gamemode or "" )
		if ( raw == "" ) then continue end

		local desc = string.Trim( tostring( server.desc or "" ) )
		if ( desc == "" ) then continue end

		local bucket = weights[ raw ]
		if ( !bucket ) then
			bucket = {}
			weights[ raw ] = bucket
		end

		local weight = math.min( math.max( tonumber( server.players ) or 0, 0 ), 10 )
		if ( desc == raw ) then
			weight = 0
		elseif ( weight < 1 ) then
			weight = 1
		end

		bucket[ desc ] = ( bucket[ desc ] or 0 ) + weight
	end

	return weights

end

local function ResolveGamemodeTitle( raw, titles, weightsByGamemode )

	local engineTitle = titles[ raw ]
	if ( isstring( engineTitle ) && engineTitle != "" ) then return engineTitle end

	local weights = weightsByGamemode[ raw ]
	if ( weights ) then
		local best, bestWeight = raw, 0
		for title, weight in pairs( weights ) do
			if ( weight > bestWeight || ( weight == bestWeight && title < best ) ) then
				best = title
				bestWeight = weight
			end
		end

		if ( bestWeight > 0 ) then return best end

		for title, weight in pairs( weights ) do
			if ( string.lower( title ) == string.lower( raw ) && title != raw ) then
				return title
			end
		end
	end

	return raw

end

function Browser.GetGamemodeTitle( name )

	local raw = tostring( name or "" )
	if ( raw == "" ) then return "" end

	if ( cache.gamemodes != GModMenu.Store.Gamemodes ) then
		cache.gamemodes = GModMenu.Store.Gamemodes
		cache.titles = GamemodeTitles()
	end

	if ( cache.titles[ raw ] ) then return cache.titles[ raw ] end
	cache.weights = cache.weights or GamemodeTitleWeights()
	cache.titles[ raw ] = ResolveGamemodeTitle( raw, cache.titles, cache.weights )
	return cache.titles[ raw ]

end

function Browser.GamemodeStats()

	local sort = Servers.GamemodeSort
	local unknown = language.GetPhrase( "server_gamemode_unreachable" )
	if ( cache.stats && cache.statsSort == sort && cache.unknown == unknown &&
		cache.statsGamemodes == GModMenu.Store.Gamemodes ) then return cache.stats end

	local found = {}
	for id, server in ipairs( Servers.List ) do
		local raw = tostring( server.gamemode or "" )
		local key = raw != "" && raw || "__unreachable__"

		local entry = found[ key ]
		if ( !entry ) then
			entry = {
				name = raw != "" && raw || "__unknown__",
				raw = raw,
				title = raw != "" && Browser.GetGamemodeTitle( raw ) || unknown,
				count = 0,
				players = 0,
				icon = GModMenu.Assets.GetGamemodeIcon( raw )
			}
			found[ key ] = entry
		end

		entry.count = entry.count + 1
		entry.players = entry.players + ( tonumber( server.players ) or 0 )
	end

	local list = {}
	for key, entry in pairs( found ) do table.insert( list, entry ) end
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
	local seen = {}

	for id, server in ipairs( Servers.List ) do
		local flag = string.lower( server.flag or "" )
		if ( flag != "" && !seen[ flag ] && Browser.HasRegionFlag( flag ) ) then
			seen[ flag ] = true
			table.insert( codes, flag )
		end
	end

	table.sort( codes )
	return codes

end

function Browser.IsRefreshing()

	return Servers.Refreshing

end

GModMenu.ServerBrowser = Browser
