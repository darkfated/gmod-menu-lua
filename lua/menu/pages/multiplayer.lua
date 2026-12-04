
local PANEL = {}

function PANEL:Init()

	self:SetMouseInputEnabled( true )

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

		if ( GModMenuStore.ServerGamemode != "" ) then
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
	self:RefreshFromStore()

end

function PANEL:RefreshFromStore()

	self.Rail:SetBackText( GModMenuStore.ServerGamemode != "" && "Return to gamemodes" || "Back to Main Menu" )
	self.Rail:SetActive( GModMenuStore.ServerSource )

	local gamemode = GModMenuStore.ServerGamemode
	local inCatalog = gamemode == ""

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

	if ( !self.Catalog:IsVisible() ) then self.Catalog:CloseMenus() end
	if ( !self.List:IsVisible() ) then self.List:CloseMenus() end

	self.Rail:ApplyFrame( gm.railX, gm.railY, gm.railW, gm.railH )

	if ( self.Catalog:IsVisible() ) then
		self.Catalog:ApplyFrame( gm.catalogX, gm.catalogY, gm.catalogW, gm.catalogH )
	end

	if ( self.List:IsVisible() ) then
		self.List:ApplyFrame( gm.catalogX, gm.catalogY, gm.catalogW, gm.catalogH )
	end

	if ( self.Connect:IsVisible() ) then
		self.Connect:ApplyFrame( gm.detailsX, gm.detailsY, gm.detailsW, gm.detailsH )
	end

	if ( self.Details:IsVisible() ) then
		self.Details:ApplyFrame( gm.detailsX, gm.detailsY, gm.detailsW, gm.detailsH )
	end

end

vgui.Register( "GModMenuMultiplayerPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "multiplayer", "GModMenuMultiplayerPage" )
