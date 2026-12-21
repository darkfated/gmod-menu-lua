
function LanguageChanged( lang )

	if ( !lang || lang == "" ) then return end

	GModMenuLanguageCatalog.Load()
	GModMenuLanguageCatalog.ApplyActive( lang )

end

hook.Add( "GameContentChanged", "GModMenuRefreshContent", function()

	if ( !IsValid( GModMenuContext.Panel( "Root" ) ) ) then return end

	GModMenuGamemodeCatalog.Load()
	GModMenuGameCatalog.Load()
	GModMenuMapCatalog.Load()
	GModMenuNewGameSettings.Load()
	GModMenuAddonsBrowser.Refresh()

end )

hook.Add( "WorkshopSubscriptionsChanged", "GModMenuRefreshAddons", function()

	GModMenuAddonsBrowser.Refresh()

end )

hook.Add( "OnScreenSizeChanged", "GModMenuResize", function()

	local root = GModMenuContext.Panel( "Root" )
	if ( IsValid( root ) ) then root:HandleScreenSize() end

end )

timer.Simple( 0, function()

	if ( IsValid( GModMenuContext.Panel( "Root" ) ) ) then return end

	GModMenuStore.SetVersion( VERSIONSTR )
	GModMenuStore.SetBranch( BRANCH )

	local root = vgui.Create( "GModMenuRoot" )
	if ( !IsValid( root ) ) then return end

	local lang = GetConVarString( "gmod_language" )
	if ( lang == "" ) then lang = "en" end

	LanguageChanged( lang )
	GModMenuStore.SetKinectAvailable( motionsensor.IsAvailable() )
	GModMenuNewsFeed.LoadOnce()

	hook.Run( "GameContentChanged" )

end )
