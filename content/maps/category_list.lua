local ITEM = {}

function ITEM:Init()

	self:SetTall( GModMenuTheme.NewGame.Row )
	self:SetMouseInputEnabled( true )
	self.Category = ""
	self.Count = 0
	self.Active = false
	self.OnSelect = nil

end

function ITEM:Paint( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local fill = ng.Category
	if ( self.Active ) then fill = ng.CategoryActive elseif ( self.Hovered ) then fill = ng.CategoryHover end

	draw.RoundedBox( ng.SmallRadius, 0, 0, w, h, fill )

	local name = self.Category
	if ( name == "Favourites" ) then name = language.GetPhrase( "newgame_favorite_maps" ) end
	if ( name == "Other" ) then name = language.GetPhrase( "spawnmenu.category.other" ) end

	local countFont = t.Fonts.Title
	local badgeW = GModMenuLayout.SnapEven( math.max( ng.Row - ng.CategoryGap * 2, GModMenuLayout.MeasureTextWidth( tostring( self.Count ), countFont ) + ng.Pad ) )
	local badgeX = w - badgeW - ng.CategoryGap
	local labelW = math.max( 0, badgeX - ng.HeaderInset * 2 )
	local label = GModMenuLayout.TruncateText( name, t.Fonts.Title, labelW )

	draw.SimpleText( label, t.Fonts.Title, ng.HeaderInset, h / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	draw.SimpleText( tostring( self.Count ), countFont, badgeX + badgeW / 2, h / 2, ng.InputBorder, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )

end

function ITEM:OnCursorEntered()
	self:SetCursor( "hand" )
end

function ITEM:OnCursorExited()
	self:SetCursor( "arrow" )
end

function ITEM:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT ) then return end
	if ( self.OnSelect ) then self.OnSelect( self.Category ) end
	return true

end

vgui.Register( "GModMenuMapCategoryItem", ITEM, "EditablePanel" )

local function GamemodeOptions()

	local options = {}
	for id, gamemode in ipairs( GModMenuStore.Gamemodes or {} ) do
		table.insert( options, {
			value = gamemode.name,
			text = gamemode.title or gamemode.name,
			icon = GModMenuAssets.GetGamemodeIcon( gamemode.name )
		} )
	end
	table.sort( options, function( a, b ) return tostring( a.text ) < tostring( b.text ) end )
	return options

end

local function CategoryOrder( name )

	if ( name == "Favourites" ) then return "1" end
	if ( name == "Sandbox" ) then return "2" end
	return name

end

local PANEL = {}

function PANEL:Init()

	self:SetFrameless( true )
	self.Items = {}
	self.OnSelect = nil
	self.OnSearch = nil
	self.SearchText = ""

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Search = vgui.Create( "GModMenuTextEntry", self )
	self.Search:SetFont( GModMenuTheme.Fonts.Title )
	self.Search:SetPlaceholderText( language.GetPhrase( "searchbar_placeholder" ) )
	self.Search:SetInputStyle( "search" )
	self.Search.OnChange = function()
		if ( self.OnSearch ) then self.OnSearch( self.Search:GetValue() ) end
	end

	self.Gamemode = vgui.Create( "GModMenuDropdown", self )
	self.Gamemode.OnSelect = function( value )
		GModMenuGamemodeCatalog.Select( value )
	end

	self.Back = vgui.Create( "GModMenuButton", self )
	self.Back:UsePopupStyle( true )
	self.Back:SetFont( GModMenuTheme.Fonts.Title )
	self.Back:BindLocalizationKey( "back_to_main_menu" )
	self.Back:SetTall( GModMenuTheme.NewGame.ButtonHeight )
	self.Back.Action = function()
		GModMenuPages.Show( "main" )
	end

	self:RefreshGamemodes()

end

function PANEL:ApplyFrame( x, y, w, h )

	local ng = GModMenuTheme.NewGame

	self:SetPos( x, y )
	self:SetSize( w, h )

	local backY = h - ng.ButtonHeight
	local gamemodeY = backY - ng.CategoryGap - ng.DropdownHeight
	local searchY = gamemodeY - ng.CategoryGap - ng.SearchHeight

	self.Scroll:SetPos( 0, 0 )
	self.Scroll:SetSize( w, math.max( 0, searchY - ng.CategoryGap ) )

	self.Search:SetPos( 0, searchY )
	self.Search:SetSize( w, ng.SearchHeight )

	self.Gamemode:SetPos( 0, gamemodeY )
	self.Gamemode:SetSize( w, ng.DropdownHeight )

	self.Back:SetPos( 0, backY )
	self.Back:SetSize( w, ng.ButtonHeight )

	self:Refresh()

end

function PANEL:RefreshGamemodes()

	if ( !IsValid( self.Gamemode ) ) then return end

	self.Gamemode:SetOptions( GamemodeOptions() )
	self.Gamemode:SetSelected( GModMenuStore.Gamemode )

end

function PANEL:CountMaps( category )

	local count = 0
	for id, name in ipairs( GModMenuStore.Maps[ category ] or {} ) do
		if ( GModMenuMapCatalog.MatchesSearch( name, self.SearchText ) ) then count = count + 1 end
	end
	return count

end

function PANEL:Refresh()

	self.Scroll:Clear()
	self.Items = {}

	local ng = GModMenuTheme.NewGame
	local names = {}

	for category in pairs( GModMenuStore.Maps ) do
		if ( self:CountMaps( category ) > 0 ) then table.insert( names, category ) end
	end

	table.sort( names, function( a, b )
		return CategoryOrder( a ) < CategoryOrder( b )
	end )

	for id, name in ipairs( names ) do
		local item = vgui.Create( "GModMenuMapCategoryItem", self.Scroll )
		item:Dock( TOP )
		item:DockMargin( 0, 0, 0, id < #names and ng.CategoryGap or 0 )
		item.Category = name
		item.Count = self:CountMaps( name )
		item.Active = name == GModMenuStore.MapCategory
		item.OnSelect = function()
			GModMenuStore.SetMapSelection( GModMenuStore.Map, name )
			if ( self.OnSelect ) then self.OnSelect( name ) end
		end
		self.Scroll:AddItem( item )
		table.insert( self.Items, item )
	end

end

function PANEL:RefreshActive()

	for id, item in ipairs( self.Items ) do
		item.Active = item.Category == GModMenuStore.MapCategory
	end

end

function PANEL:RefreshCounts( search )

	self.SearchText = search or ""
	self:Refresh()

end

vgui.Register( "GModMenuMapCategoryList", PANEL, "GModMenuCard" )
