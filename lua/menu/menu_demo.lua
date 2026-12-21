
demo = WorkshopFileBase( "demo", { "demo" } )

function demo:FetchLocal( offset, perpage )

	return GModMenuFetchLocalFiles( "demos", "dem", offset, perpage )

end

function demo:Play( filename )

	RunConsoleCommand( "progress_enable", "1" )
	RunConsoleCommand( "playdemo", filename )

end

function demo:DownloadAndPlay( id )

	steamworks.DownloadUGC( id, function( name )

		if ( !name ) then hook.Call( "LoadGModSaveFailed", nil, language.GetPhrase( "ugc.download_failed" ) ) return end
		self:Play( name )

	end )

end

function demo:ToVideo( filename )

	RunConsoleCommand( "gm_demo_to_video", filename )

end

function demo:DownloadAndToVideo( id )

	steamworks.DownloadUGC( id, function( name )

		if ( !name ) then hook.Call( "LoadGModSaveFailed", nil, language.GetPhrase( "ugc.download_failed" ) ) return end
		self:ToVideo( name )

	end )

end

function demo:FinishPublish( filename, imagename, name, desc, chosenTag, other )

	local info = GetDemoFileDetails( filename )
	if ( !info ) then return "#ugc_upload.error.demo_info" end

	steamworks.Publish( filename, imagename, name, desc, { "demo", info.mapname }, other.Callback, other.WorkshopID, other.ChangeNotes )

end
