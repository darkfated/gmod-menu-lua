
local PANEL = {}

function PANEL:Init()

	self:SetMouseInputEnabled( true )
	self.DetailOpen = false
	self.LastMode = ""

	self.Rail = vgui.Create( "GModMenuNavRail", self )
	GModMenuContext.BindPanel( "ServerRail", self.Rail )

	local sources = {
		{ key = "servers_internet", source = "internet" },
		{ key = "servers_favorites", source = "favorite" },
		{ key = "servers_history", source = "history" },
		{ key = "servers_local", source = "lan" }
	}

	for id, data in ipairs( sources ) do
		self.Rail:AddItem( data.key, data.source, function()

			GModMenuServerBrowser.SetSource( data.source )

		end )
	end

	self.Rail:SetBackAction( function()

		if ( GModMenuLayout.IsNarrowDetails() && self.DetailOpen ) then
			self:CloseDetails()
		elseif ( GModMenuStore.ServerGamemode != "" ) then
			GModMenuStore.SetServerGamemode( "" )
		else
			GModMenuPages.Show( "main" )
		end

	end )

	self.Catalog = vgui.Create( "GModMenuServerCatalog", self )
	GModMenuContext.BindPanel( "ServerCatalog", self.Catalog )

	self.List = vgui.Create( "GModMenuServerList", self )
	GModMenuContext.BindPanel( "ServerList", self.List )

	self.Details = vgui.Create( "GModMenuServerDetails", self )
	GModMenuContext.BindPanel( "ServerDetails", self.Details )

	self.Connect = vgui.Create( "GModMenuServerConnectPanel", self )
	GModMenuContext.BindPanel( "ServerConnect", self.Connect )

	self.Catalog.OnSelect = function( name )

		GModMenuStore.SetServerGamemode( name )

	end

	self.List.OnSelect = function( address )

		GModMenuStore.SetSelectedServer( address )
		self:OpenDetails()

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

	GModMenuServerBrowser.Refresh()

	GModMenuEvents.Listen( "ServersChanged", self, self.RefreshFromStore )
	GModMenuEvents.Listen( "ServerSourceChanged", self, self.RefreshFromStore )
	GModMenuEvents.Listen( "ServerViewChanged", self, self.RefreshFromStore )
	GModMenuEvents.Listen( "ServerSelectionChanged", self, self.RefreshSelection )
	GModMenuEvents.Listen( "ServerPlayersChanged", self, self.RefreshPlayers )
	GModMenuEvents.Listen( "ServersChanged", self.Connect, self.Connect.Refresh )
	GModMenuEvents.Listen( "ServerViewChanged", self.Connect, self.Connect.Refresh )

	self:RefreshFromStore()

end

function PANEL:OnPageClosed()

	GModMenuServerBrowser.Stop()

end

function PANEL:OpenDetails()

	if ( !GModMenuLayout.IsNarrowDetails() ) then return end
	self.Catalog:CloseMenus()
	self.List:CloseMenus()
	self.DetailOpen = true
	self:RefreshBackButton()
	self:InvalidateLayout( true )

end

function PANEL:CloseDetails()

	self.Catalog:CloseMenus()
	self.List:CloseMenus()
	self.DetailOpen = false
	self:RefreshBackButton()
	self:InvalidateLayout( true )

end

function PANEL:RefreshBackButton()

	if ( GModMenuLayout.IsNarrowDetails() && self.DetailOpen ) then
		self.Rail:SetBackText( "Back to List" )
	elseif ( GModMenuStore.ServerGamemode != "" ) then
		self.Rail:SetBackText( "Return to gamemodes" )
	else
		self.Rail:BindBackLocalizationKey( "back_to_main_menu" )
	end

end

function PANEL:RefreshFromStore()

	local gamemode = GModMenuStore.ServerGamemode
	local inCatalog = gamemode == ""
	local mode = inCatalog && ( "catalog:" .. tostring( GModMenuStore.ServerSource ) ) || ( "list:" .. tostring( GModMenuStore.ServerSource ) .. ":" .. tostring( gamemode ) )
	if ( mode != self.LastMode ) then
		self.DetailOpen = false
		self.Catalog:CloseMenus()
		self.List:CloseMenus()
	end
	self.LastMode = mode

	self.Rail:SetActive( GModMenuStore.ServerSource )
	self:RefreshBackButton()

	self.Catalog:SetVisible( inCatalog )
	self.Connect:SetVisible( inCatalog )
	self.List:SetVisible( !inCatalog )
	self.Details:SetVisible( !inCatalog )

	if ( inCatalog ) then
		self.Details:SetServer( nil )
		self:InvalidateLayout( true )
		return
	end

	local server = GModMenuStore.FindServer( GModMenuStore.ServerSelected )
	if ( !server ) then
		local visible = GModMenuServerBrowser.GetVisibleServers()
		server = visible[ 1 ]
		if ( server ) then GModMenuStore.SetSelectedServer( server.address ) end
	end

	self.Details:SetServer( server )
	self:InvalidateLayout( true )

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

	self.Catalog:RefreshLocalization()
	self.List:RefreshLocalization()
	self.Details:RefreshLocalization()

end

function PANEL:LayoutPage()

	local gm = GModMenuLayout.GetContentMetrics()
	local narrow = GModMenuLayout.IsNarrowDetails()
	local detailOpen = narrow && self.DetailOpen
	local inCatalog = GModMenuStore.ServerGamemode == ""

	self.Rail:ApplyFrame( gm.railX, gm.railY, gm.railW, gm.railH )

	if ( !narrow ) then
		self.Catalog:SetVisible( inCatalog )
		self.Connect:SetVisible( inCatalog )
		self.List:SetVisible( !inCatalog )
		self.Details:SetVisible( !inCatalog )

		if ( inCatalog ) then
			self.Catalog:ApplyFrame( gm.catalogX, gm.catalogY, gm.catalogW, gm.catalogH )
			self.Connect:ApplyFrame( gm.detailsX, gm.detailsY, gm.detailsW, gm.detailsH )
		else
			self.List:ApplyFrame( gm.catalogX, gm.catalogY, gm.catalogW, gm.catalogH )
			self.Details:ApplyFrame( gm.detailsX, gm.detailsY, gm.detailsW, gm.detailsH )
		end
		return
	end

	local fullX, fullW = gm.catalogX, gm.screenWidth - gm.catalogX - gm.edge

	if ( inCatalog ) then
		self.List:SetVisible( false )
		self.Details:SetVisible( false )
		if ( detailOpen ) then
			self.Catalog:SetVisible( false )
			self.Connect:SetVisible( true )
			self.Connect:ApplyFrame( fullX, gm.catalogY, fullW, gm.catalogH )
		else
			self.Connect:SetVisible( false )
			self.Catalog:SetVisible( true )
			self.Catalog:ApplyFrame( fullX, gm.catalogY, fullW, gm.catalogH )
		end
		return
	end

	self.Catalog:SetVisible( false )
	self.Connect:SetVisible( false )
	if ( detailOpen ) then
		self.List:SetVisible( false )
		self.Details:SetVisible( true )
		self.Details:ApplyFrame( fullX, gm.catalogY, fullW, gm.catalogH )
	else
		self.Details:SetVisible( false )
		self.List:SetVisible( true )
		self.List:ApplyFrame( fullX, gm.catalogY, fullW, gm.catalogH )
	end

end

vgui.Register( "GModMenuMultiplayerPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "multiplayer", "GModMenuMultiplayerPage" )
