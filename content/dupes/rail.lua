local ITEM = {}

function ITEM:Init()
	self:SetTall( GModMenuTheme.NewGame.Row )
	self:SetMouseInputEnabled( true )
	self.Category = ""
	self.TextKey = ""
	self.Text = ""
	self.Active = false
	self.Action = nil
end

function ITEM:BindLocalizationKey( key )
	self.TextKey = key or ""
	GModMenuLocalization.BindTarget( self, self.TextKey )
end

function ITEM:ApplyLocalizedText()
	self.Text = language.GetPhrase( self.TextKey )
end

function ITEM:SetActive( value )
	self.Active = value && true || false
end

function ITEM:Paint( w, h )
	local t = GModMenuTheme
	local ng = t.NewGame
	local fill = ng.Category
	if ( self.Active ) then fill = ng.CategoryActive elseif ( self.Hovered ) then fill = ng.CategoryHover end

	draw.RoundedBox( ng.SmallRadius, 0, 0, w, h, fill )
	local label = GModMenuLayout.TruncateText( self.Text, t.Fonts.Title, math.max( 0, w - ng.HeaderInset * 2 ) )
	draw.SimpleText( label, t.Fonts.Title, ng.HeaderInset, h / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
end

function ITEM:OnCursorEntered()
	self:SetCursor( "hand" )
	surface.PlaySound( "garrysmod/ui_hover.wav" )
end

function ITEM:OnCursorExited()
	self:SetCursor( "arrow" )
end

function ITEM:OnMousePressed( mouse )
	if ( mouse != MOUSE_LEFT ) then return end
	surface.PlaySound( "garrysmod/ui_click.wav" )
	if ( self.Action ) then self.Action() end
	return true
end

vgui.Register( "GModMenuDupesCategoryItem", ITEM, "EditablePanel" )

local PANEL = {}

function PANEL:Init()
	self:SetFrameless( true )
	self.Items = {}

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self.Back = vgui.Create( "GModMenuButton", self )
	self.Back:UsePopupStyle( true )
	self.Back:SetFont( GModMenuTheme.Fonts.Title )
	self.Back:BindLocalizationKey( "back_to_main_menu" )
	self.Back:SetTall( GModMenuTheme.NewGame.ButtonHeight )
	self.Back.Action = function()
		GModMenuPages.Show( "main" )
	end

	local categories = {
		{ key = "dupes.local", category = "local" },
		{ key = "dupes.subscribed_ugc", category = "subscribed_ugc" },
		{ key = "dupes.trending", category = "trending" },
		{ key = "dupes.popular", category = "popular" },
		{ key = "dupes.latest", category = "latest" },
		{ key = "dupes.favorite", category = "favorite" },
		{ key = "dupes.mine", category = "mine" },
		{ key = "dupes.followed", category = "followed" },
		{ key = "dupes.friends", category = "friends" }
	}

	for id, data in ipairs( categories ) do
		local item = vgui.Create( "GModMenuDupesCategoryItem", self.Scroll )
		item:BindLocalizationKey( data.key )
		item.Category = data.category
		item.Action = function()
			GModMenuDupesBrowser.SetCategory( data.category )
		end
		self.Scroll:AddItem( item )
		table.insert( self.Items, item )
	end

	self:Refresh()
end

function PANEL:ApplyFrame( x, y, w, h )
	local ng = GModMenuTheme.NewGame

	self:SetPos( x, y )
	self:SetSize( w, h )

	local backY = h - ng.ButtonHeight
	self.Scroll:SetPos( 0, 0 )
	self.Scroll:SetSize( w, math.max( 0, backY - ng.CategoryGap ) )
	self.Back:SetPos( 0, backY )
	self.Back:SetSize( w, ng.ButtonHeight )
	self:LayoutItems()
end

function PANEL:LayoutItems()
	local ng = GModMenuTheme.NewGame
	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()
	local w = self.Scroll:GetCanvas():GetWide()
	local y = 0

	for id, item in ipairs( self.Items ) do
		item:SetPos( 0, y )
		item:SetSize( w, ng.Row )
		y = y + ng.Row + ng.CategoryGap
	end

	self.Scroll:GetCanvas():SetTall( math.max( 0, y - ng.CategoryGap ) )
end

function PANEL:Refresh()
	for id, item in ipairs( self.Items ) do
		item:SetActive( item.Category == GModMenuStore.DupeCategory )
	end
end

vgui.Register( "GModMenuDupesRail", PANEL, "GModMenuCard" )
