
local ROW = {}

function ROW:Init()

	self:SetMouseInputEnabled( true )
	self.Entry = nil
	self.Active = false
	self.Icon = nil
	self.Name = ""
	self.Title = ""
	self.Count = 0
	self.Players = 0
	self.OnSelect = nil

end

function ROW:SetData( entry, active )

	self.Entry = entry
	self.Active = active == true
	self.Name = entry && entry.name or ""
	self.Title = tostring( entry && ( entry.title or entry.name ) || self.Name )
	self.Count = entry && entry.count or 0
	self.Players = entry && entry.players or 0
	if ( self.Raw != entry.raw ) then
		self.Raw = entry.raw
		self.Icon = GModMenu.Assets.GetGamemodeIcon( entry.raw )
	end

end

function ROW:Paint( w, h )

	local t = GModMenu.Theme
	local ng = t.NewGame
	local fill = ng.MapRowFill
	if ( self.Active ) then fill = ng.CategoryActive end

	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, fill )

	local pad = ng.Pad
	local iconSize = t.Icons.Gamemode
	local iconX = pad
	local iconY = math.floor( ( h - iconSize ) / 2 )
	if ( GModMenu.Assets.IsMaterialReady( self.Icon ) ) then
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( self.Icon )
		surface.DrawTexturedRect( iconX, iconY, iconSize, iconSize )
	end

	local rightPad = pad
	local textX = iconX + iconSize + t.Spacing.M
	local count = tostring( self.Count ) .. " " .. language.GetPhrase( "servers_servers" )
	local countW = GModMenu.Layout.MeasureTextWidth( count, t.Fonts.Title )
	local players = self.Players .. " " .. language.GetPhrase( "server_players" )
	local playersW = GModMenu.Layout.MeasureTextWidth( players, t.Fonts.Control )
	local rightW = math.max( countW, playersW )
	local textW = math.max( 0, w - textX - rightW - rightPad - t.Spacing.M )

	local ink = ng.Text
	local statInk = ng.Text
	if ( self.Active || self.Hovered ) then
		ink = t.Colors.Ink
		statInk = t.Colors.Ink
	end

	local topY = math.floor( h / 2 - t.Spacing.M )
	local bottomY = math.floor( h / 2 + t.Spacing.M )

	draw.SimpleText( GModMenu.Layout.TruncateText( self.Title, t.Fonts.Title, textW ), t.Fonts.Title, textX, h / 2, ink, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	draw.SimpleText( count, t.Fonts.Control, w - rightPad, topY, statInk, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )
	draw.SimpleText( players, t.Fonts.Body, w - rightPad, bottomY, statInk, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )

end

function ROW:OnCursorEntered()

	self:SetCursor( "hand" )

end

function ROW:OnCursorExited()

	self:SetCursor( "arrow" )

end

function ROW:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT || !self.Entry ) then return end
	self.OnSelect( self.Entry.name )
	return true

end

vgui.Register( "GModMenuServerGamemodeRow", ROW, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	local ng = GModMenu.Theme.NewGame

	self:SetFrameless( true )
	self.HeaderHeight = ng.Row
	self:SetHeaderFont( GModMenu.Theme.Fonts.Title )
	self:SetHeaderText( language.GetPhrase( "servers_gamemodes" ) )

	self.Toolbar = vgui.Create( "GModMenuServerToolbar", self )
	self.Toolbar:SetMode( "gamemodes" )
	self.Toolbar.OnSearch = function( value )

		self.SearchText = value or ""
		self:Refresh()

	end

	self.Scroll = vgui.Create( "GModMenuServerRows", self )
	self.Scroll.RowClass = "GModMenuServerGamemodeRow"
	self.Scroll.EmptyPhrase = "servers_gamemodes.subtitle"
	self.Scroll.BindRow = function( _, row, entry )

		row.OnSelect = self.OnSelect
		row:SetData( entry, false )

	end

	self.SearchText = ""
	self.OnSelect = nil

end

function PANEL:ApplyFrame( x, y, w, h )

	local ng = GModMenu.Theme.NewGame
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

function PANEL:Refresh()

	local t = GModMenu.Theme
	local ng = t.NewGame
	local search = string.lower( self.SearchText )
	local entries = GModMenu.ServerBrowser.GamemodeStats()
	local filtered = entries

	if ( search != "" ) then
		filtered = {}
		for id, entry in ipairs( entries ) do
			if ( string.find( string.lower( entry.title .. " " .. entry.name ), search, 1, true ) ) then
				table.insert( filtered, entry )
			end
		end
	end

	self:SetHeaderText( language.GetPhrase( "servers_gamemodes" ) )
	self:SetHeaderBadge( #filtered .. " " .. language.GetPhrase( "gamemodes" ) )

	self.Scroll:SetItems( filtered, ng.MapRowHeight )
	self.Toolbar:Refresh()

end

function PANEL:CloseMenus()

	self.Toolbar.Sort:CloseList()

end

function PANEL:RefreshLocalization()

	self.Toolbar:RefreshLocalization()
	self:Refresh()

end

vgui.Register( "GModMenuServerCatalog", PANEL, "GModMenuCard" )
