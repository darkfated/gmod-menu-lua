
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

	self.Active = value == true

end

function ITEM:Paint( w, h )

	local t = GModMenuTheme
	local highlight = self.Active || self.Hovered
	local inset = t.Spacing.M * 2

	t.DrawMenuRowHighlight( w, h, highlight )

	local label = GModMenuLayout.TruncateText( self.Text, t.Fonts.Menu, math.max( 0, w - inset * 2 ) )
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

	if ( mouse != MOUSE_LEFT ) then return end
	surface.PlaySound( "garrysmod/ui_click.wav" )
	self.Action()
	return true

end

vgui.Register( "GModMenuSavesCategoryItem", ITEM, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	self:SetFrameless( true )
	self.Items = {}

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self.Back = vgui.Create( "GModMenuButton", self )
	self.Back:UsePopupStyle( true )
	self.Back:SetFont( GModMenuTheme.Fonts.Title )
	self.Back:UseBackIcon()
	self.Back:BindLocalizationKey( "back_to_main_menu" )
	self.Back:SetTall( GModMenuTheme.NewGame.ButtonHeight )
	self.Back.Action = function()

		GModMenuPages.Show( "main" )

	end

	local categories = {
		{ key = "saves.local", category = "local" },
		{ key = "saves.subscribed_ugc", category = "subscribed_ugc" },
		{ key = "saves.trending", category = "trending" },
		{ key = "saves.popular", category = "popular" },
		{ key = "saves.latest", category = "latest" },
		{ key = "saves.favorite", category = "favorite" },
		{ key = "saves.mine", category = "mine" },
		{ key = "saves.followed", category = "followed" },
		{ key = "saves.friends", category = "friends" }
	}

	for id, data in ipairs( categories ) do
		local item = vgui.Create( "GModMenuSavesCategoryItem", self.Scroll )
		item:BindLocalizationKey( data.key )
		item.Category = data.category
		item.Action = function()

			GModMenuSavesBrowser.SetCategory( data.category )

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
		item:SetActive( item.Category == GModMenuStore.SaveCategory )
	end

end

vgui.Register( "GModMenuSavesRail", PANEL, "GModMenuCard" )
