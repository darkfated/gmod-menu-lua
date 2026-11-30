local ROW = {}

function ROW:Init()

	self:SetTall( GModMenuTheme.GamemodePopup.RowHeight )
	self:SetMouseInputEnabled( true )
	self.Gamemode = nil
	self.Active = false

end

function ROW:Paint( w, h )

	local t = GModMenuTheme
	local p = t.GamemodePopup
	local fill = self.Active && t.Colors.PopupActive
	if ( self.Hovered && !self.Active ) then fill = t.Colors.PopupHover end

	if ( fill ) then draw.RoundedBox( t.PopupRowRadius, 0, 0, w, h, fill ) end
	if ( self.Active ) then draw.RoundedBox( t.Spacing.XS, 0, 0, t.Spacing.S, h, t.Colors.Accent ) end

	local iconX = t.Spacing.M
	local iconY = math.floor( ( h - p.IconSize ) / 2 )
	draw.RoundedBox( p.IconSize / 2, iconX, iconY, p.IconSize, p.IconSize, t.Colors.PopupIcon )

	local mat = GModMenuAssets.GetGamemodeIcon( self.Gamemode && self.Gamemode.name )
	if ( GModMenuAssets.IsMaterialReady( mat ) ) then
		surface.SetDrawColor( t.Colors.White )
		surface.SetMaterial( mat )
		surface.DrawTexturedRect( iconX + t.Spacing.XS, iconY + t.Spacing.XS, p.IconSize - t.Spacing.XS * 2, p.IconSize - t.Spacing.XS * 2 )
	end

	local name = self.Gamemode && self.Gamemode.name or ""
	local title = self.Gamemode && ( self.Gamemode.title or name ) or ""
	local color = t.Colors.PopupText
	if ( self.Active ) then color = t.Colors.Accent end
	if ( self.Hovered && !self.Active ) then color = t.Colors.Ink end

	local textX = iconX + p.IconSize + t.Spacing.M
	local textW = math.max( 0, w - textX - t.Spacing.M )
	local oneLine = title == name || name == ""
	local titleY = oneLine && h / 2 || math.floor( h / 2 - t.Spacing.M )

	draw.SimpleText( GModMenuLayout.TruncateText( title, p.TitleFont, textW ), p.TitleFont, textX, titleY, color, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	if ( !oneLine ) then
		draw.SimpleText( GModMenuLayout.TruncateText( name, p.SubFont, textW ), p.SubFont, textX, math.floor( h / 2 + t.Spacing.M ), t.Colors.PopupMuted, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	end

end

function ROW:OnCursorEntered()
	self:SetCursor( "hand" )
end

function ROW:OnCursorExited()
	self:SetCursor( "arrow" )
end

function ROW:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || !self.Gamemode ) then return end

	GModMenuGamemodeCatalog.Select( self.Gamemode.name )
	self.Popup:Close()

	return true

end

vgui.Register( "GModMenuGamemodeRow", ROW, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	local t = GModMenuTheme
	self:SetWide( math.min( t.GamemodePopup.Width, ScrW() - t.Spacing.M * 2 ) )
	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self:RefreshContent()

end

function PANEL:RefreshContent()

	self.Scroll:Clear()

	local t = GModMenuTheme
	local p = t.GamemodePopup
	local list = GModMenuStore.Gamemodes
	local contentHeight = #list > 0 and #list * p.RowHeight + ( #list - 1 ) * t.Spacing.M or 0

	self:ApplyContentHeight( math.min( contentHeight, ScrH() * t.Popups.MaxHeightRatio ) )

	local x, y, w, h = self:GetContentBounds()
	self.Scroll:SetPos( x, y )
	self.Scroll:SetSize( w, h )

	for id, gm in ipairs( list ) do
		local row = vgui.Create( "GModMenuGamemodeRow", self.Scroll )
		row:Dock( TOP )
		row:DockMargin( 0, 0, 0, id < #list and t.Spacing.M or 0 )
		row.Gamemode = gm
		row.Active = gm.name == GModMenuStore.Gamemode
		row.Popup = self
		self.Scroll:AddItem( row )
	end

	self:UpdatePosition()

end

vgui.Register( "GModMenuGamemodeCatalogPopup", PANEL, "PopupPanel" )

