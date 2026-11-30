local PLAYER = {}

function PLAYER:Init()

	self:SetTall( GModMenuTheme.Popups.CompactRowHeight )
	self:SetMouseInputEnabled( false )
	self.Player = nil

end

function PLAYER:SetPlayerData( data )
	self.Player = data or {}
end

function PLAYER:Paint( w, h )

	local player = self.Player
	if ( !player ) then return end

	local t = GModMenuTheme
	local ng = t.NewGame
	local pad = t.Spacing.S
	local scoreX = math.floor( w * 0.62 )
	local timeX = w - pad

	draw.SimpleText( GModMenuLayout.TruncateText( player.name, t.Fonts.Control, math.max( 0, scoreX - pad * 2 ) ), t.Fonts.Control, pad, h / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	draw.SimpleText( tostring( player.score ), t.Fonts.Control, scoreX, h / 2, ng.Text, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
	draw.SimpleText( tostring( math.floor( player.time ) ), t.Fonts.Control, timeX, h / 2, ng.Text, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )

end

vgui.Register( "GModMenuServerPlayerRow", PLAYER, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	local t = GModMenuTheme

	self:SetMouseInputEnabled( true )
	self.Server = nil
	self.OnJoin = nil
	self.OnFavorite = nil
	self.FavoriteIcon = GModMenuAssets.GetIcon( "favourite_server" )
	self.FavoriteOffIcon = GModMenuAssets.GetIcon( "favourite_server_del" )

	self.Players = vgui.Create( "GModMenuScrollPanel", self )
	self.Players.Paint = function() end

	self.Password = vgui.Create( "GModMenuTextEntry", self )
	self.Password:SetFont( t.Fonts.Control )
	self.Password:SetPlaceholderText( language.GetPhrase( "password" ) )

	self.Join = vgui.Create( "GModMenuButton", self )
	self.Join:UsePrimaryStyle( true )
	self.Join:BindLocalizationKey( "servers_join_server" )
	self.Join:SetTall( t.NewGame.ButtonHeight )
	self.Join.Action = function()
		if ( self.OnJoin ) then self.OnJoin( self.Password:GetValue() ) end
	end

end

function PANEL:SetServer( server )

	local address = server && server.address or ""
	local changed = !self.Server || self.Server.address != address
	self.Server = server

	if ( changed ) then
		self.Password:SetText( "" )
		if ( address != "" ) then GModMenuServerBrowser.RequestPlayers( address ) end
	end

end

function PANEL:GetFavoriteBounds( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local s = t.Icons.Small
	local inset = ng.Pad
	return w - inset - s, inset, s, s

end

function PANEL:ApplyFrame( x, y, w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local config = t.Servers
	local pad = ng.Pad

	self:SetPos( x, y )
	self:SetSize( w, h )

	local joinY = h - pad - ng.ButtonHeight
	local passwordY = joinY - ng.ControlGap - ng.TextHeight
	local infoRows = 4
	local listY = pad + t.Icons.Gamemode + ng.ControlGap + infoRows * ng.CaptionHeight + ng.ControlGap

	self.Players:SetPos( pad, listY )
	self.Players:SetSize( math.max( 0, w - pad * 2 ), math.max( 0, passwordY - ng.ControlGap - listY ) )

	self.Password:SetPos( pad, passwordY )
	self.Password:SetSize( math.max( 0, w - pad * 2 ), ng.TextHeight )

	self.Join:SetPos( pad, joinY )
	self.Join:SetSize( math.max( 0, w - pad * 2 ), ng.ButtonHeight )

	self:RefreshPlayers()

end

function PANEL:Paint( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame

	draw.RoundedBox( ng.PanelRadius, 0, ng.SmallRadius, w, h - ng.SmallRadius, ng.Shadow )
	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Panel )

	local server = self.Server
	if ( !server ) then
		draw.SimpleText( language.GetPhrase( "join_a_server" ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		return
	end

	local config = t.Servers
	local pad = ng.Pad
	local iconSize = t.Icons.Gamemode
	local favX, favY, favSize = self:GetFavoriteBounds( w, h )
	local titleW = math.max( 0, favX - ng.ControlGap - pad - iconSize - t.Spacing.M )

	local gamemodeIcon = GModMenuAssets.GetGamemodeIcon( server.gamemode )
	if ( GModMenuAssets.IsMaterialReady( gamemodeIcon ) ) then
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( gamemodeIcon )
		surface.DrawTexturedRect( pad, pad, iconSize, iconSize )
	end

	local titleX = pad + iconSize + t.Spacing.M
	draw.SimpleText( GModMenuLayout.TruncateText( server.name, t.Fonts.Title, titleW ), t.Fonts.Title, titleX, pad + iconSize / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	local favIcon = server.favorite && self.FavoriteIcon || self.FavoriteOffIcon
	if ( GModMenuAssets.IsMaterialReady( favIcon ) ) then
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( favIcon )
		surface.DrawTexturedRect( favX, favY, favSize, favSize )
	end

	local info = {
		{ label = language.GetPhrase( "server_mapname" ), value = server.map or "" },
		{ label = language.GetPhrase( "server_players" ), value = server.players .. " / " .. server.maxplayers },
		{ label = language.GetPhrase( "server_ping" ), value = math.floor( server.ping ) .. " ms" },
		{ label = "IP", value = server.address or "" }
	}

	local y = pad + iconSize + ng.ControlGap
	local labelW = 72
	local rowH = ng.CaptionHeight
	for id, row in ipairs( info ) do
		local ry = y + ( id - 1 ) * rowH
		draw.SimpleText( row.label, ng.ControlFont, pad, ry + rowH / 2, ng.Label, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		local valueW = math.max( 0, w - pad * 2 - labelW )
		local value = GModMenuLayout.TruncateText( row.value, ng.ControlFont, valueW )
		draw.SimpleText( value, ng.ControlFont, pad + labelW, ry + rowH / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	end

	if ( server.version_c < 0 ) then
		local warnY = y + #info * rowH
		draw.SimpleText( language.GetPhrase( "server_ver_old" ), t.Fonts.Body, pad, warnY, t.Colors.Severity2, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	end

end

function PANEL:RefreshPlayers()

	local scroll = self.Players:GetVBar():GetScroll()
	self.Players:Clear()

	local server = self.Server
	if ( !server || GModMenuStore.ServerPlayersAddress != server.address ) then
		self.Players:InvalidateLayout( true )
		self.Players:PerformLayoutInternal()
		self.Players:GetVBar():SetScroll( 0 )
		return
	end

	local rows = GModMenuStore.ServerPlayers
	local t = GModMenuTheme
	local step = t.Popups.CompactRowHeight + t.Spacing.XS
	local headerH = t.Popups.CompactRowHeight + t.Spacing.XS
	local canvasTall = headerH + #rows * t.Popups.CompactRowHeight + math.max( 0, #rows - 1 ) * t.Spacing.XS

	self.Players:InvalidateLayout( true )
	self.Players:PerformLayoutInternal()
	local rowW = math.max( 0, self.Players:GetCanvas():GetWide() )

	local header = vgui.Create( "EditablePanel", self.Players:GetCanvas() )
	header:SetSize( rowW, t.Popups.CompactRowHeight )
	header:SetPos( 0, 0 )
	header.Paint = function( _, w, h )
		local ng = t.NewGame
		local pad = t.Spacing.S
		local scoreX = math.floor( w * 0.62 )
		local timeX = w - pad
		surface.SetDrawColor( t.Colors.PopupBorder )
		surface.DrawRect( 0, h - 1, w, 1 )
		draw.SimpleText( language.GetPhrase( "playerlist_name" ), t.Fonts.Body, pad, h / 2, ng.Label, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		draw.SimpleText( language.GetPhrase( "playerlist_score" ), t.Fonts.Body, scoreX, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		draw.SimpleText( language.GetPhrase( "playerlist_time" ), t.Fonts.Body, timeX, h / 2, ng.Label, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )
	end

	for id, data in ipairs( rows ) do
		local row = vgui.Create( "GModMenuServerPlayerRow", self.Players:GetCanvas() )
		row:SetSize( rowW, t.Popups.CompactRowHeight )
		row:SetPos( 0, headerH + ( id - 1 ) * step )
		row:SetPlayerData( data )
	end

	self.Players:GetCanvas():SetTall( canvasTall )
	self.Players:InvalidateLayout( true )
	self.Players:PerformLayoutInternal()
	local bar = self.Players:GetVBar()
	local maxScroll = math.max( 0, self.Players:GetCanvas():GetTall() - self.Players:GetTall() )
	bar:SetScroll( math.Clamp( scroll, 0, maxScroll ) )

end

function PANEL:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || !self.Server ) then return end

	local px, py = self:LocalToScreen( 0, 0 )
	local mx, my = gui.MouseX() - px, gui.MouseY() - py
	local favX, favY, favW, favH = self:GetFavoriteBounds( self:GetWide(), self:GetTall() )
	if ( mx >= favX && mx <= favX + favW && my >= favY && my <= favY + favH && self.OnFavorite ) then
		self.OnFavorite( self.Server.address )
		return true
	end

end

function PANEL:RefreshLocalization()

	self.Password:SetPlaceholderText( language.GetPhrase( "password" ) )
	self:RefreshPlayers()

end

vgui.Register( "GModMenuServerDetails", PANEL, "EditablePanel" )
