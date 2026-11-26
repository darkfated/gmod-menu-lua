local ROW = {}

function ROW:Init()

	self:SetMouseInputEnabled( true )
	self.Server = nil
	self.OnJoin = nil

end

function ROW:SetServer( server )
	self.Server = server
end

function ROW:Paint( w, h )

	local server = self.Server
	if ( !server ) then return end

	local t = GModMenuTheme
	local ng = t.NewGame
	local fill = ng.Category
	local ink = ng.Text

	if ( self.Hovered ) then
		fill = ng.CategoryHover
		ink = t.Colors.Ink
	end

	draw.RoundedBox( ng.SmallRadius, 0, 0, w, h, fill )

	local pad = t.Spacing.M
	local count = server.players .. "/" .. server.maxplayers
	local countW = GModMenuLayout.MeasureTextWidth( count, t.Fonts.Body )
	local textW = math.max( 0, w - pad * 2 - countW - t.Spacing.M )

	draw.SimpleText( GModMenuLayout.TruncateText( server.name, t.Fonts.Control, textW ), t.Fonts.Control, pad, h / 2, ink, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	draw.SimpleText( count, t.Fonts.Body, w - pad, h / 2, ng.Text, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )

end

function ROW:OnCursorEntered()
	self:SetCursor( "hand" )
end

function ROW:OnCursorExited()
	self:SetCursor( "arrow" )
end

function ROW:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || !self.Server ) then return end
	if ( self.OnJoin ) then self.OnJoin( self.Server.address ) end
	return true

end

vgui.Register( "GModMenuServerFavoriteRow", ROW, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	local t = GModMenuTheme
	local ng = t.NewGame

	self:SetMouseInputEnabled( true )
	self.OnJoin = nil

	self.Header = vgui.Create( "EditablePanel", self )
	self.Header.Paint = function( _, w, h )
		draw.SimpleText( language.GetPhrase( "servers_favorites" ), t.Fonts.Title, ng.HeaderInset, h / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	end

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

end

function PANEL:ApplyFrame( x, y, w, h )

	local ng = GModMenuTheme.NewGame

	self:SetPos( x, y )
	self:SetSize( w, h )

	self.Header:SetPos( 0, 0 )
	self.Header:SetSize( w, ng.Row )

	self.Scroll:SetPos( 0, ng.Row )
	self.Scroll:SetSize( w, math.max( 0, h - ng.Row ) )

	self:Refresh()

end

function PANEL:Refresh()

	local t = GModMenuTheme
	local ng = t.NewGame
	local favorites = {}

	for id, server in ipairs( GModMenuStore.Servers or {} ) do
		if ( server.favorite ) then table.insert( favorites, server ) end
	end

	table.sort( favorites, function( a, b )
		if ( a.name != b.name ) then return a.name < b.name end
		return a.address < b.address
	end )

	self.Scroll:Clear()

	local rowH = ng.Row
	local gap = ng.CategoryGap
	local canvasTall = #favorites == 0 && ( ng.Pad * 2 + rowH ) || ( ng.Pad * 2 + #favorites * rowH + math.max( 0, #favorites - 1 ) * gap )
	self.Scroll:GetCanvas():SetTall( canvasTall )
	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()
	local rowW = math.max( 0, self.Scroll:GetCanvas():GetWide() - ng.Pad * 2 )

	if ( #favorites == 0 ) then
		local empty = vgui.Create( "EditablePanel", self.Scroll:GetCanvas() )
		empty:SetSize( rowW, rowH )
		empty:SetPos( ng.Pad, ng.Pad )
		empty.Paint = function( _, w, h )
			draw.SimpleText( language.GetPhrase( "servers_favorites" ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		end
		return
	end

	for id, server in ipairs( favorites ) do
		local row = vgui.Create( "GModMenuServerFavoriteRow", self.Scroll:GetCanvas() )
		row:SetSize( rowW, rowH )
		row:SetPos( ng.Pad, ng.Pad + ( id - 1 ) * ( rowH + gap ) )
		row:SetServer( server )
		row.OnJoin = self.OnJoin
	end

end

function PANEL:Paint( w, h )

	local ng = GModMenuTheme.NewGame
	draw.RoundedBox( ng.PanelRadius, 0, ng.SmallRadius, w, h - ng.SmallRadius, ng.Shadow )
	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Panel )

end

vgui.Register( "GModMenuServerFavorites", PANEL, "EditablePanel" )
