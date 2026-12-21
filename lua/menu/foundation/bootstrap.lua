
function LanguageChanged( lang )

	if ( !lang || lang == "" ) then return end

	GModMenuLanguageCatalog.Load()
	GModMenuLanguageCatalog.ApplyActive( lang )

end

hook.Add( "GameContentChanged", "GModMenuRefreshContent", function()

	local root = GModMenuContext.Panel( "Root" )
	if ( IsValid( root ) ) then root:RefreshAllData() end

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

	vgui.Create( "GModMenuRoot" )

	local lang = GetConVarString( "gmod_language" )
	if ( lang == "" ) then lang = "en" end

	GModMenuLanguageCatalog.ApplyActive( lang )

end )
