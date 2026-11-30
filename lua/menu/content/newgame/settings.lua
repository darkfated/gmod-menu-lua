local Settings = {}

local function CopySettings()

	local source = GModMenuStore.ServerSettings or {}
	local data = table.Copy( source )
	data.settings = {}

	for key, option in pairs( source.settings or {} ) do
		data.settings[ key ] = table.Copy( option )
	end

	return data

end

local function ReadConVar( name, fallback )

	local convar = GetConVar( name )
	if ( !convar ) then return fallback end
	return convar:GetString()

end

function Settings.Load()

	local gamemode = engine.ActiveGamemode()
	local data = {
		hostname = ReadConVar( "hostname", "Garry's Mod" ),
		sv_lan = ReadConVar( "sv_lan", "0" ) == "1",
		p2p_enabled = ReadConVar( "p2p_enabled", "0" ) == "1",
		p2p_friendsonly = ReadConVar( "p2p_friendsonly", "0" ) == "1",
		settings = {}
	}

	local text = file.Read( "gamemodes/" .. gamemode .. "/" .. gamemode .. ".txt", "GAME" )
	if ( text ) then
		local parsed = util.KeyValuesToTable( text )
		if ( istable( parsed.settings ) ) then
			for key, option in pairs( parsed.settings ) do
				if ( !option.name ) then continue end
				local convar = GetConVar( option.name )
				if ( !convar ) then continue end
				data.settings[ key ] = {
					name = option.name,
					text = option.text or option.name,
					type = option.type,
					value = convar:GetString(),
					singleplayer = option.singleplayer and true or false
				}
			end
		end
	end

	GModMenuStore.SetServerSettings( data )

end

function Settings.SetField( key, value )

	local data = CopySettings()
	data[ key ] = value
	GModMenuStore.SetServerSettings( data, true )

end

function Settings.SetOption( key, value )

	local data = CopySettings()
	if ( !data.settings[ key ] ) then return end
	data.settings[ key ].value = value
	GModMenuStore.SetServerSettings( data, true )

end

function Settings.Apply( maxPlayers, map )

	local data = table.Copy( GModMenuStore.ServerSettings )
	local players = math.max( 1, math.floor( maxPlayers or 1 ) )

	GModMenuMapCatalog.SaveLastMap( map, GModMenuStore.MapCategory )
	hook.Run( "StartGame" )
	RunConsoleCommand( "progress_enable" )
	RunConsoleCommand( "disconnect" )
	RunConsoleCommand( "maxplayers", tostring( players ) )

	if ( players > 0 ) then RunConsoleCommand( "sv_cheats", "0" ) end

	local groups = { Numeric = {}, Text = {}, CheckBox = {} }
	for key, option in pairs( data.settings ) do
		if ( groups[ option.type ] ) then table.insert( groups[ option.type ], option ) end
	end

	local function ApplyGroup( name )

		for id, option in ipairs( groups[ name ] ) do
			local value = tostring( option.value or "" )
			if ( name == "CheckBox" ) then value = value == "1" && "1" || "0" end
			RunConsoleCommand( option.name, value )
		end

	end

	timer.Simple( 0.2, function()

		ApplyGroup( "Numeric" )
		ApplyGroup( "Text" )
		ApplyGroup( "CheckBox" )

		RunConsoleCommand( "hostname", data.hostname )
		RunConsoleCommand( "p2p_enabled", data.p2p_enabled and "1" or "0" )
		RunConsoleCommand( "p2p_friendsonly", data.p2p_friendsonly and "1" or "0" )
		RunConsoleCommand( "sv_lan", data.sv_lan and "1" or "0" )
		RunConsoleCommand( "maxplayers", tostring( players ) )
		RunConsoleCommand( "map", string.Trim( map ) )

	end )

	GModMenuPages.Show( "main" )

end

GModMenuNewGameSettings = Settings
