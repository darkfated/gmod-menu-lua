
GModMenuDupesBrowser = GModMenuCreateWorkshopBrowser( {
	prefix = "Dupe",
	listField = "Dupes",
	tag = "dupe",
	iconEvent = "DupeIconChanged",
	workshop = ws_dupe,
	publishCommand = "dupe_publish",
	actionName = "Deploy",

	ReadWorkshopInfo = function( record, info )

		record.tags = tostring( info.tags or "" )
		record.updated = tonumber( info.timeupdated or info.time_updated or 0 ) or 0
		record.blocked = info.blocked == true

	end,

	ReadRecord = function( dupe, record )

		if ( record.tags && record.tags != "" ) then dupe.tags = record.tags end
		if ( ( tonumber( record.updated ) or 0 ) > 0 ) then dupe.updated = tonumber( record.updated ) end
		dupe.blocked = record.blocked == true

	end,

	DecorateWorkshopEntry = function( dupe, record )

		dupe.source = "workshop"
		dupe.file = ""
		dupe.preview = ""
		dupe.tags = record.tags or ""
		dupe.updated = record.updated or 0
		dupe.added = 0
		dupe.blocked = record.blocked == true

	end,

	DecorateLocalEntry = function( dupe, path, index )

		dupe.source = "local"
		dupe.tags = ""
		dupe.updated = 0
		dupe.added = index
		dupe.blocked = false
		dupe.subscribed = false

	end,

	DecorateSubscribedEntry = function( dupe, content, tags )

		dupe.source = "ugc"
		dupe.file = tostring( content.file or "" )
		dupe.preview = ""
		dupe.tags = tags
		dupe.updated = tonumber( content.updated or 0 ) or 0
		dupe.added = tonumber( content.timeadded or 0 ) or 0
		dupe.blocked = false

	end,

	Activate = function( browser, id )

		local dupe = browser.Find( id )
		if ( !dupe || !IsInGame() ) then return false end
		if ( !dupe.localFile && browser.WorkshopDisabled() ) then return false end

		if ( dupe.localFile ) then
			ws_dupe:Arm( dupe.file )
			return true
		end

		local wsid = dupe.wsid
		if ( wsid == "" || wsid == "0" ) then return false end

		return ws_dupe:DownloadAndArm( wsid )

	end
} )
