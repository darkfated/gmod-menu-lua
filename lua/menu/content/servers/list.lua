
local Servers = GModMenu.Store.Servers

local ROW = {}

local function RankLevel( rank )

	if ( rank < 50 ) then return 5 end
	if ( rank < 100 ) then return 4 end
	if ( rank < 200 ) then return 3 end
	if ( rank < 300 ) then return 2 end
	return 1

end

local function RankColor( level, selected )

	local colors = {
		Color( 214, 92, 92, selected && 235 || 215 ),
		Color( 228, 156, 86, selected && 235 || 215 ),
		Color( 228, 200, 92, selected && 235 || 215 ),
		Color( 160, 204, 104, selected && 235 || 215 ),
		Color( 108, 192, 124, selected && 235 || 215 )
	}

	return colors[ math.Clamp( level, 1, 5 ) ]

end

local function DrawRank( x, y, w, h, rank, selected )

	local level = RankLevel( rank )
	local fillW = math.Clamp( math.floor( w * ( level / 5 ) ), 4, w )
	local bg = selected && Color( 255, 255, 255, 40 ) || Color( 255, 255, 255, 24 )

	draw.RoundedBox( math.floor( h / 2 ), x, y, w, h, bg )
	draw.RoundedBox( math.floor( h / 2 ), x, y, fillW, h, RankColor( level, selected ) )

end

local function DrawFlagIcon( row, x, y, size )

	local t = GModMenu.Theme
	local ng = t.NewGame
	local flag = row.Server && GModMenu.Assets.GetFlag( row.Server.flag )
	local fw, fh = t.Icons.FlagWidth, t.Icons.FlagHeight

	if ( GModMenu.Assets.IsMaterialReady( flag ) ) then
		surface.SetDrawColor( 255, 255, 255, 245 )
		surface.SetMaterial( flag )
		surface.DrawTexturedRect( x + math.floor( ( size - fw ) / 2 ), y + math.floor( ( size - fh ) / 2 ), fw, fh )
		return
	end

	draw.SimpleText( "?", t.Fonts.Body, x + size / 2, y + size / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )

end

function ROW:Init()

	local t = GModMenu.Theme

	self:SetMouseInputEnabled( true )
	self.Server = nil
	self.Selected = false
	self.LastClick = 0
	self.OnSelect = nil
	self.OnFavorite = nil
	self.OnJoin = nil
	self.FavoriteIcon = GModMenu.Assets.GetIcon( "favourite_server" )
	self.FavoriteOffIcon = GModMenu.Assets.GetIcon( "favourite_server_del" )
	self.LockIcon = GModMenu.Assets.GetMaterial( "icon16/lock.png" )
	self:SetTall( t.Servers.RowHeight )

end

function ROW:SetServer( server, selected )

	if ( self.Server && self.Server.address != server.address ) then self.LastClick = 0 end
	self.Server = server
	self.Selected = selected == true

end

function ROW:GetFavoriteBounds( w, h )

	if ( self.FavoriteHitW ) then
		return self.FavoriteHitX, self.FavoriteHitY, self.FavoriteHitW, self.FavoriteHitH
	end

	local t = GModMenu.Theme
	local s = 16
	local inset = math.floor( ( h - s ) / 2 )
	return w - inset - s, inset, s, s

end

