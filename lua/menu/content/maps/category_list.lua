
local NewGame = GModMenu.Store.NewGame

local function GamemodeOptions()

	local options = {}
	for id, gamemode in ipairs( GModMenu.Store.Gamemodes ) do
		table.insert( options, {
			value = gamemode.name,
			text = gamemode.title or gamemode.name,
			icon = GModMenu.Assets.GetGamemodeIcon( gamemode.name )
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

local function CategoryName( name )

	if ( name == "Favourites" ) then return language.GetPhrase( "newgame_favorite_maps" ) end
	if ( name == "Other" ) then return language.GetPhrase( "spawnmenu.category.other" ) end
	return name

end

local PANEL = {}

function PANEL:Init()

	local ng = GModMenu.Theme.NewGame

	self:SetFrameless( true )
	self.OnSelect = nil
	self.OnSearch = nil
	self.SearchText = ""

	self.Nav = vgui.Create( "GModMenuNavRail", self )

	self.Search = vgui.Create( "GModMenuTextEntry", self.Nav )
	self.Search:SetFont( GModMenu.Theme.Fonts.Title )
	self.Search:SetPlaceholderText( language.GetPhrase( "searchbar_placeholder" ) )
	self.Search:SetInputStyle( "search" )
	self.Search.OnChange = function()

		if ( self.OnSearch ) then self.OnSearch( self.Search:GetValue() ) end

	end

	self.Gamemode = vgui.Create( "GModMenuDropdown", self.Nav )
	self.Gamemode.OnSelect = function( value )

		GModMenu.GamemodeCatalog.Select( value )

	end

	self.Nav:AddBottomControl( self.Search, ng.SearchHeight )
	self.Nav:AddBottomControl( self.Gamemode, ng.DropdownHeight )

	self:RefreshGamemodes()

end

function PANEL:ApplyFrame( x, y, w, h )

	self:SetPos( x, y )
	self:SetSize( w, h )
	self.Nav:ApplyFrame( 0, 0, w, h )
	self:Refresh()

end

function PANEL:RefreshGamemodes()

	self.Gamemode:SetOptions( GamemodeOptions() )
	self.Gamemode:SetSelected( GModMenu.Store.Gamemode )

end

function PANEL:CountMaps( category )

	local count = 0
	for id, name in ipairs( NewGame.Maps[ category ] or {} ) do
		if ( GModMenu.MapCatalog.MatchesSearch( name, self.SearchText ) ) then count = count + 1 end
	end
	return count

end

function PANEL:Refresh()

	local names = {}

	self.Nav:ClearItems()

	for category in pairs( NewGame.Maps ) do
		if ( self:CountMaps( category ) > 0 ) then table.insert( names, category ) end
	end

	table.sort( names, function( a, b )

		return CategoryOrder( a ) < CategoryOrder( b )

	end )

	for id, name in ipairs( names ) do
		local item = self.Nav:AddItem( nil, name, function()

			NewGame.SetMapSelection( NewGame.Map, name )
			if ( self.OnSelect ) then self.OnSelect( name ) end

		end )
		item:SetText( CategoryName( name ) )
		item:SetCount( self:CountMaps( name ) )
		item:SetActive( name == NewGame.MapCategory )
	end

	self.Nav:LayoutItems()

end

function PANEL:RefreshActive()

	self.Nav:SetActive( NewGame.MapCategory )

end

function PANEL:RefreshCounts( search )

	self.SearchText = search or ""
	self:Refresh()

end

vgui.Register( "GModMenuMapCategoryList", PANEL, "GModMenuCard" )
