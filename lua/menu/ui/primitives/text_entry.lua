
local PANEL = {}

local function TargetHeight( style )

	local ng = GModMenu.Theme.NewGame
	return style == "search" && ng.SearchHeight || ng.TextHeight

end

function PANEL:Init()

	local t = GModMenu.Theme
	local ng = t.NewGame

	self:SetFont( ng.ControlFont )
	self:SetTextColor( ng.InputText )
	self:SetPaintBackground( false )
	self:SetCursor( "beam" )
	self.m_bLoseFocusOnClickAway = true
	self.Placeholder = ""
	self.InputStyle = "text"
	self:SetTall( ng.TextHeight )

end

function PANEL:SetPlaceholderText( text )

	self.Placeholder = text or ""

end

function PANEL:SetInputStyle( style )

	style = style or "text"
	if ( self.InputStyle == style ) then return end

	self.InputStyle = style
	self:SetTall( TargetHeight( style ) )
	self:InvalidateLayout()

end

function PANEL:PerformLayout()

	self:SetTall( TargetHeight( self.InputStyle ) )

end

function PANEL:Paint( w, h )

	local t = GModMenu.Theme
	local ng = t.NewGame
	local focused = self:HasFocus()
	local enabled = self:IsEnabled()
	local border = ng.Disabled
	if ( enabled ) then border = ng.InputBorder end
	if ( focused ) then border = ng.FocusBorder end
	local inset = math.max( 1, math.floor( ng.SmallRadius / 2 ) )

	draw.RoundedBox( ng.InputRadius, 0, 0, w, h, border )
	draw.RoundedBox( ng.InputRadius, inset, inset, w - inset * 2, h - inset * 2, ng.Panel )

	local value = self:GetValue()
	local font = self:GetFont()
	local textX = t.Spacing.M
	local maxW = math.max( 0, w - textX * 2 )

	surface.SetFont( font )

	if ( value == "" && self.Placeholder != "" && !focused ) then
		draw.SimpleText( GModMenu.Layout.TruncateText( self.Placeholder, font, maxW ), font, textX, h / 2, ng.Placeholder, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		return true
	end

	local drawValue = self.InputStyle == "password" && string.rep( "*", utf8.len( value ) or #value ) || value
	local textW = surface.GetTextSize( drawValue )
	while ( textW > maxW && #drawValue > 0 ) do
		drawValue = string.sub( drawValue, 2 )
		textW = surface.GetTextSize( drawValue )
	end

	draw.SimpleText( drawValue, font, textX, h / 2, enabled && self:GetTextColor() || ng.Disabled, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	if ( focused && math.floor( CurTime() * 2 ) % 2 == 0 ) then
		local caretX = math.min( w - textX - 1, textX + textW )
		local caretW = math.max( 1, math.floor( ng.SmallRadius / 2 ) )
		local caretH = math.floor( ng.Row / 2 )
		surface.SetDrawColor( ng.FocusBorder )
		surface.DrawRect( caretX, math.floor( ( h - caretH ) / 2 ), caretW, caretH )
	end

	return true

end

vgui.Register( "GModMenuTextEntry", PANEL, "DTextEntry" )
