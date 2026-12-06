local function RegisterWorkshopCatalog( config )

	local TILE = {}

	function TILE:Init()

		self:SetMouseInputEnabled( true )
		self.Item = nil
		self.Icon = nil
		self.Selected = false
		self.LastClick = 0
		self.OnSelect = nil
		self.OnStart = nil

	end

	function TILE:SetItem( item, selected )

		self.Item = item
		self[ config.itemField ] = item
		if ( item && config.browser.EnsureIcon ) then config.browser.EnsureIcon( item.id ) end
		self.Icon = item && config.browser.GetIcon( item.id )
		self.Selected = selected == true

	end

	TILE[ "Set" .. config.itemName ] = TILE.SetItem

	function TILE:GetChipText()

		if ( !self.Item ) then return "" end
		return self.Item.localFile && "LOCAL" || "WS"

	end

	function TILE:Paint( w, h )

		local t = GModMenuTheme
		local ng = t.NewGame
		local cfg = t.Addons
		local item = self.Item
		local geo = t.GetTileGeometry( w, h )
		local pad = geo.pad
		local fill = self.Selected && ng.CategoryActive || ng.Panel

		draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Category )
		draw.RoundedBox( ng.PanelRadius, 1, 1, math.max( 0, w - 2 ), math.max( 0, h - 2 ), fill )

		GModMenuAssets.DrawPreview( self.Icon, geo.previewX, pad, geo.previewSize )

		local chipText = self:GetChipText()
		if ( chipText != "" ) then
			local chipFont = t.Fonts.Body
			local greenChip = item.localFile || item.subscribed
			local chipFill = greenChip && cfg.StatusOn || ng.CategoryActive
			local chipW = GModMenuLayout.SnapEven( GModMenuLayout.MeasureTextWidth( chipText, chipFont ) + ng.HeaderInset )
			draw.RoundedBox( ng.SmallRadius, w - pad - chipW, pad, chipW, geo.chipHeight, chipFill )
			draw.SimpleText( chipText, chipFont, w - pad - chipW / 2, pad + geo.chipHeight / 2, greenChip && t.Colors.White || ng.Text, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		end

		if ( item && item.favorite ) then
			local icon = GModMenuAssets.GetIcon( "favourite_server" )
			if ( GModMenuAssets.IsMaterialReady( icon ) ) then
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( icon )
				surface.DrawTexturedRect( pad, pad + 2, geo.chipHeight - 4, geo.chipHeight - 4 )
			end
		end

		if ( !item ) then return end

		local textPad = geo.textPad
		local textY = geo.textY
		local font = t.Fonts.Control
		local title = GModMenuLayout.TruncateText( item.title, font, math.max( 0, w - textPad * 2 ) )
		draw.SimpleText( title, font, textPad, textY, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	end

	function TILE:OnCursorEntered()

		self:SetCursor( "hand" )

	end

	function TILE:OnCursorExited()

		self:SetCursor( "arrow" )

	end

	function TILE:OnMousePressed( mouse )

		if ( mouse != MOUSE_LEFT || !self.Item ) then return end
		surface.PlaySound( "garrysmod/ui_click.wav" )

		local now = CurTime()
		local doubleClick = now - self.LastClick < 0.3
		self.LastClick = now

		self.OnSelect( self.Item.id )
		if ( doubleClick ) then self.OnStart( self.Item.id ) end
		return true

	end

	vgui.Register( config.tileClass, TILE, "EditablePanel" )

	local PANEL = {}

	function PANEL:Init()

		local ng = GModMenuTheme.NewGame

		self:SetFrameless( true )
		self.HeaderHeight = ng.Row
		self:SetHeaderFont( GModMenuTheme.Fonts.Title )
		self:SetHeaderText( language.GetPhrase( config.langPrefix .. ".local" ) )

		self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
		self.Scroll.Paint = function() end

		self.Pagination = vgui.Create( "GModMenuPagination", self )
		self.Pagination:SetBrowser( config.browser )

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
		local grid = GModMenuLayout.GetTileGrid( self.Scroll )
		local gap = grid.gap
		local available = grid.available
		local availableH = grid.availableH
		local tileW = grid.w
		local tileH = grid.h
		local columns = grid.columns
		local rows = grid.rows
		local capacity = columns * rows

		config.browser.SetPageSize( capacity )

		local list = config.browser.GetVisible()
		local total = GModMenuStore[ config.totalKey ]
		self:SetHeaderText( language.GetPhrase( config.langPrefix .. "." .. GModMenuStore[ config.categoryKey ] ) )
		self:SetHeaderBadge( total .. " " .. language.GetPhrase( config.langPrefix ) )

		if ( #list == 0 ) then
			local disabled = config.browser.WorkshopDisabled() && GModMenuStore[ config.categoryKey ] != "local"
			local empty = vgui.Create( "EditablePanel", self.Scroll:GetCanvas() )
			empty:SetSize( available, math.min( ng.MapRowHeight, availableH ) )
			empty:SetPos( pad, 0 )
			empty.Paint = function( _, w, h )

				local key = config.langPrefix .. ".none"
				if ( GModMenuStore[ config.loadingKey ] ) then
					key = config.langPrefix .. ".loading"
				elseif ( disabled ) then
					key = "ugc.disabled"
				end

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
			local item = list[ id ]
			local col = ( id - 1 ) % columns
			local row = math.floor( ( id - 1 ) / columns )
			local tile = vgui.Create( config.tileClass, self.Scroll:GetCanvas() )
			tile:SetSize( tileW, tileH )
			tile:SetPos( grid.x + col * grid.stepX, row * grid.stepY )
			tile:SetItem( item, item.id == GModMenuStore[ config.selectedKey ] )
			tile.OnSelect = function( selectedId )

				self.OnSelect( selectedId )

			end
			tile.OnStart = function( selectedId )

				self.OnStart( selectedId )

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
			if ( IsValid( tile ) && tile.Item ) then tile.Selected = tile.Item.id == GModMenuStore[ config.selectedKey ] end
		end

	end

	function PANEL:RefreshIcons()

		for id, tile in ipairs( self.Tiles ) do
			if ( IsValid( tile ) && tile.Item ) then tile.Icon = config.browser.GetIcon( tile.Item.id ) end
		end

	end

	function PANEL:RefreshLocalization()

		self:Refresh()

	end

	vgui.Register( config.catalogClass, PANEL, "GModMenuCard" )

end

RegisterWorkshopCatalog( {
	itemField = "Dupe",
	itemName = "Dupe",
	tileClass = "GModMenuDupesTile",
	catalogClass = "GModMenuDupesCatalog",
	browser = GModMenuDupesBrowser,
	selectedKey = "DupeSelected",
	categoryKey = "DupeCategory",
	totalKey = "DupeTotal",
	loadingKey = "DupeLoading",
	langPrefix = "dupes"
} )

RegisterWorkshopCatalog( {
	itemField = "Save",
	itemName = "Save",
	tileClass = "GModMenuSavesTile",
	catalogClass = "GModMenuSavesCatalog",
	browser = GModMenuSavesBrowser,
	selectedKey = "SaveSelected",
	categoryKey = "SaveCategory",
	totalKey = "SaveTotal",
	loadingKey = "SaveLoading",
	langPrefix = "saves"
} )
