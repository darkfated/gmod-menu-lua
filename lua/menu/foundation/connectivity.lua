
local function BindPanelMethod( event, identifier, role, method )

	GModMenuEvents.Listen( event, identifier, function( ... )

		local panel = GModMenuContext.Panel( role )
		if ( IsValid( panel ) && isfunction( panel[ method ] ) ) then panel[ method ]( panel, ... ) end

	end )

end

local function BindRootMethod( event, identifier, method )

	GModMenuEvents.Listen( event, identifier, function( ... )

		local root = GModMenuContext.Panel( "Root" )
		if ( IsValid( root ) ) then root[ method ]( root, ... ) end

	end )

end

local function BindPopupMethod( event, identifier, popupName, method )

	GModMenuEvents.Listen( event, identifier, function( ... )

		local popup = GModMenuContext.GetPopup( popupName )
		if ( IsValid( popup ) ) then popup[ method ]( popup, ... ) end

	end )

end

local function BindPopupRefresh( event, identifier, popupName )

	BindPopupMethod( event, identifier, popupName, "RefreshContent" )

end

BindRootMethod( "ScreenResized", "RootApplyScreenSize", "ApplyScreenSize" )
BindRootMethod( "PageChanged", "RootRefreshVersionBadge", "RefreshVersionBadge" )

GModMenuEvents.Listen( "LanguageChanged", "LocalizationApplyLanguage", function()

	GModMenuLocalization.RefreshAllTargets()

end )

BindPanelMethod( "LanguageChanged", "PageRefreshLanguage", "Page", "RefreshLocalization" )

BindPanelMethod( "ProblemsChanged", "ActionsRefreshProblems", "Actions", "RefreshFromStore" )
BindPanelMethod( "ProblemsChanged", "ProblemsPanelRefresh", "Problems", "Refresh" )
BindPanelMethod( "LuaErrorRepeated", "ProblemsUpdateErrorCount", "Problems", "UpdateErrorCount" )
BindPanelMethod( "GamemodeChanged", "ActionsRefreshGamemode", "Actions", "RefreshFromStore" )
BindPanelMethod( "LanguageChanged", "ActionsRefreshLanguage", "Actions", "RefreshFromStore" )
BindPanelMethod( "KinectChanged", "ActionsRefreshKinect", "Actions", "RefreshFromStore" )

GModMenuEvents.Listen( "GamemodeChanged", "BackdropApplyGamemode", function( name )

	GModMenuBackdrop.ReloadSet( name )

end )

GModMenuEvents.Listen( "MapChanged", "BackdropPreviewMap", function( map )

	if ( GModMenuPages.GetActiveName() != "newgame" ) then return end
	if ( !GModMenuBackdrop.ShowMap( map, "none" ) && GModMenuBackdrop.MapName ) then GModMenuBackdrop.ShowMenu( "none" ) end

end )

GModMenuEvents.Listen( "PageChanged", "BackdropApplyPage", function( name )

	if ( name == "newgame" && GModMenuBackdrop.ShowMap( GModMenuStore.Map, "none" ) ) then return end
	if ( GModMenuBackdrop.MapName ) then GModMenuBackdrop.ShowMenu( "none" ) end

end )

BindPanelMethod( "InGameChanged", "PageRefreshForInGame", "Page", "RefreshFromStore" )
BindPanelMethod( "ScreenResized", "PageRelayout", "Page", "LayoutPage" )
BindPanelMethod( "MapsChanged", "PageRefreshMaps", "Page", "RefreshFromStore" )
BindPanelMethod( "MapChanged", "PageRefreshMapSelection", "Page", "RefreshSelection" )
BindPanelMethod( "ServerSettingsChanged", "PageRefreshSettings", "Page", "RefreshServerSettings" )
BindPanelMethod( "GamemodeChanged", "PageReloadNewGame", "Page", "RefreshGamemode" )
BindPanelMethod( "GamemodesChanged", "PageReloadNewGameList", "Page", "RefreshGamemode" )

