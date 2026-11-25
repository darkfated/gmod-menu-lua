local TILE = {}

function TILE:Init()

	self:SetMouseInputEnabled( true )
	self.MapName = ""
	self.Favorite = false
	self.Selected = false
	self.LastClick = 0
	self.Grid = nil
	self.Thumbnail = nil
	self.FavoriteIcon = GModMenuAssets.GetIcon( "favourite_server" )
	self.FavoriteOffIcon = GModMenuAssets.GetIcon( "favourite_server_del" )

end

function TILE:SetTileSize( w, h )

	self:SetSize( w, h )

end

function TILE:SetMapName( name )

	self.MapName = name or ""
	local mat = GModMenuAssets.GetMaterial( "maps/thumb/" .. self.MapName .. ".png" )
	self.Thumbnail = GModMenuAssets.IsMaterialReady( mat ) && mat || nil

end

function TILE:Paint( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local border = self.Selected && t.Colors.Accent || ( self.Hovered && ng.InputBorder || ng.TileBorder )
	local inset = t.Border
	local innerW = w - inset * 2
	local innerH = h - inset * 2
	local labelH = ng.TileLabelHeight + ng.SmallRadius
	local iconSize = ng.FavoriteIconSize
	local iconX = w - iconSize - ng.FavInset
	local iconY = ng.FavInset

	surface.SetDrawColor( ng.Shadow )
	surface.DrawRect( 0, ng.SmallRadius, w, h - ng.SmallRadius )
	surface.SetDrawColor( border )
	surface.DrawRect( 0, 0, w, h )

	if ( self.Thumbnail ) then
		surface.SetDrawColor( t.Colors.White )
		surface.SetMaterial( self.Thumbnail )
		surface.DrawTexturedRect( inset, inset, innerW, innerH )
	else
		GModMenuTheme.DrawGradientBox( inset, inset, innerW, innerH, ng.Category, ng.Panel, 0 )
		local parts = string.Split( self.MapName, "_" )
		local monogram = ""
		for i = 1, math.min( 2, #parts ) do monogram = monogram .. string.upper( string.sub( parts[ i ], 1, 1 ) ) end
		if ( monogram == "" ) then monogram = self.MapName end
		draw.SimpleText( monogram, t.Fonts.Title, w / 2, ( h - labelH ) / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
	end

	local panelY = h - labelH
	surface.SetDrawColor( t.Colors.Caption )
	surface.DrawRect( inset, panelY, innerW, labelH )

	local label = GModMenuLayout.TruncateText( self.MapName, ng.MapLabelFont, innerW - ng.CategoryGap * 2 )
	draw.SimpleText( label, ng.MapLabelFont, w / 2, panelY + labelH / 2 - 1, t.Colors.White, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )

	if ( self.Favorite || self.Hovered ) then
		local icon = self.Favorite && self.Hovered && self.FavoriteOffIcon || self.FavoriteIcon
		surface.SetDrawColor( self.Favorite && t.Colors.White || ng.FavoriteIdle )
		surface.SetMaterial( icon )
		surface.DrawTexturedRect( iconX, iconY, iconSize, iconSize )
	end

end

function TILE:IsFavoriteHotspot( x, y )

	local ng = GModMenuTheme.NewGame
	local iconSize = ng.FavoriteIconSize
	local iconX = self:GetWide() - iconSize - ng.FavInset
	local iconY = ng.FavInset

	return x >= iconX && x <= iconX + iconSize && y >= iconY && y <= iconY + iconSize

end

function TILE:OnCursorEntered()
	self:SetCursor( "hand" )
end

function TILE:OnCursorExited()
	self:SetCursor( "arrow" )
end

function TILE:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT ) then return end

	local x, y = self:ScreenToLocal( gui.MouseX(), gui.MouseY() )
	if ( self:IsFavoriteHotspot( x, y ) ) then
		GModMenuMapCatalog.ToggleFavorite( self.MapName )
		return true
	end

	local now = CurTime()
	local doubleClick = now - self.LastClick < 0.3
	self.LastClick = now

	if ( IsValid( self.Grid ) ) then self.Grid:SelectMap( self.MapName ) end
	if ( doubleClick && IsValid( self.Grid ) && self.Grid.OnStart ) then self.Grid.OnStart() end

	return true

end

vgui.Register( "GModMenuMapTile", TILE, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	local ng = GModMenuTheme.NewGame

	self:SetFrameless( true )
	self.HeaderHeight = ng.Row
	self:SetHeaderFont( GModMenuTheme.Fonts.Title )
	self:SetHeaderText( language.GetPhrase( "new_game" ) )

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Tiles = {}
	self.Category = ""
	self.Search = ""
	self.Cols = 1
	self.TileW = ng.TileSize + ng.TilePadding * 2
	self.TileH = self.TileW + ng.TileLabelHeight - ng.TilePadding
	self.OnStart = nil

end

function PANEL:ApplyFrame( x, y, w, h, gm )

	local ng = GModMenuTheme.NewGame

	self:SetPos( x, y )
	self:SetSize( w, h )

	self.TileW = gm.tileW
	self.TileH = gm.tileH
	self.Cols = gm.tileCols

	self.Scroll:SetPos( 0, ng.Row )
	self.Scroll:SetSize( w, math.max( 0, h - ng.Row ) )

	self:Refresh()

end

function PANEL:SelectMap( name )
	GModMenuStore.SetMapSelection( name, self.Category )
end

function PANEL:SetCategory( category, search )

	self.Category = category or ""
	self.Search = search or ""
	self:Refresh()

end

function PANEL:Refresh()

	self.Scroll:Clear()
	self.Tiles = {}

	local t = GModMenuTheme
	local list = table.Copy( GModMenuStore.Maps[ self.Category ] or {} )
	table.sort( list )

	local favorites = {}
	for id, name in ipairs( GModMenuStore.Maps.Favourites or {} ) do favorites[ name ] = true end

	local filtered = {}
	for id, name in ipairs( list ) do
		if ( GModMenuMapCatalog.MatchesSearch( name, self.Search ) ) then table.insert( filtered, name ) end
	end

	local categoryName = self.Category
	if ( categoryName == "Favourites" ) then categoryName = language.GetPhrase( "newgame_favorite_maps" ) end
	if ( categoryName == "Other" ) then categoryName = language.GetPhrase( "spawnmenu.category.other" ) end

	self:SetHeaderText( categoryName )
	self:SetHeaderBadge( #filtered .. " " .. language.GetPhrase( #filtered == 1 && "newgame_map" || "newgame_maps" ) )

	for id, name in ipairs( filtered ) do
		local tile = vgui.Create( "GModMenuMapTile", self.Scroll )
		tile:SetTileSize( self.TileW, self.TileH )
		tile:SetMapName( name )
		tile.Favorite = favorites[ name ] and true or false
		tile.Selected = name == string.Trim( GModMenuStore.Map )
		tile.Grid = self
		table.insert( self.Tiles, tile )
	end

	self:LayoutTiles()

end

function PANEL:LayoutTiles()

	local ng = GModMenuTheme.NewGame
	local gap = ng.TileGap
	local cols = math.max( 1, self.Cols )
	local rows = math.max( 1, math.ceil( #self.Tiles / cols ) )

	for id, tile in ipairs( self.Tiles ) do
		local col = ( id - 1 ) % cols
		local row = math.floor( ( id - 1 ) / cols )
		tile:SetPos( ng.Pad + col * ( self.TileW + gap ), ng.Pad + row * ( self.TileH + gap ) )
	end

	self.Scroll:GetCanvas():SetTall( ng.Pad * 2 + rows * self.TileH + ( rows - 1 ) * gap )

end

function PANEL:RefreshSelection()

	for id, tile in ipairs( self.Tiles ) do
		tile.Selected = tile.MapName == string.Trim( GModMenuStore.Map )
	end

end

function PANEL:ScrollToSelection()

	for id, tile in ipairs( self.Tiles ) do
		if ( tile.Selected ) then
			self.Scroll:ScrollToChild( tile )
			return
		end
	end

end

vgui.Register( "GModMenuMapGrid", PANEL, "GModMenuCard" )
