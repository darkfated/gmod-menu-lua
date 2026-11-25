local ROW = {}

local function GetMaterialSize( mat )

	local ok, w, h = pcall( function() return mat:Width(), mat:Height() end )
	if ( ok && w && h && w > 0 && h > 0 ) then return w, h end

	if ( mat.GetTexture ) then
		local texOk, tex = pcall( function() return mat:GetTexture( "$basetexture" ) end )
		if ( texOk && tex ) then
			local sizeOk, texW, texH = pcall( function() return tex:Width(), tex:Height() end )
			if ( sizeOk && texW && texH && texW > 0 && texH > 0 ) then return texW, texH end
		end
	end

end

local function DrawThumbnail( row, x, y, w, h )
	local t = GModMenuTheme
	local ng = t.NewGame
	local mat = row.Thumbnail

	if ( mat ) then
		local mw, mh = GetMaterialSize( mat )
		if ( mw && mh ) then
			local scale = math.max( w / mw, h / mh )
			local sw, sh = w / scale, h / scale
			local u1 = ( mw - sw ) / ( mw * 2 )
			local v1 = ( mh - sh ) / ( mh * 2 )
			local u2 = u1 + sw / mw
			local v2 = v1 + sh / mh

			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( mat )
			surface.DrawTexturedRectUV( x, y, w, h, u1, v1, u2, v2 )
			return
		end
	end

	GModMenuTheme.DrawGradientBox( x, y, w, h, ng.Category, ng.Panel, ng.MapThumbRadius )

	local parts = string.Split( row.MapName, "_" )
	local monogram = ""
	for i = 1, math.min( 2, #parts ) do monogram = monogram .. string.upper( string.sub( parts[ i ], 1, 1 ) ) end
	if ( monogram == "" ) then monogram = row.MapName end
	draw.SimpleText( monogram, t.Fonts.Body, x + w / 2, y + h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
end

function ROW:Init()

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

function ROW:SetRowSize( w, h )
	self:SetSize( w, h )
end

function ROW:SetMapName( name )

	self.MapName = name or ""
	local mat = GModMenuAssets.GetMaterial( "maps/thumb/" .. self.MapName .. ".png" )
	self.Thumbnail = GModMenuAssets.IsMaterialReady( mat ) && mat || nil

end

function ROW:Paint( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local thumbW = ng.MapThumbWidth
	local thumbH = ng.MapThumbHeight
	local iconSize = ng.FavoriteIconSize
	local thumbInset = math.floor( ( h - thumbH ) / 2 )
	local iconInset = math.floor( ( h - iconSize ) / 2 )
	local textX = thumbInset * 2 + thumbW
	local iconX = w - iconInset - iconSize
	local iconY = iconInset

	if ( self.Selected ) then
		draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.CategoryActive )
	elseif ( self.Hovered ) then
		draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.DropdownHoverFill )
	end

	DrawThumbnail( self, thumbInset, thumbInset, thumbW, thumbH )

	local ink = ng.Text
	if ( self.Selected ) then ink = ng.InputText end
	local textW = math.max( t.Spacing.M, iconX - textX - t.Spacing.S )
	local label = GModMenuLayout.TruncateText( self.MapName, ng.MapLabelFont, textW )
	draw.SimpleText( label, ng.MapLabelFont, textX, h / 2, ink, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	local icon = self.Favorite && self.FavoriteIcon || self.FavoriteOffIcon
	surface.SetDrawColor( 255, 255, 255, 255 )
	surface.SetMaterial( icon )
	surface.DrawTexturedRect( iconX, iconY, iconSize, iconSize )

end

function ROW:IsFavoriteHotspot( x, y )

	local ng = GModMenuTheme.NewGame
	local iconSize = ng.FavoriteIconSize
	local iconInset = math.floor( ( self:GetTall() - iconSize ) / 2 )
	local iconX = self:GetWide() - iconInset - iconSize
	local iconY = iconInset

	return x >= iconX && x <= iconX + iconSize && y >= iconY && y <= iconY + iconSize

end

function ROW:OnCursorEntered()
	self:SetCursor( "hand" )
end

function ROW:OnCursorExited()
	self:SetCursor( "arrow" )
end

function ROW:OnMousePressed( mouse )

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

vgui.Register( "GModMenuMapRow", ROW, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	local ng = GModMenuTheme.NewGame

	self:SetFrameless( true )
	self.HeaderHeight = ng.Row
	self:SetHeaderFont( GModMenuTheme.Fonts.Title )
	self:SetHeaderText( language.GetPhrase( "new_game" ) )

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Rows = {}
	self.Category = ""
	self.Search = ""
	self.RowW = ng.MapRowMinWidth
	self.RowH = ng.MapRowHeight
	self.RowGap = ng.MapRowGap
	self.OnStart = nil

end

function PANEL:ApplyFrame( x, y, w, h, gm )

	local ng = GModMenuTheme.NewGame

	self:SetPos( x, y )
	self:SetSize( w, h )

	self.RowW = gm.mapRowW
	self.RowH = gm.mapRowH
	self.RowGap = gm.mapRowGap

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
	self.Rows = {}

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
		local row = vgui.Create( "GModMenuMapRow", self.Scroll )
		row:SetRowSize( self.RowW, self.RowH )
		row:SetMapName( name )
		row.Favorite = favorites[ name ] and true or false
		row.Selected = name == string.Trim( GModMenuStore.Map )
		row.Grid = self
		table.insert( self.Rows, row )
	end

	self:LayoutRows()

end

function PANEL:LayoutRows()

	local ng = GModMenuTheme.NewGame
	local count = #self.Rows
	local step = self.RowH + self.RowGap

	for id, row in ipairs( self.Rows ) do
		row:SetPos( ng.Pad, ng.Pad + ( id - 1 ) * step )
	end

	self.Scroll:GetCanvas():SetTall( ng.Pad * 2 + count * self.RowH + math.max( 0, count - 1 ) * self.RowGap )

end

function PANEL:RefreshSelection()

	for id, row in ipairs( self.Rows ) do
		row.Selected = row.MapName == string.Trim( GModMenuStore.Map )
	end

end

function PANEL:ScrollToSelection()

	for id, row in ipairs( self.Rows ) do
		if ( row.Selected ) then
			self.Scroll:ScrollToChild( row )
			return
		end
	end

end

vgui.Register( "GModMenuMapGrid", PANEL, "GModMenuCard" )
