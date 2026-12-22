
demo = WorkshopFileBase( "demo", { "demo" } )

function demo:FetchLocal( offset, perpage )

	return GModMenu.FetchLocalFiles( "demos", "dem", offset, perpage )

end

function demo:Play( filename )

	RunConsoleCommand( "progress_enable", "1" )
	RunConsoleCommand( "playdemo", filename )

end

function demo:DownloadAndPlay( id )

	GModMenu.DownloadUGC( id, function( name )

		self:Play( name )

	end )

end

function demo:ToVideo( filename )

	RunConsoleCommand( "gm_demo_to_video", filename )

end

function demo:DownloadAndToVideo( id )

	GModMenu.DownloadUGC( id, function( name )

		self:ToVideo( name )

	end )

end

function demo:FinishPublish( filename, imagename, name, desc, chosenTag, other )

	local info = GetDemoFileDetails( filename )
	if ( !info ) then return "#ugc_upload.error.demo_info" end

	steamworks.Publish( filename, imagename, name, desc, { "demo", info.mapname }, other.Callback, other.WorkshopID, other.ChangeNotes )

end