function ROW:Paint( w, h )

	local server = self.Server
	if ( !server ) then return end

	local t = GModMenu.Theme
	local ng = t.NewGame
	local config = t.Servers
	local fill = ng.MapRowFill
	local ink = ng.Text
	local subInk = ng.Label

	if ( self.Selected ) then
		ink = t.Colors.Ink
		subInk = ng.Text
	elseif ( self.Hovered ) then
		ink = t.Colors.Ink
		subInk = ng.Text
	end

	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, fill )

	local thumbInset = math.floor( ( h - config.ThumbSize ) / 2 )
	DrawFlagIcon( self, thumbInset, thumbInset, config.ThumbSize )

	local textX = thumbInset + config.ThumbSize + t.Spacing.M
	local right = w - thumbInset
	local gap = t.Spacing.M

	local rankW = 44
	local rankH = 6
	local favSize = 16
	local lockW = 14
	local hasLock = server.pass == true

	local playersText = server.players .. " / " .. server.maxplayers
	local pingText = math.floor( server.ping ) .. " ms"
	local infoW = math.max( 56, GModMenu.Layout.MeasureTextWidth( playersText, t.Fonts.Control ), GModMenu.Layout.MeasureTextWidth( pingText, t.Fonts.Body ) )

	local function GetLayout( showBadges, showInfo, showMap )

		local r = right
		local rankX = showBadges && r - rankW || 0
		if ( showBadges ) then r = rankX - gap end

		local favX = showBadges && r - favSize || 0
		if ( showBadges ) then r = favX - gap end

		local lockX = r - lockW
		if ( hasLock ) then r = lockX - gap end

		local infoRight = r
		local contentRight = showInfo && infoRight - infoW - gap || infoRight
		local availableW = math.max( 0, contentRight - textX )
		local mapW = showMap && math.Clamp( math.floor( availableW * config.MapColumnRatio ), 0, config.MapColumnMax ) || 0
		local nameRight = showMap && contentRight - mapW - gap || contentRight

		return {
			rankX = rankX,
			favX = favX,
			lockX = lockX,
			infoRight = infoRight,
			mapRight = contentRight,
			mapW = mapW,
			nameW = math.max( 0, nameRight - textX ),
			showBadges = showBadges,
			showInfo = showInfo,
			showMap = showMap
		}

	end

	local layout = GetLayout( true, true, true )
	if ( layout.nameW < config.NameMinWidth ) then layout = GetLayout( false, true, true ) end
	if ( layout.nameW < config.NameMinWidth ) then layout = GetLayout( false, true, false ) end
	if ( layout.nameW < config.NameMinWidth ) then layout = GetLayout( false, false, false ) end

	local favY = math.floor( ( h - favSize ) / 2 )
	self.FavoriteHitX, self.FavoriteHitY = layout.showBadges && layout.favX || -1, favY
	self.FavoriteHitW, self.FavoriteHitH = layout.showBadges && favSize || 0, favSize

	local topY = math.floor( h / 2 - 8 )
	local bottomY = math.floor( h / 2 + 8 )

	local nameColor = self.Selected && t.Colors.Ink || ink
	GModMenu.Layout.DrawHoverScrolledText( self, server.name, t.List.TitleFont, textX, h / 2, layout.nameW, nameColor, draw.TEXT_ALIGN_CENTER, 12 )

	if ( layout.mapW > 0 ) then
		local detail = server.map or ""
		draw.SimpleText( GModMenu.Layout.TruncateText( detail, t.Fonts.Control, layout.mapW ), t.Fonts.Control, layout.mapRight, h / 2, subInk, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )
	end

	if ( layout.showInfo ) then
		draw.SimpleText( playersText, t.Fonts.Control, layout.infoRight, topY, ng.Text, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )
		draw.SimpleText( pingText, t.Fonts.Body, layout.infoRight, bottomY, ng.Text, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )
	end

	if ( hasLock && GModMenu.Assets.IsMaterialReady( self.LockIcon ) ) then
		surface.SetDrawColor( 255, 255, 255, 210 )
		surface.SetMaterial( self.LockIcon )
		surface.DrawTexturedRect( layout.lockX, math.floor( ( h - lockW ) / 2 ), lockW, lockW )
	end

	if ( layout.showBadges ) then
		local favIcon = server.favorite && self.FavoriteIcon || self.FavoriteOffIcon
		if ( GModMenu.Assets.IsMaterialReady( favIcon ) ) then
			surface.SetDrawColor( 255, 255, 255, 235 )
			surface.SetMaterial( favIcon )
			surface.DrawTexturedRect( layout.favX, favY, favSize, favSize )
		end

		DrawRank( layout.rankX, math.floor( ( h - rankH ) / 2 ), rankW, rankH, server.rank or 0, self.Selected )
	end

end

function ROW:OnCursorEntered()

	self:SetCursor( "hand" )

end

function ROW:OnCursorExited()

	self:SetCursor( "arrow" )

end

function ROW:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || !self.Server ) then return end
	surface.PlaySound( "garrysmod/ui_click.wav" )

	local px, py = self:LocalToScreen( 0, 0 )
	local mx, my = gui.MouseX() - px, gui.MouseY() - py
	local favX, favY, favW, favH = self:GetFavoriteBounds( self:GetWide(), self:GetTall() )
	if ( mx >= favX && mx <= favX + favW && my >= favY && my <= favY + favH ) then
		self.OnFavorite( self.Server.address )
		return true
	end

	local now = CurTime() * 1000
	if ( self.LastClick > 0 && now - self.LastClick < GModMenu.Theme.Servers.JoinDelay ) then
		self.LastClick = 0
		self.OnJoin( self.Server.address )
		return true
	end
	self.LastClick = now

	self.OnSelect( self.Server.address )
	return true

end

