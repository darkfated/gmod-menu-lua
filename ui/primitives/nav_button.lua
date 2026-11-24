local NAVBUTTON = {}

function NAVBUTTON:ResizeToContent()

	local t = GModMenuTheme

	if ( self.HideText || self.Text == "" ) then
		self:SetWide( t.Nav.ButtonHeight )
		return
	end

	self:SetWide( math.Clamp( self:GetContentWidth(), t.Nav.ButtonHeight, 220 ) )

end

function NAVBUTTON:PerformLayout()

	local base = vgui.GetControlTable( "GModMenuButton" )
	base.PerformLayout( self )
	self:ResizeToContent()

end

vgui.Register( "GModMenuNavButton", NAVBUTTON, "GModMenuButton" )
