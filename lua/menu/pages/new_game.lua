
local PLAYER_COUNTS = { 1, 2, 4, 8, 16, 32, 64, 128 }

local CONTROLS = {}

function CONTROLS:Init()

	local t = GModMenuTheme
	local ng = t.NewGame

	self:SetMouseInputEnabled( true )

	self.Players = vgui.Create( "GModMenuDropdown", self )
	local playerOptions = {}
	for id, count in ipairs( PLAYER_COUNTS ) do
		playerOptions[ id ] = { value = count, text = "maxplayers_" .. count }
	end
	self.Players:SetOptions( playerOptions )
	self.Players.OnSelect = function( value )

		GModMenuStore.SetMaxPlayers( value )
		self:RefreshOptions()

	end

	self.Options = vgui.Create( "GModMenuScrollPanel", self )
	self.Start = vgui.Create( "GModMenuButton", self )
	self.Start:UsePrimaryStyle( true )
	self.Start:BindLocalizationKey( "start_game" )
	self.Start:SetTall( ng.ButtonHeight )
	self.Start.Action = function()

		GModMenuNewGameSettings.Apply( GModMenuStore.MaxPlayers, GModMenuStore.Map )

	end

	self:RefreshPlayers()

end

function CONTROLS:Paint( w, h )

	local ng = GModMenuTheme.NewGame

	draw.RoundedBox( ng.PanelRadius, 0, ng.SmallRadius, w, h - ng.SmallRadius, ng.Shadow )
	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Panel )

end

function CONTROLS:ApplyFrame( x, y, w, h )

	local ng = GModMenuTheme.NewGame

	self:SetPos( x, y )
	self:SetSize( w, h )

	local px = ng.Pad
	local pw = w - ng.Pad * 2
	local playersY = ng.Pad
	local optionsY = playersY + ng.DropdownHeight + ng.ControlGap
	local startY = h - ng.Pad - ng.ButtonHeight

	self.Players:SetPos( px, playersY )
	self.Players:SetSize( pw, ng.DropdownHeight )

	self.Options:SetPos( px, optionsY )
	self.Options:SetSize( pw, math.max( 0, startY - ng.ControlGap - optionsY ) )

	self.Start:SetPos( px, startY )
	self.Start:SetSize( pw, ng.ButtonHeight )

	self:RefreshPlayers()
	self:RefreshOptions()

end

function CONTROLS:RefreshPlayers()

	self.Players:SetSelected( GModMenuStore.MaxPlayers )

end

function CONTROLS:ClearOptions()

	self.Options:Clear()

end

function CONTROLS:AddEntry( label, getValue, setValue, style, enabled, indent )

	local t = GModMenuTheme
	local ng = t.NewGame
	local numeric = style == "numeric"
	local row = vgui.Create( "EditablePanel", self.Options )
	row:SetTall( numeric && ng.Row || ng.ControlRowHeight )
	row:SetMouseInputEnabled( true )
	row:SetKeyboardInputEnabled( false )
	row:Dock( TOP )
	row:DockMargin( indent or 0, ng.ControlGap, 0, 0 )
	row.Paint = function() end
	row.OnMousePressed = function() return true end

	local caption = vgui.Create( "DLabel", row )
	caption:SetFont( ng.ControlFont )
	caption:SetTextColor( ng.Label )
	caption:SetText( language.GetPhrase( label ) )
	caption:SetMouseInputEnabled( true )
	caption.OnMousePressed = function() return true end

	local entry = vgui.Create( "GModMenuTextEntry", row )
	entry:SetFont( ng.ControlFont )
	entry:SetText( getValue() )
	entry:SetEnabled( enabled != false )
	entry.OnChange = function()

		setValue( entry:GetValue() )

	end

	if ( numeric ) then
		caption:Dock( LEFT )
		caption:SetWide( math.max( 0, self.Options:GetWide() - ng.NumericWidth - ng.ControlGap ) )
		caption:SetTall( ng.Row )
		entry:Dock( RIGHT )
		entry:SetWide( ng.NumericWidth )
	else
		caption:Dock( TOP )
		caption:SetTall( ng.CaptionHeight )
		entry:Dock( BOTTOM )
		entry:SetTall( ng.TextHeight )
	end

	self.Options:AddItem( row )

end

