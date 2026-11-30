local COLUMNS = 6
local ROWS = 4

local TILE = {}

function TILE:Init()
	self:SetMouseInputEnabled( true )
	self.Addon = nil
	self.Icon = nil
	self.Selected = false
	self.OnSelect = nil
end

function TILE:SetAddon( addon, selected )
	self.Addon = addon
	self.Icon = addon && GModMenuAddonsBrowser.GetIcon( addon.id ) || nil
	self.Selected = selected && true || false
end

function TILE:GetStatusText()
	if ( !self.Addon ) then return "" end
	local status = self.Addon.mounted && "ON" || "OFF"
	return self.Addon.pending && ( status .. "*" ) || status
end

function TILE:Paint( w, h )
	local t = GModMenuTheme
	local ng = t.NewGame
	local cfg = t.Addons
	local addon = self.Addon
	local pad = cfg.TilePad
	local fill = self.Selected && ng.CategoryActive || ng.Panel

	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Category )
	draw.RoundedBox( ng.PanelRadius, 1, 1, math.max( 0, w - 2 ), math.max( 0, h - 2 ), fill )

	local captionH = math.max( cfg.ChipHeight, ng.CaptionHeight - pad * 2 )
	local previewSize = math.max( 0, math.min( w - pad * 2, h - captionH - pad * 3 ) )
	local previewX = math.floor( ( w - previewSize ) / 2 )
	GModMenuAddonsBrowser.DrawPreview( self.Icon, previewX, pad, previewSize )

	local chipText = self:GetStatusText()
	if ( chipText != "" ) then
		local chipFont = t.Fonts.Body
		local chipFill = string.sub( chipText, 1, 2 ) == "ON" && cfg.StatusOn || cfg.StatusOff
		local chipW = GModMenuLayout.SnapEven( GModMenuLayout.MeasureTextWidth( chipText, chipFont ) + ng.HeaderInset )
		draw.RoundedBox( ng.SmallRadius, w - pad - chipW, pad, chipW, cfg.ChipHeight, chipFill )
		draw.SimpleText( chipText, chipFont, w - pad - chipW / 2, pad + cfg.ChipHeight / 2, t.Colors.White, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
	end

	if ( !addon ) then return end

	local textPad = cfg.TileTextPad
	local textY = pad + previewSize + pad
	local font = t.Fonts.Control
	local title = GModMenuLayout.TruncateText( addon.title, font, math.max( 0, w - textPad * 2 ) )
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
	if ( mouse != MOUSE_LEFT || !self.Addon ) then return end
	surface.PlaySound( "garrysmod/ui_click.wav" )
	if ( self.OnSelect ) then self.OnSelect( self.Addon.id ) end
	return true
end

vgui.Register( "GModMenuAddonTile", TILE, "EditablePanel" )

local PANEL = {}

function PANEL:Init()
	local ng = GModMenuTheme.NewGame

	self:SetFrameless( true )
	self.HeaderHeight = ng.Row
	self:SetHeaderFont( GModMenuTheme.Fonts.Title )
	self:SetHeaderText( language.GetPhrase( "addons.subscribed" ) )

	self.Toolbar = vgui.Create( "GModMenuAddonsToolbar", self )
	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	self.Tiles = {}
	self.OnSelect = nil
end

function PANEL:ApplyFrame( x, y, w, h )
	local ng = GModMenuTheme.NewGame
	local gap = ng.CategoryGap
	local toolbarY = ng.Row + gap
	local toolbarH = self.Toolbar:PreferredHeight( w )
	local scrollY = toolbarY + toolbarH + gap * 2

	self:SetPos( x, y )
	self:SetSize( w, h )
	self.Toolbar:ApplyFrame( 0, toolbarY, w, toolbarH )
	self.Scroll:SetPos( 0, scrollY )
	self.Scroll:SetSize( w, math.max( 0, h - scrollY ) )
	self:Refresh()
end

function PANEL:CategoryTitleKey()
	local category = GModMenuStore.AddonCategory
	if ( category == "enabled" ) then return "addons.enabled_only" end
	if ( category == "disabled" ) then return "addons.disabled_only" end
	if ( category == "ugc" ) then return "addons.downloaded_ugc" end
	return "addons.subscribed"
end

function PANEL:Refresh()
	local t = GModMenuTheme
	local ng = t.NewGame
	local cfg = t.Addons
	local list = GModMenuAddonsBrowser.GetVisibleAddons()
	local key = self:CategoryTitleKey()

	self:SetHeaderText( language.GetPhrase( key ) )
	self:SetHeaderBadge( #list .. " " .. language.GetPhrase( "addons" ) )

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
	local rowW = columns * tileW + gap * ( columns - 1 )
	local startX = pad + math.max( 0, math.floor( ( available - rowW ) / 2 ) )
	local stepX = tileW + gap
	local stepY = tileH + gap
	local emptyKey = GModMenuAddonsBrowser.WorkshopDisabled() && "addons.disabled" || "addons.none"

	if ( #list == 0 ) then
		local empty = vgui.Create( "EditablePanel", self.Scroll:GetCanvas() )
		empty:SetSize( available, ng.MapRowHeight )
		empty:SetPos( pad, 0 )
		empty.Paint = function( _, w, h )
			draw.SimpleText( language.GetPhrase( emptyKey ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		end
		self.Scroll:GetCanvas():SetTall( ng.MapRowHeight + pad )
		self.Scroll:GetVBar():SetScroll( 0 )
		self.Toolbar:Refresh()
		return
	end

	local rowsNeeded = math.ceil( #list / columns )
	self.Scroll:GetCanvas():SetTall( rowsNeeded * tileH + math.max( 0, rowsNeeded - 1 ) * gap + pad )

	for id, addon in ipairs( list ) do
		local col = ( id - 1 ) % columns
		local row = math.floor( ( id - 1 ) / columns )
		local tile = vgui.Create( "GModMenuAddonTile", self.Scroll:GetCanvas() )
		tile:SetSize( tileW, tileH )
		tile:SetPos( startX + col * stepX, row * stepY )
		tile:SetAddon( addon, addon.id == GModMenuStore.AddonSelected )
		tile.OnSelect = function( selectedId )
			if ( self.OnSelect ) then self.OnSelect( selectedId ) end
		end
		self.Tiles[ id ] = tile
	end

	self.Scroll:InvalidateLayout( true )
	self.Scroll:PerformLayoutInternal()
	self.Scroll:GetVBar():SetScroll( math.min( scroll, self.Scroll:GetVBar().CanvasSize or scroll ) )
	self.Toolbar:Refresh()
end

function PANEL:RefreshSelection()
	for id, tile in ipairs( self.Tiles ) do
		if ( IsValid( tile ) && tile.Addon ) then tile.Selected = tile.Addon.id == GModMenuStore.AddonSelected end
	end
end

function PANEL:RefreshIcons()
	for id, tile in ipairs( self.Tiles ) do
		if ( IsValid( tile ) && tile.Addon ) then tile.Icon = GModMenuAddonsBrowser.GetIcon( tile.Addon.id ) end
	end
end

function PANEL:CloseMenus()
	if ( IsValid( self.Toolbar ) ) then self.Toolbar:CloseMenus() end
end

function PANEL:RefreshLocalization()
	self:Refresh()
end

vgui.Register( "GModMenuAddonsCatalog", PANEL, "GModMenuCard" )
