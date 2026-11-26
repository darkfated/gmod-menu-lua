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
	self.OnBack = nil

	self.Back = vgui.Create( "GModMenuButton", self )
	self.Back:UsePopupStyle( true )
	self.Back:SetFont( t.Fonts.Control )
	self.Back:SetTall( t.NewGame.Row )
	self.Back.Action = function()
		if ( self.OnBack ) then self.OnBack() end
	end

	self.Search = vgui.Create( "GModMenuTextEntry", self )
	self.Search:SetFont( t.Fonts.Control )
	self.Search:SetPlaceholderText( language.GetPhrase( "svsearch_placeholder" ) )
	self.Search:SetInputStyle( "search" )
	self.Search.OnChange = function()
		GModMenuStore.SetServerSearch( self.Search:GetValue() )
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
		if ( IsValid( popup ) ) then popup:Toggle() end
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

function PANEL:ApplyFrame( x, y, w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local gap = ng.CategoryGap

	self:SetPos( x, y )
	self:SetSize( w, h )

	self:Refresh()

	local usable = math.max( 0, w - gap * 2 )
	local hasIcon = self.Back:HasIconTexture()
	local iconW = hasIcon && ( t.Icons.Gamemode + t.Nav.TextGap ) || 0
	local backText = self.Back.Text or ""
	local backW = math.Clamp( GModMenuLayout.MeasureTextWidth( backText, t.Fonts.Control ) + ng.HeaderInset * 2 + iconW, 96, 260 )
	local filterW = math.min( 112, math.max( 88, math.floor( usable * 0.12 ) ) )
	local sortW = math.min( 176, math.max( 136, math.floor( usable * 0.2 ) ) )
	local gapTotal = gap * 2 + gap
	local searchW = usable - backW - filterW - sortW - gapTotal

	if ( searchW < 120 ) then
		local overflow = 120 - searchW
		local takeSort = math.min( overflow, math.max( 0, sortW - 112 ) )
		sortW = sortW - takeSort
		overflow = overflow - takeSort
		local takeBack = math.min( overflow, math.max( 0, backW - 96 ) )
		backW = backW - takeBack
		overflow = overflow - takeBack
		local takeFilter = math.min( overflow, math.max( 0, filterW - 80 ) )
		filterW = filterW - takeFilter
		searchW = math.max( 80, usable - backW - filterW - sortW - gapTotal )
	end

	local rowH = math.min( ng.Row, h )
	local yCenter = math.floor( ( h - rowH ) / 2 )
	local xPos = gap

	self.Back:SetPos( xPos, yCenter )
	self.Back:SetSize( backW, rowH )
	xPos = xPos + backW + gap

	self.Search:SetPos( xPos, yCenter )
	self.Search:SetSize( searchW, rowH )
	xPos = xPos + searchW + gap

	self.Sort:SetPos( xPos, yCenter )
	self.Sort:SetSize( sortW, rowH )

	self.Filters:SetPos( w - gap - filterW, yCenter )
	self.Filters:SetSize( filterW, rowH )

end

function PANEL:Refresh()

	local gm = GModMenuStore.ServerGamemode or ""
	local text = gm
	local iconName = gm
	if ( gm == "" ) then
		text = language.GetPhrase( "servers_gamemodes" )
		iconName = ""
	elseif ( gm == "__unknown__" ) then
		text = language.GetPhrase( "server_gamemode_unreachable" )
		iconName = ""
	else
		for id, gamemode in ipairs( GModMenuStore.Gamemodes or {} ) do
			if ( gamemode.name == gm ) then
				text = gamemode.title or gm
				break
			end
		end
	end

	local icon = iconName != "" && GModMenuAssets.GetGamemodeIcon( iconName ) || nil
	if ( GModMenuAssets.IsMaterialReady( icon ) ) then
		self.Back:SetIconMaterialAsset( icon, GModMenuTheme.Icons.Gamemode, GModMenuTheme.Icons.Gamemode, GModMenuTheme.Colors.White )
	else
		self.Back.Icon = nil
		self.Back.IconColor = nil
	end
	self.Back:SetButtonText( text )
	self.Back:InvalidateLayout( true )
	self.Sort:SetSelected( GModMenuStore.ServerSort )

end

function PANEL:RefreshLocalization()

	self.Search:SetPlaceholderText( language.GetPhrase( "svsearch_placeholder" ) )
	self:Refresh()

end

vgui.Register( "GModMenuServerToolbar", PANEL, "EditablePanel" )
