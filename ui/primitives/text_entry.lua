local PANEL = {}

function PANEL:Init()

	local t = GModMenuTheme

	self:SetFont( t.Fonts.Control )
	self:SetTextColor( t.NewGame.InputText )
	self:SetPaintBackground( false )
	self.m_bLoseFocusOnClickAway = false
	self.Placeholder = ""
	self.InputStyle = "text"
	self:SetTall( t.NewGame.TextHeight )

end

function PANEL:SetPlaceholderText( text )
	self.Placeholder = text or ""
end

function PANEL:SetInputStyle( style )

	self.InputStyle = style or "text"
	self:SetTall( GModMenuTheme.NewGame.TextHeight )

end

function PANEL:PerformLayout()

	local ng = GModMenuTheme.NewGame
	self:SetTall( self.InputStyle == "search" && ng.SearchHeight || ng.TextHeight )

end

function PANEL:Paint( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local border = ng.InputBorder
	if ( self:HasFocus() ) then border = ng.FocusBorder end
	if ( !self:IsEnabled() ) then border = ng.Disabled end

	local inset = ng.SmallRadius / 2

	draw.RoundedBox( ng.InputRadius, 0, 0, w, h, border )
	draw.RoundedBox( ng.InputRadius, inset, inset, w - inset * 2, h - inset * 2, ng.Panel )

	local value = self:GetValue() or ""
	local font = self:GetFont() or t.Fonts.Body
	local textX = ng.HeaderInset / 2
	local textW = 0

	if ( value == "" && self.Placeholder != "" ) then
		draw.SimpleText( self.Placeholder, font, textX, h / 2, ng.Placeholder, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	else
		draw.SimpleText( value, font, textX, h / 2, self:GetTextColor(), draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		surface.SetFont( font )
		textW = surface.GetTextSize( value )
	end

	if ( self:HasFocus() && math.floor( CurTime() * 2 ) % 2 == 0 ) then
		surface.SetDrawColor( ng.FocusBorder )
		surface.DrawRect( textX + textW, h / 2 - ng.Row / 4, ng.SmallRadius / 2, ng.Row / 2 )
	end

	return true

end

vgui.Register( "GModMenuTextEntry", PANEL, "DTextEntry" )
