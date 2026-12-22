local PANEL = {}
local singleton

local function NormalizeDownload( value )

	return ( value:gsub( "\\", "/" ):gsub( "%.bz2", "" ):gsub( "%.ztmp", "" ) )

end

local function CallLoadingPage( web, method, ... )

	local args = util.TableToJSON( { ... } )
	web:RunJavascript( string.format( [[if ( typeof window.%s === "function" ) window.%s.apply( window, %s );]], method, method, args ) )

end

function PANEL:Init()

	self:SetSize( ScrW(), ScrH() )
	self:SetZPos( 2000 )
	self:SetMouseInputEnabled( false )
	self:SetKeyboardInputEnabled( false )
	self:SetVisible( false )

end

function PANEL:OnScreenSizeChanged()

	self:SetSize( ScrW(), ScrH() )

end

function PANEL:OnActivate()

	self.CheckedSingleplayer = false
	self:OnScreenSizeChanged()
	self:SetVisible( true )
	self:MoveToFront()

end

function PANEL:OnDeactivate()

	self:ClearURL()
	self.Details = nil
	self:SetVisible( false )
	if ( GModMenu.Pages.GetActiveName() == "newgame" ) then GModMenu.Pages.Show( "main" ) end
	system.FlashWindow()

end

local function LayoutDetails( details, w, h )

	local t = GModMenu.Theme
	local pad = t.Loading.Pad
	local size = math.Clamp( math.floor( h / 6 ), 84, t.Loading.Preview )
	local x = pad + size + t.NewGame.Pad
	local width = math.Clamp( w - x - pad, 0, 720 )
	local font = size < 110 && t.Fonts.Title || t.Fonts.Tab

	details.width, details.height = w, h
	details.size, details.x, details.font = size, x, font
	surface.SetFont( font )
	local _, textH = surface.GetTextSize( "Wg" )
	local server = details.server != "" && details.server || "Garry's Mod"
	details.lines = {}
	for i, text in ipairs( { server, details.map, details.modeTitle } ) do
		details.lines[ i ] = {
			y = math.floor( pad + ( i - 0.5 ) * size / 3 - textH / 2 ),
			text = GModMenu.Layout.TruncateText( text, font, width )
		}
	end

end

local function DrawDetails( details, w, h )

	if ( details.width != w || details.height != h ) then LayoutDetails( details, w, h ) end
	local pad = GModMenu.Theme.Loading.Pad
	GModMenu.Assets.DrawPreview( details.preview, pad, pad, details.size )

	surface.SetFont( details.font )
	surface.SetTextColor( 255, 255, 255, 255 )
	for _, line in ipairs( details.lines ) do
		surface.SetTextPos( details.x, line.y )
		surface.DrawText( line.text )
	end

end

function PANEL:Paint( w, h )

	local t = GModMenu.Theme
	local root = GModMenu.Context.Root
	if ( !self.WebReady && IsValid( root ) && IsValid( root.Background ) ) then
		root.Background:DrawBackground( w, h, true )
	else
		surface.SetDrawColor( t.Colors.Ink )
		surface.DrawRect( 0, 0, w, h )
	end
	if ( self.WebReady ) then return end
	if ( self.Details ) then DrawDetails( self.Details, w, h ) end

end

function PANEL:ClearURL()

	if ( IsValid( self.Web ) ) then self.Web:Remove() end
	self.Web = nil
	self.WebReady = false
	self.DetailsSent = false
	self.LastStatus = nil
	self.NumDownloadables = 0

end

