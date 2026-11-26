local CATEGORY = {}

local function DrawArrow( x, y, expanded, color )

	local t = GModMenuTheme
	local s = t.Spacing.S
	local q = t.Spacing.XS

	surface.SetDrawColor( color )

	if ( expanded ) then
		surface.DrawLine( x - q, y, x, y + s )
		surface.DrawLine( x, y + s, x + q, y )
	else
		surface.DrawLine( x, y - s, x + q, y )
		surface.DrawLine( x + q, y, x, y + s )
	end

end

function CATEGORY:Init()

	self:SetMouseInputEnabled( true )
	self.Key = ""
	self.TextKey = ""
	self.Text = ""
	self.Font = GModMenuTheme.Fonts.Body
	self.RowHeight = GModMenuTheme.Rail.ItemHeight
	self.Depth = 0
	self.Active = false
	self.Expanded = true
	self.SubCategories = {}
	self.Action = nil

end

function CATEGORY:SetFont( font )
	self.Font = font or GModMenuTheme.Fonts.Body
end

function CATEGORY:SetRowHeight( height )

	self.RowHeight = height or GModMenuTheme.Rail.ItemHeight
	self:InvalidateLayout( true )

end

function CATEGORY:SetDepth( depth )
	self.Depth = depth or 0
end

function CATEGORY:BindLocalizationKey( key )

	self.Key = key or ""
	self.TextKey = self.Key
	GModMenuLocalization.BindTarget( self, self.TextKey )

end

function CATEGORY:SetCategoryText( text )

	self.Text = text or ""
	self.TextKey = ""
	self:InvalidateLayout()

end

function CATEGORY:ApplyLocalizedText()

	if ( self.TextKey == "" ) then return end

	self.Text = language.GetPhrase( self.TextKey )
	self:InvalidateLayout()

end

function CATEGORY:SetAction( action )
	self.Action = action
end

function CATEGORY:HasSubCategories()
	return #self.SubCategories > 0
end

function CATEGORY:SetExpandedState( value )

	self.Expanded = value and true or false
	self:InvalidateLayout( true )

end

function CATEGORY:Toggle()

	if ( !self:HasSubCategories() ) then return end
	self:SetExpandedState( !self.Expanded )

end

function CATEGORY:AddSubCategory( key, action )

	local child = vgui.Create( "GModMenuCategory", self )
	child:SetDepth( self.Depth + 1 )
	child:BindLocalizationKey( key )
	child:SetAction( action )
	table.insert( self.SubCategories, child )
	self.Expanded = true
	self:InvalidateLayout( true )

	return child

end

function CATEGORY:GetContentHeight()

	if ( !self:HasSubCategories() || !self.Expanded ) then return self.RowHeight end

	local t = GModMenuTheme
	local height = self.RowHeight

	for id, child in ipairs( self.SubCategories ) do
		if ( child:IsVisible() ) then height = height + child:GetContentHeight() + t.Rail.ItemGap end
	end

	return height

end

function CATEGORY:PerformLayout( w, h )

	w = w or self:GetWide()
	h = h or self:GetTall()

	if ( !self:HasSubCategories() || !self.Expanded ) then
		for id, child in ipairs( self.SubCategories ) do child:SetVisible( false ) end
		return
	end

	local t = GModMenuTheme
	local m = GModMenuLayout.GetMetrics()
	local y = self.RowHeight

	for id, child in ipairs( self.SubCategories ) do
		child:SetVisible( true )
		child:SetFont( m.optionFont )
		child:SetRowHeight( m.itemHeight )
		child:SetPos( 0, y )
		child:SetSize( w, child:GetContentHeight() )
		y = y + child:GetContentHeight() + t.Rail.ItemGap
	end

end

function CATEGORY:Paint( w, h )

	local t = GModMenuTheme
	local rowH = math.min( self.RowHeight, h )
	local highlight = self.Active || self.Hovered

	local inset = t.Spacing.M * 2 + self.Depth * t.Spacing.M
	local textW = math.max( t.Spacing.M, w - inset - t.Spacing.M * 2 )
	local arrowX = w - t.Spacing.M * 2

	if ( highlight ) then
		draw.RoundedBox( 6, 0, 0, w, rowH, Color( 0, 0, 0, 110 ) )
		surface.SetDrawColor( t.Colors.Accent )
		surface.DrawRect( 0, 0, 4, rowH )
	end

	if ( self:HasSubCategories() ) then
		textW = math.max( t.Spacing.M, textW - t.Icons.Medium )
		DrawArrow( arrowX, rowH / 2, self.Expanded, highlight && t.Colors.Accent || t.Colors.Muted )
	end

	local text = GModMenuLayout.TruncateText( self.Text, self.Font, textW )
	local color = highlight && t.Colors.Accent || t.Colors.Paper

	draw.SimpleText( text, self.Font, inset, rowH / 2, color, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

end

function CATEGORY:OnCursorEntered()

	self:SetCursor( "hand" )
	surface.PlaySound( "garrysmod/ui_hover.wav" )

end

function CATEGORY:OnCursorExited()
	self:SetCursor( "arrow" )
end

function CATEGORY:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT ) then return end

	surface.PlaySound( "garrysmod/ui_click.wav" )
	self:Toggle()
	if ( self.Action ) then self:Action() end

end

vgui.Register( "GModMenuCategory", CATEGORY, "EditablePanel" )
