
local PANEL = {}

function PANEL:Init()

	local t = GModMenu.Theme

	self:SetMouseInputEnabled( true )
	self:SetTall( t.NewGame.Row )
	self.Checked = false
	self.LabelText = ""
	self.Font = t.NewGame.ControlFont
	self.Indent = 0
	self.OnChange = nil

end

function PANEL:SetIndent( value )

	self.Indent = value or 0

end

function PANEL:SetFont( font )

	self.Font = font or GModMenu.Theme.Fonts.Body

end

function PANEL:SetLabelText( text )

	local t = GModMenu.Theme
	self.LabelText = text or ""
	local width = t.NewGame.FavSize + t.NewGame.CheckGap + GModMenu.Layout.MeasureTextWidth( language.GetPhrase( self.LabelText ), self.Font ) + self.Indent
	self:SetWide( GModMenu.Layout.SnapEven( width ) )

end

function PANEL:SetChecked( value )

	self.Checked = value == true

end

function PANEL:IsChecked()

	return self.Checked

end

function PANEL:Paint( w, h )

	local t = GModMenu.Theme
	local size = GModMenu.Layout.SnapEven( t.NewGame.FavSize )
	local x = self.Indent
	local y = math.floor( ( h - size ) / 2 )
	local inset = t.NewGame.SmallRadius / 2
	local radius = t.NewGame.SmallRadius + t.Border
	local innerSize = size - inset * 2
	local enabled = self:IsEnabled()

	if ( self.Checked && enabled ) then
		draw.RoundedBox( radius, x, y, size, size, t.NewGame.ButtonFill )
	else
		local border = t.NewGame.InputBorder
		if ( self.Hovered && enabled ) then border = t.NewGame.ButtonFill end
		if ( !enabled ) then border = t.NewGame.Disabled end

		draw.RoundedBox( radius, x, y, size, size, border )
		draw.RoundedBox( radius, x + inset, y + inset, innerSize, innerSize, t.NewGame.Panel )
	end

	local ink = enabled && t.NewGame.Label || t.NewGame.Disabled
	draw.SimpleText( language.GetPhrase( self.LabelText ), self.Font, x + size + t.NewGame.CheckGap, h / 2, ink, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

end

function PANEL:OnCursorEntered()

	if ( self:IsEnabled() ) then self:SetCursor( "hand" ) end

end

function PANEL:OnCursorExited()

	self:SetCursor( "arrow" )

end

function PANEL:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || !self:IsEnabled() ) then return end

	self.Checked = !self.Checked
	if ( self.OnChange ) then self.OnChange( self.Checked ) end
	return true

end

vgui.Register( "GModMenuCheckBox", PANEL, "EditablePanel" )