function PANEL:ShowURL( url, force )

	if ( !url || #url < 6 ) then return end
	if ( IsValid( self.Web ) && !force ) then return end
	self:ClearURL()
	if ( url:match( "^https?://" ) ) then
		local separator = string.find( url, "?", 1, true ) && "&" || "?"
		url = url .. separator .. "reload=" .. os.time()
	end

	local web = vgui.Create( "HTML", self )
	self.Web = web
	web:Dock( FILL )
	web:SetMouseInputEnabled( false )
	web:SetKeyboardInputEnabled( false )
	web:SetAlpha( 0 )
	web.OnDocumentReady = function( panel )

		if ( self.Web != panel ) then return end
		panel:SetAlpha( 255 )
		self.WebReady = true
		self.DetailsSent = false
		self.LastStatus = nil
		self.NumDownloadables = 0

	end
	web:OpenURL( url )

end

function PANEL:CheckDownloadTables()

	local count = NumDownloadables()
	if ( !count || count == self.NumDownloadables ) then return end
	local files = GetDownloadables()
	if ( !files ) then return end
	self.NumDownloadables = count

	local needed, total = 0, 0
	for _, filename in pairs( files ) do
		if ( !file.Exists( NormalizeDownload( filename ), "GAME" ) ) then needed = needed + 1 end
		total = total + 1
	end

	if ( needed == 0 ) then return end
	CallLoadingPage( self.Web, "SetFilesNeeded", needed )
	CallLoadingPage( self.Web, "SetFilesTotal", total )

end

function PANEL:UpdateLoadingPage()

	local web, details = self.Web, self.Details
	if ( !details || !self.WebReady || !IsValid( web ) || web:IsLoading() ) then return end

	if ( !self.DetailsSent ) then
		CallLoadingPage( web, "GameDetails", details.server, details.url, details.map, details.players,
			details.steamID, details.mode, GetConVarNumber( "snd_musicvolume" ), GetConVarString( "gmod_language" ), details.modeTitle )
		self.DetailsSent = true
	end

	local status = GetLoadStatus()
	if ( status && status != self.LastStatus ) then
		self.LastStatus = status
		status = NormalizeDownload( string.Trim( status ) )
		local filename = status:match( "%w+/%w+ %- (.+) is downloading" )
			or status:match( "Downloading '(.+)' via Workshop$" )
			or status:match( "Downloading (.+)" )
		if ( filename ) then
			CallLoadingPage( web, "DownloadingFile", filename )
		else
			CallLoadingPage( web, "SetStatusChanged", status )
		end
	end
	self:CheckDownloadTables()

end

function PANEL:Think()

	if ( !self.CheckedSingleplayer && IsHostingGame() ) then
		local map = string.StripExtension( GetConVarString( "host_map" ) )
		GameDetails( GetConVarString( "hostname" ), "", map, 1, 1, "", GetConVarString( "gamemode" ) )
		self.CheckedSingleplayer = true
	end

	if ( self.WebReady ) then self:UpdateLoadingPage() end

end

vgui.Register( "GModMenuLoadingPanel", PANEL, "EditablePanel" )

local function GetPanel()

	if ( !IsValid( singleton ) ) then singleton = vgui.Create( "GModMenuLoadingPanel" ) end
	return singleton

end

function GetLoadPanel()

	return GetPanel()

end

function IsInLoading()

	return IsValid( singleton ) && singleton:IsVisible()

end

function GameDetails( serverName, serverURL, mapName, maxPlayers, visiblePlayers, steamID, gamemode )

	if ( engine.IsPlayingDemo && engine.IsPlayingDemo() ) then return end
	if ( !gamemode || gamemode == "" ) then gamemode = engine.ActiveGamemode() end

	local panel = GetPanel()
	local map = tostring( mapName or "" )
	if ( map == "" && panel.Details ) then map = panel.Details.map end
	local server = tostring( serverName or "" )
	local id = tostring( steamID or "" )
	local url = tostring( serverURL or "" ):Replace( "%s", id ):Replace( "%m", map )
	local modeTitle = gamemode
	for _, entry in pairs( engine.GetGamemodes() ) do
		if ( entry.name != gamemode ) then continue end
		modeTitle = entry.title or gamemode
		break
	end

	local multiplayer = ( tonumber( maxPlayers ) or 1 ) > 1
	local preview = map != "" && GModMenu.Assets.GetMaterial( "maps/thumb/" .. map .. ".png" )
	if ( !GModMenu.Assets.IsMaterialReady( preview ) ) then preview = GModMenu.Assets.GetGamemodeIcon( gamemode ) end
	panel.Details = {
		server = server,
		map = map,
		url = url,
		players = tonumber( visiblePlayers ) or maxPlayers or 1,
		steamID = id,
		mode = gamemode,
		modeTitle = modeTitle,
		preview = preview
	}

	local cvar = GetConVar( "cl_enable_loadingurl" )
	if ( multiplayer && ( url:match( "^https?://" ) || url:match( "^asset://" ) ) && ( !cvar || cvar:GetBool() ) ) then
		panel:ShowURL( url, true )
	else
		panel:ClearURL()
	end
	panel:SetVisible( true )
	panel:MoveToFront()

end

hook.Add( "StartGame", "GModMenuLoadingPrepare", function()

	local game = GModMenu.Store.NewGame
	GameDetails( game.Settings.hostname, "", game.Map, game.MaxPlayers, 1, "", engine.ActiveGamemode() )

end )
