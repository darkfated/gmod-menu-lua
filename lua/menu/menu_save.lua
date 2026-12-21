
ws_save = WorkshopFileBase( "save", { "save" } )

function ws_save:FetchLocal( offset, perpage )

	return GModMenuFetchLocalFiles( "saves", "gms", offset, perpage )

end

function ws_save:DownloadAndLoad( id, onDownloaded )

	steamworks.DownloadUGC( id, function( name )

		if ( !name ) then hook.Call( "LoadGModSaveFailed", nil, language.GetPhrase( "ugc.download_failed" ) ) return end
		if ( onDownloaded ) then onDownloaded( name ) return end

		self:Load( name )

	end )

end

function ws_save:Load( filename )

	RunConsoleCommand( "gm_load", filename )

end

function ws_save:FinishPublish( filename, imagename, name, desc, chosenTag, other )

	local info = GetSaveFileDetails( filename )
	if ( !info ) then return "#ugc_upload.error.save_info" end

	steamworks.Publish( filename, imagename, name, desc, { "save", info.map, chosenTag }, other.Callback, other.WorkshopID, other.ChangeNotes )

end

concommand.Add( "save_publish", function( ply, cmd, args )

	if ( !args[1] || !args[2] ) then return end
	ws_save:Publish( args[1], args[2] )
	gui.ActivateGameUI()

end, nil, "", { FCVAR_DONTRECORD } )
