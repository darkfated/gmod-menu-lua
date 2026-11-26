local ROW = {}

local function DrawThumbnail( row, x, y, size )

	local mat = row.Thumbnail
	if ( mat ) then
		local mw, mh = GModMenuAssets.GetSize( mat )
		if ( mw && mh ) then
			local scale = math.max( size / mw, size / mh )
			local sw, sh = size / scale, size / scale
			local u1 = ( mw - sw ) / ( mw * 2 )
			local v1 = ( mh - sh ) / ( mh * 2 )
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( mat )
			surface.DrawTexturedRectUV( x, y, size, size, u1, v1, u1 + sw / mw, v1 + sh / mh )
			return
		end
	end

	local t = GModMenuTheme
	local ng = t.NewGame
	GModMenuTheme.DrawGradientBox( x, y, size, size, ng.Category, ng.Panel, t.Servers.ThumbRadius )

	local parts = string.Split( row.MapName or "", "_" )
	local monogram = ""
	for i = 1, math.min( 2, #parts ) do monogram = monogram .. string.upper( string.sub( parts[ i ], 1, 1 ) ) end
	if ( monogram == "" ) then monogram = "?" end
	draw.SimpleText( monogram, t.Fonts.Body, x + size / 2, y + size / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )

end

function ROW:Init()

	local t = GModMenuTheme

	self:SetMouseInputEnabled( true )
	self.Server = nil
	self.MapName = ""
	self.Thumbnail = nil
	self.Selected = false
	self.LastClick = 0
	self.OnSelect = nil
	self.OnFavorite = nil
	self.OnJoin = nil
	self.FavoriteIcon = GModMenuAssets.GetIcon( "favourite_server" )
	self.FavoriteOffIcon = GModMenuAssets.GetIcon( "favourite_server_del" )
	self.LockIcon = GModMenuAssets.GetMaterial( "icon16/lock.png" )
	self:SetTall( t.Servers.RowHeight )

end

function ROW:SetServer( server, selected )

	self.Server = server
	self.Selected = selected and true or false
	self.MapName = server && server.map or ""
	local mat = GModMenuAssets.GetMaterial( "maps/thumb/" .. self.MapName .. ".png" )
	self.Thumbnail = GModMenuAssets.IsMaterialReady( mat ) && mat || nil

end

function ROW:GetFavoriteBounds( w, h )

	local t = GModMenuTheme
	local s = t.Icons.Small
	local inset = math.floor( ( h - s ) / 2 )
	return w - inset - s, inset, s, s

end

function ROW:Paint( w, h )

	local server = self.Server
	if ( !server ) then return end

	local t = GModMenuTheme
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
	DrawThumbnail( self, thumbInset, thumbInset, config.ThumbSize )

	local textX = thumbInset + config.ThumbSize + t.Spacing.M
	local favX, favY, favSize = self:GetFavoriteBounds( w, h )
	local flagW = t.Icons.FlagWidth
	local flagH = t.Icons.FlagHeight
	local flagX = favX - t.Spacing.M - flagW
	local lockSize = t.Icons.FlagWidth
	local lockX = flagX - t.Spacing.S - lockSize
	local playersText = server.players .. " / " .. server.maxplayers
	local pingText = math.floor( server.ping ) .. " ms"
	local rightW = math.max( GModMenuLayout.MeasureTextWidth( playersText, t.Fonts.Control ), GModMenuLayout.MeasureTextWidth( pingText, t.Fonts.Body ) )
	local rightEdge = lockX - t.Spacing.M
	local textW = math.max( 0, rightEdge - rightW - t.Spacing.M - textX )

	local topY = math.floor( h / 2 - t.Spacing.M )
	local bottomY = math.floor( h / 2 + t.Spacing.M )

	local nameColor = self.Selected && t.Colors.Ink || ink
	draw.SimpleText( GModMenuLayout.TruncateText( server.name, t.Fonts.Control, textW ), t.Fonts.Control, textX, topY, nameColor, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	local detail = server.map or ""
	draw.SimpleText( GModMenuLayout.TruncateText( detail, t.Fonts.Body, textW ), t.Fonts.Body, textX, bottomY, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	draw.SimpleText( playersText, t.Fonts.Control, rightEdge, topY, ng.Text, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )
	draw.SimpleText( pingText, t.Fonts.Body, rightEdge, bottomY, ng.Text, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )

	local favIcon = server.favorite && self.FavoriteIcon || self.FavoriteOffIcon
	if ( GModMenuAssets.IsMaterialReady( favIcon ) ) then
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( favIcon )
		surface.DrawTexturedRect( favX, favY, favSize, favSize )
	end

	local flag = GModMenuAssets.GetFlag( server.flag )
	if ( GModMenuAssets.IsMaterialReady( flag ) ) then
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( flag )
		surface.DrawTexturedRect( flagX, math.floor( ( h - flagH ) / 2 ), flagW, flagH )
	end

	if ( server.pass && GModMenuAssets.IsMaterialReady( self.LockIcon ) ) then
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( self.LockIcon )
		surface.DrawTexturedRect( lockX, math.floor( ( h - lockSize ) / 2 ), lockSize, lockSize )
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
		if ( self.OnFavorite ) then self.OnFavorite( self.Server.address ) end
		return true
	end

	local now = CurTime() * 1000
	if ( self.LastClick > 0 && now - self.LastClick < GModMenuTheme.Servers.JoinDelay ) then
		self.LastClick = 0
		if ( self.OnJoin ) then self.OnJoin( self.Server.address ) end
		return true
	end
	self.LastClick = now

	if ( self.OnSelect ) then self.OnSelect( self.Server.address ) end
	return true

end

vgui.Register( "GModMenuServerRow", ROW, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	local ng = GModMenuTheme.NewGame

	self:SetFrameless( true )
	self.HeaderHeight = ng.Row
	self:SetHeaderFont( GModMenuTheme.Fonts.Title )
	self:SetHeaderText( language.GetPhrase( "servers_servers" ) )

	self.Toolbar = vgui.Create( "GModMenuServerToolbar", self )
	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self.Rows = {}
	self.OnSelect = nil
	self.OnFavorite = nil
	self.OnJoin = nil

end

function PANEL:ApplyFrame( x, y, w, h )

	local ng = GModMenuTheme.NewGame

	self:SetPos( x, y )
	self:SetSize( w, h )

	local toolbarY = ng.Row + ng.CategoryGap
	local toolbarH = ng.Row
	local scrollY = toolbarY + toolbarH + ng.CategoryGap

	self.Toolbar:ApplyFrame( 0, toolbarY, w, toolbarH )

	self.Scroll:SetPos( 0, scrollY )
	self.Scroll:SetSize( w, math.max( 0, h - scrollY ) )

	self:Refresh()

end

function PANEL:Refresh()

	local t = GModMenuTheme
	local ng = t.NewGame
	local list = GModMenuServerBrowser.GetVisibleServers()

	self:SetHeaderText( language.GetPhrase( "servers_servers" ) )
	self:SetHeaderBadge( #list .. " " .. language.GetPhrase( "servers_server" .. ( #list == 1 && "" || "s" ) ) )

	local scroll = self.Scroll:GetVBar():GetScroll()
	self.Scroll:Clear()
	self.Rows = {}

	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()
	local rowW = math.max( 0, self.Scroll:GetCanvas():GetWide() - ng.Pad * 2 )

	if ( #list == 0 ) then
		local empty = vgui.Create( "EditablePanel", self.Scroll )
		empty:SetSize( rowW, ng.MapRowHeight )
		empty:SetPos( ng.Pad, ng.Pad )
		empty.Paint = function( _, w, h )
			draw.SimpleText( language.GetPhrase( "join_a_server" ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		end
		self.Scroll:GetCanvas():SetTall( ng.Pad * 2 + ng.MapRowHeight )
		self.Scroll:GetVBar():SetScroll( 0 )
		return
	end

	local step = t.Servers.RowHeight + ng.MapRowGap
	local canvasTall = ng.Pad * 2 + #list * t.Servers.RowHeight + math.max( 0, #list - 1 ) * ng.MapRowGap
	self.Scroll:GetCanvas():SetTall( canvasTall )

	for id, server in ipairs( list ) do
		local row = vgui.Create( "GModMenuServerRow", self.Scroll )
		row:SetSize( rowW, t.Servers.RowHeight )
		row:SetPos( ng.Pad, ng.Pad + ( id - 1 ) * step )
		row:SetServer( server, server.address == GModMenuStore.ServerSelected )
		row.OnSelect = function( address )
			if ( self.OnSelect ) then self.OnSelect( address ) end
		end
		row.OnFavorite = function( address )
			if ( self.OnFavorite ) then self.OnFavorite( address ) end
		end
		row.OnJoin = function( address )
			if ( self.OnJoin ) then self.OnJoin( address ) end
		end
		self.Rows[ id ] = row
	end

	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()
	self.Scroll:GetVBar():SetScroll( math.min( scroll, self.Scroll:GetVBar().CanvasSize or scroll ) )

end

function PANEL:RefreshSelection()

	local address = GModMenuStore.ServerSelected
	for id, row in ipairs( self.Rows ) do
		if ( IsValid( row ) && row.Server ) then row.Selected = row.Server.address == address end
	end

end

function PANEL:RefreshLocalization()

	self.Toolbar:RefreshLocalization()
	self:Refresh()

end

vgui.Register( "GModMenuServerList", PANEL, "GModMenuCard" )
