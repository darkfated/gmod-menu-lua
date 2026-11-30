local COLUMNS = 6
local ROWS = 4

local TILE = {}

function TILE:Init()
	self:SetMouseInputEnabled( true )
	self.Dupe = nil
	self.Icon = nil
	self.Selected = false
	self.LastClick = 0
	self.OnSelect = nil
	self.OnStart = nil
end

function TILE:SetDupe( dupe, selected )
	self.Dupe = dupe
	self.Icon = dupe && GModMenuDupesBrowser.GetIcon( dupe.id ) || nil
	self.Selected = selected && true || false
end

function TILE:GetChipText()
	if ( !self.Dupe ) then return "" end
	return self.Dupe.localFile && "LOCAL" || "WS"
end

function TILE:Paint( w, h )
	local t = GModMenuTheme
	local ng = t.NewGame
	local cfg = t.Addons
	local dupe = self.Dupe
	local pad = cfg.TilePad
	local fill = self.Selected && ng.CategoryActive || ng.Panel

	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Category )
	draw.RoundedBox( ng.PanelRadius, 1, 1, math.max( 0, w - 2 ), math.max( 0, h - 2 ), fill )

	local captionH = math.max( cfg.ChipHeight, ng.CaptionHeight - pad * 2 )
	local previewSize = math.max( 0, math.min( w - pad * 2, h - captionH - pad * 3 ) )
	local previewX = math.floor( ( w - previewSize ) / 2 )
	GModMenuDupesBrowser.DrawPreview( self.Icon, previewX, pad, previewSize )

	local chipText = self:GetChipText()
	if ( chipText != "" ) then
		local chipFont = t.Fonts.Body
		local chipFill = dupe.localFile && cfg.StatusOn || ng.CategoryActive
		local chipW = GModMenuLayout.SnapEven( GModMenuLayout.MeasureTextWidth( chipText, chipFont ) + ng.HeaderInset )
		draw.RoundedBox( ng.SmallRadius, w - pad - chipW, pad, chipW, cfg.ChipHeight, chipFill )
		draw.SimpleText( chipText, chipFont, w - pad - chipW / 2, pad + cfg.ChipHeight / 2, dupe.localFile && t.Colors.White || ng.Text, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
	end

	if ( dupe && dupe.favorite ) then
		local icon = GModMenuAssets.GetIcon( "favourite_server" )
		if ( GModMenuAssets.IsMaterialReady( icon ) ) then
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( icon )
			surface.DrawTexturedRect( pad, pad + 2, cfg.ChipHeight - 4, cfg.ChipHeight - 4 )
		end
	end

	if ( !dupe ) then return end

	local textPad = cfg.TileTextPad
	local textY = pad + previewSize + pad
	local font = t.Fonts.Control
	local title = GModMenuLayout.TruncateText( dupe.title, font, math.max( 0, w - textPad * 2 ) )
	draw.SimpleText( title, font, textPad, textY + captionH / 2 - 1, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
end

function TILE:OnCursorEntered()
	self:SetCursor( "hand" )
	surface.PlaySound( "garrysmod/ui_hover.wav" )
end

function TILE:OnCursorExited()
	self:SetCursor( "arrow" )
end

function TILE:OnMousePressed( mouse )
	if ( mouse != MOUSE_LEFT || !self.Dupe ) then return end
	surface.PlaySound( "garrysmod/ui_click.wav" )

	local now = CurTime()
	local doubleClick = now - self.LastClick < 0.3
	self.LastClick = now

	if ( self.OnSelect ) then self.OnSelect( self.Dupe.id ) end
	if ( doubleClick && self.OnStart ) then self.OnStart( self.Dupe.id ) end
	return true
end

vgui.Register( "GModMenuDupesTile", TILE, "EditablePanel" )

local PANEL = {}

function PANEL:Init()
	local ng = GModMenuTheme.NewGame

	self:SetFrameless( true )
	self.HeaderHeight = ng.Row
	self:SetHeaderFont( GModMenuTheme.Fonts.Title )
	self:SetHeaderText( language.GetPhrase( "dupes.local" ) )

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self.Pagination = vgui.Create( "GModMenuDupesPagination", self )

	self.Tiles = {}
	self.OnSelect = nil
	self.OnStart = nil
end

function PANEL:ApplyFrame( x, y, w, h )
	local ng = GModMenuTheme.NewGame
	local gap = ng.CategoryGap
	local paginationH = self.Pagination:PreferredHeight( w )
	local scrollY = ng.Row + gap

	self:SetPos( x, y )
	self:SetSize( w, h )
	self.Scroll:SetPos( 0, scrollY )
	self.Scroll:SetSize( w, math.max( 0, h - scrollY - paginationH - gap ) )
	self.Pagination:ApplyFrame( 0, h - paginationH, w, paginationH )
	self:Refresh()
end

function PANEL:Refresh()
	local t = GModMenuTheme
	local ng = t.NewGame
	local cfg = t.Addons

	local scroll = self.Scroll:GetVBar():GetScroll()
	self.Scroll:Clear()
	self.Tiles = {}
	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()

	local bar = self.Scroll:GetVBar()
	local pad = ng.Pad
	local gap = cfg.TileGap
	local available = math.max( gap * ( COLUMNS - 1 ) + 1, self.Scroll:GetWide() - bar:GetWide() - t.ScrollGap - pad * 2 )
	local availableH = math.max( gap * ( ROWS - 1 ) + 1, self.Scroll:GetTall() - pad * 2 )
	local tileW = math.max( 1, math.floor( ( available - gap * ( COLUMNS - 1 ) ) / COLUMNS ) )
	local tileH = math.max( 1, math.floor( ( availableH - gap * ( ROWS - 1 ) ) / ROWS ) )
	local columns = COLUMNS
	local rows = ROWS
	local capacity = columns * rows

	GModMenuDupesBrowser.SetPageSize( capacity )

	local list = GModMenuDupesBrowser.GetVisibleDupes()
	local total = GModMenuStore.DupeTotal
	self:SetHeaderText( language.GetPhrase( "dupes." .. GModMenuStore.DupeCategory ) )
	self:SetHeaderBadge( total .. " " .. language.GetPhrase( "dupes" ) )

	local rowW = columns * tileW + gap * ( columns - 1 )
	local startX = pad + math.max( 0, math.floor( ( available - rowW ) / 2 ) )
	local stepX = tileW + gap
	local stepY = tileH + gap

	if ( #list == 0 ) then
		local disabled = GModMenuDupesBrowser.WorkshopDisabled() && GModMenuStore.DupeCategory != "local"
		local empty = vgui.Create( "EditablePanel", self.Scroll:GetCanvas() )
		empty:SetSize( available, math.min( ng.MapRowHeight, availableH ) )
		empty:SetPos( pad, 0 )
		empty.Paint = function( _, w, h )
			local key = GModMenuStore.DupeLoading && "dupes.loading" || ( disabled && "ugc.disabled" || "dupes.none" )
			draw.SimpleText( language.GetPhrase( key ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		end
		self.Scroll:GetCanvas():SetTall( math.min( ng.MapRowHeight, availableH ) + pad )
		self.Scroll:GetVBar():SetScroll( 0 )
		self:RefreshPagination()
		return
	end

	local shown = math.min( #list, capacity )
	local visibleRows = math.ceil( shown / columns )
	self.Scroll:GetCanvas():SetTall( visibleRows * tileH + math.max( 0, visibleRows - 1 ) * gap + pad )

	for id = 1, shown do
		local dupe = list[ id ]
		local col = ( id - 1 ) % columns
		local row = math.floor( ( id - 1 ) / columns )
		local tile = vgui.Create( "GModMenuDupesTile", self.Scroll:GetCanvas() )
		tile:SetSize( tileW, tileH )
		tile:SetPos( startX + col * stepX, row * stepY )
		tile:SetDupe( dupe, dupe.id == GModMenuStore.DupeSelected )
		tile.OnSelect = function( selectedId )
			if ( self.OnSelect ) then self.OnSelect( selectedId ) end
		end
		tile.OnStart = function( selectedId )
			if ( self.OnStart ) then self.OnStart( selectedId ) end
		end
		self.Tiles[ id ] = tile
	end

	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()
	self.Scroll:GetVBar():SetScroll( math.min( scroll, self.Scroll:GetVBar().CanvasSize or scroll ) )
	self:RefreshPagination()
end

function PANEL:RefreshPagination()
	self.Pagination:Refresh()
	local paginationH = self.Pagination:PreferredHeight( self:GetWide() )
	self.Pagination:ApplyFrame( 0, self:GetTall() - paginationH, self:GetWide(), paginationH )
end

function PANEL:RefreshSelection()
	for id, tile in ipairs( self.Tiles ) do
		if ( IsValid( tile ) && tile.Dupe ) then tile.Selected = tile.Dupe.id == GModMenuStore.DupeSelected end
	end
end

function PANEL:RefreshIcons()
	for id, tile in ipairs( self.Tiles ) do
		if ( IsValid( tile ) && tile.Dupe ) then tile.Icon = GModMenuDupesBrowser.GetIcon( tile.Dupe.id ) end
	end
end

function PANEL:RefreshLocalization()
	self:Refresh()
end

vgui.Register( "GModMenuDupesCatalog", PANEL, "GModMenuCard" )
