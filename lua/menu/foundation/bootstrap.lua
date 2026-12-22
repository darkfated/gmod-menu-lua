
function LanguageChanged( lang )

	if ( !lang || lang == "" ) then return end

	GModMenu.LanguageCatalog.Load()
	GModMenu.LanguageCatalog.ApplyActive( lang )

end

hook.Add( "GameContentChanged", "GModMenuRefreshContent", function()

	if ( !IsValid( GModMenu.Context.Root ) ) then return end

	GModMenu.GamemodeCatalog.Load()
	GModMenu.GameCatalog.Load()
	GModMenu.MapCatalog.Load()
	GModMenu.NewGameSettings.Load()
	GModMenu.AddonsBrowser.Refresh()

end )

hook.Add( "WorkshopSubscriptionsChanged", "GModMenuRefreshAddons", function()

	GModMenu.AddonsBrowser.Refresh()

end )

hook.Add( "OnScreenSizeChanged", "GModMenuResize", function()

	local root = GModMenu.Context.Root
	if ( IsValid( root ) ) then root:HandleScreenSize() end

end )

timer.Simple( 0, function()

	if ( IsValid( GModMenu.Context.Root ) ) then return end

	GModMenu.Store.SetVersion( VERSIONSTR )
	GModMenu.Store.SetBranch( BRANCH )

	local root = vgui.Create( "GModMenuRoot" )
	if ( !IsValid( root ) ) then return end

	local lang = GetConVarString( "gmod_language" )
	if ( lang == "" ) then lang = "en" end

	LanguageChanged( lang )
	GModMenu.Store.SetKinectAvailable( motionsensor.IsAvailable() )
	GModMenu.NewsFeed.LoadOnce()

	hook.Run( "GameContentChanged" )

end )
