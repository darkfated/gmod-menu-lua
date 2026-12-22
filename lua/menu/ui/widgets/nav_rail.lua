
local ITEM = {}

function ITEM:Init()

	self:SetTall( GModMenu.Theme.NewGame.Row )
	self:SetMouseInputEnabled( true )
	self.Value = nil
	self.TextKey = ""
	self.Text = ""
	self.Count = nil
	self.Active = false
	self.Action = nil
	self.Indent = 0

end

function ITEM:BindLocalizationKey( key )

	self.TextKey = key or ""
	if ( self.TextKey == "" ) then return end
	GModMenu.Localization.BindTarget( self, self.TextKey )

end

function ITEM:ApplyLocalizedText()

	if ( self.TextKey == "" ) then return end
	self.Text = language.GetPhrase( self.TextKey )

end

function ITEM:SetText( text )

	self.Text = tostring( text or "" )
	self.TextKey = ""

end

function ITEM:SetCount( count )

	self.Count = count

end

function ITEM:SetActive( value )

	self.Active = value == true

end

function ITEM:SetIndent( value )

	self.Indent = value or 0

end

function ITEM:Paint( w, h )

	local t = GModMenu.Theme
	local highlight = self.Active || self.Hovered
	local inset = t.Spacing.M * 2 + ( self.Indent or 0 )
	local countW = 0

	t.DrawMenuRowHighlight( w, h, highlight )

	if ( self.Count != nil ) then
		local font = t.Fonts.Control
		local count = tostring( self.Count )
		countW = GModMenu.Layout.MeasureTextWidth( count, font ) + t.Spacing.M
		draw.SimpleText( count, font, w - t.Spacing.M * 2, h / 2, highlight && t.Colors.Accent || t.Colors.Muted, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )
	end

	local labelW = math.max( 0, w - inset - t.Spacing.M * 2 - countW )
	local label = GModMenu.Layout.TruncateText( self.Text, t.Fonts.Menu, labelW )
	draw.SimpleText( label, t.Fonts.Menu, inset, h / 2, highlight && t.Colors.Accent || t.Colors.Paper, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

end

function ITEM:OnCursorEntered()

	self:SetCursor( "hand" )
	surface.PlaySound( "garrysmod/ui_hover.wav" )

end

function ITEM:OnCursorExited()

	self:SetCursor( "arrow" )

end

function ITEM:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || !self.Action ) then return end
	surface.PlaySound( "garrysmod/ui_click.wav" )
	self.Action()
	return true

end

vgui.Register( "GModMenuNavItem", ITEM, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	self.Items = {}
	self.Bottom = {}

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self.Back = vgui.Create( "GModMenuButton", self )
	self.Back:UsePopupStyle( true )
	self.Back:SetFont( GModMenu.Theme.Fonts.Title )
	self.Back:UseBackIcon()
	self.Back:BindLocalizationKey( "back_to_main_menu" )
	self.Back:SetTall( GModMenu.Theme.NewGame.ButtonHeight )
	self.Back:SetClickSound( "garrysmod/ui_return.wav" )
	self.Back.Action = function()

		GModMenu.Pages.Show( "main" )

	end

end

function PANEL:AddItem( key, value, action, indent )

	local item = vgui.Create( "GModMenuNavItem", self.Scroll )
	if ( key && key != "" ) then item:BindLocalizationKey( key ) end
	item.Value = value
	item.Action = action
	item:SetIndent( indent or 0 )
	self.Scroll:AddItem( item )
	table.insert( self.Items, item )
	return item

end

function PANEL:ClearItems()

	self.Scroll:Clear()
	self.Items = {}

end

function PANEL:AddBottomControl( control, height )

	table.insert( self.Bottom, { Control = control, Height = height } )

end

function PANEL:SetActive( value )

	for id, item in ipairs( self.Items ) do
		item:SetActive( item.Value == value )
	end

end

function PANEL:SetBackAction( action )

	self.Back.Action = action

end

function PANEL:SetBackText( text )

	self.Back:SetButtonText( text )

end

function PANEL:BindBackLocalizationKey( key )

	self.Back:BindLocalizationKey( key )

end

function PANEL:LayoutItems()

	local ng = GModMenu.Theme.NewGame

	local count = 0
	for _, item in ipairs( self.Items ) do
		if ( item:IsVisible() ) then count = count + 1 end
	end

	local height = math.max( 0, count * ( ng.Row + ng.CategoryGap ) - ng.CategoryGap )
	local w = self.Scroll:GetListWidth( height )
	local y = 0

	for id, item in ipairs( self.Items ) do
		if ( item:IsVisible() ) then
			item:SetPos( 0, y )
			item:SetSize( w, ng.Row )
			y = y + ng.Row + ng.CategoryGap
		end
	end

	self.Scroll:GetCanvas():SetTall( height )
	self.Scroll:InvalidateLayout( true )

end

function PANEL:ApplyFrame( x, y, w, h )

	local ng = GModMenu.Theme.NewGame

	self:SetPos( x, y )
	self:SetSize( w, h )

	local contentBottom = h - ng.ButtonHeight
	self.Back:SetPos( 0, contentBottom )
	self.Back:SetSize( w, ng.ButtonHeight )

	contentBottom = contentBottom - ng.CategoryGap

	for id = #self.Bottom, 1, -1 do
		local entry = self.Bottom[ id ]
		contentBottom = contentBottom - entry.Height
		entry.Control:SetPos( 0, contentBottom )
		entry.Control:SetSize( w, entry.Height )
		contentBottom = contentBottom - ng.CategoryGap
	end

	self.Scroll:SetPos( 0, 0 )
	self.Scroll:SetSize( w, math.max( 0, contentBottom ) )
	self:LayoutItems()

end

vgui.Register( "GModMenuNavRail", PANEL, "EditablePanel" )