function CONTROLS:AddToggle( label, getValue, setValue, enabled, indent )

	local t = GModMenuTheme
	local ng = t.NewGame
	local button = vgui.Create( "GModMenuCheckBox", self.Options )
	button:SetFont( ng.ControlFont )
	button:SetLabelText( label )
	button:SetChecked( getValue() )
	button:SetEnabled( enabled != false )
	button:SetTall( ng.Row )
	button:Dock( TOP )

	local gap = ng.ControlGap
	if ( indent && indent > 0 ) then gap = ng.ControlSubGap end
	button:DockMargin( indent or 0, gap, 0, 0 )
	button.OnChange = function( value )

		setValue( value )

	end
	self.Options:AddItem( button )

end

function CONTROLS:RefreshOptions()

	self:ClearOptions()

	local data = GModMenuStore.ServerSettings

	if ( GModMenuStore.MaxPlayers > 1 ) then
		self:AddEntry( "server_name", function() return GModMenuStore.ServerSettings.hostname end, function( value )

			GModMenuNewGameSettings.SetField( "hostname", value )

		end, "text" )
		self:AddToggle( "lan_server", function() return GModMenuStore.ServerSettings.sv_lan end, function( value )

			GModMenuNewGameSettings.SetField( "sv_lan", value )
			if ( value ) then GModMenuNewGameSettings.SetField( "p2p_enabled", false ) end
			self:RefreshOptions()

		end )
		self:AddToggle( "p2p_server", function() return GModMenuStore.ServerSettings.p2p_enabled end, function( value )

			GModMenuNewGameSettings.SetField( "p2p_enabled", value )
			if ( value ) then GModMenuNewGameSettings.SetField( "sv_lan", false ) end
			self:RefreshOptions()

		end )
		self:AddToggle( "p2p_server_friendsonly", function() return GModMenuStore.ServerSettings.p2p_friendsonly end, function( value )

			GModMenuNewGameSettings.SetField( "p2p_friendsonly", value )

		end, GModMenuStore.ServerSettings.p2p_enabled, GModMenuTheme.NewGame.ControlSubIndent )
	end

	local keys = {}
	for key in pairs( data.settings ) do table.insert( keys, key ) end
	table.sort( keys, function( a, b )

		return tostring( data.settings[ a ].text ) < tostring( data.settings[ b ].text )

	end )

	for id, key in ipairs( keys ) do
		local option = data.settings[ key ]
		if ( GModMenuStore.MaxPlayers <= 1 && !option.singleplayer ) then continue end
		local optionKey = key
		if ( option.type == "CheckBox" ) then
			self:AddToggle( option.text, function()

				local current = GModMenuStore.ServerSettings.settings[ optionKey ]
				return current.value == "1"

			end, function( value )

				GModMenuNewGameSettings.SetOption( optionKey, value && "1" || "0" )

			end )
		else
			self:AddEntry( option.text, function()

				local current = GModMenuStore.ServerSettings.settings[ optionKey ]
				return current.value

			end, function( value )

				GModMenuNewGameSettings.SetOption( optionKey, value )

			end, option.type == "Numeric" && "numeric" || "text" )
		end
	end

end

function CONTROLS:StartGame()

	self.Start.Action()

end

