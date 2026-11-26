local PANEL = {}

function PANEL:Init()

	local t = GModMenuTheme

	self:SetMouseInputEnabled( true )
	self.HeaderHeight = 0
	self.HeaderText = ""
	self.HeaderBadge = ""
	self.HeaderFont = t.Fonts.Title
	self.Frameless = false
	self.HeaderIcon = nil
	self.HeaderIconW = 0
	self.HeaderIconH = 0

end

function PANEL:SetHeaderText( text )
	self.HeaderText = text or ""
end

function PANEL:SetHeaderBadge( text )
	self.HeaderBadge = text or ""
end

function PANEL:SetHeaderFont( font )
	self.HeaderFont = font or GModMenuTheme.Fonts.Title
end

function PANEL:SetFrameless( value )
	self.Frameless = value and true or false
end

function PANEL:Paint( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame

	if ( self.Frameless ) then
		if ( self.HeaderHeight <= 0 ) then return end
		draw.RoundedBox( ng.PanelRadius, 0, ng.SmallRadius, w, self.HeaderHeight - ng.SmallRadius, ng.Shadow )
		draw.RoundedBox( ng.PanelRadius, 0, 0, w, self.HeaderHeight, ng.Panel )
	else
		draw.RoundedBox( ng.PanelRadius, 0, ng.SmallRadius, w, h - ng.SmallRadius, ng.Shadow )
		draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Panel )
	end

	if ( self.HeaderHeight <= 0 ) then return end

	local badgeFont = t.Fonts.Title
	local badgeX = w
	local badgeW = 0

	if ( self.HeaderBadge != "" ) then
		badgeW = GModMenuLayout.SnapEven( GModMenuLayout.MeasureTextWidth( self.HeaderBadge, badgeFont ) )
		badgeX = w - badgeW - ng.HeaderInset
	end

	local iconX = ng.HeaderInset
	local textX = ng.HeaderInset
	local iconW = self.HeaderIconW or 0
	local iconH = self.HeaderIconH or 0
	if ( GModMenuAssets.IsMaterialReady( self.HeaderIcon ) && iconW > 0 && iconH > 0 ) then
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( self.HeaderIcon )
		surface.DrawTexturedRect( iconX, math.floor( ( self.HeaderHeight - iconH ) / 2 ), iconW, iconH )
		textX = iconX + iconW + t.Spacing.S
	end

	local labelW = math.max( 0, badgeX - textX - ng.HeaderInset )
	local label = GModMenuLayout.TruncateText( self.HeaderText, self.HeaderFont, labelW )
	draw.SimpleText( label, self.HeaderFont, textX, self.HeaderHeight / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	if ( self.HeaderBadge == "" ) then return end

	draw.SimpleText( self.HeaderBadge, badgeFont, badgeX, self.HeaderHeight / 2, ng.Label, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

end

vgui.Register( "GModMenuCard", PANEL, "EditablePanel" )
