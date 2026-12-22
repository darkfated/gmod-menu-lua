
local ROW = {}

function ROW:Init()

	self:SetSize( GModMenu.Theme.Popups.FlagCellWidth, GModMenu.Theme.Popups.FlagCellHeight )
	self:SetMouseInputEnabled( true )
	self.Lang = ""

end

function ROW:Paint( w, h )

	local t = GModMenu.Theme
	local selected = self.Lang == GModMenu.Store.Language

	if ( selected ) then
		draw.RoundedBox( t.PopupRowRadius, 0, 0, w, h, t.Colors.PopupActive )
	elseif ( self.Hovered ) then
		draw.RoundedBox( t.PopupRowRadius, 0, 0, w, h, t.Colors.PopupHover )
	end

	local fx = math.floor( ( w - t.Icons.FlagWidth ) / 2 )
	local fy = math.floor( ( h - t.Icons.FlagHeight ) / 2 )

	draw.RoundedBox( t.Border, fx - t.Border, fy - t.Border, t.Icons.FlagWidth + t.Border * 2, t.Icons.FlagHeight + t.Border * 2, t.Colors.FlagBorder )

	local mat = GModMenu.Assets.GetLanguageIcon( self.Lang )
	if ( GModMenu.Assets.IsMaterialReady( mat ) ) then
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( mat )
		surface.DrawTexturedRect( fx, fy, t.Icons.FlagWidth, t.Icons.FlagHeight )
	end

end

function ROW:OnCursorEntered()

	self:SetCursor( "hand" )

end

function ROW:OnCursorExited()

	self:SetCursor( "arrow" )

end

function ROW:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || self.Lang == "" ) then return end

	GModMenu.LanguageCatalog.Select( self.Lang )
	self.Popup:Close()

	return true

end

vgui.Register( "GModMenuLanguageRow", ROW, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	self:SetWide( GModMenu.Theme.Popups.Width )
	self.Rows = {}
	GModMenu.Events.Listen( "LanguagesChanged", self, self.RefreshIfVisible )
	GModMenu.Events.Listen( "LanguageChanged", self, self.RefreshIfVisible )

end

function PANEL:RefreshContent()

	for id, row in ipairs( self.Rows ) do
		if ( IsValid( row ) ) then row:Remove() end
	end

	self.Rows = {}

	local t = GModMenu.Theme
	local list = GModMenu.Store.Languages
	local maxContentWidth = t.Popups.Width - self.ContentPadding * 2
	local cols = math.max( 1, math.floor( ( maxContentWidth + t.Spacing.S ) / ( t.Popups.FlagCellWidth + t.Spacing.S ) ) )
	local usedW = cols * t.Popups.FlagCellWidth + ( cols - 1 ) * t.Spacing.S

	self:ApplyContentWidth( usedW )

	local x, y = self:GetContentBounds()
	local rows = math.max( 1, math.ceil( #list / cols ) )
	local contentHeight = rows * t.Popups.FlagCellHeight + ( rows - 1 ) * t.Spacing.S

	self:ApplyContentHeight( contentHeight )

	x, y = self:GetContentBounds()

	for id, lang in ipairs( list ) do
		local cell = vgui.Create( "GModMenuLanguageRow", self )
		cell:SetPos( x + ( ( id - 1 ) % cols ) * ( t.Popups.FlagCellWidth + t.Spacing.S ), y + math.floor( ( id - 1 ) / cols ) * ( t.Popups.FlagCellHeight + t.Spacing.S ) )
		cell.Lang = lang
		cell.Popup = self
		table.insert( self.Rows, cell )
	end

	self:UpdatePosition()

end

vgui.Register( "GModMenuLanguageCatalogPopup", PANEL, "PopupPanel" )

