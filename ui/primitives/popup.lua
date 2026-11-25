local POPUP = {}

function POPUP:Init()

	self:SetSize( GModMenuTheme.Popups.Width, 80 )
	self:SetVisible( false )
	self:SetMouseInputEnabled( true )
	self:SetZPos( 900 )

	self.AnchorButton = nil
	self.AnchorOrigin = nil
	self.ContentPadding = GModMenuTheme.Spacing.S

end

function POPUP:GetContentBounds()

	local w, h = self:GetSize()
	return self.ContentPadding, self.ContentPadding, w - self.ContentPadding * 2, h - self.ContentPadding * 2

end

function POPUP:ApplyContentHeight( contentHeight )

	self:SetTall( GModMenuLayout.SnapEven( math.max( 32, contentHeight ) ) + self.ContentPadding * 2 )

end

function POPUP:ApplyContentWidth( contentWidth )

	self:SetWide( GModMenuLayout.SnapEven( math.max( 32, contentWidth ) ) + self.ContentPadding * 2 )

end

function POPUP:BindAnchorButton( button, origin )

	self.AnchorButton = button
	self.AnchorOrigin = origin or button
	self:UpdatePosition()

end

function POPUP:UpdatePosition()

	local t = GModMenuTheme
	local w, h = self:GetSize()
	local margin = t.Spacing.M

	if ( IsValid( self.AnchorButton ) && IsValid( self.AnchorOrigin ) ) then
		local buttonX, buttonY = self.AnchorButton:LocalToScreen( 0, 0 )
		local buttonW, buttonH = self.AnchorButton:GetSize()

		local x = buttonX + buttonW / 2 - w / 2
		local y = buttonY + buttonH + t.Popups.AnchorGap

		self:SetPos(
			math.Clamp( x, margin, math.max( margin, ScrW() - w - margin ) ),
			math.Clamp( y, margin, math.max( margin, ScrH() - h - margin ) )
		)
		return
	end

	local x, y = GModMenuLayout.GetFallbackPopupPosition( margin, h )
	self:SetPos(
		math.Clamp( x, margin, math.max( margin, ScrW() - w - margin ) ),
		math.Clamp( y, margin, math.max( margin, ScrH() - h - margin ) )
	)

end

function POPUP:Open()

	GModMenuContext.ForEachPopup( function( popup )
		if ( popup != self ) then popup:Close() end
	end )

	self:SetVisible( true )
	self:RefreshContent()
	self:UpdatePosition()

end

function POPUP:Close()

	if ( !self:IsVisible() ) then return end
	self:SetVisible( false )

end

function POPUP:Toggle()
	if ( self:IsVisible() ) then self:Close() else self:Open() end
end

function POPUP:RefreshContent()
end

function POPUP:OnMousePressed( mouse )
	if ( mouse == MOUSE_LEFT ) then self:Close() end
end

function POPUP:Paint()

	local t = GModMenuTheme
	GModMenuTheme.DrawPanelFrame( self, t.Colors.PopupFill, t.Colors.PopupBorder )

end

vgui.Register( "GModMenuPopupPanel", POPUP, "EditablePanel" )

local PANEL = {}

vgui.Register( "PopupPanel", PANEL, "GModMenuPopupPanel" )
