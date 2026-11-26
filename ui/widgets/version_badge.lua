local PANEL = {}

function PANEL:Init()

	self:SetSize( 16, GModMenuTheme.Version.Height )
	self:SetZPos( 1000 )
	self:SetMouseInputEnabled( true )
	self.Value = ""
	self.Secondary = ""
	self.SecondaryColor = GModMenuTheme.Colors.Muted

end

function PANEL:SetVersionText( text, secondary, secondaryColor )

	self.Value = text or ""
	self.Secondary = secondary or ""
	self.SecondaryColor = secondaryColor or GModMenuTheme.Colors.Muted
	self:PerformLayout()

end

function PANEL:GetVersionText()
	return self.Value
end

function PANEL:PerformLayout()

	local t = GModMenuTheme
	local w = t.Version.PadX * 2
	if ( self.Value != "" ) then
		w = w + GModMenuLayout.MeasureTextWidth( self.Value, t.Fonts.Body )
	end
	if ( self.Secondary != "" ) then
		if ( self.Value != "" ) then w = w + t.Spacing.S * 2 end
		w = w + GModMenuLayout.MeasureTextWidth( self.Secondary, t.Fonts.Body )
	end
	self:SetWide( math.max( 16, math.min( w, ScrW() - t.Version.Right - t.Spacing.M ) ) )

end

function PANEL:Paint( w, h )

	local t = GModMenuTheme
	local x = t.Version.PadX
	local maxW = w - t.Version.PadX * 2

	draw.RoundedBox( t.Radius, 0, 0, w, h, t.Colors.VersionBackground )

	if ( self.Secondary == "" ) then
		draw.SimpleText( GModMenuLayout.TruncateText( self.Value, t.Fonts.Body, maxW ), t.Fonts.Body, x, h / 2, t.Colors.Paper, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		return
	end

	local mainW = 0
	local gap = 0
	if ( self.Value != "" ) then
		mainW = GModMenuLayout.MeasureTextWidth( self.Value, t.Fonts.Body )
		gap = t.Spacing.S * 2
		draw.SimpleText( self.Value, t.Fonts.Body, x, h / 2, t.Colors.Paper, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	end

	local secondaryW = math.max( 0, maxW - mainW - gap )
	local secondary = GModMenuLayout.TruncateText( self.Secondary, t.Fonts.Body, secondaryW )
	draw.SimpleText( secondary, t.Fonts.Body, x + mainW + gap, h / 2, self.SecondaryColor, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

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
