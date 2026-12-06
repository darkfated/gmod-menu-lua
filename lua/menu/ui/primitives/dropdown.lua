
local ITEM = {}

local function DrawIcon( material, x, y )

	if ( !GModMenuAssets.IsMaterialReady( material ) ) then return false end

	local t = GModMenuTheme
	local size = t.Icons.Gamemode
	surface.SetDrawColor( t.Colors.White )
	surface.SetMaterial( material )
	surface.DrawTexturedRect( x, y - size / 2, size, size )
	return true

end

function ITEM:Init()

	local t = GModMenuTheme

	self:SetMouseInputEnabled( true )
	self:SetTall( t.Popups.RowHeight )
	self.RowText = ""
	self.Icon = nil
	self.Value = nil
	self.Selected = false
	self.Dropdown = nil

end

function ITEM:SetRowText( text )

	self.RowText = text or ""

end

function ITEM:SetIcon( material )

	self.Icon = material

end

function ITEM:Paint( w, h )

	local t = GModMenuTheme
	local fill = self.Selected && t.Colors.PopupActive
	if ( self.Hovered && !self.Selected ) then fill = t.Colors.PopupHover end

	local ink = t.Colors.PopupText
	if ( self.Selected ) then ink = t.Colors.Accent end
	if ( self.Hovered && !self.Selected ) then ink = t.Colors.Ink end

	if ( fill ) then draw.RoundedBox( t.PopupRowRadius, 0, 0, w, h, fill ) end

	local textX = t.Spacing.S * 2
	if ( DrawIcon( self.Icon, t.Spacing.S, h / 2 ) ) then textX = textX + t.Icons.Gamemode end

	local text = GModMenuLayout.TruncateText( self.RowText, t.Fonts.Control, math.max( 0, w - textX - t.Spacing.S ) )
	draw.SimpleText( text, t.Fonts.Control, textX, h / 2, ink, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

end

function ITEM:OnCursorEntered()

	self:SetCursor( "hand" )

end

function ITEM:OnCursorExited()

	self:SetCursor( "arrow" )

end

function ITEM:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT ) then return end
	if ( IsValid( self.Dropdown ) ) then self.Dropdown:Choose( self.Value ) end
	return true

end

vgui.Register( "GModMenuDropdownItem", ITEM, "EditablePanel" )

local LABEL = {}

function LABEL:Init()

	self:SetMouseInputEnabled( true )
	self:SetTall( GModMenuTheme.NewGame.DropdownHeight )
	self.LabelText = ""
	self.Icon = nil
	self.Dropdown = nil

end

function LABEL:SetRowText( text )

	self.LabelText = text or ""

end

function LABEL:SetIcon( material )

	self.Icon = material

end