vgui.Register( "GModMenuServerRow", ROW, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	local ng = GModMenu.Theme.NewGame

	self:SetFrameless( true )
	self.HeaderHeight = ng.Row
	self:SetHeaderFont( GModMenu.Theme.Fonts.Title )
	self:SetHeaderText( "Servers" )

	self.Toolbar = vgui.Create( "GModMenuServerToolbar", self )
	self.Toolbar:SetMode( "servers" )
	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self.Rows = {}
	self.OnSelect = nil
	self.OnFavorite = nil
	self.OnJoin = nil

end

function PANEL:ApplyFrame( x, y, w, h )

	local ng = GModMenu.Theme.NewGame

	self:SetPos( x, y )
	self:SetSize( w, h )

	local toolbarY = ng.Row + ng.CategoryGap
	local toolbarH = self.Toolbar:PreferredHeight( w )
	local scrollY = toolbarY + toolbarH + ng.CategoryGap * 2

	self.Toolbar:ApplyFrame( 0, toolbarY, w, toolbarH )

	self.Scroll:SetPos( 0, scrollY )
	self.Scroll:SetSize( w, math.max( 0, h - scrollY ) )

	self:Refresh()

end

function PANEL:Refresh()

	local t = GModMenu.Theme
	local ng = t.NewGame
	local list = GModMenu.ServerBrowser.GetVisibleServers()

	local gm = Servers.Gamemode or ""
	local title = gm
	local icon = nil
	if ( gm == "" || gm == "__unknown__" ) then
		title = gm == "__unknown__" && language.GetPhrase( "server_gamemode_unreachable" ) || language.GetPhrase( "servers_servers" )
	else
		title = GModMenu.ServerBrowser.GetGamemodeTitle and GModMenu.ServerBrowser.GetGamemodeTitle( gm ) or gm
		icon = GModMenu.Assets.GetGamemodeIcon( gm )
	end

	self:SetHeaderText( title )
	if ( GModMenu.Assets.IsMaterialReady( icon ) ) then
		self.HeaderIcon = icon
		self.HeaderIconW = GModMenu.Theme.Icons.Gamemode
		self.HeaderIconH = GModMenu.Theme.Icons.Gamemode
	else
		self.HeaderIcon = nil
	end
	self:SetHeaderBadge( #list .. " " .. language.GetPhrase( "servers_server" .. ( #list == 1 && "" || "s" ) ) )

	local scroll = self.Scroll:GetVBar():GetScroll()
	for id = #self.Rows, #list + 1, -1 do
		self.Rows[ id ]:Remove()
		self.Rows[ id ] = nil
	end

	if ( IsValid( self.Empty ) ) then self.Empty:SetVisible( #list == 0 ) end

	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()
	local rowW = math.max( 0, self.Scroll:GetCanvas():GetWide() - ng.Pad * 2 )

	if ( #list == 0 ) then
		local empty = self.Empty
		if ( !IsValid( empty ) ) then
			empty = vgui.Create( "EditablePanel", self.Scroll:GetCanvas() )
			self.Empty = empty
			empty.Paint = function( _, w, h )

				draw.SimpleText( language.GetPhrase( "join_a_server" ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )

			end
		end
		empty:SetSize( rowW, ng.MapRowHeight )
		empty:SetPos( ng.Pad, 0 )
		self.Scroll:GetCanvas():SetTall( ng.MapRowHeight + ng.Pad )
		self.Scroll:GetVBar():SetScroll( 0 )
		self.Toolbar:Refresh()
		return
	end

	local step = t.Servers.RowHeight + ng.MapRowGap
	local canvasTall = #list * t.Servers.RowHeight + math.max( 0, #list - 1 ) * ng.MapRowGap + ng.Pad
	self.Scroll:GetCanvas():SetTall( canvasTall )

	for id, server in ipairs( list ) do
		local row = self.Rows[ id ]
		if ( !IsValid( row ) ) then
			row = vgui.Create( "GModMenuServerRow", self.Scroll:GetCanvas() )
			self.Rows[ id ] = row
		end
		row.OnSelect = self.OnSelect
		row.OnFavorite = self.OnFavorite
		row.OnJoin = self.OnJoin
		row:SetSize( rowW, t.Servers.RowHeight )
		row:SetPos( ng.Pad, ( id - 1 ) * step )
		row:SetServer( server, server.address == Servers.Selected )
	end

	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()
	local bar = self.Scroll:GetVBar()
	local maxScroll = math.max( 0, self.Scroll:GetCanvas():GetTall() - self.Scroll:GetTall() )
	bar:SetScroll( math.Clamp( scroll, 0, maxScroll ) )
	self.Toolbar:Refresh()

end

function PANEL:RefreshSelection()

	local address = Servers.Selected
	for id, row in ipairs( self.Rows ) do
		if ( IsValid( row ) && row.Server ) then row.Selected = row.Server.address == address end
	end

end

function PANEL:CloseMenus()

	self.Toolbar.Sort:CloseList()

end

function PANEL:RefreshLocalization()

	self.Toolbar:RefreshLocalization()
	self:Refresh()

end

vgui.Register( "GModMenuServerList", PANEL, "GModMenuCard" )
