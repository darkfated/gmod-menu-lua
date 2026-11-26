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

function CARD:Paint( w, h )

	local panel = self:GetParent()
	if ( !IsValid( panel ) ) then return end

	local t = GModMenuTheme
	local load = t.Loading
	local pad = load.Pad
	local icon = math.min( load.Icon, h - pad * 2 )
	local textX = pad + icon + load.Gap
	local textW = math.max( 0, w - textX - pad )
	local font = t.Fonts.Control

	surface.SetFont( font )
	local _, fontH = surface.GetTextSize( "Wg" )
	local band = math.max( fontH + t.Spacing.XS, icon / 4 )

	local players = panel.MaxPlayers > 0 && ( panel.MaxPlayersVisible .. " / " .. panel.MaxPlayers ) || tostring( panel.MaxPlayersVisible )
	local rows = {
		{ "Server:", panel.ServerName },
		{ "Map:", panel.ServerMap },
		{ "Gamemode:", panel.NiceGamemode },
		{ "Players:", players }
	}

	draw.RoundedBox( t.Radius, 0, 0, w, h, load.Fill )

	draw.RoundedBox( t.NewGame.MapThumbRadius, pad, pad, icon, icon, t.NewGame.Category )
	if ( GModMenuAssets.IsMaterialReady( panel.IconMaterial ) ) then
		surface.SetMaterial( panel.IconMaterial )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawTexturedRect( pad, pad, icon, icon )
	else
		draw.SimpleText( BuildMonogram( panel.MapName ), font, pad + icon / 2, pad + icon / 2, load.Placeholder, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
	end

	for i, row in ipairs( rows ) do

		local y = pad + ( i - 1 ) * band + ( band - fontH ) / 2
		local label = GModMenuLayout.TruncateText( row[ 1 ], font, textW )
		local labelW = GModMenuLayout.MeasureTextWidth( label, font )
		local value = GModMenuLayout.TruncateText( row[ 2 ], font, math.max( 0, textW - labelW - t.Spacing.S ) )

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
	self.MaxPlayers = 0
	self.MaxPlayersVisible = 0
	self.Active = false
	self.CheckedSingleplayer = false
	self.Web = nil
	self.LastScreenW = ScrW()
	self.LastScreenH = ScrH()

	self.Background = vgui.Create( "GModMenuBackground", self )
	self.Background:SetZPos( 0 )
	self.Background:SetFill( GModMenuBackdrop.GetFill() )
	self.Background:SetGradient( GModMenuBackdrop.GetGradient() )
	self.Background:SetLayers( GModMenuBackdrop.GetLayers() )

	self.Card = vgui.Create( "GModMenuLoadingCard", self )
	self.Card:SetZPos( 10 )
	self.Card:SetMouseInputEnabled( false )
	self.Card:SetKeyboardInputEnabled( false )

end

function PANEL:PerformLayout()

	self:SetSize( ScrW(), ScrH() )

	if ( IsValid( self.Background ) ) then
		self.Background:SetPos( 0, 0 )
		self.Background:SetSize( ScrW(), ScrH() )
	end

	if ( IsValid( self.Web ) ) then
		self.Web:SetPos( 0, 0 )
		self.Web:SetSize( ScrW(), ScrH() )
	end

	if ( !IsValid( self.Card ) ) then return end

	local load = GModMenuTheme.Loading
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
		local mat = GModMenuAssets.GetMaterial( "maps/thumb/" .. self.MapName .. ".png" )
		if ( GModMenuAssets.IsMaterialReady( mat ) ) then self.IconMaterial = mat end
	end

	self:RefreshBackground()

end

function PANEL:RefreshBackground()

	if ( !IsValid( self.Background ) ) then return end

	if ( self.MapName == "" ) then
		GModMenuBackdrop.ClearMapOverride()
	else
		GModMenuBackdrop.ShowMap( self.MapName )
	end

	self.Background:SetFill( GModMenuBackdrop.GetFill() )
	self.Background:SetGradient( GModMenuBackdrop.GetGradient() )
	self.Background:SetLayers( GModMenuBackdrop.GetLayers() )
	if ( !IsValid( self.Web ) ) then self.Background:SetVisible( true ) end

end

function PANEL:ShowURL( url, force )

	url = Normalize( url )
	if ( string.len( url ) < 6 ) then return end

	if ( IsValid( self.Web ) && !force ) then return end
	if ( IsValid( self.Web ) ) then self.Web:Remove() end

	self.ServerURL = url

	self.Web = vgui.Create( "HTML", self )
	self.Web:SetZPos( 20 )
	self.Web:SetMouseInputEnabled( false )
	self.Web:SetKeyboardInputEnabled( false )
	self.Web:SetSize( ScrW(), ScrH() )
	self.Web:OpenURL( url )

	if ( IsValid( self.Card ) ) then self.Card:SetVisible( false ) end
	if ( IsValid( self.Background ) ) then self.Background:SetVisible( false ) end

	self:SetVisible( true )
	self:MoveToFront()

end

function PANEL:ApplyDetails( serverName, serverURL, mapName, maxPlayers, visiblePlayers, steamID, gamemode )

	self.ServerName = Normalize( serverName )
	self.ServerURL = Normalize( serverURL )
	self.ServerMap = Normalize( mapName )
	if ( self.ServerMap == "" ) then self.ServerMap = self.MapName end

	if ( self.ServerMap != self.MapName ) then self:SetMap( self.ServerMap ) end

	self.Gamemode = Normalize( gamemode )
	self.NiceGamemode = self.Gamemode

	for _, entry in pairs( engine.GetGamemodes() ) do
		if ( self.Gamemode == entry.name ) then
			self.NiceGamemode = entry.title or entry.name
			break
		end
	end

	self.MaxPlayers = math.max( 0, math.floor( tonumber( maxPlayers ) or 0 ) )
	self.MaxPlayersVisible = math.max( 0, math.floor( tonumber( visiblePlayers ) or 1 ) )
	if ( self.MaxPlayers > 0 ) then self.MaxPlayersVisible = math.min( self.MaxPlayersVisible, self.MaxPlayers ) end

end

function PANEL:OnActivate()

	self.Active = true
	self.CheckedSingleplayer = false
	GModMenuBackdrop.SetAnimationOwner( "loading" )
	self:SetSize( ScrW(), ScrH() )

	if ( !IsValid( self.Web ) ) then
		if ( IsValid( self.Card ) ) then self.Card:SetVisible( true ) end
		if ( IsValid( self.Background ) ) then self.Background:SetVisible( true ) end
		self:RefreshBackground()
	end

	self:SetVisible( true )
	self:MoveToFront()

end

function PANEL:OnDeactivate()

	self.Active = false
	GModMenuBackdrop.SetAnimationOwner( "root" )

	if ( IsValid( self.Web ) ) then
		self.Web:Remove()
		self.Web = nil
	end

	if ( IsValid( self.Card ) ) then self.Card:SetVisible( true ) end
	if ( IsValid( self.Background ) ) then self.Background:SetVisible( true ) end
	if ( GModMenuPages && GModMenuPages.GetActiveName() != "newgame" ) then GModMenuBackdrop.ClearMapOverride() end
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

	if ( !IsValid( self.Web ) && IsValid( self.Background ) ) then
		GModMenuBackdrop.Advance()
		self.Background:SetFill( GModMenuBackdrop.GetFill() )
		self.Background:SetGradient( GModMenuBackdrop.GetGradient() )
		self.Background:SetLayers( GModMenuBackdrop.GetLayers() )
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
	GModMenuBackdrop.SetAnimationOwner( "loading" )

	if ( maxPlayers > 1 && IsCustomURL( serverURL ) ) then
		local cvar = GetConVar( "cl_enable_loadingurl" )
		if ( !cvar || cvar:GetBool() ) then panel:ShowURL( serverURL, true ) end
	end

	panel:ApplyDetails( serverName, serverURL, mapName, maxPlayers, visiblePlayers, steamID, gamemode )
	panel:SetVisible( true )
	panel:MoveToFront()

end

function Loading.Prepare( mapName, maxPlayers )

	local hostname = GModMenuStore.ServerSettings.hostname
	if ( !hostname || hostname == "" ) then hostname = "Garry's Mod" end

	local players = maxPlayers or GModMenuStore.MaxPlayers
	local panel = GetPanel()
	GModMenuBackdrop.SetAnimationOwner( "loading" )

	if ( IsValid( panel.Web ) ) then
		panel.Web:Remove()
		panel.Web = nil
	end

	if ( IsValid( panel.Card ) ) then panel.Card:SetVisible( true ) end
	if ( IsValid( panel.Background ) ) then panel.Background:SetVisible( true ) end

	panel:SetMap( mapName )
	panel:ApplyDetails( hostname, "", panel.MapName, players, 1, "", engine.ActiveGamemode() )
	panel.Active = true
	panel:SetSize( ScrW(), ScrH() )
	panel:SetVisible( true )
	panel:MoveToFront()

	return panel

end

hook.Add( "StartGame", "GModMenuLoadingPrepare", function()

	Loading.Prepare( GModMenuStore.Map, GModMenuStore.MaxPlayers )

end )

GModMenuLoading = Loading