vgui.Register( "GModMenuNewGameControls", CONTROLS, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	local savedPlayers = tonumber( cookie.GetString( "MaxPlayers", "1" ) ) or 1
	if ( !table.HasValue( PLAYER_COUNTS, savedPlayers ) ) then savedPlayers = 1 end
	GModMenuStore.SetMaxPlayers( savedPlayers )

	local map, category
	if ( GModMenuMapCatalog.HasLastMap() ) then
		map, category = GModMenuMapCatalog.LoadLastMap()
	end

	if ( map && GModMenuStore.Maps[ category ] ) then
		GModMenuStore.SetMapSelection( map, category )
	else
		local favourites = table.Copy( GModMenuStore.Maps.Favourites or {} )
		table.sort( favourites )
		if ( #favourites > 0 ) then
			GModMenuStore.SetMapSelection( favourites[ 1 ], "Favourites" )
		else
			GModMenuStore.SetMapSelection( "gm_flatgrass", "Sandbox" )
		end
	end

	self.SearchText = ""
	self.DetailOpen = false

	self.Categories = vgui.Create( "GModMenuMapCategoryList", self )
	self.Grid = vgui.Create( "GModMenuMapGrid", self )
	self.Controls = vgui.Create( "GModMenuNewGameControls", self )

	GModMenuContext.BindPanel( "MapCategories", self.Categories )
	GModMenuContext.BindPanel( "MapGrid", self.Grid )
	GModMenuContext.BindPanel( "NewGameControls", self.Controls )

	self.Categories.Nav.Back.Action = function()

		if ( GModMenuLayout.IsNarrowDetails() && self.DetailOpen ) then
			self:CloseDetails()
		else
			GModMenuPages.Show( "main" )
		end

	end
	self:RefreshBackButton()

	self.Categories.OnSelect = function()

		self.DetailOpen = false
		self:RefreshBackButton()
		self.Grid:SetCategory( GModMenuStore.MapCategory, self.SearchText )
		self:InvalidateLayout( true )

	end
	self.Categories.OnSearch = function( text )

		self.SearchText = text
		self.Categories:RefreshCounts( self.SearchText )
		self.Grid:SetCategory( GModMenuStore.MapCategory, self.SearchText )

	end
	self.Grid.OnStart = function()

		self.Controls:StartGame()

	end
	self.Grid.OnSelect = function()

		self:OpenDetails()

	end

	GModMenuNewGameSettings.Load()

	GModMenuEvents.Listen( "MapsChanged", self, self.RefreshFromStore )
	GModMenuEvents.Listen( "MapChanged", self, self.RefreshSelection )
	GModMenuEvents.Listen( "ServerSettingsChanged", self, self.RefreshServerSettings )
	GModMenuEvents.Listen( "GamemodeChanged", self, self.RefreshGamemode )
	GModMenuEvents.Listen( "GamemodesChanged", self.Categories, self.Categories.RefreshGamemodes )

	self:RefreshFromStore()

	timer.Simple( 0.1, function()

		if ( IsValid( self.Grid ) ) then self.Grid:ScrollToSelection() end

	end )

end

function PANEL:RefreshBackButton()

	if ( GModMenuLayout.IsNarrowDetails() && self.DetailOpen ) then
		self.Categories.Nav:SetBackText( "Back to List" )
	else
		self.Categories.Nav:BindBackLocalizationKey( "back_to_main_menu" )
	end

end

function PANEL:OpenDetails()

	if ( !GModMenuLayout.IsNarrowDetails() ) then return end
	self.DetailOpen = true
	self:RefreshBackButton()
	self:InvalidateLayout( true )

end

function PANEL:CloseDetails()

	self.DetailOpen = false
	self:RefreshBackButton()
	self:InvalidateLayout( true )

end

function PANEL:RefreshFromStore()

	self:RefreshBackButton()
	self.Categories:Refresh()
	self.Categories:RefreshGamemodes()
	self.Grid:SetCategory( GModMenuStore.MapCategory, self.SearchText )
	self.Controls:RefreshPlayers()
	self.Controls:RefreshOptions()

end

function PANEL:RefreshSelection()

	self.Categories:RefreshActive()
	self.Grid:RefreshSelection()

end

function PANEL:RefreshServerSettings()

	self.Controls:RefreshOptions()

end

function PANEL:RefreshGamemode()

	GModMenuNewGameSettings.Load()
	self:RefreshFromStore()

end

function PANEL:RefreshLocalization()

	self:RefreshFromStore()

end

function PANEL:LayoutPage()

	local gm = GModMenuLayout.GetContentMetrics()
	local narrow = GModMenuLayout.IsNarrowDetails()
	local detailOpen = narrow && self.DetailOpen

	self.Categories:ApplyFrame( gm.railX, gm.railY, gm.railW, gm.railH )

	if ( !narrow ) then
		self.Grid:SetVisible( true )
		self.Controls:SetVisible( true )
		self.Grid:ApplyFrame( gm.catalogX, gm.catalogY, gm.catalogW, gm.catalogH )
		self.Controls:ApplyFrame( gm.detailsX, gm.detailsY, gm.detailsW, gm.detailsH )
		return
	end

	if ( detailOpen ) then
		self.Grid:SetVisible( false )
		self.Controls:SetVisible( true )
		self.Controls:ApplyFrame( gm.catalogX, gm.catalogY, gm.screenWidth - gm.catalogX - gm.edge, gm.catalogH )
	else
		self.Controls:SetVisible( false )
		self.Grid:SetVisible( true )
		self.Grid:ApplyFrame( gm.catalogX, gm.catalogY, gm.screenWidth - gm.catalogX - gm.edge, gm.catalogH )
	end

end

vgui.Register( "GModMenuNewGamePage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "newgame", "GModMenuNewGamePage" )
