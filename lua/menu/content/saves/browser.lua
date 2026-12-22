
local function SaveMeta( path )

	local f = file.Open( path, "rb", "GAME" )
	if ( !f ) then return "", 0 end

	local size = tonumber( f:Size() ) or 0
	f:Seek( 4 )
	local map = string.Trim( f:ReadLine() or "" )
	f:Close()

	return map, size

end

local function RequestLoad( path, map )

	if ( !path || path == "" ) then return end

	if ( map != "" && !string.StartsWith( path, "content/4000" ) ) then
		local current = game.GetMap()
		if ( current != "" && map != current ) then
			GModMenu.Context.Confirm(
				language.GetPhrase( "saves.confirm_load_title" ),
				string.format( language.GetPhrase( "saves.mapchange_message" ), map ),
				language.GetPhrase( "saves.dialog_load" ),
				function() ws_save:Load( path ) end
			)
			return
		end
	end

	ws_save:Load( path )

end

GModMenu.SavesBrowser = GModMenu.CreateWorkshopBrowser( {
	state = GModMenu.Store.Saves,
	tag = "save",
	workshop = ws_save,
	publishCommand = "save_publish",
	actionName = "Load",

	DecorateLocalEntry = function( save, path )

		save.map, save.size = SaveMeta( path )

	end,

	Activate = function( browser, id )

		local save = browser.Find( id )
		if ( !save || ( !save.localFile && browser.WorkshopDisabled() ) ) then return false end

		if ( save.localFile ) then
			RequestLoad( save.file, save.map )
			return true
		end

		local wsid = save.wsid
		if ( wsid == "" || wsid == "0" ) then return false end

		ws_save:DownloadAndLoad( wsid, function( name )

			local map = ""
			if ( !string.StartsWith( name, "content/4000" ) ) then map = SaveMeta( name ) end
			RequestLoad( name, map )

		end )

		return true

	end
} )

hook.Add( "PostGameSaved", "GModMenuSavesRefresh", function()

	if ( GModMenu.Pages.GetActiveName() == "saves" ) then GModMenu.SavesBrowser.Refresh() end

end )
