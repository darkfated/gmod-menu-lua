
local Servers = GModMenu.Store.Servers

local FLAG = {}

function FLAG:Init()

	self:SetSize( GModMenu.Theme.Popups.FlagCellWidth, GModMenu.Theme.Popups.FlagCellHeight )
	self:SetMouseInputEnabled( true )
	self.Code = ""

end

function FLAG:Paint( w, h )

	local t = GModMenu.Theme
	local countries = Servers.Filters.Countries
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

	local mat = GModMenu.Assets.GetFlag( self.Code )
	if ( GModMenu.Assets.IsMaterialReady( mat ) ) then
		surface.SetDrawColor( 255, 255, 255, selected && 255 || 100 )
		surface.SetMaterial( mat )
		surface.DrawTexturedRect( fx, fy, t.Icons.FlagWidth, t.Icons.FlagHeight )
	end

end

function FLAG:OnCursorEntered()

	self:SetCursor( "hand" )

end

function FLAG:OnCursorExited()

	self:SetCursor( "arrow" )

end

function FLAG:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || self.Code == "" ) then return end

	local filters = table.Copy( Servers.Filters )
	filters.Countries = table.Copy( filters.Countries )
	local hasFilter = table.Count( filters.Countries ) > 0
	local current = !hasFilter || filters.Countries[ self.Code ] != false
	filters.Countries[ self.Code ] = !current
	Servers.SetFilters( filters )

	return true

end

vgui.Register( "GModMenuServerCountryFlag", FLAG, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	local t = GModMenu.Theme

	self:SetWide( t.Popups.Width )
	self.ContentPadding = t.Spacing.S * 2
	self.CodesKey = nil
	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	GModMenu.Events.Listen( "ServerViewChanged", self, self.RefreshIfVisible )
	GModMenu.Events.Listen( "ServersChanged", self, self.RefreshIfVisible )

end

function PANEL:RefreshContent()

	local t = GModMenu.Theme
	local countries = GModMenu.ServerBrowser.GetRegionCodes()
	local codesKey = table.concat( countries, "\1" )
	if ( self.CodesKey == codesKey && self:GetWide() > 0 ) then
		self:UpdatePosition()
		return
	end
	self.CodesKey = codesKey

	local innerW = math.max( 0, self:GetWide() - self.ContentPadding * 2 )
	local cols = math.max( 1, math.floor( ( innerW + t.Spacing.S ) / ( t.Popups.FlagCellWidth + t.Spacing.S ) ) )
	local rows = math.max( 1, math.ceil( math.max( 1, #countries ) / cols ) )
	local gridH = #countries > 0 && ( rows * t.Popups.FlagCellHeight + ( rows - 1 ) * t.Spacing.S ) || t.Popups.CompactRowHeight

	self:ApplyContentHeight( math.min( gridH, ScrH() * t.Popups.MaxHeightRatio ) )

	local x, y, w, h = self:GetContentBounds()
	self.Scroll:SetPos( x, y )
	self.Scroll:SetSize( w, h )
	self.Scroll:Clear()

	if ( #countries == 0 ) then
		self:UpdatePosition()
		return
	end

	local grid = vgui.Create( "EditablePanel", self.Scroll )
	grid:Dock( TOP )
	grid:SetTall( gridH )
	grid.PerformLayout = function( pnl, sw )

		local c = math.max( 1, math.floor( ( sw + t.Spacing.S ) / ( t.Popups.FlagCellWidth + t.Spacing.S ) ) )
		local usedW = c * t.Popups.FlagCellWidth + ( c - 1 ) * t.Spacing.S
		local offsetX = math.max( 0, math.floor( ( sw - usedW ) / 2 ) )
		for id, child in ipairs( pnl:GetChildren() ) do
			child:SetPos( offsetX + ( ( id - 1 ) % c ) * ( t.Popups.FlagCellWidth + t.Spacing.S ), math.floor( ( id - 1 ) / c ) * ( t.Popups.FlagCellHeight + t.Spacing.S ) )
		end

	end
	self.Scroll:AddItem( grid )

	for id, code in ipairs( countries ) do
		local cell = vgui.Create( "GModMenuServerCountryFlag", grid )
		cell.Code = code
	end

	self:UpdatePosition()

end

vgui.Register( "GModMenuServerRegionsPopup", PANEL, "PopupPanel" )
