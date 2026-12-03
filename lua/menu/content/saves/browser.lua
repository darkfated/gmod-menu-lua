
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
			local popup = GModMenuContext.GetPopup( "saveConfirm" )
			if ( IsValid( popup ) ) then
				popup:SetRequest(
					language.GetPhrase( "saves.confirm_load_title" ),
					string.format( language.GetPhrase( "saves.mapchange_message" ), map ),
					language.GetPhrase( "saves.dialog_load" ),
					function() RunConsoleCommand( "gm_load", path ) end
				)
				popup:Open()
				return
			end
		end
	end

	RunConsoleCommand( "gm_load", path )

end

GModMenuSavesBrowser = GModMenuCreateWorkshopBrowser( {
	prefix = "Save",
	listField = "Saves",
	tag = "save",
	iconEvent = "SaveIconChanged",
	localPattern = "saves/*.gms",
	localFolder = "saves",
	localDescription = "saves.local_description",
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

		steamworks.DownloadUGC( wsid, function( name )

			if ( !name ) then return end

			local map = ""
			if ( !string.StartsWith( name, "content/4000" ) ) then map = SaveMeta( name ) end
			RequestLoad( name, map )

		end )

		return true

	end
} )

hook.Add( "PostGameSaved", "GModMenuSavesRefresh", function()

	GModMenuSavesBrowser.Refresh()

end )
