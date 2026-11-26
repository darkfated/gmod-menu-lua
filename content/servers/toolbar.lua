local SORT_OPTIONS = {
	{ value = "rank", text = "server_ranking" },
	{ value = "ping", text = "server_ping" },
	{ value = "players", text = "server_players" },
	{ value = "name", text = "server_name_header" },
	{ value = "map", text = "server_mapname" }
}

local PANEL = {}

function PANEL:Init()

	local t = GModMenuTheme

	self:SetMouseInputEnabled( true )
	self.ShowSort = true
	self.ShowFilters = true
	self.SearchPlaceholderKey = "svsearch_placeholder"
	self.OnSearch = nil

	self.Search = vgui.Create( "GModMenuTextEntry", self )
	self.Search:SetFont( t.Fonts.Control )
	self.Search:SetPlaceholderText( language.GetPhrase( self.SearchPlaceholderKey ) )
	self.Search:SetInputStyle( "search" )
	self.Search.OnChange = function()
		local value = self.Search:GetValue() or ""
		if ( self.OnSearch ) then
			self.OnSearch( value )
		else
			GModMenuStore.SetServerSearch( value )
		end
	end

	self.RefreshButton = vgui.Create( "GModMenuButton", self )
	self.RefreshButton:UsePopupStyle( true )
	self.RefreshButton:SetFont( t.Fonts.Control )
	self.RefreshButton:BindLocalizationKey( "servers_refresh" )
	self.RefreshButton.Action = function()
		if ( GModMenuServerBrowser.IsRefreshing() ) then
			GModMenuServerBrowser.Stop()
		else
			GModMenuServerBrowser.Refresh()
		end
	end

	self.Sort = vgui.Create( "GModMenuDropdown", self )
	self.Sort:SetOptions( SORT_OPTIONS )
	self.Sort.OnSelect = function( value )
		GModMenuStore.SetServerSort( value )
	end

	self.Filters = vgui.Create( "GModMenuButton", self )
	self.Filters:UsePopupStyle( true )
	self.Filters:SetFont( t.Fonts.Control )
	self.Filters:SetButtonText( "Filters" )
	self.Filters.Action = function()
		local popup = GModMenuContext.GetPopup( "filters" )
		if ( IsValid( popup ) ) then
			popup:SetAnchorDirection( "below", "end" )
			popup:Toggle()
		end
	end
	self.Filters.OnMousePressed = function( button, mouse )
		if ( mouse != MOUSE_LEFT ) then return end
		surface.PlaySound( "garrysmod/ui_click.wav" )
		if ( button.Action ) then button.Action() end
		return true
	end

	local popup = GModMenuContext.GetPopup( "filters" )
	if ( IsValid( popup ) ) then popup:BindAnchorButton( self.Filters, self ) end

	self:Refresh()

end

function PANEL:SetMode( mode )

	self.ShowSort = mode != "gamemodes"
	self.ShowFilters = mode != "gamemodes"
	self.SearchPlaceholderKey = mode == "gamemodes" && "gmsearch_placeholder" || "svsearch_placeholder"
	self.Search:SetPlaceholderText( language.GetPhrase( self.SearchPlaceholderKey ) )
	if ( IsValid( self.Sort ) ) then self.Sort:SetVisible( self.ShowSort ) end
	if ( IsValid( self.Filters ) ) then self.Filters:SetVisible( self.ShowFilters ) end

end

function PANEL:ApplyFrame( x, y, w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local gap = ng.CategoryGap

	self:SetPos( x, y )
	self:SetSize( w, h )

	self:Refresh()

	local usable = math.max( 0, w - gap * 2 )
	local refreshLabel = language.GetPhrase( "servers_refresh" )
	local stopLabel = language.GetPhrase( "servers_stoprefresh" )
	local refreshW = math.Clamp( math.max( GModMenuLayout.MeasureTextWidth( refreshLabel, t.Fonts.Control ), GModMenuLayout.MeasureTextWidth( stopLabel, t.Fonts.Control ) ) + ng.HeaderInset * 2, 132, 196 )
	local sortW = self.ShowSort && math.Clamp( refreshW, 132, 180 ) || 0
	local filterW = self.ShowFilters && math.Clamp( refreshW, 132, 180 ) || 0
	local controlCount = 1 + ( self.ShowSort && 1 || 0 ) + ( self.ShowFilters && 1 || 0 )
	local searchW = math.max( 80, usable - refreshW - sortW - filterW - gap * controlCount )

	local rowH = math.min( ng.Row, h )
	local yCenter = math.floor( ( h - rowH ) / 2 )
	local xPos = gap

	self.Search:SetPos( xPos, yCenter )
	self.Search:SetSize( searchW, rowH )
	xPos = xPos + searchW + gap

	self.RefreshButton:SetPos( xPos, yCenter )
	self.RefreshButton:SetSize( refreshW, rowH )
	xPos = xPos + refreshW + gap

	if ( self.ShowSort ) then
		self.Sort:SetPos( xPos, yCenter )
		self.Sort:SetSize( sortW, rowH )
		xPos = xPos + sortW + gap
	end

	if ( self.ShowFilters ) then
		self.Filters:SetPos( w - gap - filterW, yCenter )
		self.Filters:SetSize( filterW, rowH )
	end

end

function PANEL:Refresh()

	self.Sort:SetSelected( GModMenuStore.ServerSort )
	local refreshing = GModMenuServerBrowser.IsRefreshing()
	self.RefreshButton:SetButtonText( language.GetPhrase( refreshing && "servers_stoprefresh" || "servers_refresh" ) )

end

function PANEL:RefreshLocalization()

	self.Search:SetPlaceholderText( language.GetPhrase( self.SearchPlaceholderKey or "svsearch_placeholder" ) )
	self:Refresh()

end

vgui.Register( "GModMenuServerToolbar", PANEL, "EditablePanel" )
