
local PANEL = {}

function PANEL:Init()

	self:SetMouseInputEnabled( true )
	self:SetKeyboardInputEnabled( true )
	self:SetTall( GModMenu.Theme.Nav.ButtonHeight )

	self.Icon = nil
	self.IconWidth = GModMenu.Theme.Icons.Medium
	self.IconHeight = GModMenu.Theme.Icons.Medium
	self.IconColor = nil
	self.Text = ""
	self.TextKey = ""
	self.Font = nil
	self.HideText = false
	self.TextWidth = 0
	self.PopupStyle = false
	self.PrimaryStyle = false
	self.IconOnly = false
	self.Truncate = true
	self.Active = false
	self.Disabled = false
	self.ClickSound = "garrysmod/ui_click.wav"

end

function PANEL:UsePopupStyle( value )

	self.PopupStyle = value == true
	self:InvalidateLayout()

end

function PANEL:UsePrimaryStyle( value )

	self.PrimaryStyle = value == true
	self:InvalidateLayout()

end

function PANEL:SetFont( font )

	self.Font = font
	self:InvalidateLayout()

end

function PANEL:GetTextFont()

	return self.Font || ( self.PrimaryStyle && GModMenu.Theme.NewGame.ButtonFont ) || GModMenu.Theme.Fonts.Body

end

function PANEL:SetTruncate( value )

	self.Truncate = value == true
	self:InvalidateLayout()

end

function PANEL:SetClickSound( sound )

	self.ClickSound = sound

end

function PANEL:UseIconOnly( value )

	self.IconOnly = value == true
	if ( self.IconOnly ) then self.HideText = true end
	self:InvalidateLayout()

end

function PANEL:SetDisabled( value )

	self.Disabled = value == true
	self:SetMouseInputEnabled( !self.Disabled )
	if ( self.Disabled ) then self:SetCursor( "arrow" ) end
	self:InvalidateLayout()

end

function PANEL:IsEnabled()

	return !self.Disabled

end

function PANEL:HasIconTexture()

	return GModMenu.Assets.IsMaterialReady( self.Icon )

end

function PANEL:GetPaddingX()

	if ( self.PrimaryStyle ) then return GModMenu.Theme.Spacing.M * 2 end
	return self.PopupStyle and GModMenu.Theme.Spacing.S or GModMenu.Theme.Nav.ButtonPadX

end

function PANEL:BindLocalizationKey( key )

	self.TextKey = key or ""
	GModMenu.Localization.BindTarget( self, self.TextKey )

end

function PANEL:SetButtonText( text )

	self.Text = text or ""
	self.TextKey = ""
	self:PerformLayout()

end

function PANEL:ApplyLocalizedText()

	if ( self.TextKey == "" ) then return end

	self.Text = language.GetPhrase( self.TextKey )
	self:PerformLayout()

end

function PANEL:SetIconByName( name, size )

	self.Icon = GModMenu.Assets.GetIcon( name )
	self.IconWidth = size or GModMenu.Theme.Icons.Medium
	self.IconHeight = self.IconWidth
	self:PerformLayout()

end

function PANEL:SetIconMaterialAsset( mat, w, h, color )

	self.Icon = mat
	self.IconWidth = w or GModMenu.Theme.Icons.Medium
	self.IconHeight = h or self.IconWidth
	self.IconColor = color
	self:PerformLayout()

end

function PANEL:UseBackIcon()

	self:SetIconMaterialAsset( GModMenu.Assets.GetIcon( "back_to_main_menu" ), GModMenu.Theme.Icons.Back, GModMenu.Theme.Icons.Back, GModMenu.Theme.Colors.White )

end

function PANEL:PerformLayout()

	self.TextWidth = GModMenu.Layout.MeasureTextWidth( self.Text, self:GetTextFont() )

end

function PANEL:GetContentWidth( padding )

	local t = GModMenu.Theme
	local iconW = self:HasIconTexture() and self.IconWidth or 0
	if ( self.IconOnly ) then return iconW + ( padding or 0 ) end

	local pad = padding or self:GetPaddingX()
	if ( self.HideText || self.Text == "" ) then return iconW + pad * 2 end

	local gap = iconW > 0 and t.Nav.TextGap or 0
	return iconW + gap + GModMenu.Layout.MeasureTextWidth( self.Text, self:GetTextFont() ) + pad * 2

end

function PANEL:SizeToContentsX( padding )

	self:SetWide( math.ceil( self:GetContentWidth( padding ) ) )
	return self:GetWide()

