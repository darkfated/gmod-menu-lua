local COUNTRY = {}

function COUNTRY:Init()

	self:SetSize( GModMenuTheme.Popups.FlagCellWidth, GModMenuTheme.Popups.FlagCellHeight )
	self:SetMouseInputEnabled( true )
	self.Code = ""

end

function COUNTRY:Paint( w, h )

	local t = GModMenuTheme
	local countries = GModMenuStore.ServerFilters.Countries or {}
	local hasFilter = table.Count( countries ) > 0
	local selected = !hasFilter || countries[ self.Code ] != false

	if ( selected ) then
		draw.RoundedBox( t.PopupRowRadius, 0, 0, w, h, t.Colors.PopupActive )
	elseif ( self.Hovered ) then
		draw.RoundedBox( t.PopupRowRadius, 0, 0, w, h, t.Colors.PopupHover )
	end

	local fx = math.floor( ( w - t.Icons.FlagWidth ) / 2 )
	local fy = math.floor( ( h - t.Icons.FlagHeight ) / 2 )

	draw.RoundedBox( t.Border, fx - t.Border, fy - t.Border, t.Icons.FlagWidth + t.Border * 2, t.Icons.FlagHeight + t.Border * 2, t.Colors.FlagBorder )

	local mat = GModMenuAssets.GetFlag( self.Code )
	if ( GModMenuAssets.IsMaterialReady( mat ) ) then
		surface.SetDrawColor( 255, 255, 255, selected && 255 || 100 )
		surface.SetMaterial( mat )
		surface.DrawTexturedRect( fx, fy, t.Icons.FlagWidth, t.Icons.FlagHeight )
	end

end

function COUNTRY:OnCursorEntered()
	self:SetCursor( "hand" )
end

function COUNTRY:OnCursorExited()
	self:SetCursor( "arrow" )
end

function COUNTRY:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || self.Code == "" ) then return end

	local filters = table.Copy( GModMenuStore.ServerFilters )
	filters.Countries = table.Copy( filters.Countries or {} )
	local hasFilter = table.Count( filters.Countries ) > 0
	local current = !hasFilter || filters.Countries[ self.Code ] != false
	filters.Countries[ self.Code ] = !current
	GModMenuStore.SetServerFilters( filters )

	return true

end

vgui.Register( "GModMenuServerCountryFlag", COUNTRY, "EditablePanel" )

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
	if ( self.Active ) then fill = ng.CategoryActive end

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

	draw.SimpleText( GModMenuLayout.TruncateText( self.Title, t.Fonts.Title, textW ), t.Fonts.Title, textX, h / 2, ink, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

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

	self.Toolbar = vgui.Create( "GModMenuServerToolbar", self )
	self.Toolbar:SetMode( "gamemodes" )
	self.Toolbar.OnSearch = function( value )
		self:SetSearchText( value or "" )
	end

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self.Rows = {}
	self.SearchText = ""
	self.OnSelect = nil

end

function PANEL:ApplyFrame( x, y, w, h )

	local ng = GModMenuTheme.NewGame
	local gap = ng.CategoryGap
	local toolbarY = ng.Row + gap
	local toolbarH = ng.Row
	local scrollY = toolbarY + toolbarH + gap * 2

	self:SetPos( x, y )
	self:SetSize( w, h )

	self.Toolbar:ApplyFrame( 0, toolbarY, w, toolbarH )
	self.Scroll:SetPos( 0, scrollY )
	self.Scroll:SetSize( w, math.max( 0, h - scrollY ) )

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

	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()
	local rowW = math.max( 0, self.Scroll:GetCanvas():GetWide() - ng.Pad * 2 )

	if ( #filtered == 0 ) then
		local empty = vgui.Create( "EditablePanel", self.Scroll )
		empty:SetSize( rowW, ng.MapRowHeight )
		empty:SetPos( ng.Pad, 0 )
		empty.Paint = function( _, w, h )
			draw.SimpleText( language.GetPhrase( "servers_gamemodes.subtitle" ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		end
		self.Scroll:GetCanvas():SetTall( ng.MapRowHeight + ng.Pad )
	else
		for id, entry in ipairs( filtered ) do
			local row = vgui.Create( "GModMenuServerGamemodeRow", self.Scroll )
			row:SetSize( rowW, ng.MapRowHeight )
			row:SetPos( ng.Pad, ( id - 1 ) * step )
			row:SetData( entry, false )
			row.OnSelect = function( name )
				if ( self.OnSelect ) then self.OnSelect( name ) end
			end
			table.insert( self.Rows, row )
		end
		self.Scroll:GetCanvas():SetTall( #filtered * ng.MapRowHeight + math.max( 0, #filtered - 1 ) * ng.MapRowGap + ng.Pad )
	end
	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()
	self.Scroll:GetVBar():SetScroll( math.min( scroll, self.Scroll:GetVBar().CanvasSize or scroll ) )

end

function PANEL:RefreshLocalization()

	self.Toolbar:RefreshLocalization()
	self:Refresh()

end

vgui.Register( "GModMenuServerCatalog", PANEL, "GModMenuCard" )
