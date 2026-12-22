
local NewGame = GModMenu.Store.NewGame

local Loading = {}

local PANEL = {}

local CARD = {}

local singleton = nil

local function Normalize( value )

	return tostring( value or "" )

end

local function BuildMonogram( name )

	local parts = string.Split( Normalize( name ), "_" )
	local monogram = ""
	for i = 1, math.min( 2, #parts ) do monogram = monogram .. string.upper( string.sub( parts[ i ], 1, 1 ) ) end
	if ( monogram == "" ) then monogram = "GM" end

	return monogram

end

local function IsCustomURL( url )

	if ( !url || url == "" ) then return false end
	return string.sub( url, 1, 4 ) == "http" || string.sub( url, 1, 8 ) == "asset://"

end

local function CacheBust( url )

	if ( string.sub( url, 1, 4 ) != "http" ) then return url end

	local separator = "?"
	if ( string.find( url, "?", 1, true ) ) then separator = "&" end

	return url .. separator .. "reload=" .. os.time()

end

function CARD:Paint( w, h )

	local panel = self:GetParent()

	local t = GModMenu.Theme
	local load = t.Loading
	local pad = load.Pad
	local icon = math.min( load.Icon, h - pad * 2 )
	local textX = pad + icon + load.Gap
	local textW = math.max( 0, w - textX - pad )
	local font = t.Fonts.Control

	surface.SetFont( font )
	local _, fontH = surface.GetTextSize( "Wg" )

	local rows = {
		{ "Server:", panel.ServerName },
		{ "Map:", panel.ServerMap },
		{ "Gamemode:", panel.NiceGamemode }
	}
	local band = fontH + t.Spacing.M * 3
	local blockH = ( #rows - 1 ) * band + fontH
	local textY = pad + math.max( 0, ( icon - blockH ) / 2 )

	draw.RoundedBox( t.Radius, 0, 0, w, h, load.Fill )

	draw.RoundedBox( t.NewGame.MapThumbRadius, pad, pad, icon, icon, t.NewGame.Category )
	if ( GModMenu.Assets.IsMaterialReady( panel.IconMaterial ) ) then
		surface.SetMaterial( panel.IconMaterial )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawTexturedRect( pad, pad, icon, icon )
	else
		draw.SimpleText( BuildMonogram( panel.MapName ), font, pad + icon / 2, pad + icon / 2, load.Placeholder, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
	end

	for i, row in ipairs( rows ) do

		local y = textY + ( i - 1 ) * band
		local label = GModMenu.Layout.TruncateText( row[ 1 ], font, textW )
		local labelW = GModMenu.Layout.MeasureTextWidth( label, font )
		local value = GModMenu.Layout.TruncateText( row[ 2 ], font, math.max( 0, textW - labelW - t.Spacing.S ) )

		draw.SimpleText( label, font, textX, y, load.Label, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_TOP )
		draw.SimpleText( value, font, textX + labelW + t.Spacing.S, y, load.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_TOP )

	end

end

vgui.Register( "GModMenuLoadingCard", CARD, "Panel" )

function PANEL:Init()

	self:SetSize( ScrW(), ScrH() )
	self:SetZPos( 2000 )
	self:SetMouseInputEnabled( false )
	self:SetKeyboardInputEnabled( false )

	self.MapName = ""
	self.IconMaterial = nil
	self.ServerName = ""
	self.ServerURL = ""
	self.ServerMap = ""
	self.Gamemode = ""
	self.NiceGamemode = ""
	self.Active = false
	self.CheckedSingleplayer = false
	self.Web = nil
	self.WebURL = nil
	self.LastScreenW = ScrW()
	self.LastScreenH = ScrH()

	self.Background = vgui.Create( "GModMenuBackground", self )
	self.Background:SetZPos( 0 )
	self.Background:SetBackdrop()

	self.Card = vgui.Create( "GModMenuLoadingCard", self )
	self.Card:SetZPos( 10 )
	self.Card:SetMouseInputEnabled( false )
	self.Card:SetKeyboardInputEnabled( false )

end

function PANEL:PerformLayout()

	self:SetSize( ScrW(), ScrH() )

	self.Background:SetPos( 0, 0 )
	self.Background:SetSize( ScrW(), ScrH() )

	if ( IsValid( self.Web ) ) then
		self.Web:SetPos( 0, 0 )
		self.Web:SetSize( ScrW(), ScrH() )
	end

	local load = GModMenu.Theme.Loading
	local edge = math.min( load.Edge, math.floor( ScrW() / 4 ) )
	local width = math.min( load.Width, ScrW() - edge * 2 )
	local height = math.min( load.Height, ScrH() - edge * 2 )

	self.Card:SetPos( edge, edge )
	self.Card:SetSize( math.max( 320, width ), math.max( 180, height ) )

end

function PANEL:SetMap( name )

	self.MapName = Normalize( name )
	self.IconMaterial = nil

	if ( self.MapName != "" ) then
		local mat = GModMenu.Assets.GetMaterial( "maps/thumb/" .. self.MapName .. ".png" )
		if ( GModMenu.Assets.IsMaterialReady( mat ) ) then self.IconMaterial = mat end
	end

	self:RefreshBackground()

end

function PANEL:RefreshBackground()

	if ( self.MapName == "" || !GModMenu.Backdrop.ShowMap( self.MapName, "none" ) ) then
		if ( GModMenu.Backdrop.MapName ) then GModMenu.Backdrop.ShowMenu( "none" ) end
	end

	self.Background:SetBackdrop()
	if ( !IsValid( self.Web ) || !self.Web:IsVisible() ) then self.Background:SetVisible( true ) end

end

function PANEL:ClearURL()

	if ( IsValid( self.Web ) ) then self.Web:Remove() end
	self.Web = nil
	self.WebURL = nil
	self.WebReady = false
	self.OldStatus = nil
	self.NumDownloadables = 0
	self.Card:SetVisible( true )
	self.Background:SetVisible( true )

end

function PANEL:ShowURL( url, force )

	url = Normalize( url )
	if ( string.len( url ) < 6 ) then return end

	if ( IsValid( self.Web ) && !force && self.WebURL == url && self.Web:IsVisible() ) then return end

	self:ClearURL()
	self.ServerURL = url
	self.WebURL = url

	self.Web = vgui.Create( "HTML", self )
	self.Web:SetZPos( 20 )
	self.Web:SetMouseInputEnabled( false )
	self.Web:SetKeyboardInputEnabled( false )
	self.Web.OnDocumentReady = function( web )

		if ( self.Web != web ) then return end
		self.WebReady = true
		self.DetailsSent = false
		self.OldStatus = nil
		self.NumDownloadables = 0

	end

	self:PerformLayout()
	self.Web:OpenURL( CacheBust( url ) )
	self.Web:SetVisible( true )

	self.Card:SetVisible( false )
	self.Background:SetVisible( false )

	self:SetVisible( true )
	self:MoveToFront()

end

function PANEL:ApplyDetails( serverName, serverURL, mapName, maxPlayers, visiblePlayers, steamID, gamemode )

	self.ServerName = Normalize( serverName )
	self.ServerURL = Normalize( serverURL )
	self.VisiblePlayers = tonumber( visiblePlayers ) or maxPlayers
	self.SteamID = Normalize( steamID )
	self.DetailsSent = false
	self.ServerMap = Normalize( mapName )
	if ( self.ServerMap == "" ) then self.ServerMap = self.MapName end

	if ( self.ServerMap != "" ) then self:SetMap( self.ServerMap ) end

	self.Gamemode = Normalize( gamemode )
	self.NiceGamemode = self.Gamemode

	for _, entry in pairs( engine.GetGamemodes() ) do
		if ( self.Gamemode == entry.name ) then
			self.NiceGamemode = entry.title or entry.name
			break
		end
	end

end

local function CallLoadingPage( web, method, ... )

	local args = util.TableToJSON( { ... } )
	web:RunJavascript( string.format( [[if ( typeof window.%s === "function" ) window.%s.apply( window, %s );]], method, method, args ) )

end

local function NormalizeDownload( value )

	return ( value:gsub( "\\", "/" ):gsub( "%.bz2", "" ):gsub( "%.ztmp", "" ) )

end

function PANEL:CheckForStatusChanges()

	local status = GetLoadStatus()
	if ( !status || self.OldStatus == status ) then return end
	self.OldStatus = status

	status = NormalizeDownload( string.Trim( status ) )
	local filename = status:match( "%w+/%w+ %- (.+) is downloading" )
		or status:match( "Downloading '(.+)' via Workshop$" )
		or status:match( "Downloading (.+)" )

	if ( filename ) then
		CallLoadingPage( self.Web, "DownloadingFile", filename )
	else
		CallLoadingPage( self.Web, "SetStatusChanged", status )
	end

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

	if ( !self.WebReady || self.Web:IsLoading() ) then return end

	if ( !self.DetailsSent ) then
		CallLoadingPage( self.Web, "GameDetails", self.ServerName, self.ServerURL, self.ServerMap,
			self.VisiblePlayers, self.SteamID, self.Gamemode, GetConVarNumber( "snd_musicvolume" ),
			GetConVarString( "gmod_language" ), self.NiceGamemode )
		self.DetailsSent = true
	end

	self:CheckForStatusChanges()
	self:CheckDownloadTables()

end

function PANEL:OnActivate()

	self.Active = true
	self.CheckedSingleplayer = false
	GModMenu.Backdrop.SetAnimationOwner( "loading" )
	self:SetSize( ScrW(), ScrH() )

	if ( !IsValid( self.Web ) || !self.Web:IsVisible() ) then
		self.Card:SetVisible( true )
		self.Background:SetVisible( true )
		self:RefreshBackground()
	end

	self:SetVisible( true )
	self:MoveToFront()

end

function PANEL:OnDeactivate()

	self.Active = false
	GModMenu.Backdrop.SetAnimationOwner( "root" )

	self:ClearURL()

	if ( GModMenu.Pages.GetActiveName() == "newgame" ) then
		GModMenu.Pages.Show( "main" )
	elseif ( GModMenu.Backdrop.MapName ) then
		GModMenu.Backdrop.ShowMenu( "none" )
	end

	self:SetVisible( false )
	system.FlashWindow()

end

function PANEL:OnScreenSizeChanged()

	self:SetSize( ScrW(), ScrH() )
	self:InvalidateLayout( true )

end

function PANEL:Think()

	if ( !self.Active && !self:IsVisible() ) then return end

	local sw, sh = ScrW(), ScrH()
	if ( sw != self.LastScreenW || sh != self.LastScreenH ) then
		self.LastScreenW = sw
		self.LastScreenH = sh
		self:OnScreenSizeChanged()
	end

	if ( IsValid( self.Web ) && self.Web:IsVisible() ) then
		self:UpdateLoadingPage()
	else
		GModMenu.Backdrop.Advance()
		self.Background:SetBackdrop()
	end

	if ( self.CheckedSingleplayer || !IsHostingGame() ) then return end

	local map = GetConVarString( "host_map" )
	map = string.StripExtension( map )
	GameDetails( GetConVarString( "hostname" ), "", map, 1, 1, "", GetConVarString( "gamemode" ) )
	self.CheckedSingleplayer = true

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

	serverURL = Normalize( serverURL )
	serverURL = serverURL:Replace( "%s", Normalize( steamID ) )
	serverURL = serverURL:Replace( "%m", Normalize( mapName ) )

	local panel = GetPanel()
	GModMenu.Backdrop.SetAnimationOwner( "loading" )
	local cvar = GetConVar( "cl_enable_loadingurl" )
	if ( maxPlayers > 1 && IsCustomURL( serverURL ) && ( !cvar || cvar:GetBool() ) ) then
		panel:ShowURL( serverURL, true )
	else
		panel:ClearURL()
	end

	panel:ApplyDetails( serverName, serverURL, mapName, maxPlayers, visiblePlayers, steamID, gamemode )
	panel:SetVisible( true )
	panel:MoveToFront()

end

function Loading.Prepare( mapName, maxPlayers )

	local hostname = NewGame.Settings.hostname
	if ( hostname == "" ) then hostname = "Garry's Mod" end

	local players = maxPlayers or NewGame.MaxPlayers
	local panel = GetPanel()
	GModMenu.Backdrop.SetAnimationOwner( "loading" )
	panel:ClearURL()

	panel.Background:SetVisible( true )

	panel:SetMap( mapName )
	panel:ApplyDetails( hostname, "", panel.MapName, players, 1, "", engine.ActiveGamemode() )
	panel.Active = true
	panel:SetSize( ScrW(), ScrH() )
	panel:SetVisible( true )
	panel:MoveToFront()

	return panel

end

hook.Add( "StartGame", "GModMenuLoadingPrepare", function()

	Loading.Prepare( NewGame.Map, NewGame.MaxPlayers )

end )

GModMenu.Loading = Loading
