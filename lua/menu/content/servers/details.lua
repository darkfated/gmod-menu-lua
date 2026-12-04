local ROW_PAD = 20

local PLAYER = {}

function PLAYER:Init()

	self:SetTall( GModMenuTheme.Popups.CompactRowHeight )
	self:SetMouseInputEnabled( false )
	self.Player = nil

end

function PLAYER:SetPlayerData( data )

	self.Player = data

end

function PLAYER:Paint( w, h )

	local player = self.Player
	if ( !player ) then return end

	local t = GModMenuTheme
	local ng = t.NewGame
	local scoreX = math.floor( w * 0.62 )
	local timeX = w - ROW_PAD

	surface.SetDrawColor( 0, 0, 0, 16 )
	surface.DrawRect( 0, h - 1, w, 1 )

	local nameW = math.max( 0, scoreX - ROW_PAD * 2 )
	draw.SimpleText( GModMenuLayout.TruncateText( player.name, t.Fonts.Control, nameW ), t.Fonts.Control, ROW_PAD, h / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	draw.SimpleText( tostring( player.score ), t.Fonts.Control, scoreX, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
	draw.SimpleText( tostring( math.floor( player.time ) ), t.Fonts.Control, timeX, h / 2, ng.Label, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )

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
		self:RefreshPlayers()
	end

	self:InvalidateLayout( true )

end

function PANEL:GetFavoriteBounds( w )

	local t = GModMenuTheme
	local s = t.Icons.Small
	local inset = t.Addons.DetailsPad
	return w - inset - s, inset, s, s

end

function PANEL:GetLayout( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local cfg = t.Addons
	local pad = cfg.DetailsPad
	local innerW = math.max( 0, w - pad * 2 )
	local gap = ng.ControlGap
	local joinY = h - pad - ng.ButtonHeight
	local passwordY = joinY - gap - ng.TextHeight
	local listBottom = passwordY - gap
	local chipH = cfg.ChipHeight
	local infoRowH = ng.CaptionHeight
	local infoH = infoRowH * 3
	local server = self.Server
	local oldVersion = server && ( server.version_c or 0 ) < 0

	local iconSize = t.Icons.Small
	local favX = w - pad - t.Icons.Small
	local titleX = pad + iconSize + gap
	local titleW = math.max( 0, favX - gap - titleX )

	local layout = {
		pad = pad,
		innerW = innerW,
		joinY = joinY,
		passwordY = passwordY,
		titleH = iconSize,
		titleX = titleX,
		titleW = titleW,
		chipH = chipH,
		infoRowH = infoRowH,
		chipY = pad,
		infoY = pad,
		warningY = 0,
		listY = pad,
		listH = math.max( 0, listBottom - pad )
	}

	if ( !server ) then return layout end

	local warningH = oldVersion && infoRowH || 0
	local warningGap = warningH > 0 && gap || 0
	local warningExtra = warningGap + warningH

	layout.chipY = pad + layout.titleH + gap
	layout.infoY = layout.chipY + chipH + gap
	layout.warningY = layout.infoY + infoH + warningGap
	layout.listY = layout.infoY + infoH + warningExtra + gap
	layout.listH = math.max( 0, listBottom - layout.listY )

	return layout

end

function PANEL:PerformLayout()

	local w, h = self:GetWide(), self:GetTall()
	local ng = GModMenuTheme.NewGame
	local layout = self:GetLayout( w, h )

	self.Players:SetPos( layout.pad, layout.listY )
	self.Players:SetSize( layout.innerW, layout.listH )

	self.Password:SetPos( layout.pad, layout.passwordY )
	self.Password:SetSize( layout.innerW, ng.TextHeight )

	self.Join:SetPos( layout.pad, layout.joinY )
	self.Join:SetSize( layout.innerW, ng.ButtonHeight )

end

function PANEL:ApplyFrame( x, y, w, h )

	self:SetPos( x, y )
	self:SetSize( w, h )
	self:PerformLayout()
	self:RefreshPlayers()

end

function PANEL:Paint( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local layout = self:GetLayout( w, h )
	local pad = layout.pad

	draw.RoundedBox( ng.PanelRadius, 0, ng.SmallRadius, w, h - ng.SmallRadius, ng.Shadow )
	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Panel )

	local server = self.Server
	if ( !server ) then
		draw.SimpleText( language.GetPhrase( "join_a_server" ), t.Fonts.Title, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		return
	end

	local favX, favY, favSize = self:GetFavoriteBounds( w )
	local favIcon = server.favorite && self.FavoriteIcon || self.FavoriteOffIcon
	if ( GModMenuAssets.IsMaterialReady( favIcon ) ) then
		surface.SetDrawColor( 255, 255, 255, 235 )
		surface.SetMaterial( favIcon )
		surface.DrawTexturedRect( favX, favY, favSize, favSize )
	end

	local iconSize = t.Icons.Small
	local icon = GModMenuAssets.GetGamemodeIcon( server.gamemode )
	local iconY = pad + math.floor( ( layout.titleH - iconSize ) / 2 )
	if ( GModMenuAssets.IsMaterialReady( icon ) ) then
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( icon )
		surface.DrawTexturedRect( pad, iconY, iconSize, iconSize )
	end

	draw.SimpleText( GModMenuLayout.TruncateText( server.name, t.Fonts.Title, layout.titleW ), t.Fonts.Title, layout.titleX, pad + layout.titleH / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	local chipFont = t.Fonts.Control
	local chipH = layout.chipH
	local chipY = layout.chipY
	local status = math.floor( server.ping ) .. " ms"
	local statusFill = t.Addons.StatusOn
	if ( server.ping > 150 ) then statusFill = Color( 228, 156, 86, 210 ) end
	if ( server.ping > 300 || ( server.version_c or 0 ) < 0 ) then statusFill = t.Addons.StatusOff end

	local playersText = server.players .. " / " .. server.maxplayers
	local playersW = GModMenuLayout.SnapEven( GModMenuLayout.MeasureTextWidth( playersText, chipFont ) + ng.HeaderInset )
	local statusW = GModMenuLayout.SnapEven( GModMenuLayout.MeasureTextWidth( status, chipFont ) + ng.HeaderInset )
	local playersX = w - pad - playersW
	local statusX = playersX - ng.ControlGap - statusW

	draw.RoundedBox( ng.SmallRadius, statusX, chipY, statusW, chipH, statusFill )
	draw.SimpleText( status, chipFont, statusX + statusW / 2, chipY + chipH / 2, t.Colors.White, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
	draw.RoundedBox( ng.SmallRadius, playersX, chipY, playersW, chipH, ng.Category )
	draw.SimpleText( playersText, chipFont, playersX + playersW / 2, chipY + chipH / 2, ng.Text, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )

	local info = {
		{ label = "IP", value = server.address or "" },
		{ label = "Gamemode", value = server.gamemode or "" },
		{ label = language.GetPhrase( "server_mapname" ), value = server.map or "" }
	}

	for id, row in ipairs( info ) do
		local ry = layout.infoY + ( id - 1 ) * layout.infoRowH
		local label = row.label .. ":"
		local valueW = math.max( 0, w - pad * 2 - GModMenuLayout.MeasureTextWidth( label .. " ", ng.ControlFont ) - ng.ControlGap )
		draw.SimpleText( label, ng.ControlFont, pad, ry + layout.infoRowH / 2, ng.Label, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		draw.SimpleText( GModMenuLayout.TruncateText( row.value, ng.ControlFont, valueW ), ng.ControlFont, w - pad, ry + layout.infoRowH / 2, ng.Text, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )
	end

	if ( ( server.version_c or 0 ) < 0 ) then
		draw.SimpleText( language.GetPhrase( "server_ver_old" ), t.Fonts.Body, pad, layout.warningY + layout.infoRowH / 2, t.Colors.Severity2, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	end

end

function PANEL:RefreshPlayers()

	local scroll = self.Players:GetVBar():GetScroll()
	self.Players:Clear()

	local server = self.Server
	if ( !server || GModMenuStore.ServerPlayersAddress != server.address ) then
		self.Players:GetCanvas():SetTall( 0 )
		self.Players:InvalidateLayout( true )
		self.Players:PerformLayoutInternal()
		self.Players:GetVBar():SetScroll( 0 )
		return
	end

	local rows = GModMenuStore.ServerPlayers
	local t = GModMenuTheme
	local ng = t.NewGame
	local rowH = t.Popups.CompactRowHeight
	local step = rowH + ng.ControlSubGap
	local headerH = rowH + ng.ControlSubGap
	local canvasTall = headerH + #rows * rowH + math.max( 0, #rows - 1 ) * ng.ControlSubGap

	self.Players:GetCanvas():SetTall( canvasTall )
	self.Players:InvalidateLayout( true )
	self.Players:PerformLayoutInternal()

	local rowW = math.max( 0, self.Players:GetCanvas():GetWide() )
	local header = vgui.Create( "EditablePanel", self.Players:GetCanvas() )
	header:SetSize( rowW, rowH )
	header:SetPos( 0, 0 )
	header.Paint = function( _, w, h )

		local scoreX = math.floor( w * 0.62 )
		draw.RoundedBox( ng.SmallRadius, 0, 0, w, h, Color( 255, 255, 255, 12 ) )
		draw.SimpleText( language.GetPhrase( "playerlist_name" ), t.Fonts.Body, ROW_PAD, h / 2, ng.Label, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		draw.SimpleText( language.GetPhrase( "playerlist_score" ), t.Fonts.Body, scoreX, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		draw.SimpleText( language.GetPhrase( "playerlist_time" ), t.Fonts.Body, w - ROW_PAD, h / 2, ng.Label, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )

	end

	for id, data in ipairs( rows ) do
		local row = vgui.Create( "GModMenuServerPlayerRow", self.Players:GetCanvas() )
		row:SetSize( rowW, rowH )
		row:SetPos( 0, headerH + ( id - 1 ) * step )
		row:SetPlayerData( data )
	end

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
	local favX, favY, favW, favH = self:GetFavoriteBounds( self:GetWide() )
	if ( mx >= favX && mx <= favX + favW && my >= favY && my <= favY + favH ) then
		if ( self.OnFavorite ) then self.OnFavorite( self.Server.address ) end
		return true
	end

end

function PANEL:RefreshLocalization()

	self.Password:SetPlaceholderText( language.GetPhrase( "password" ) )
	self:RefreshPlayers()

end

vgui.Register( "GModMenuServerDetails", PANEL, "EditablePanel" )
