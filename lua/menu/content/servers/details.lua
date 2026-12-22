
local Servers = GModMenu.Store.Servers
local Theme = GModMenu.Theme
local Colors = Theme.Colors
local color_white = color_white or Colors.White
local Fonts = Theme.Fonts
local Style = Theme.NewGame
local Pad = Style.Pad
local Gap = Style.ControlGap
local RowHeight = Theme.Popups.CompactRowHeight
local TEXT_ALIGN_LEFT = draw.TEXT_ALIGN_LEFT
local TEXT_ALIGN_CENTER = draw.TEXT_ALIGN_CENTER
local TEXT_ALIGN_RIGHT = draw.TEXT_ALIGN_RIGHT

local function DrawColumns( w, y, name, score, time, heading )

	local font = heading && Fonts.Body || Fonts.Control
	local ink = heading && Style.Label || Style.Text
	local scoreX = math.floor( w * 0.54 )
	local nameW = math.max( 0, scoreX - Gap - 26 )

	draw.SimpleText( GModMenu.Layout.TruncateText( name, font, nameW ), font, Gap, y, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText( score, font, scoreX, y, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	draw.SimpleText( time, Fonts.Body, w - Gap, y, Style.Label, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )

end

local function FormatTime( seconds )

	seconds = math.max( 0, math.floor( seconds ) )
	local minutes = math.floor( seconds / 60 )
	if ( minutes < 60 ) then return string.format( "%02d:%02d", minutes, seconds % 60 ) end
	return string.format( "%d:%02d:%02d", math.floor( minutes / 60 ), minutes % 60, seconds % 60 )

end

local PANEL = {}

function PANEL:Init()

	self:SetMouseInputEnabled( true )
	self.Body = vgui.Create( "EditablePanel", self )
	self.Body:Dock( FILL )
	self.Body:DockPadding( Pad, Pad, Pad, Pad )
	self.Body:SetVisible( false )

	self.Header = vgui.Create( "EditablePanel", self.Body )
	self.Header:Dock( TOP )
	self.Header:SetTall( Style.Row + RowHeight * 2 )
	self.Header.Paint = function( _, w, h ) self:PaintHeader( w, h ) end

	self.Favorite = vgui.Create( "GModMenuButton", self.Header )
	self.Favorite:Dock( RIGHT )
	self.Favorite:DockMargin( 0, 0, 0, RowHeight * 2 )
	self.Favorite:SetWide( Style.Row )
	self.Favorite:UsePopupStyle( true )
	self.Favorite.Action = function()

		if ( self.Server && self.OnFavorite ) then self.OnFavorite( self.Server.address ) end

	end

	self.Address = vgui.Create( "GModMenuButton", self.Body )
	self.Address:Dock( TOP )
	self.Address:DockMargin( 0, Gap, 0, 0 )
	self.Address:SetTall( RowHeight )
	self.Address:SetTooltip( "#copy" )
	self.Address:SetFont( Fonts.Body )
	self.Address:SetIconMaterialAsset( GModMenu.Assets.GetMaterial( "icon16/page_copy.png" ), 16, 16, Colors.White )
	self.Address.Action = function()

		if ( self.Server ) then SetClipboardText( self.Server.address ) end

	end

	self.Stats = vgui.Create( "Panel", self.Body )
	self.Stats:Dock( TOP )
	self.Stats:SetTall( RowHeight + Pad * 2 )
	self.Stats.Paint = function( _, w, h ) self:PaintStats( w, h ) end

	self.Columns = vgui.Create( "Panel", self.Body )
	self.Columns:Dock( TOP )
	self.Columns:SetTall( RowHeight )
	self.Columns.Paint = function( _, w, h )

		draw.RoundedBox( Style.SmallRadius, 0, 0, w, h, Colors.Paper )
		DrawColumns( w - self:GetBarWidth(), h / 2, language.GetPhrase( "playerlist_name" ),
			language.GetPhrase( "playerlist_score" ), language.GetPhrase( "playerlist_time" ), true )

	end

	self.Join = vgui.Create( "GModMenuButton", self.Body )
	self.Join:Dock( BOTTOM )
	self.Join:DockMargin( 0, Gap, 0, 0 )
	self.Join:SetTall( Style.ButtonHeight )
	self.Join:UsePrimaryStyle( true )
	self.Join:SetFont( Fonts.Title )
	self.Join:BindLocalizationKey( "servers_join_server" )
	self.Join.Action = function()

		if ( self.Server && self.OnJoin ) then self.OnJoin( self.Server.pass && self.Password:GetValue() || "" ) end

	end

	self.Password = vgui.Create( "GModMenuTextEntry", self.Body )
	self.Password:Dock( BOTTOM )
	self.Password:DockMargin( 0, Gap, 0, 0 )
	self.Password:SetInputStyle( "password" )
	self.Password.OnEnter = self.Join.Action

	self.Players = vgui.Create( "GModMenuScrollPanel", self.Body )
	self.Players:Dock( FILL )
	self.Players.Paint = function( _, w, h )

		if ( self.Rows && #self.Rows > 0 ) then return end
		local key = self.Rows && "empty" || "ugc.loading"
		if ( !self.Rows && self.RequestTime && CurTime() - self.RequestTime > Theme.Servers.PollInterval ) then key = "timed_out" end
		draw.SimpleText( language.GetPhrase( key ), Fonts.Body, w / 2, h / 2, Style.Label, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	end

	-- One canvas for the whole scoreboard. Only draw rows in the viewport.
	self.Board = vgui.Create( "Panel", self.Players:GetCanvas() )
	self.Board:Dock( TOP )
	self.Board:SetMouseInputEnabled( false )
	self.Board.Paint = function( _, w ) self:PaintPlayers( w ) end
	self:RefreshLocalization()

end

function PANEL:GetBarWidth()

	local bar = self.Players:GetVBar()
	return bar.Enabled && bar:GetWide() + Theme.ScrollGap || 0

end

function PANEL:RefreshPlayers()

	local server = self.Server
	local rows = server && Servers.PlayersAddress == server.address && Servers.Players || nil
	if ( !rows && server && server.players == 0 ) then rows = {} end
	self.Rows = rows
	self.Board:SetTall( rows && #rows * RowHeight || 0 )
	self.Players:InvalidateLayout()

end

function PANEL:SetServer( server )

	if ( self.Server == server && self.Source == Servers.Source ) then return end
	local previous = self.Server
	local changed = self.Source != Servers.Source || !previous || !server || previous.address != server.address
	self.Source = Servers.Source
	self.Server = server
	self.Body:SetVisible( server != nil )

	if ( changed ) then
		self.RequestTime = server && CurTime() || nil
		self.Password:SetText( "" )
		self.Players:GetVBar():SetScroll( 0 )
	end
	if ( !server ) then
		self:RefreshPlayers()
		return
	end

	self.ModeIcon = GModMenu.Assets.GetGamemodeIcon( server.gamemode )
	self.Mode = GModMenu.ServerBrowser.GetGamemodeTitle( server.gamemode )
	self.Address:SetButtonText( server.address )
	self.Favorite.Active = server.favorite
	local icon = GModMenu.Assets.GetIcon( server.favorite && "favourite_server" || "favourite_server_del" )
	self.Favorite:SetIconMaterialAsset( icon, Theme.Icons.Medium, Theme.Icons.Medium, color_white )
	self.Favorite:SetTooltip( server.favorite && "#unfavorite_this_server" || "#favorite_this_server" )
	self.Password:SetVisible( server.pass )
	if ( !server.pass ) then self.Password:SetText( "" ) end
	self.Body:InvalidateLayout()
	self:RefreshPlayers()
	if ( changed ) then GModMenu.ServerBrowser.RequestPlayers( server.address ) end

end

function PANEL:PaintHeader( w, h )

	local server = self.Server
	if ( !server ) then return end
	local size = Theme.Icons.Gamemode
	local x = 0
	if ( GModMenu.Assets.IsMaterialReady( self.ModeIcon ) ) then
		surface.SetDrawColor( color_white )
		surface.SetMaterial( self.ModeIcon )
		surface.DrawTexturedRect( x, ( Style.Row - size ) / 2, size, size )
		x = x + size + Gap
	end

	local titleW = math.max( 0, w - x - self.Favorite:GetWide() - Gap )
	GModMenu.Layout.DrawHoverScrolledText( self.Header, server.name, Fonts.Title, x, Style.Row / 2, titleW, Style.Text, TEXT_ALIGN_CENTER )

	local status = ""
	if ( server.version_c < 0 ) then status = language.GetPhrase( "server_ver_old" ) end
	local statusW = GModMenu.Layout.MeasureTextWidth( status, Fonts.Body )
	local modeY = Style.Row + RowHeight / 2
	draw.SimpleText( status, Fonts.Body, w, modeY, Theme.Addons.StatusOff, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
	draw.SimpleText( GModMenu.Layout.TruncateText( self.Mode, Fonts.Control, w - statusW - Gap ), Fonts.Control, 0, modeY, Style.Label, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	local label = language.GetPhrase( "server_mapname" )
	local mapW = math.max( 0, w - GModMenu.Layout.MeasureTextWidth( label, Fonts.Body ) - Gap )
	draw.SimpleText( label, Fonts.Body, 0, h - RowHeight / 2, Style.Label, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText( GModMenu.Layout.TruncateText( server.map, Fonts.Body, mapW ), Fonts.Body, w, h - RowHeight / 2, Style.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )

end

function PANEL:PaintStats( w, h )

	local server = self.Server
	if ( !server ) then return end
	local ping = math.floor( server.ping )
	local color = ping > 150 && Theme.Addons.StatusOff || Theme.Servers.LowPing
	local pingText = ping .. " ms"
	local count = language.GetPhrase( "server_players" ) .. "  " .. server.players .. " / " .. server.maxplayers
	if ( GModMenu.Layout.MeasureTextWidth( count, Fonts.Control ) + Gap + GModMenu.Layout.MeasureTextWidth( pingText, Fonts.Body ) > w ) then
		count = server.players .. " / " .. server.maxplayers
	end
	draw.SimpleText( count, Fonts.Control, 0, 21, Style.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText( pingText, Fonts.Body, w, 21, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )

	local fraction = math.Clamp( server.players / math.max( server.maxplayers, 1 ), 0, 1 )
	draw.RoundedBox( 2, 0, h - Pad, w, 5, Colors.Paper )
	if ( fraction > 0 ) then draw.RoundedBox( 2, 0, h - Pad, math.max( 4, w * fraction ), 5, Colors.Accent ) end

end

function PANEL:PaintPlayers( w )

	if ( !self.Rows ) then return end
	local scroll = self.Players:GetVBar():GetScroll()
	local first = math.floor( scroll / RowHeight ) + 1
	local last = math.ceil( ( scroll + self.Players:GetTall() ) / RowHeight )
	for i = first, math.min( last, #self.Rows ) do
		local player = self.Rows[ i ]
		local y = ( i - 1 ) * RowHeight
		if ( i % 2 == 0 ) then
			surface.SetDrawColor( Theme.Servers.Stripe )
			surface.DrawRect( 0, y, w, RowHeight )
		end
		DrawColumns( w, y + RowHeight / 2, player.name, tostring( player.score ), FormatTime( player.time ) )
	end

end

function PANEL:RefreshLocalization()

	self.Password:SetPlaceholderText( language.GetPhrase( "password" ) )

end

function PANEL:ApplyFrame( x, y, w, h )

	self:SetPos( x, y )
	self:SetSize( w, h )

end

function PANEL:Paint( w, h )

	draw.RoundedBox( Style.PanelRadius, 0, Style.SmallRadius, w, h - Style.SmallRadius, Style.Shadow )
	draw.RoundedBox( Style.PanelRadius, 0, 0, w, h, Style.Panel )
	if ( self.Server ) then return end
	local key = Servers.Refreshing && "ugc.loading" || "join_a_server"
	draw.SimpleText( language.GetPhrase( key ), Fonts.Title, w / 2, h / 2, Style.Label, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

end

vgui.Register( "GModMenuServerDetails", PANEL, "EditablePanel" )
