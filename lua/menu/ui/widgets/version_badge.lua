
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

function PANEL:PerformLayout()

	local t = GModMenuTheme
	local w = t.Version.PadX * 2
	if ( self.Value != "" ) then
		w = w + GModMenuLayout.MeasureTextWidth( self.Value, t.Fonts.Body )
	end
	self:SetWide( math.max( 16, math.min( w, ScrW() - t.Version.Right - t.Spacing.M ) ) )

end

function PANEL:Paint( w, h )

	local t = GModMenuTheme
	local maxW = w - t.Version.PadX * 2
	local value = GModMenuLayout.TruncateText( self.Value, t.Fonts.Body, maxW )

	draw.RoundedBox( t.Radius, 0, 0, w, h, t.Colors.VersionBackground )
	draw.SimpleText( value, t.Fonts.Body, t.Version.PadX, h / 2, t.Colors.Paper, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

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
