
local ROW = {}

function ROW:Init()

	self:SetTall( GModMenu.Theme.Popups.RowHeight )
	self:SetMouseInputEnabled( true )
	self.Gamemode = nil
	self.Active = false

end

function ROW:Paint( w, h )

	local t = GModMenu.Theme
	local fill = self.Active && t.Colors.PopupActive
	if ( self.Hovered && !self.Active ) then fill = t.Colors.PopupHover end

	if ( fill ) then draw.RoundedBox( t.PopupRowRadius, 0, 0, w, h, fill ) end

	local mat = GModMenu.Assets.GetGamemodeIcon( self.Gamemode && self.Gamemode.name )
	if ( GModMenu.Assets.IsMaterialReady( mat ) ) then
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( mat )
		surface.DrawTexturedRect( t.Spacing.S, math.floor( ( h - t.Icons.Gamemode ) / 2 ), t.Icons.Gamemode, t.Icons.Gamemode )
	end

	local title = self.Gamemode && ( self.Gamemode.title or self.Gamemode.name ) or ""
	local color = t.Colors.PopupText
	if ( self.Active ) then color = t.Colors.Accent end
	if ( self.Hovered && !self.Active ) then color = t.Colors.Ink end
	local textX = t.Spacing.S * 2 + t.Icons.Gamemode

	draw.SimpleText( GModMenu.Layout.TruncateText( title, t.Fonts.Control, w - textX - t.Spacing.S ), t.Fonts.Control, textX, h / 2, color, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

end

function ROW:OnCursorEntered()

	self:SetCursor( "hand" )

end

function ROW:OnCursorExited()

	self:SetCursor( "arrow" )

end

function ROW:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || !self.Gamemode ) then return end

	GModMenu.GamemodeCatalog.Select( self.Gamemode.name )
	self.Popup:Close()

	return true

end

vgui.Register( "GModMenuGamemodeRow", ROW, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	self:SetWide( GModMenu.Theme.Popups.Width )
	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	GModMenu.Events.Listen( "GamemodesChanged", self, self.RefreshIfVisible )
	GModMenu.Events.Listen( "GamemodeChanged", self, self.RefreshIfVisible )

end

function PANEL:RefreshContent()

	self.Scroll:Clear()

	local t = GModMenu.Theme
	local list = GModMenu.Store.Gamemodes
	local contentHeight = #list > 0 and #list * t.Popups.RowHeight + ( #list - 1 ) * t.Spacing.S or 0

	self:ApplyContentHeight( math.min( contentHeight, ScrH() * t.Popups.MaxHeightRatio ) )

	local x, y, w, h = self:GetContentBounds()
	self.Scroll:SetPos( x, y )
	self.Scroll:SetSize( w, h )

	for id, gm in ipairs( list ) do
		local row = vgui.Create( "GModMenuGamemodeRow", self.Scroll )
		row:Dock( TOP )
		row:DockMargin( 0, 0, 0, id < #list and t.Spacing.S or 0 )
		row.Gamemode = gm
		row.Active = gm.name == GModMenu.Store.Gamemode
		row.Popup = self
		self.Scroll:AddItem( row )
	end

	self:UpdatePosition()

end

vgui.Register( "GModMenuGamemodeCatalogPopup", PANEL, "PopupPanel" )

