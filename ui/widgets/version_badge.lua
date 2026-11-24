local PANEL = {}

function PANEL:Init()

	self:SetSize( 16, GModMenuTheme.Version.Height )
	self:SetZPos( 1000 )
	self:SetMouseInputEnabled( true )
	self.Value = ""

end

function PANEL:SetVersionText( text )

	self.Value = text or ""
	self:PerformLayout()

end

function PANEL:GetVersionText()
	return self.Value
end

function PANEL:PerformLayout()

	local t = GModMenuTheme
	local w = GModMenuLayout.MeasureTextWidth( self.Value, t.Fonts.Body ) + t.Version.PadX * 2
	self:SetWide( math.max( 16, math.min( w, ScrW() - t.Spacing.M * 2 ) ) )

end

function PANEL:Paint( w, h )

	local t = GModMenuTheme

	draw.RoundedBox( t.Spacing.XS, 0, 0, w, h, t.Colors.VersionBackground )
	draw.SimpleText( GModMenuLayout.TruncateText( self.Value, t.Fonts.Body, w - t.Version.PadX * 2 ), t.Fonts.Body, t.Version.PadX, h / 2, t.Colors.Muted, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

end

function PANEL:OnCursorEntered()
	self:SetCursor( "hand" )
	surface.PlaySound( "garrysmod/ui_hover.wav" )
end

function PANEL:OnCursorExited()
	self:SetCursor( "arrow" )
end

function PANEL:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT ) then return end

	surface.PlaySound( "garrysmod/ui_click.wav" )
	GModMenuNewsFeed.OpenChangelog()

end

vgui.Register( "GModMenuVersionBadge", PANEL, "EditablePanel" )
