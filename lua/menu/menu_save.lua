
ws_save = WorkshopFileBase( "save", { "save" } )

function ws_save:FetchLocal( offset, perpage )

	return GModMenu.FetchLocalFiles( "saves", "gms", offset, perpage )

end

function ws_save:DownloadAndLoad( id, onDownloaded )

	GModMenu.DownloadUGC( id, onDownloaded or function( name )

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
