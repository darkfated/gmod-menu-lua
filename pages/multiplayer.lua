local PANEL = {}

function PANEL:Init()

	self:SetMouseInputEnabled( true )

	self.Rail = vgui.Create( "GModMenuServerRail", self )
	GModMenuContext.BindPanel( "ServerRail", self.Rail )

	local sources = {
		{ key = "servers_internet", source = "internet" },
		{ key = "servers_favorites", source = "favorite" },
		{ key = "servers_history", source = "history" },
		{ key = "servers_local", source = "lan" }
	}

	for id, data in ipairs( sources ) do
		local item = self.Rail:AddItem( data.key, function()
			GModMenuServerBrowser.SetSource( data.source )
		end )
		item.Source = data.source
	end

	self.Rail.OnSearch = function( text )
		if ( GModMenuStore.ServerGamemode == "" ) then
			self.Catalog:SetSearchText( text )
		else
			GModMenuStore.SetServerSearch( text )
		end
	end

	self.Catalog = vgui.Create( "GModMenuServerCatalog", self )
	GModMenuContext.BindPanel( "ServerCatalog", self.Catalog )

	self.List = vgui.Create( "GModMenuServerList", self )
	GModMenuContext.BindPanel( "ServerList", self.List )

	self.Details = vgui.Create( "GModMenuServerDetails", self )
	GModMenuContext.BindPanel( "ServerDetails", self.Details )

	self.Connect = vgui.Create( "GModMenuServerConnectPanel", self )

	self.BackButton = vgui.Create( "GModMenuButton", self )
	self.BackButton:UsePopupStyle( true )
	self.BackButton:SetFont( GModMenuTheme.NewGame.ControlFont )
	self.BackButton:SetTruncate( false )
	self.BackButton:SetButtonText( "Back" )
	self.BackButton.Action = function()
		self.ShowRightPanel = false
		self:InvalidateLayout( true )
	end

	self.Catalog.OnSelect = function( name )
		GModMenuStore.SetServerGamemode( name )
		if ( GModMenuLayout.GetNewGameMetrics( true ).narrow ) then
			self.ShowRightPanel = false
			self:InvalidateLayout( true )
		end
	end
	self.List.Toolbar.OnBack = function()
		GModMenuStore.SetServerGamemode( "" )
	end

	self.List.OnSelect = function( address )
		GModMenuStore.SetSelectedServer( address )
		if ( GModMenuLayout.GetNewGameMetrics( true ).narrow ) then
			self.ShowRightPanel = true
			self:InvalidateLayout( true )
		end
	end
	self.List.OnFavorite = function( address )
		GModMenuServerBrowser.ToggleFavorite( address )
	end
	self.List.OnJoin = function( address )
		GModMenuServerBrowser.Join( address, "" )
	end
	self.Details.OnFavorite = self.List.OnFavorite
	self.Details.OnJoin = function( password )
		GModMenuServerBrowser.Join( GModMenuStore.ServerSelected, password )
	end

	self.ViewGamemode = ""
	self.ShowRightPanel = false

	GModMenuServerBrowser.Refresh()
	self:RefreshFromStore()

end

function PANEL:RefreshFromStore()

	self.Rail:Refresh()
	self.Catalog:Refresh()

	local gamemode = GModMenuStore.ServerGamemode
	if ( gamemode != self.ViewGamemode ) then self.ShowRightPanel = false end
	self.ViewGamemode = gamemode

	if ( gamemode == "" ) then
		self.Rail.Search:SetPlaceholderText( language.GetPhrase( "gmsearch_placeholder" ) )
		self.Catalog:SetVisible( true )
		self.List:SetVisible( false )
		self.Details:SetVisible( false )
		self.Details:SetServer( nil )
		return
	end

	self.Rail.Search:SetPlaceholderText( language.GetPhrase( "svsearch_placeholder" ) )
	self.Catalog:SetVisible( false )
	self.List:SetVisible( true )
	self.Details:SetVisible( true )
	self.List:Refresh()

	local server = GModMenuStore.FindServer( GModMenuStore.ServerSelected )
	if ( !server ) then
		local visible = GModMenuServerBrowser.GetVisibleServers()
		server = visible[ 1 ]
		if ( server ) then GModMenuStore.SetSelectedServer( server.address ) end
	end
	self.Details:SetServer( server )

end

function PANEL:RefreshSelection()

	if ( GModMenuStore.ServerGamemode == "" ) then return end
	self.List:RefreshSelection()
	self.Details:SetServer( GModMenuStore.FindServer( GModMenuStore.ServerSelected ) )

end

function PANEL:RefreshPlayers()

	if ( GModMenuStore.ServerGamemode == "" ) then return end
	self.Details:RefreshPlayers()

end

function PANEL:RefreshLocalization()

	self.Rail:RefreshLocalization()
	self.Catalog:RefreshLocalization()
	self.List:RefreshLocalization()
	self.Details:RefreshLocalization()

end

function PANEL:LayoutPage()

	local narrow = GModMenuLayout.GetNewGameMetrics( true ).narrow
	local inCatalog = GModMenuStore.ServerGamemode == ""
	local showRightPanel = narrow && !inCatalog && self.ShowRightPanel
	local showLeftPanel = !showRightPanel
	local gm = GModMenuLayout.GetNewGameMetrics( !narrow || showRightPanel )

	self.Rail:SetVisible( showLeftPanel )
	self.Catalog:SetVisible( showLeftPanel && inCatalog )
	self.List:SetVisible( showLeftPanel && !inCatalog )
	self.Connect:SetVisible( !narrow && inCatalog )
	self.Details:SetVisible( !narrow && !inCatalog || showRightPanel )
	self.BackButton:SetVisible( showRightPanel )

	if ( self.Rail:IsVisible() ) then
		self.Rail:ApplyFrame( gm.categoryX, gm.categoryY, gm.categoryW, gm.categoryH )
	end

	if ( self.Catalog:IsVisible() ) then
		self.Catalog:ApplyFrame( gm.gridX, gm.gridY, gm.gridW, gm.gridH )
	end

	if ( self.Connect:IsVisible() ) then
		self.Connect:ApplyFrame( gm.settingsX, gm.settingsY, gm.settingsW, gm.settingsH )
	end

	if ( self.List:IsVisible() ) then
		self.List:ApplyFrame( gm.gridX, gm.gridY, gm.gridW, gm.gridH )
	end

	if ( self.Details:IsVisible() ) then
		if ( showRightPanel ) then
			local ng = GModMenuTheme.NewGame
			local btnH = ng.ButtonHeight
			local gap = ng.ControlGap
			local btnW = math.max( 120, self.BackButton:GetContentWidth( ng.Pad ) )

			self.BackButton:SetPos( gm.settingsX, gm.settingsY )
			self.BackButton:SetSize( btnW, btnH )
			self.Details:ApplyFrame( gm.settingsX, gm.settingsY + btnH + gap, gm.settingsW, math.max( 0, gm.settingsH - btnH - gap ) )
		else
			self.Details:ApplyFrame( gm.settingsX, gm.settingsY, gm.settingsW, gm.settingsH )
		end
	end

end

vgui.Register( "GModMenuMultiplayerPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "multiplayer", "GModMenuMultiplayerPage" )
