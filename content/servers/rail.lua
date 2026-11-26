local ITEM = {}

function ITEM:Init()

	self:SetTall( GModMenuTheme.NewGame.Row )
	self:SetMouseInputEnabled( true )
	self.Source = ""
	self.TextKey = ""
	self.Text = ""
	self.Count = nil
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
	self.Active = value and true or false
end

function ITEM:Paint( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local fill = ng.Category
	local ink = ng.Text

	if ( self.Active ) then
		fill = ng.CategoryActive
	elseif ( self.Hovered ) then
		fill = ng.CategoryHover
	end

	draw.RoundedBox( ng.SmallRadius, 0, 0, w, h, fill )

	local label = GModMenuLayout.TruncateText( self.Text, t.Fonts.Title, w - ng.HeaderInset * 2 )
	draw.SimpleText( label, t.Fonts.Title, ng.HeaderInset, h / 2, ink, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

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

vgui.Register( "GModMenuServerSourceItem", ITEM, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	self:SetFrameless( true )
	self.Items = {}
	self.OnSearch = nil

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self.RefreshButton = vgui.Create( "GModMenuButton", self )
	self.RefreshButton:UsePopupStyle( true )
	self.RefreshButton:SetFont( GModMenuTheme.Fonts.Control )
	self.RefreshButton:BindLocalizationKey( "servers_refresh" )
	self.RefreshButton.Action = function()
		if ( GModMenuServerBrowser.IsRefreshing() ) then
			GModMenuServerBrowser.Stop()
		else
			GModMenuServerBrowser.Refresh()
		end
	end

	self.Search = vgui.Create( "GModMenuTextEntry", self )
	self.Search:SetFont( GModMenuTheme.Fonts.Title )
	self.Search:SetPlaceholderText( language.GetPhrase( "gmsearch_placeholder" ) )
	self.Search:SetInputStyle( "search" )
	self.Search.OnChange = function()
		if ( self.OnSearch ) then self.OnSearch( self.Search:GetValue() or "" ) end
	end

	self.Back = vgui.Create( "GModMenuButton", self )
	self.Back:UsePopupStyle( true )
	self.Back:SetFont( GModMenuTheme.Fonts.Title )
	self.Back:BindLocalizationKey( "back_to_main_menu" )
	self.Back:SetTall( GModMenuTheme.NewGame.ButtonHeight )
	self.Back.Action = function()
		GModMenuStore.SetServerGamemode( "" )
		GModMenuPages.Show( "main" )
	end

end

function PANEL:AddItem( key, action )

	local item = vgui.Create( "GModMenuServerSourceItem", self.Scroll )
	item:BindLocalizationKey( key )
	item.Action = action
	self.Scroll:AddItem( item )
	table.insert( self.Items, item )
	return item

end

function PANEL:ApplyFrame( x, y, w, h )

	local ng = GModMenuTheme.NewGame

	self:SetPos( x, y )
	self:SetSize( w, h )

	local backY = h - ng.ButtonHeight
	local refreshY = backY - ng.CategoryGap - ng.Row
	local searchY = refreshY - ng.CategoryGap - ng.SearchHeight

	self.Scroll:SetPos( 0, 0 )
	self.Scroll:SetSize( w, math.max( 0, searchY - ng.CategoryGap ) )

	self.Search:SetPos( 0, searchY )
	self.Search:SetSize( w, ng.SearchHeight )

	self.RefreshButton:SetPos( 0, refreshY )
	self.RefreshButton:SetSize( w, ng.Row )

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
		if ( item:IsVisible() ) then
			item:SetPos( 0, y )
			item:SetSize( w, ng.Row )
			y = y + ng.Row + ng.CategoryGap
		end
	end

	self.Scroll:GetCanvas():SetTall( math.max( 0, y - ng.CategoryGap ) )

end

function PANEL:Refresh()

	local source = GModMenuStore.ServerSource
	for id, item in ipairs( self.Items ) do
		if ( item.Source != "" ) then item:SetActive( item.Source == source ) end
	end
	local refreshing = GModMenuServerBrowser.IsRefreshing()
	self.RefreshButton:BindLocalizationKey( refreshing && "servers_stoprefresh" || "servers_refresh" )
	self:LayoutItems()

end

function PANEL:RefreshLocalization()

	if ( GModMenuStore.ServerGamemode == "" ) then
		self.Search:SetPlaceholderText( language.GetPhrase( "gmsearch_placeholder" ) )
	else
		self.Search:SetPlaceholderText( language.GetPhrase( "svsearch_placeholder" ) )
	end

end

function PANEL:SetSearchText( text )
	self.Search:SetText( text or "" )
end

vgui.Register( "GModMenuServerRail", PANEL, "GModMenuCard" )
