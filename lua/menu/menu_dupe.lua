
ws_dupe = WorkshopFileBase( "dupe", { "dupe" } )

function ws_dupe:FetchLocal( offset, perpage )

	return GModMenuFetchLocalFiles( "dupes", "dupe", offset, perpage )

end

function ws_dupe:Arm( filename )

	if ( !IsInGame() ) then return end
	RunConsoleCommand( "dupe_arm", filename )

end

function ws_dupe:DownloadAndArm( id )

	if ( !IsInGame() || hook.Run( "CanArmDupe", LocalPlayer() ) == false ) then return false end

	steamworks.DownloadUGC( id, function( name )

		if ( name ) then self:Arm( name ) end

	end )

	return true

end

function ws_dupe:FinishPublish( filename, imagename, name, desc, chosenTag, other )

	steamworks.Publish( filename, imagename, name, desc, { "dupe", chosenTag }, other.Callback, other.WorkshopID, other.ChangeNotes )

end

concommand.Add( "dupe_publish", function( ply, cmd, args )

	if ( !args[1] || !args[2] ) then return end
	ws_dupe:Publish( args[1], args[2] )
	gui.ActivateGameUI()

end, nil, "", { FCVAR_DONTRECORD } )
