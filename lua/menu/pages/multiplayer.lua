
local Servers = GModMenuStore.Servers

local PANEL = {}

function PANEL:Init()

	self:SetMouseInputEnabled( true )
	self.DetailOpen = false
	self.LastMode = ""

	self.Rail = vgui.Create( "GModMenuNavRail", self )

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
		elseif ( Servers.Gamemode != "" ) then
			Servers.SetGamemode( "" )
		else
			GModMenuPages.Show( "main" )
		end

	end )

	self.Catalog = vgui.Create( "GModMenuServerCatalog", self )

	self.List = vgui.Create( "GModMenuServerList", self )

	self.Details = vgui.Create( "GModMenuServerDetails", self )

	self.Connect = vgui.Create( "GModMenuServerConnectPanel", self )

	self.Catalog.OnSelect = function( name )

		Servers.SetGamemode( name )

	end

	self.List.OnSelect = function( address )

		Servers.SetSelected( address )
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

		GModMenuServerBrowser.Join( Servers.Selected, password )

	end

end

function PANEL:OnPageOpened()

	GModMenuServerBrowser.Refresh()

	GModMenuEvents.Listen( "ServersChanged", self, self.RefreshFromStore )
	GModMenuEvents.Listen( "ServerSourceChanged", self, self.RefreshFromStore )
	GModMenuEvents.Listen( "ServerViewChanged", self, self.RefreshFromStore )
	GModMenuEvents.Listen( "ServerSelectionChanged", self, self.RefreshSelection )
	GModMenuEvents.Listen( "ServerPlayersChanged", self, self.RefreshPlayers )
	GModMenuEvents.Listen( "ServersChanged", self.Connect, self.Connect.Refresh )
	GModMenuEvents.Listen( "ServerViewChanged", self.Connect, self.Connect.Refresh )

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
	elseif ( Servers.Gamemode != "" ) then
		self.Rail:SetBackText( "Return to gamemodes" )
	else
		self.Rail:BindBackLocalizationKey( "back_to_main_menu" )
	end

end

function PANEL:RefreshFromStore()

	local gamemode = Servers.Gamemode
	local inCatalog = gamemode == ""
	local mode = inCatalog && ( "catalog:" .. tostring( Servers.Source ) ) || ( "list:" .. tostring( Servers.Source ) .. ":" .. tostring( gamemode ) )
	if ( mode != self.LastMode ) then
		self.DetailOpen = false
		self.Catalog:CloseMenus()
		self.List:CloseMenus()
	end
	self.LastMode = mode

	self.Rail:SetActive( Servers.Source )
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

	local visible = GModMenuServerBrowser.GetVisibleServers()
	local server = visible[ 1 ]
	for _, entry in ipairs( visible ) do
		if ( entry.address == Servers.Selected ) then
			server = entry
			break
		end
	end

	local address = server && server.address
	if ( address != Servers.Selected ) then
		Servers.SetSelected( address )
	else
		self.Details:SetServer( server )
	end
	self:InvalidateLayout( true )

end

function PANEL:RefreshSelection()

	if ( Servers.Gamemode == "" ) then return end
	self.List:RefreshSelection()
	self.Details:SetServer( Servers.Find( Servers.Selected ) )

end

function PANEL:RefreshPlayers()

	if ( Servers.Gamemode == "" ) then return end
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
	local inCatalog = Servers.Gamemode == ""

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
