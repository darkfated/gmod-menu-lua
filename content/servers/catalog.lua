local ROW = {}

function ROW:Init()

	self:SetMouseInputEnabled( true )
	self.Entry = nil
	self.Active = false
	self.Icon = nil
	self.Name = ""
	self.Title = ""
	self.Count = 0
	self.Players = 0
	self.OnSelect = nil

end

function ROW:SetData( entry, active )

	self.Entry = entry
	self.Active = active and true or false
	self.Name = entry && entry.name or ""
	self.Title = entry && entry.title or self.Name
	self.Count = entry && entry.count or 0
	self.Players = entry && entry.players or 0
	self.Icon = entry && entry.icon or nil

end

function ROW:Paint( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local fill = ng.MapRowFill
	if ( self.Active ) then fill = ng.CategoryActive elseif ( self.Hovered ) then fill = ng.CategoryHover end

	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, fill )

	local pad = ng.Pad
	local iconSize = t.Icons.Gamemode
	local iconX = pad
	local iconY = math.floor( ( h - iconSize ) / 2 )
	if ( GModMenuAssets.IsMaterialReady( self.Icon ) ) then
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( self.Icon )
		surface.DrawTexturedRect( iconX, iconY, iconSize, iconSize )
	end

	local rightPad = pad
	local textX = iconX + iconSize + t.Spacing.M
	local count = tostring( self.Count ) .. " " .. language.GetPhrase( "servers_servers" )
	local countW = GModMenuLayout.MeasureTextWidth( count, t.Fonts.Title )
	local players = self.Players .. " " .. language.GetPhrase( "server_players" )
	local playersW = GModMenuLayout.MeasureTextWidth( players, t.Fonts.Control )
	local rightW = math.max( countW, playersW )
	local textW = math.max( 0, w - textX - rightW - rightPad - t.Spacing.M )

	local ink = ng.Text
	local statInk = ng.Text
	if ( self.Active || self.Hovered ) then
		ink = t.Colors.Ink
		statInk = t.Colors.Ink
	end

	local topY = math.floor( h / 2 - t.Spacing.M )
	local bottomY = math.floor( h / 2 + t.Spacing.M )

	draw.SimpleText( GModMenuLayout.TruncateText( self.Title, t.Fonts.Control, textW ), t.Fonts.Control, textX, h / 2, ink, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	draw.SimpleText( count, t.Fonts.Control, w - rightPad, topY, statInk, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )
	draw.SimpleText( players, t.Fonts.Body, w - rightPad, bottomY, statInk, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )

end

function ROW:OnCursorEntered()
	self:SetCursor( "hand" )
end

function ROW:OnCursorExited()
	self:SetCursor( "arrow" )
end

function ROW:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || !self.Entry ) then return end
	if ( self.OnSelect ) then self.OnSelect( self.Entry.name ) end
	return true

end

vgui.Register( "GModMenuServerGamemodeRow", ROW, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	local ng = GModMenuTheme.NewGame

	self:SetFrameless( true )
	self.HeaderHeight = ng.Row
	self:SetHeaderFont( GModMenuTheme.Fonts.Title )
	self:SetHeaderText( language.GetPhrase( "servers_gamemodes" ) )

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self.Rows = {}
	self.SearchText = ""
	self.OnSelect = nil

end

function PANEL:ApplyFrame( x, y, w, h )

	local ng = GModMenuTheme.NewGame

	self:SetPos( x, y )
	self:SetSize( w, h )

	self.Scroll:SetPos( 0, ng.Row )
	self.Scroll:SetSize( w, math.max( 0, h - ng.Row ) )

	self:Refresh()

end

function PANEL:SetSearchText( text )

	self.SearchText = text or ""
	self:Refresh()

end

function PANEL:Refresh()

	local t = GModMenuTheme
	local ng = t.NewGame
	local search = string.lower( self.SearchText )
	local entries = GModMenuServerBrowser.GamemodeStats()
	local filtered = {}

	for id, entry in ipairs( entries ) do
		if ( search == "" || string.find( string.lower( entry.title .. " " .. entry.name ), search, 1, true ) ) then
			table.insert( filtered, entry )
		end
	end

	self:SetHeaderText( language.GetPhrase( "servers_gamemodes" ) )
	self:SetHeaderBadge( #filtered .. " " .. language.GetPhrase( "servers_gmcount" ) )

	local scroll = self.Scroll:GetVBar():GetScroll()
	self.Scroll:Clear()
	self.Rows = {}

	local step = ng.MapRowHeight + ng.MapRowGap
	local canvasTall = #filtered == 0 && ( ng.Pad * 2 + ng.MapRowHeight ) || ( ng.Pad * 2 + #filtered * ng.MapRowHeight + math.max( 0, #filtered - 1 ) * ng.MapRowGap )
	self.Scroll:GetCanvas():SetTall( canvasTall )
	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()
	local rowW = math.max( 0, self.Scroll:GetCanvas():GetWide() - ng.Pad * 2 )

	if ( #filtered == 0 ) then
		local empty = vgui.Create( "EditablePanel", self.Scroll )
		empty:SetSize( rowW, ng.MapRowHeight )
		empty:SetPos( ng.Pad, ng.Pad )
		empty.Paint = function( _, w, h )
			draw.SimpleText( language.GetPhrase( "servers_gamemodes.subtitle" ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		end
		self.Scroll:GetVBar():SetScroll( 0 )
		return
	end

	for id, entry in ipairs( filtered ) do
		local row = vgui.Create( "GModMenuServerGamemodeRow", self.Scroll )
		row:SetSize( rowW, ng.MapRowHeight )
		row:SetPos( ng.Pad, ng.Pad + ( id - 1 ) * step )
		row:SetData( entry, false )
		row.OnSelect = function( name )
			if ( self.OnSelect ) then self.OnSelect( name ) end
		end
		table.insert( self.Rows, row )
	end

	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()
	self.Scroll:GetVBar():SetScroll( math.min( scroll, self.Scroll:GetVBar().CanvasSize or scroll ) )

end

function PANEL:RefreshLocalization()

	self:Refresh()

end

vgui.Register( "GModMenuServerCatalog", PANEL, "GModMenuCard" )
