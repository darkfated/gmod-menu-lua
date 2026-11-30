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
	GModMenuDupesBrowser.Refresh()
	GModMenuSavesBrowser.Refresh()
end )

hook.Add( "OnScreenSizeChanged", "GModMenuResize", function()

	local root = GModMenuContext.Panel( "Root" )
	if ( IsValid( root ) && isfunction( root.HandleScreenSize ) ) then
		root:HandleScreenSize()
	else
		GModMenuEvents.Broadcast( "ScreenResized" )
	end

end )

hook.Add( "LoadGModSaveFailed", "GModMenuLoadFailure", function( str )

	Derma_Message( str, "#ugc.load_failed", "#dialog.ok" )
	if ( gui.IsConsoleVisible() ) then gui.ShowConsole() end

end )

timer.Simple( 0, function()

	if ( IsValid( GModMenuContext.Panel( "Root" ) ) ) then return end

	vgui.Create( "GModMenuRoot" )

	local lang = GetConVarString( "gmod_language" )
	if ( lang == "" ) then lang = "en" end

	GModMenuLanguageCatalog.ApplyActive( lang )

end )
