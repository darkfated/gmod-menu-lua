
local SORT_OPTIONS = {
	{ value = "rank", text = "server_ranking" },
	{ value = "ping", text = "server_ping" },
	{ value = "players", text = "server_players" },
	{ value = "name", text = "server_name_header" },
	{ value = "map", text = "server_mapname" }
}

local MIN_SEARCH_WIDTH = 160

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

		local value = self.Search:GetValue()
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
	self.Sort:SetVisible( self.ShowSort )
	self.Filters:SetVisible( self.ShowFilters )

end

function PANEL:GetRefreshWidth()

	local t = GModMenuTheme
	local ng = t.NewGame
	local refreshLabel = language.GetPhrase( "servers_refresh" )
	local stopLabel = language.GetPhrase( "servers_stoprefresh" )
	local labelW = math.max( GModMenuLayout.MeasureTextWidth( refreshLabel, t.Fonts.Control ), GModMenuLayout.MeasureTextWidth( stopLabel, t.Fonts.Control ) )

	return math.Clamp( labelW + ng.HeaderInset * 2, 132, 196 )

end

function PANEL:GetControlWidth()

	return math.Clamp( self:GetRefreshWidth(), 132, 180 )

end

function PANEL:IsCompact( width )

	if ( !self.ShowSort && !self.ShowFilters ) then return false end

	local ng = GModMenuTheme.NewGame
	local gap = ng.CategoryGap
	local usable = math.max( 0, ( width or self:GetWide() ) - gap * 2 )
	local sortW = self.ShowSort && self:GetControlWidth() || 0
	local filterW = self.ShowFilters && self:GetControlWidth() || 0
	local count = 1 + ( self.ShowSort && 1 || 0 ) + ( self.ShowFilters && 1 || 0 )

	return usable - self:GetRefreshWidth() - sortW - filterW - gap * count < MIN_SEARCH_WIDTH

end

function PANEL:PreferredHeight( width )

	local ng = GModMenuTheme.NewGame

	return self:IsCompact( width ) && ng.Row * 2 + ng.CategoryGap || ng.Row

end

function PANEL:ApplyFrame( x, y, w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local gap = ng.CategoryGap

	self:SetPos( x, y )
	self:SetSize( w, h )

	self:Refresh()

	local usable = math.max( 0, w - gap * 2 )
	local rowH = math.min( ng.Row, h )

	if ( self:IsCompact( w ) ) then
		local refreshW = math.min( self:GetRefreshWidth(), math.max( 96, math.floor( usable * 0.34 ) ) )
		local searchW = math.max( 80, usable - refreshW - gap )
		local bottomY = ng.Row + gap

		self.Search:SetPos( gap, 0 )
		self.Search:SetSize( searchW, rowH )

		self.RefreshButton:SetPos( w - gap - refreshW, 0 )
		self.RefreshButton:SetSize( refreshW, rowH )

		local count = ( self.ShowSort && 1 || 0 ) + ( self.ShowFilters && 1 || 0 )
		local controlW = math.max( 60, math.floor( ( usable - gap * ( count - 1 ) ) / math.max( 1, count ) ) )
		local xPos = gap

		if ( self.ShowSort ) then
			self.Sort:SetPos( xPos, bottomY )
			self.Sort:SetSize( controlW, rowH )
			xPos = xPos + controlW + gap
		end

		if ( self.ShowFilters ) then
			self.Filters:SetPos( xPos, bottomY )
			self.Filters:SetSize( controlW, rowH )
		end

		return
	end

	local refreshW = self:GetRefreshWidth()
	local sortW = self.ShowSort && self:GetControlWidth() || 0
	local filterW = self.ShowFilters && self:GetControlWidth() || 0
	local count = 1 + ( self.ShowSort && 1 || 0 ) + ( self.ShowFilters && 1 || 0 )
	local searchW = math.max( 80, usable - refreshW - sortW - filterW - gap * count )
	local yCenter = math.floor( ( h - rowH ) / 2 )
	local xPos = gap

	self.Search:SetPos( xPos, yCenter )
	self.Search:SetSize( searchW, rowH )
	xPos = xPos + searchW + gap

	if ( self.ShowSort ) then
		self.Sort:SetPos( xPos, yCenter )
		self.Sort:SetSize( sortW, rowH )
		xPos = xPos + sortW + gap
	end

	if ( self.ShowFilters ) then
		self.Filters:SetPos( xPos, yCenter )
		self.Filters:SetSize( filterW, rowH )
	end

	self.RefreshButton:SetPos( w - gap - refreshW, yCenter )
	self.RefreshButton:SetSize( refreshW, rowH )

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