BindPanelMethod( "ServersChanged", "PageRefreshServers", "Page", "RefreshFromStore" )
BindPanelMethod( "ServerSourceChanged", "PageRefreshServerSource", "Page", "RefreshFromStore" )
BindPanelMethod( "ServerViewChanged", "PageRefreshServerView", "Page", "RefreshFromStore" )
BindPanelMethod( "ServersChanged", "ServerConnectRefreshOnServers", "ServerConnect", "Refresh" )
BindPanelMethod( "ServerViewChanged", "ServerConnectRefreshOnView", "ServerConnect", "Refresh" )
BindPanelMethod( "ServerSelectionChanged", "PageRefreshServerSelection", "Page", "RefreshSelection" )
BindPanelMethod( "ServerPlayersChanged", "PageRefreshServerPlayers", "Page", "RefreshPlayers" )

BindPanelMethod( "AddonsChanged", "PageRefreshAddons", "Page", "RefreshFromStore" )
BindPanelMethod( "AddonViewChanged", "PageRefreshAddonView", "Page", "RefreshFromStore" )
BindPanelMethod( "AddonSelectionChanged", "PageRefreshAddonSelection", "Page", "RefreshSelection" )
BindPanelMethod( "AddonIconChanged", "PageRefreshAddonIcon", "Page", "RefreshIcons" )

BindPanelMethod( "DupesChanged", "PageRefreshDupes", "Page", "RefreshFromStore" )
BindPanelMethod( "DupeViewChanged", "PageRefreshDupeView", "Page", "RefreshFromStore" )
BindPanelMethod( "DupeSelectionChanged", "PageRefreshDupeSelection", "Page", "RefreshSelection" )
BindPanelMethod( "DupeIconChanged", "PageRefreshDupeIcon", "Page", "RefreshIcons" )

BindPanelMethod( "SavesChanged", "PageRefreshSaves", "Page", "RefreshFromStore" )
BindPanelMethod( "SaveViewChanged", "PageRefreshSaveView", "Page", "RefreshFromStore" )
BindPanelMethod( "SaveSelectionChanged", "PageRefreshSaveSelection", "Page", "RefreshSelection" )
BindPanelMethod( "SaveIconChanged", "PageRefreshSaveIcon", "Page", "RefreshIcons" )

BindPanelMethod( "GamemodeChanged", "SideMenuRelayout", "SideMenu", "LayoutMenu" )
BindPanelMethod( "NewsChanged", "NewsApplyIncomingData", "News", "RefreshFromStore" )

BindPopupRefresh( "GamemodesChanged", "GamemodesPopupApplyData", "gamemodes" )
BindPopupRefresh( "GamemodeChanged", "GamemodesPopupApplyActive", "gamemodes" )
BindPopupRefresh( "GamesChanged", "GamesPopupApplyData", "games" )
BindPopupRefresh( "LanguageChanged", "GamesPopupApplyLanguage", "games" )
BindPopupRefresh( "LanguagesChanged", "LanguagesPopupApplyData", "languages" )
BindPopupRefresh( "LanguageChanged", "LanguagesPopupApplyActive", "languages" )
BindPopupRefresh( "KinectChanged", "KinectPopupApplyAvailability", "kinect" )
BindPopupRefresh( "LanguageChanged", "KinectPopupApplyLanguage", "kinect" )
BindPopupRefresh( "LanguageChanged", "ServerFiltersPopupApplyLanguage", "filters" )
BindPopupRefresh( "ServerViewChanged", "ServerRegionsPopupApplyView", "regions" )
BindPopupRefresh( "ServersChanged", "ServerRegionsPopupApplyServers", "regions" )

GModMenuEvents.Listen( "ScreenResized", "PopupsUpdatePositions", function()

	GModMenuContext.ForEachPopup( function( popup ) popup:UpdatePosition() end )

end )

GModMenuEvents.Listen( "PageChanged", "ServerBrowserApplyPage", function( name )

	GModMenuContext.ForEachPopup( function( popup ) popup:Close() end )
	if ( name != "multiplayer" ) then GModMenuServerBrowser.Stop() end

end )
