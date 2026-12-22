
local addresses = {}
local prefixes = {}
local ranges = {}
local patterns = {}

local function IPv4( address )

	local a, b, c, d = address:match( "^(%d+)%.(%d+)%.(%d+)%.(%d+)$" )
	if ( !a ) then return end

	a, b, c, d = tonumber( a ), tonumber( b ), tonumber( c ), tonumber( d )
	if ( a > 255 || b > 255 || c > 255 || d > 255 ) then return end
	return ( ( a * 256 + b ) * 256 + c ) * 256 + d

end

function GModMenu.LoadServerBlacklist( rules )

	addresses, prefixes, ranges = {}, {}, {}
	patterns = { host = {}, desc = {}, gm = {}, map = {} }

	for _, rule in pairs( rules ) do
		if ( !isstring( rule ) || rule == "" ) then continue end

		local field, value = rule:match( "^(%a+):(.*)$" )
		if ( field == "name" ) then field = "host" end
		if ( patterns[ field ] ) then
			if ( value != "" ) then table.insert( patterns[ field ], value ) end
		elseif ( rule:sub( -1 ) == "*" ) then
			prefixes[ rule:sub( 1, -2 ) ] = rule
		elseif ( rule:find( "/", 1, true ) ) then
			local ip, bits = rule:match( "^([%d%.]+)/(%d+)$" )
			local address = ip && IPv4( ip )
			if ( !address || tonumber( bits ) > 32 ) then continue end

			-- Precompute each network, including /0 and /32.
			local size = 2 ^ ( 32 - tonumber( bits ) )
			ranges[ size ] = ranges[ size ] or {}
			ranges[ size ][ math.floor( address / size ) ] = rule
		else
			addresses[ rule ] = true
		end
	end

end

local function MatchField( field, text )

	local rules = patterns[ field ]
	if ( !rules || #rules == 0 || !text ) then return end

	local lower = text:lower()
	for id, pattern in ipairs( rules ) do
		if ( !pattern ) then continue end
		local ok, match = pcall( string.find, text, pattern )
		if ( ok && !match && lower != text ) then ok, match = pcall( string.find, lower, pattern ) end
		if ( !ok ) then
			rules[ id ] = false
		elseif ( match ) then
			return field .. ": " .. pattern
		end
	end

end

function IsServerBlacklisted( address, hostname, description, gm, map )

	local ip = address:match( "^(%d+%.%d+%.%d+%.%d+):%d+$" ) or address
	if ( addresses[ address ] ) then return address end
	if ( addresses[ ip ] ) then return ip end

	for prefix, rule in pairs( prefixes ) do
		if ( address:sub( 1, #prefix ) == prefix ) then return rule end
	end

	if ( next( ranges ) ) then
		local number = IPv4( ip )
		if ( number ) then
			for size, networks in pairs( ranges ) do
				local rule = networks[ math.floor( number / size ) ]
				if ( rule ) then return rule end
			end
		end
	end

	return MatchField( "host", hostname ) or MatchField( "desc", description ) or
		MatchField( "gm", gm ) or MatchField( "map", map ) or nil

end