function LABEL:Paint( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local fill = ng.DropdownFill
	if ( self.Hovered ) then fill = ng.DropdownHoverFill end

	local inset = ng.SmallRadius / 2
	draw.RoundedBox( ng.InputRadius, 0, 0, w, h, ng.DropdownBorder )
	draw.RoundedBox( ng.InputRadius, inset, inset, w - inset * 2, h - inset * 2, fill )

	local textX = ng.DropdownRowPadX
	if ( DrawIcon( self.Icon, textX, h / 2 ) ) then textX = textX + t.Icons.Gamemode + t.Spacing.S end

	local text = GModMenuLayout.TruncateText( self.LabelText, ng.ControlFont, math.max( 0, w - textX - ng.DropdownRowPadX - ng.SmallRadius ) )
	draw.SimpleText( text, ng.ControlFont, textX, h / 2, ng.InputText, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	local caretX = w - ng.DropdownRowPadX
	local caretY = h / 2
	surface.SetDrawColor( t.NewGame.InputText )
	surface.DrawPoly( {
		{ x = caretX, y = caretY + t.NewGame.SmallRadius },
		{ x = caretX - t.NewGame.SmallRadius, y = caretY - t.NewGame.SmallRadius },
		{ x = caretX + t.NewGame.SmallRadius, y = caretY - t.NewGame.SmallRadius }
	} )

end

function LABEL:OnCursorEntered()

	self:SetCursor( "hand" )

end

function LABEL:OnCursorExited()

	self:SetCursor( "arrow" )

end

function LABEL:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT ) then return end
	self.Dropdown:ToggleList()
	return true

end

vgui.Register( "GModMenuDropdownLabel", LABEL, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	self:SetMouseInputEnabled( true )
	self:SetZPos( 100 )
	self:SetTall( GModMenuTheme.NewGame.DropdownHeight )
	self.Options = {}
	self.Selected = nil
	self.OnSelect = nil
	self.List = nil

	self.Label = vgui.Create( "GModMenuDropdownLabel", self )
	self.Label.Dropdown = self

end

function PANEL:SetOptions( options )

	self.Options = options
	self:RefreshLabel()
	if ( IsValid( self.List ) ) then self:BuildList() end

end

function PANEL:SetSelected( value )

	self.Selected = value
	self:RefreshLabel()

	if ( IsValid( self.List ) ) then
		for id, item in ipairs( self.List.Scroll:GetCanvas():GetChildren() ) do
			if ( item.Value != nil ) then item.Selected = item.Value == self.Selected end
		end
	end

end

function PANEL:GetSelected()

	return self.Selected

end

function PANEL:RefreshLabel()

	for id, option in ipairs( self.Options ) do
		if ( option.value == self.Selected ) then
			local text = option.label or language.GetPhrase( option.text or tostring( option.value ) )
			self.Label:SetRowText( text )
			self.Label:SetIcon( option.icon )
			return
		end
	end

	self.Label:SetRowText( "" )
	self.Label:SetIcon( nil )

end

function PANEL:LayoutListContent()

	local list = self.List
	if ( !IsValid( list ) || !IsValid( list.Scroll ) ) then return end

	local x, y, w, h = list:GetContentBounds()
	list.Scroll:SetPos( x, y )
	list.Scroll:SetSize( w, h )

end

function PANEL:BuildList()

	local list = self.List
	if ( !IsValid( list ) || !IsValid( list.Scroll ) ) then return end

	local t = GModMenuTheme
	local host = list.Scroll
	host:Clear()

	for id, option in ipairs( self.Options ) do
		local text = option.label or language.GetPhrase( option.text or tostring( option.value ) )
		local item = vgui.Create( "GModMenuDropdownItem", host )
		item:SetRowText( text )
		item:SetIcon( option.icon )
		item.Value = option.value
		item.Selected = option.value == self.Selected
		item.Dropdown = self
		item:Dock( TOP )
		item:DockMargin( 0, 0, 0, id < #self.Options && t.Spacing.S || 0 )
		host:AddItem( item )
	end

	local rows = math.max( 1, math.min( #self.Options, t.NewGame.DropdownMaxRows ) )
	local contentH = #self.Options > 0 && rows * t.Popups.RowHeight + ( rows - 1 ) * t.Spacing.S || t.Popups.RowHeight
	list:ApplyContentHeight( math.min( contentH, ScrH() * t.Popups.MaxHeightRatio ) )
	self:LayoutListContent()

end

function PANEL:ToggleList()

	if ( IsValid( self.List ) ) then
		self:CloseList()
		return
	end

	local root = GModMenuContext.Panel( "Root" )
	if ( !IsValid( root ) ) then return end

	GModMenuContext.ForEachPopup( function( popup ) popup:Close() end )

	local list = vgui.Create( "GModMenuPopupPanel", root )
	list:SetZPos( 500 )
	list:SetWide( self:GetWide() )
	list.Dropdown = self
	list.WasDown = input.IsMouseDown( MOUSE_LEFT )
	list:SetVisible( true )

	list.Scroll = vgui.Create( "GModMenuScrollPanel", list )
	list.Scroll.Paint = function() end

	self.List = list
	GModMenuContext.BindPopup( "dropdown", list )

	list.Close = function()

		if ( IsValid( self ) ) then
			self:CloseList()
			return
		end

		GModMenuContext.BindPopup( "dropdown", nil )
		if ( IsValid( list ) ) then list:Remove() end

	end

	self:BuildList()
	self:PositionList()

	list.Think = function()

		if ( !IsValid( self ) ) then
			GModMenuContext.BindPopup( "dropdown", nil )
			if ( IsValid( list ) ) then list:Remove() end
			return
		end
		if ( !list:IsVisible() ) then self:CloseList() return end

		local otherPopup = false
		GModMenuContext.ForEachPopup( function( popup )

			if ( popup != list && popup:IsVisible() ) then otherPopup = true end

		end )
		if ( otherPopup ) then self:CloseList() return end

		self:PositionList()

		local down = input.IsMouseDown( MOUSE_LEFT )
		if ( down && !list.WasDown ) then
			local mx, my = gui.MouseX(), gui.MouseY()
			local lx, ly = list:LocalToScreen( 0, 0 )
			local bx, by = self:LocalToScreen( 0, 0 )
			local inList = mx >= lx && mx <= lx + list:GetWide() && my >= ly && my <= ly + list:GetTall()
			local inButton = mx >= bx && mx <= bx + self:GetWide() && my >= by && my <= by + self:GetTall()

			if ( !inList && !inButton ) then self:CloseList() return end
		end

		list.WasDown = down

	end

	list.OnKeyCodePressed = function( _, key )

		if ( key == KEY_ESCAPE ) then self:CloseList() end

	end
	list:SetKeyboardInputEnabled( true )

end

function PANEL:PositionList()

	if ( !IsValid( self.List ) ) then return end

	local t = GModMenuTheme
	local margin = t.Spacing.M
	self.List:SetWide( self:GetWide() )

	local x, y = self:LocalToScreen( 0, self:GetTall() + t.NewGame.DropdownGap )
	local w, h = self.List:GetSize()
	if ( y + h > ScrH() - margin ) then
		local _, buttonY = self:LocalToScreen( 0, 0 )
		y = buttonY - h - t.NewGame.DropdownGap
	end

	self.List:SetPos(
		math.Clamp( x, margin, math.max( margin, ScrW() - w - margin ) ),
		math.Clamp( y, margin, math.max( margin, ScrH() - h - margin ) )
	)
	self:LayoutListContent()

end

function PANEL:CloseList()

	local list = self.List
	self.List = nil
	GModMenuContext.BindPopup( "dropdown", nil )

	if ( IsValid( list ) ) then list:Remove() end

end

function PANEL:Choose( value )

	self:SetSelected( value )
	if ( self.OnSelect ) then self.OnSelect( value ) end
	self:CloseList()

end

function PANEL:PerformLayout()

	local t = GModMenuTheme
	self.Label:SetPos( 0, 0 )
	self.Label:SetSize( self:GetWide(), t.NewGame.DropdownHeight )

end

function PANEL:OnRemove()

	self:CloseList()

end

function PANEL:Paint()
end

vgui.Register( "GModMenuDropdown", PANEL, "EditablePanel" )
