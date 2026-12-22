
local LEGEND = {}

function LEGEND:Init()

	self:SetTall( GModMenu.Theme.Popups.CompactRowHeight )
	self.CaptionText = ""
	self.IconName = nil

end

function LEGEND:Paint( w, h )

	local t = GModMenu.Theme

	if ( self.IconName ) then
		local mat = GModMenu.Assets.GetIcon( self.IconName )
		local iconY = math.floor( ( h - t.Icons.FlagWidth ) / 2 )
		if ( GModMenu.Assets.IsMaterialReady( mat ) ) then
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( mat )
			surface.DrawTexturedRect( t.Spacing.S, iconY, t.Icons.FlagWidth, t.Icons.FlagWidth )
		end
	end

	draw.SimpleText( self.CaptionText, t.Fonts.Control, t.Spacing.S * 2 + t.Icons.FlagWidth, h / 2, t.Colors.PopupMuted, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

end

vgui.Register( "GModMenuGameLegend", LEGEND, "EditablePanel" )

local ROW = {}

function ROW:Init()

	self:SetTall( GModMenu.Theme.Popups.CompactRowHeight )
	self:SetMouseInputEnabled( true )
	self.Game = nil

end

function ROW:Paint( w, h )

	local game = self.Game
	if ( !game ) then return end

	local t = GModMenu.Theme
	local enabled = game.owned && game.installed
	local color = enabled and t.Colors.PopupText or t.Colors.PopupDisabled
	if ( self.Hovered && enabled && !game.mounted ) then color = t.Colors.Ink end
	if ( enabled && game.mounted ) then color = t.Colors.Accent end

	if ( self.Hovered && enabled && !game.mounted ) then
		draw.RoundedBox( t.PopupRowRadius, 0, 0, w, h, t.Colors.PopupHover )
	end

	local y = math.floor( ( h - t.Icons.FlagWidth ) / 2 )

	if ( game.installed ) then
		draw.RoundedBox( t.Border, t.Spacing.S, y, t.Icons.FlagWidth, t.Icons.FlagWidth, t.Colors.PopupBorder )
		draw.RoundedBox( t.Border, t.Spacing.S + t.Border, y + t.Border, t.Icons.FlagWidth - t.Border * 2, t.Icons.FlagWidth - t.Border * 2, t.Colors.PopupFill )
		if ( game.mounted ) then draw.RoundedBox( t.Border, t.Spacing.S + t.Spacing.XS, y + t.Spacing.XS, t.Spacing.M, t.Spacing.M, t.Colors.Check ) end
	else
		local icon = game.owned and "notinstalled" or "notowned"
		local mat = GModMenu.Assets.GetIcon( icon )
		if ( GModMenu.Assets.IsMaterialReady( mat ) ) then
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( mat )
			surface.DrawTexturedRect( t.Spacing.S, y, t.Icons.FlagWidth, t.Icons.FlagWidth )
		end
	end

	local gameIcon = GModMenu.Assets.GetGameIcon( game.folder )
	if ( GModMenu.Assets.IsMaterialReady( gameIcon ) ) then
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( gameIcon )
		surface.DrawTexturedRect( t.Spacing.S * 2 + t.Icons.FlagWidth, y, t.Icons.FlagWidth, t.Icons.FlagWidth )
	end

	local textX = t.Spacing.S * 2 + t.Spacing.S + t.Icons.FlagWidth * 2
	draw.SimpleText( GModMenu.Layout.TruncateText( game.title or "", t.Fonts.Control, w - textX - t.Spacing.S ), t.Fonts.Control, textX, h / 2, color, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

end

function ROW:OnCursorEntered()

	self:SetCursor( "hand" )

end

function ROW:OnCursorExited()

	self:SetCursor( "arrow" )

end

function ROW:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || !self.Game ) then return end

	if ( self.Game.installed ) then GModMenu.GameCatalog.SetMounted( self.Game, !self.Game.mounted ) end

	return true

end

vgui.Register( "GModMenuGameRow", ROW, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	self:SetWide( GModMenu.Theme.Popups.GamesWidth )
	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	GModMenu.Events.Listen( "GamesChanged", self, self.RefreshIfVisible )
	GModMenu.Events.Listen( "LanguageChanged", self, self.RefreshIfVisible )

end

function PANEL:RefreshContent()

	self.Scroll:Clear()

	local t = GModMenu.Theme
	local list = GModMenu.Store.Games
	local head = t.Popups.CompactRowHeight * 2 + t.Spacing.S * 2 + t.Spacing.S + t.Border
	local contentHeight = head + #list * t.Popups.CompactRowHeight + math.max( 0, #list - 1 ) * t.Spacing.S

	self:ApplyContentHeight( math.min( contentHeight, ScrH() * t.Popups.GamesMaxHeightRatio ) )

	local x, y, w, h = self:GetContentBounds()
	self.Scroll:SetPos( x, y )
	self.Scroll:SetSize( w, h )

	local notOwned = vgui.Create( "GModMenuGameLegend", self.Scroll )
	notOwned.CaptionText = language.GetPhrase( "game_not_owned" )
	notOwned.IconName = "notowned"
	notOwned:Dock( TOP )
	notOwned:DockMargin( 0, 0, 0, t.Spacing.S )
	self.Scroll:AddItem( notOwned )

	local notInstalled = vgui.Create( "GModMenuGameLegend", self.Scroll )
	notInstalled.CaptionText = language.GetPhrase( "game_not_installed" )
	notInstalled.IconName = "notinstalled"
	notInstalled:Dock( TOP )
	notInstalled:DockMargin( 0, 0, 0, t.Spacing.S )
	self.Scroll:AddItem( notInstalled )

	local line = vgui.Create( "EditablePanel", self.Scroll )
	line:SetTall( t.Border )
	line:Dock( TOP )
	line:DockMargin( 0, 0, 0, t.Spacing.S )
	line.Paint = function( _, lw, lh )

		surface.SetDrawColor( GModMenu.Theme.Colors.PopupBorder )
		surface.DrawRect( 0, 0, lw, lh )

	end
	self.Scroll:AddItem( line )

	for id, game in ipairs( list ) do
		local row = vgui.Create( "GModMenuGameRow", self.Scroll )
		row:Dock( TOP )
		row:DockMargin( 0, 0, 0, id < #list and t.Spacing.S or 0 )
		row.Game = game
		self.Scroll:AddItem( row )
	end

	self:UpdatePosition()

end

vgui.Register( "GModMenuGameCatalogPopup", PANEL, "PopupPanel" )

