local COLUMNS = 6
local ROWS = 4

local ROW = {}

local function DrawThumbnail( row, x, y, size )
	local t = GModMenuTheme
	local ng = t.NewGame
	local mat = row.Thumbnail

	if ( mat ) then
		local mw, mh = GModMenuAssets.GetSize( mat )
		if ( mw && mh ) then
			local scale = math.max( size / mw, size / mh )
			local sw, sh = size / scale, size / scale
			local u1 = ( mw - sw ) / ( mw * 2 )
			local v1 = ( mh - sh ) / ( mh * 2 )
			local u2 = u1 + sw / mw
			local v2 = v1 + sh / mh

			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( mat )
			surface.DrawTexturedRectUV( x, y, size, size, u1, v1, u2, v2 )
			return
		end
	end

	draw.RoundedBox( ng.SmallRadius, x, y, size, size, ng.Category )

	local parts = string.Split( row.MapName, "_" )
	local monogram = ""
	for i = 1, math.min( 2, #parts ) do monogram = monogram .. string.upper( string.sub( parts[ i ], 1, 1 ) ) end
	if ( monogram == "" ) then monogram = row.MapName end
	draw.SimpleText( monogram, t.Fonts.Body, x + size / 2, y + size / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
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

function ROW:SetMapName( name )

	self.MapName = name or ""
	local mat = GModMenuAssets.GetMaterial( "maps/thumb/" .. self.MapName .. ".png" )
	self.Thumbnail = GModMenuAssets.IsMaterialReady( mat ) && mat || nil

end

function ROW:Paint( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local cfg = t.Addons
	local geo = t.GetTileGeometry( w, h )
	local pad = geo.pad
	local fill = self.Selected && ng.CategoryActive || ng.Panel

	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Category )
	draw.RoundedBox( ng.PanelRadius, 1, 1, math.max( 0, w - 2 ), math.max( 0, h - 2 ), fill )

	DrawThumbnail( self, geo.previewX, pad, geo.previewSize )

	local chip = geo.chipHeight
	local chipX = w - pad - chip
	draw.RoundedBox( ng.SmallRadius, chipX, pad, chip, chip, self.Favorite && cfg.StatusOn || t.Colors.Caption )

	local icon = self.Favorite && self.FavoriteIcon || self.FavoriteOffIcon
	surface.SetDrawColor( 255, 255, 255, 255 )
	surface.SetMaterial( icon )
	surface.DrawTexturedRect( chipX + 2, pad + 2, chip - 4, chip - 4 )

	local textPad = geo.textPad
	local textY = geo.textY
	local font = ng.MapLabelFont
	local title = GModMenuLayout.TruncateText( self.MapName, font, math.max( 0, w - textPad * 2 ) )
	draw.SimpleText( title, font, textPad, textY, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

end

function ROW:IsFavoriteHotspot( x, y )

	local pad = GModMenuTheme.Addons.TilePad
	local chip = GModMenuTheme.Addons.ChipHeight
	local chipX = self:GetWide() - pad - chip

	return x >= chipX && x <= chipX + chip && y >= pad && y <= pad + chip

end

function ROW:OnCursorEntered()
	self:SetCursor( "hand" )
	surface.PlaySound( "garrysmod/ui_hover.wav" )
end

function ROW:OnCursorExited()
	self:SetCursor( "arrow" )
end

function ROW:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT ) then return end

	surface.PlaySound( "garrysmod/ui_click.wav" )

	local x, y = self:ScreenToLocal( gui.MouseX(), gui.MouseY() )
	if ( self:IsFavoriteHotspot( x, y ) ) then
		GModMenuMapCatalog.ToggleFavorite( self.MapName )
		return true
	end

	local now = CurTime()
	local doubleClick = now - self.LastClick < 0.3
	self.LastClick = now

	if ( IsValid( self.Grid ) ) then self.Grid:SelectMap( self.MapName ) end
	if ( IsValid( self.Grid ) && self.Grid.OnSelect ) then self.Grid.OnSelect( self.MapName, doubleClick ) end
	if ( doubleClick && IsValid( self.Grid ) && self.Grid.OnStart ) then self.Grid.OnStart() end

	return true

end

vgui.Register( "GModMenuMapCard", ROW, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	local ng = GModMenuTheme.NewGame

	self:SetFrameless( true )
	self.HeaderHeight = ng.Row
	self:SetHeaderFont( GModMenuTheme.Fonts.Title )
	self:SetHeaderText( language.GetPhrase( "new_game" ) )

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self.Cards = {}
	self.Category = ""
	self.Search = ""
	self.OnStart = nil

end

function PANEL:ApplyFrame( x, y, w, h )

	local ng = GModMenuTheme.NewGame

	self:SetPos( x, y )
	self:SetSize( w, h )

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

	local t = GModMenuTheme
	local ng = t.NewGame
	local scroll = self.Scroll:GetVBar():GetScroll()

	self.Scroll:Clear()
	self.Cards = {}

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

	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()

	local cfg = t.Addons
	local pad = ng.Pad
	local grid = GModMenuLayout.GetTileGrid( self.Scroll, COLUMNS, ROWS )
	local gap = grid.gap
	local available = grid.available
	local cardW = grid.w
	local tilePad = cfg.TilePad
	local captionH = math.max( cfg.ChipHeight, ng.CaptionHeight - tilePad * 2 )
	local cardH = math.min( grid.h, cardW + captionH + tilePad )
	local columns = COLUMNS
	local stepY = cardH + gap

	if ( #filtered == 0 ) then
		local empty = vgui.Create( "EditablePanel", self.Scroll:GetCanvas() )
		empty:SetSize( available, ng.MapRowHeight )
		empty:SetPos( pad, pad )
		empty.Paint = function( _, w, h )
			draw.SimpleText( language.GetPhrase( "addons.none" ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		end
		self.Scroll:GetCanvas():SetTall( ng.MapRowHeight + pad * 2 )
		self.Scroll:GetVBar():SetScroll( 0 )
		return
	end

	local rowsNeeded = math.ceil( #filtered / columns )
	self.Scroll:GetCanvas():SetTall( pad * 2 + rowsNeeded * cardH + math.max( 0, rowsNeeded - 1 ) * gap )

	for id, name in ipairs( filtered ) do
		local col = ( id - 1 ) % columns
		local row = math.floor( ( id - 1 ) / columns )
		local card = vgui.Create( "GModMenuMapCard", self.Scroll:GetCanvas() )
		card:SetSize( cardW, cardH )
		card:SetPos( grid.x + col * grid.stepX, pad + row * stepY )
		card:SetMapName( name )
		card.Favorite = favorites[ name ] and true or false
		card.Selected = name == string.Trim( GModMenuStore.Map )
		card.Grid = self
		self.Cards[ id ] = card
	end

	local bar = self.Scroll:GetVBar()
	local maxScroll = math.max( 0, self.Scroll:GetCanvas():GetTall() - self.Scroll:GetTall() )
	bar:SetScroll( math.Clamp( scroll, 0, maxScroll ) )

end

function PANEL:RefreshSelection()

	for id, card in ipairs( self.Cards ) do
		card.Selected = card.MapName == string.Trim( GModMenuStore.Map )
	end

end

function PANEL:ScrollToSelection()

	for id, card in ipairs( self.Cards ) do
		if ( card.Selected ) then
			self.Scroll:ScrollToChild( card )
			return
		end
	end

end

vgui.Register( "GModMenuMapGrid", PANEL, "GModMenuCard" )
