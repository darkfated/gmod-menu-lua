
local NewGame = GModMenu.Store.NewGame

local ROW = {}

local function DrawThumbnail( row, x, y, size )

	local t = GModMenu.Theme
	local ng = t.NewGame
	local mat = row.Thumbnail

	if ( mat ) then
		local mw, mh = GModMenu.Assets.GetSize( mat )
		if ( mw > 0 && mh > 0 ) then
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
	self.FavoriteIcon = GModMenu.Assets.GetIcon( "favourite_server" )
	self.FavoriteOffIcon = GModMenu.Assets.GetIcon( "favourite_server_del" )

end

function ROW:SetMapName( name )

	self.MapName = name or ""
	local mat = GModMenu.Assets.GetMaterial( "maps/thumb/" .. self.MapName .. ".png" )
	self.Thumbnail = GModMenu.Assets.IsMaterialReady( mat ) && mat

end

function ROW:Paint( w, h )

	local t = GModMenu.Theme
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
	GModMenu.Layout.DrawHoverScrolledText( self, self.MapName, font, textPad, textY, math.max( 0, w - textPad * 2 ), ng.Text, draw.TEXT_ALIGN_CENTER, 24 )

end

function ROW:IsFavoriteHotspot( x, y )

	local pad = GModMenu.Theme.Addons.TilePad
	local chip = GModMenu.Theme.Addons.ChipHeight
	local chipX = self:GetWide() - pad - chip

	return x >= chipX && x <= chipX + chip && y >= pad && y <= pad + chip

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
		surface.PlaySound( "garrysmod/ui_click.wav" )
		GModMenu.MapCatalog.ToggleFavorite( self.MapName )
		return true
	end

	local now = CurTime()
	local doubleClick = now - self.LastClick < 0.3
	self.LastClick = now

	self.Grid:SelectMap( self.MapName )
	self.Grid.OnSelect( self.MapName, doubleClick )
	if ( doubleClick ) then self.Grid.OnStart() end

	return true

end

vgui.Register( "GModMenuMapCard", ROW, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	local ng = GModMenu.Theme.NewGame

	self:SetFrameless( true )
	self.HeaderHeight = ng.Row
	self:SetHeaderFont( GModMenu.Theme.Fonts.Title )
	self:SetHeaderText( language.GetPhrase( "new_game" ) )

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self.Cards = {}
	self.Category = ""
	self.Search = ""
	self.OnStart = nil

end

function PANEL:ApplyFrame( x, y, w, h )

	local ng = GModMenu.Theme.NewGame

	self:SetPos( x, y )
	self:SetSize( w, h )

	self.Scroll:SetPos( 0, ng.Row )
	self.Scroll:SetSize( w, math.max( 0, h - ng.Row ) )

	self:Refresh()

end

function PANEL:SelectMap( name )

	NewGame.SetMapSelection( name, self.Category )

end

function PANEL:SetCategory( category, search )

	self.Category = category or ""
	self.Search = search or ""
	self:Refresh()

end

function PANEL:Refresh()

	local t = GModMenu.Theme
	local ng = t.NewGame
	local scroll = self.Scroll:GetVBar():GetScroll()

	self.Scroll:Clear()
	self.Cards = {}

	local list = table.Copy( NewGame.Maps[ self.Category ] or {} )
	table.sort( list )

	local favorites = {}
	for id, name in ipairs( NewGame.Maps.Favourites or {} ) do favorites[ name ] = true end

	local filtered = {}
	for id, name in ipairs( list ) do
		if ( GModMenu.MapCatalog.MatchesSearch( name, self.Search ) ) then table.insert( filtered, name ) end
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
	local grid = GModMenu.Layout.GetTileGrid( self.Scroll )
	local gap = grid.gap
	local available = grid.available
	local cardW = grid.w
	local tilePad = cfg.TilePad
	local captionH = math.max( cfg.ChipHeight, ng.CaptionHeight - tilePad * 2 )
	local cardH = math.min( grid.h, cardW + captionH + tilePad )
	local columns = grid.columns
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
	local contentH = pad + rowsNeeded * stepY - gap
	grid.available = self.Scroll:GetListWidth( contentH, pad )
	self.Scroll:GetCanvas():SetTall( contentH + pad )

	for id, name in ipairs( filtered ) do
		local col = ( id - 1 ) % columns
		local row = math.floor( ( id - 1 ) / columns )
		local card = vgui.Create( "GModMenuMapCard", self.Scroll:GetCanvas() )
		local x, width = GModMenu.Layout.GetTileColumn( grid, col )
		card:SetSize( width, cardH )
		card:SetPos( x, pad + row * stepY )
		card:SetMapName( name )
		card.Favorite = favorites[ name ] == true
		card.Selected = name == string.Trim( NewGame.Map )
		card.Grid = self
		self.Cards[ id ] = card
	end

	local bar = self.Scroll:GetVBar()
	local maxScroll = math.max( 0, self.Scroll:GetCanvas():GetTall() - self.Scroll:GetTall() )
	bar:SetScroll( math.Clamp( scroll, 0, maxScroll ) )

end

function PANEL:RefreshSelection()

	for id, card in ipairs( self.Cards ) do
		card.Selected = card.MapName == string.Trim( NewGame.Map )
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
