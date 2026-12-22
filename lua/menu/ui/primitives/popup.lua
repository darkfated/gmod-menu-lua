
local POPUP = {}

function POPUP:Init()

	self:SetSize( GModMenuTheme.Popups.Width, 80 )
	self:SetVisible( false )
	self:SetMouseInputEnabled( true )
	self:SetKeyboardInputEnabled( true )
	self:SetZPos( 900 )

	self.AnchorButton = nil
	self.AnchorOrigin = nil
	self.AnchorDirection = "left"
	self.AnchorAlign = "start"
	self.AnchorWidth = nil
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

function POPUP:SetAnchorDirection( direction, align )

	self.AnchorDirection = direction or "left"
	if ( align ) then self.AnchorAlign = align end
	self:UpdatePosition()

end

function POPUP:SetAnchorWidth( width )

	self.AnchorWidth = width
	if ( width ) then self:SetWide( width ) end
	self:UpdatePosition()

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
		local x = buttonX - w - t.Popups.AnchorGap
		local y = buttonY

		if ( self.AnchorDirection == "below" ) then
			if ( self.AnchorWidth ) then w = self.AnchorWidth self:SetWide( w ) end
			x = buttonX
			if ( self.AnchorAlign == "end" ) then x = buttonX + self.AnchorButton:GetWide() - w end
			y = buttonY + self.AnchorButton:GetTall() + t.Popups.AnchorGap
		elseif ( self.AnchorDirection == "above" ) then
			if ( self.AnchorWidth ) then w = self.AnchorWidth self:SetWide( w ) end
			x = buttonX
			if ( self.AnchorAlign == "end" ) then x = buttonX + self.AnchorButton:GetWide() - w end
			y = buttonY - h - t.Popups.AnchorGap
		elseif ( self.AnchorDirection == "right" ) then
			x = buttonX + self.AnchorButton:GetWide() + t.Popups.AnchorGap
			y = buttonY
		end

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
	self.WasMouseDown = true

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

function POPUP:RefreshIfVisible()

	if ( self:IsVisible() ) then self:RefreshContent() end

end

function POPUP:Think()

	if ( !self:IsVisible() ) then
		self.WasMouseDown = false
		return
	end

	local down = input.IsMouseDown( MOUSE_LEFT ) || input.IsMouseDown( MOUSE_RIGHT )
	if ( down && !self.WasMouseDown ) then
		local mx, my = gui.MouseX(), gui.MouseY()
		local x, y = self:LocalToScreen( 0, 0 )
		local inside = mx >= x && mx < x + self:GetWide() && my >= y && my < y + self:GetTall()
		local onAnchor = false
		if ( !inside && IsValid( self.AnchorButton ) ) then
			local ax, ay = self.AnchorButton:LocalToScreen( 0, 0 )
			onAnchor = mx >= ax && mx < ax + self.AnchorButton:GetWide() && my >= ay && my < ay + self.AnchorButton:GetTall()
		end
		if ( !inside && !onAnchor ) then self:Close() end
	end

	self.WasMouseDown = down

end

function POPUP:OnMousePressed( mouse )
end

function POPUP:Paint()

	local t = GModMenuTheme
	GModMenuTheme.DrawPanelFrame( self, t.Colors.PopupFill, t.Colors.PopupBorder )

end

vgui.Register( "GModMenuPopupPanel", POPUP, "EditablePanel" )

local PANEL = {}

vgui.Register( "PopupPanel", PANEL, "GModMenuPopupPanel" )
