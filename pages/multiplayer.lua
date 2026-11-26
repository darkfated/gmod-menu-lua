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

	self.Catalog.OnSelect = function( name )
		GModMenuStore.SetServerGamemode( name )
	end
	self.List.Toolbar.OnBack = function()
		GModMenuStore.SetServerGamemode( "" )
	end

	self.List.OnSelect = function( address )
		GModMenuStore.SetSelectedServer( address )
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

	GModMenuServerBrowser.Refresh()
	self:RefreshFromStore()

end

function PANEL:RefreshFromStore()

	self.Rail:Refresh()
	self.Catalog:Refresh()

	local gamemode = GModMenuStore.ServerGamemode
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

	local m = GModMenuLayout.GetNewGameMetrics()

	self.Rail:ApplyFrame( m.categoryX, m.categoryY, m.categoryW, m.categoryH )

	local inCatalog = GModMenuStore.ServerGamemode == ""
	self.Catalog:SetVisible( inCatalog )
	self.Connect:SetVisible( inCatalog )
	self.List:SetVisible( !inCatalog )
	self.Details:SetVisible( !inCatalog )

	if ( inCatalog ) then
		self.Catalog:ApplyFrame( m.gridX, m.gridY, m.gridW, m.gridH )
		self.Connect:ApplyFrame( m.settingsX, m.settingsY, m.settingsW, m.settingsH )
	else
		self.List:ApplyFrame( m.gridX, m.gridY, m.gridW, m.gridH )
		self.Details:ApplyFrame( m.settingsX, m.settingsY, m.settingsW, m.settingsH )
	end

end

vgui.Register( "GModMenuMultiplayerPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "multiplayer", "GModMenuMultiplayerPage" )
