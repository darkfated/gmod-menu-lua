
-- Support for old addons

function GetMapList()

	return GModMenuStore.Maps

end

function UpdateMapList()

	GModMenuMapCatalog.Refresh()

end

function UpdateAddonMapList()

	GModMenuMapCatalog.Refresh()

end

function ToggleFavourite( map )

	GModMenuMapCatalog.ToggleFavorite( map )

end

function SaveLastMap( map, cat )

	GModMenuMapCatalog.SaveLastMap( map, cat )

end

function LoadLastMap()

	return GModMenuMapCatalog.LoadLastMap()

end

function HasLastMap()

	return GModMenuMapCatalog.HasLastMap()

end

ws_dupe = WorkshopFileBase( "dupe", { "dupe" } )

function ws_dupe:FinishPublish( filename, imagename, name, desc, chosenTag, other )

	steamworks.Publish( filename, imagename, name, desc, { "dupe", chosenTag }, other.Callback, other.WorkshopID, other.ChangeNotes )

end

concommand.Add( "dupe_publish", function( ply, cmd, args )

	if ( !args[1] || !args[2] ) then return end
	ws_dupe:Publish( args[1], args[2] )
	gui.ActivateGameUI()

end, nil, "", { FCVAR_DONTRECORD } )

ws_save = WorkshopFileBase( "save", { "save" } )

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

demo = WorkshopFileBase( "demo", { "demo" } )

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