end

function PANEL:MeasureContentForWidth( w )

	local t = GModMenu.Theme
	local font = self:GetTextFont()
	local text = self.HideText and "" or self.Text
	local iconW = self:HasIconTexture() and self.IconWidth or 0
	local gap = iconW > 0 and t.Nav.TextGap or 0
	local pad = self:GetPaddingX()
	local textW = 0

	if ( text != "" ) then
		local maxW = math.max( 0, w - iconW - gap - pad * 2 )
		textW = GModMenu.Layout.MeasureTextWidth( text, font )

		if ( textW > maxW && self.Truncate ) then
			text = GModMenu.Layout.TruncateText( text, font, maxW )
			textW = GModMenu.Layout.MeasureTextWidth( text, font )
		end
	end

	local totalW = iconW
	if ( text != "" ) then totalW = totalW + gap + textW end

	return text, totalW, iconW, gap

end

function PANEL:Paint( w, h )

	local t = GModMenu.Theme
	local font = self:GetTextFont()

	if ( self.PrimaryStyle ) then
		local fill = t.NewGame.ButtonFill
		if ( self.Hovered && self:IsEnabled() ) then fill = t.NewGame.ButtonHoverFill end
		if ( !self:IsEnabled() ) then fill = t.NewGame.Category end
		draw.RoundedBox( t.NewGame.ButtonRadius, 0, 0, w, h, fill )
	elseif ( !self.IconOnly ) then
		if ( self.PopupStyle ) then
			local fill = t.Colors.PopupFill
			if ( self.Active ) then fill = t.Colors.PopupActive end
			if ( self.Hovered && !self.Active ) then fill = t.Colors.PopupHover end

			draw.RoundedBox( t.Radius, 0, 0, w, h, t.Colors.PopupBorder )
			draw.RoundedBox( t.PopupRowRadius, t.Border, t.Border, w - t.Border * 2, h - t.Border * 2, fill )
		else
			local fill = t.Colors.Paper
			if ( self.Active ) then fill = t.Colors.Accent end
			if ( self.Hovered && !self.Active ) then fill = t.Colors.White end

			draw.RoundedBox( t.Radius, 0, 0, w, h, fill )
		end
	end

	local text, totalW, iconW, gap = self:MeasureContentForWidth( w )
	local startX = math.floor( ( w - totalW ) / 2 )

	if ( iconW > 0 ) then
		local iconColor = self.IconColor or t.Colors.White
		if ( !self.IconColor ) then
			if ( self.PopupStyle ) then iconColor = t.Colors.PopupIcon end
			if ( self.IconOnly ) then
				iconColor = t.Colors.Paper
				if ( self.Hovered && self:IsEnabled() ) then iconColor = t.Colors.White end
				if ( !self:IsEnabled() ) then iconColor = t.Colors.RowDisabled end
			end
		end

		surface.SetDrawColor( iconColor )
		surface.SetMaterial( self.Icon )
		surface.DrawTexturedRect( startX, math.floor( ( h - self.IconHeight ) / 2 ), self.IconWidth, self.IconHeight )
	end

	if ( text != "" ) then
		local ink
		if ( self.PrimaryStyle ) then
			ink = self:IsEnabled() && t.NewGame.ButtonText || t.NewGame.Label
		elseif ( self.PopupStyle ) then
			ink = t.Colors.PopupText
			if ( self.Active ) then ink = t.Colors.Accent end
			if ( self.Hovered && !self.Active ) then ink = t.Colors.Ink end
			if ( !self:IsEnabled() ) then ink = t.Colors.PopupDisabled end
		else
			ink = self.Active and t.Colors.BadgeText or t.Colors.Ink
		end
		draw.SimpleText( text, font, startX + iconW + gap, h / 2, ink, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	end

end

function PANEL:OnCursorEntered()

	if ( !self:IsEnabled() ) then return end
	self:SetCursor( "hand" )

end

function PANEL:OnCursorExited()

	self:SetCursor( "arrow" )

end

function PANEL:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || !self:IsEnabled() ) then return false end

	if ( self.ClickSound ) then surface.PlaySound( self.ClickSound ) end
	if ( self.Action ) then self:Action() end

	return true

end

function PANEL:DoClick()

	self:OnMousePressed( MOUSE_LEFT )

end

vgui.Register( "GModMenuButton", PANEL, "EditablePanel" )
