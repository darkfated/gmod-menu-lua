local COLUMNS = 6
local ROWS = 4

local TILE = {}

function TILE:Init()
	self:SetMouseInputEnabled( true )
	self.Save = nil
	self.Icon = nil
	self.Selected = false
	self.LastClick = 0
	self.OnSelect = nil
	self.OnStart = nil
end

function TILE:SetSave( save, selected )
	self.Save = save
	self.Icon = save && GModMenuSavesBrowser.GetIcon( save.id ) || nil
	self.Selected = selected && true || false
end

function TILE:GetChipText()
	if ( !self.Save ) then return "" end
	return self.Save.localFile && "LOCAL" || "WS"
end

function TILE:Paint( w, h )
	local t = GModMenuTheme
	local ng = t.NewGame
	local cfg = t.Addons
	local save = self.Save
	local geo = t.GetTileGeometry( w, h )
	local pad = geo.pad
	local fill = self.Selected && ng.CategoryActive || ng.Panel

	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Category )
	draw.RoundedBox( ng.PanelRadius, 1, 1, math.max( 0, w - 2 ), math.max( 0, h - 2 ), fill )

	GModMenuSavesBrowser.DrawPreview( self.Icon, geo.previewX, pad, geo.previewSize )

	local chipText = self:GetChipText()
	if ( chipText != "" ) then
		local chipFont = t.Fonts.Body
		local greenChip = save.localFile || save.subscribed
		local chipFill = greenChip && cfg.StatusOn || ng.CategoryActive
		local chipW = GModMenuLayout.SnapEven( GModMenuLayout.MeasureTextWidth( chipText, chipFont ) + ng.HeaderInset )
		draw.RoundedBox( ng.SmallRadius, w - pad - chipW, pad, chipW, geo.chipHeight, chipFill )
		draw.SimpleText( chipText, chipFont, w - pad - chipW / 2, pad + geo.chipHeight / 2, greenChip && t.Colors.White || ng.Text, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
	end

	if ( save && save.favorite ) then
		local icon = GModMenuAssets.GetIcon( "favourite_server" )
		if ( GModMenuAssets.IsMaterialReady( icon ) ) then
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( icon )
			surface.DrawTexturedRect( pad, pad + 2, geo.chipHeight - 4, geo.chipHeight - 4 )
		end
	end

	if ( !save ) then return end

	local textPad = geo.textPad
	local textY = geo.textY
	local font = t.Fonts.Control
	local title = GModMenuLayout.TruncateText( save.title, font, math.max( 0, w - textPad * 2 ) )
	draw.SimpleText( title, font, textPad, textY, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
end

function TILE:OnCursorEntered()
	self:SetCursor( "hand" )
	surface.PlaySound( "garrysmod/ui_hover.wav" )
end

function TILE:OnCursorExited()
	self:SetCursor( "arrow" )
end

function TILE:OnMousePressed( mouse )
	if ( mouse != MOUSE_LEFT || !self.Save ) then return end
	surface.PlaySound( "garrysmod/ui_click.wav" )

	local now = CurTime()
	local doubleClick = now - self.LastClick < 0.3
	self.LastClick = now

	if ( self.OnSelect ) then self.OnSelect( self.Save.id ) end
	if ( doubleClick && self.OnStart ) then self.OnStart( self.Save.id ) end
	return true
end

vgui.Register( "GModMenuSavesTile", TILE, "EditablePanel" )

local PANEL = {}

function PANEL:Init()
	local ng = GModMenuTheme.NewGame

	self:SetFrameless( true )
	self.HeaderHeight = ng.Row
	self:SetHeaderFont( GModMenuTheme.Fonts.Title )
	self:SetHeaderText( language.GetPhrase( "saves.local" ) )

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self.Pagination = vgui.Create( "GModMenuSavesPagination", self )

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

	local scroll = self.Scroll:GetVBar():GetScroll()
	self.Scroll:Clear()
	self.Tiles = {}
	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()

	local pad = ng.Pad
	local grid = GModMenuLayout.GetTileGrid( self.Scroll, COLUMNS, ROWS )
	local gap = grid.gap
	local available = grid.available
	local availableH = grid.availableH
	local tileW = grid.w
	local tileH = grid.h
	local columns = COLUMNS
	local rows = ROWS
	local capacity = columns * rows

	GModMenuSavesBrowser.SetPageSize( capacity )

	local list = GModMenuSavesBrowser.GetVisibleSaves()
	local total = GModMenuStore.SaveTotal
	self:SetHeaderText( language.GetPhrase( "saves." .. GModMenuStore.SaveCategory ) )
	self:SetHeaderBadge( total .. " " .. language.GetPhrase( "saves" ) )

	if ( #list == 0 ) then
		local disabled = GModMenuSavesBrowser.WorkshopDisabled() && GModMenuStore.SaveCategory != "local"
		local empty = vgui.Create( "EditablePanel", self.Scroll:GetCanvas() )
		empty:SetSize( available, math.min( ng.MapRowHeight, availableH ) )
		empty:SetPos( pad, 0 )
		empty.Paint = function( _, w, h )
			local key = GModMenuStore.SaveLoading && "saves.loading" || ( disabled && "ugc.disabled" || "saves.none" )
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
		local save = list[ id ]
		local col = ( id - 1 ) % columns
		local row = math.floor( ( id - 1 ) / columns )
		local tile = vgui.Create( "GModMenuSavesTile", self.Scroll:GetCanvas() )
		tile:SetSize( tileW, tileH )
		tile:SetPos( grid.x + col * grid.stepX, row * grid.stepY )
		tile:SetSave( save, save.id == GModMenuStore.SaveSelected )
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
	local bar = self.Scroll:GetVBar()
	local maxScroll = math.max( 0, self.Scroll:GetCanvas():GetTall() - self.Scroll:GetTall() )
	bar:SetScroll( math.Clamp( scroll, 0, maxScroll ) )
	self:RefreshPagination()
end

function PANEL:RefreshPagination()
	self.Pagination:Refresh()
	local paginationH = self.Pagination:PreferredHeight( self:GetWide() )
	self.Pagination:ApplyFrame( 0, self:GetTall() - paginationH, self:GetWide(), paginationH )
end

function PANEL:RefreshSelection()
	for id, tile in ipairs( self.Tiles ) do
		if ( IsValid( tile ) && tile.Save ) then tile.Selected = tile.Save.id == GModMenuStore.SaveSelected end
	end
end

function PANEL:RefreshIcons()
	for id, tile in ipairs( self.Tiles ) do
		if ( IsValid( tile ) && tile.Save ) then tile.Icon = GModMenuSavesBrowser.GetIcon( tile.Save.id ) end
	end
end

function PANEL:RefreshLocalization()
	self:Refresh()
end

vgui.Register( "GModMenuSavesCatalog", PANEL, "GModMenuCard" )
