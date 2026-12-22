
function GModMenu.DownloadUGC( id, callback )

	steamworks.DownloadUGC( id, function( name )

		if ( !name || name == "" ) then
			hook.Call( "LoadGModSaveFailed", nil, language.GetPhrase( "ugc.download_failed" ) )
			return
		end

		callback( name )

	end )

end

hook.Add( "LoadGModSaveFailed", "GModMenuLoadFailure", function( str, wsid )

	gui.ActivateGameUI()

	wsid = tostring( wsid or "" )
	if ( wsid:match( "^[1-9]%d*$" ) ) then
		Derma_Query( str, "#ugc.load_failed", "#dialog.ok", nil, "#ugc.open_map", function()

			steamworks.ViewFile( wsid )

		end )
	else
		Derma_Message( str, "#ugc.load_failed", "#dialog.ok" )
	end

	if ( gui.IsConsoleVisible() ) then gui.ShowConsole() end

end )
