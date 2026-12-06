local function FormatSaveSize( size )

	size = tonumber( size ) or 0
	if ( size <= 0 ) then return "" end
	if ( size < 1024 ) then return size .. " B" end
	if ( size < 1024 * 1024 ) then return math.floor( size / 1024 ) .. " KB" end
	return string.format( "%.1f MB", size / 1024 / 1024 )

end

GModMenuCreateWorkshopDetails( {
	className = "GModMenuSavesDetails",
	setMethod = "SetSave",
	kind = "saves",
	browser = GModMenuSavesBrowser,
	confirmPopup = "saveConfirm",
	primaryText = "Load save",
	primaryPrimary = true,
	deleteText = "Delete save",
	publishText = "Publish save",
	PrimaryAction = function( self )
		if ( GModMenuSavesBrowser.Load( self.Record.id ) && self.Record.localFile ) then self:Refresh() end
	end,
	IsPrimaryDisabled = function( self, record, blocked )
		return !record || ( blocked && !record.localFile )
	end,
	GetRows = function( self )

		local save = self.Record
		if ( !save ) then return {} end

		local sourceValue = language.GetPhrase( "steam_workshop" )
		if ( save.localFile ) then
			sourceValue = save.file
		elseif ( save.wsid != "" ) then
			sourceValue = save.wsid
		end

		local author = save.author
		if ( author == "" ) then
			author = language.GetPhrase( "steam_workshop" )
			if ( save.localFile ) then author = language.GetPhrase( "saves.local" ) end
		end

		local map = save.map
		if ( !map || map == "" ) then map = language.GetPhrase( "saves.noneonmap" ) end

		return {
			{ label = "Author", value = author },
			{ label = language.GetPhrase( "steam_workshop" ), value = sourceValue },
			{ label = "Map", value = map },
			{ label = "Size", value = FormatSaveSize( save.size ) }
		}

	end
} )
