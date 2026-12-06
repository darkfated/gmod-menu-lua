GModMenuCreateWorkshopDetails( {
	className = "GModMenuDupesDetails",
	setMethod = "SetDupe",
	kind = "dupes",
	browser = GModMenuDupesBrowser,
	confirmPopup = "dupeConfirm",
	primaryText = "Deploy dupe",
	deleteText = "Delete dupe",
	publishText = "Publish dupe",
	PrimaryAction = function( self )
		GModMenuDupesBrowser.Deploy( self.Record.id )
	end,
	IsPrimaryDisabled = function( self, record, blocked )
		return !record || !IsInGame() || ( blocked && !record.localFile )
	end,
	GetRows = function( self )

		local dupe = self.Record
		if ( !dupe ) then return {} end

		local sourceValue = language.GetPhrase( "steam_workshop" )
		if ( dupe.localFile ) then
			sourceValue = dupe.file
		elseif ( dupe.wsid != "" ) then
			sourceValue = dupe.wsid
		end

		local author = dupe.author
		if ( author == "" ) then
			author = language.GetPhrase( "steam_workshop" )
			if ( dupe.localFile ) then author = language.GetPhrase( "dupes.local" ) end
		end

		return {
			{ label = "Author", value = author },
			{ label = language.GetPhrase( "steam_workshop" ), value = sourceValue }
		}

	end
} )
