local Browser = {}

local TAG = "save"

local CATEGORY_INFO = {
	trending = { type = "trending", userid = "0" },
	popular = { type = "popular", userid = "0" },
	latest = { type = "latest", userid = "0" },
	favorite = { type = "favorite", userid = "0" },
	mine = { type = "mine", userid = "1" },
	followed = { type = "followed", userid = "0" },
	friends = { type = "friends", userid = "0" }
}

local localSaves = {}
local subscribedSaves = {}
local workshopLists = {}
local workshopTotals = {}
local workshopInfo = {}
local subscribedIds = {}
local icons = {}
local requestedInfo = {}
local requestedPreview = {}
local fallbackIcon = nil

local BuildList

local function NormalizeId( value )
	return tostring( value or "" )
end

local function MakeKey( source, id )
	return source .. ":" .. id
end

local function ListKey( category, page, size )
	return category .. ":" .. page .. ":" .. size
end

local function PageCount( total, size )
	if ( total <= 0 || size <= 0 ) then return 0 end
	return math.ceil( total / size )
end

local function ResultKeys( results )
	local keys = {}
	for key in pairs( results or {} ) do
		if ( tonumber( key ) ) then table.insert( keys, key ) end
	end
	table.sort( keys )
	return keys
end

local function StopLoading()
	if ( GModMenuStore.SaveLoading ) then GModMenuStore.SetSaveLoading( false ) end
end

local function GetFallbackIcon()
	if ( !fallbackIcon ) then fallbackIcon = GModMenuAssets.GetGamemodeIcon( "" ) end
	return fallbackIcon
end

local function SaveMeta( path )
	local f = file.Open( path, "rb", "GAME" )
	if ( !f ) then return "", 0 end

	local size = tonumber( f:Size() ) or 0
	f:Seek( 4 )
	local map = string.Trim( f:ReadLine() or "" )
	f:Close()

	return map, size
end

local function CreateImageMaterial( name )
	if ( AddonMaterial ) then return AddonMaterial( name ) end

	local path = string.gsub( name, "\\", "/" )
	if ( !string.find( path, "^%.%./" ) ) then path = "../" .. path end

	return GModMenuAssets.GetMaterial( path )
end

local function LocalIcon( path )
	local mat = GModMenuAssets.GetMaterial( path )
	if ( GModMenuAssets.IsMaterialReady( mat ) ) then return mat end

	mat = GModMenuAssets.GetMaterial( "../" .. path )
	if ( GModMenuAssets.IsMaterialReady( mat ) ) then return mat end

	return GetFallbackIcon()
end

local function RequestPreview( wsid, previewid )
	if ( icons[ wsid ] || requestedPreview[ wsid ] ) then return end
	requestedPreview[ wsid ] = true

	steamworks.Download( previewid, false, function( name )
		if ( !name ) then
			requestedPreview[ wsid ] = nil
			return
		end

		local mat = CreateImageMaterial( name )
		if ( !GModMenuAssets.IsMaterialReady( mat ) ) then
			requestedPreview[ wsid ] = nil
			return
		end

		GModMenuAssets.GetAspectRatio( mat )
		icons[ wsid ] = mat
		GModMenuEvents.Broadcast( "SaveIconChanged", wsid )
	end )
end

local function ApplyWorkshopInfo( wsid, info )
	local record = workshopInfo[ wsid ] or {}

	if ( info && info.error == nil ) then
		record.title = tostring( info.title or "" )
		record.description = tostring( info.description or "" )
		record.author = tostring( info.ownername or info.owner or "" )
		record.favorite = info.favorite && true || false

		local previewid = NormalizeId( info.previewid )
		if ( previewid != "" && previewid != "0" ) then RequestPreview( wsid, previewid ) end
	end

	workshopInfo[ wsid ] = record
end

local function RequestWorkshopInfo( wsid )
	if ( !wsid || wsid == "" || wsid == "0" || requestedInfo[ wsid ] ) then return end
	requestedInfo[ wsid ] = true

	steamworks.FileInfo( wsid, function( info )
		ApplyWorkshopInfo( wsid, info )
		BuildList()
	end )
end

local function ApplySaveRecord( save, wsid )
	local record = workshopInfo[ wsid ]
	if ( !record ) then return end
	if ( record.title && record.title != "" ) then save.title = record.title end
	if ( record.description && record.description != "" ) then save.description = record.description end
	if ( record.author && record.author != "" ) then save.author = record.author end
	save.favorite = record.favorite && true || false
end

local function WorkshopEntry( wsid )
	local record = workshopInfo[ wsid ] or {}
	local title = record.title && record.title != "" && record.title || wsid

	return {
		id = MakeKey( "workshop", wsid ),
		wsid = wsid,
		localFile = false,
		title = title,
		description = record.description or "",
		author = record.author or "",
		subscribed = subscribedIds[ wsid ] && true || false,
		favorite = record.favorite && true || false
	}
end

local function LoadLocal()
	local files = file.Find( "saves/*.gms", "MOD", "datedesc" ) or {}
	local list = {}

	for _, name in ipairs( files ) do
		local path = "saves/" .. name
		local base = name:StripExtension()
		local preview = "saves/" .. base .. ".jpg"
		local map, size = SaveMeta( path )

		table.insert( list, {
			id = MakeKey( "local", path ),
			wsid = "",
			localFile = true,
			title = base,
			file = path,
			preview = preview,
			description = language.GetPhrase( "saves.local_description" ),
			author = "",
			map = map,
			size = size,
			favorite = false,
			icon = LocalIcon( preview )
		} )
	end

	localSaves = list
end

local function LoadSubscribed()
	local list = {}
	subscribedIds = {}

	local getUserContent = engine.GetUserContent
	local content = getUserContent && getUserContent() or {}

	for _, entry in pairs( content ) do
		local tags = tostring( entry.tags or "" )
		if ( string.find( string.lower( tags ), TAG, 1, true ) ) then
			local wsid = NormalizeId( entry.wsid )
			if ( wsid != "" && wsid != "0" ) then
				subscribedIds[ wsid ] = true
				table.insert( list, {
					id = MakeKey( "ugc", wsid ),
					wsid = wsid,
					localFile = false,
					title = tostring( entry.title or wsid ),
					description = "",
					author = "",
					subscribed = true,
					favorite = false
				} )
				RequestWorkshopInfo( wsid )
			end
		end
	end

	subscribedSaves = list
end

BuildList = function()

	local category = GModMenuStore.SaveCategory
	local page = GModMenuStore.SavePage
	local size = GModMenuStore.SavePageSize
	local source
	local total
	local result = {}

	if ( category == "local" || category == "subscribed_ugc" ) then
		source = category == "local" && localSaves || subscribedSaves
		total = #source

		local first = ( page - 1 ) * size + 1
		local last = math.min( first + size - 1, total )
		for index = first, last do
			local save = source[ index ]
			if ( save && save.wsid != "" ) then ApplySaveRecord( save, save.wsid ) end
			table.insert( result, save )
		end

	else
		source = workshopLists[ ListKey( category, page, size ) ] or {}
		total = workshopTotals[ category ] or #source
		for _, save in ipairs( source ) do
			if ( save.wsid != "" ) then ApplySaveRecord( save, save.wsid ) end
			table.insert( result, save )
		end
	end

	GModMenuStore.SetSaves( result, total )

	local selected = GModMenuStore.SaveSelected
	if ( selected ) then
		local found = false
		for _, save in ipairs( result ) do
			if ( save.id == selected ) then found = true break end
		end
		if ( !found ) then GModMenuStore.SetSelectedSave( nil ) end
	end

end

local function FetchWorkshopCategory( category )

	local config = CATEGORY_INFO[ category ]
	if ( !config ) then
		StopLoading()
		BuildList()
		return
	end

	local page = GModMenuStore.SavePage
	local size = GModMenuStore.SavePageSize
	local key = ListKey( category, page, size )
	if ( workshopLists[ key ] ) then
		StopLoading()
		BuildList()
		return
	end

	if ( !steamworks.GetList || Browser.WorkshopDisabled() ) then
		StopLoading()
		workshopLists[ key ] = {}
		workshopTotals[ category ] = 0
		BuildList()
		return
	end

	GModMenuStore.SetSaveLoading( true )

	steamworks.GetList( config.type, { TAG }, ( page - 1 ) * size, size, 0, config.userid, function( data )
		local current = GModMenuStore.SaveCategory == category && GModMenuStore.SavePage == page && GModMenuStore.SavePageSize == size
		local results = data && data.results || data || {}
		local keys = ResultKeys( results )
		local list = {}

		for _, resultKey in ipairs( keys ) do
			local wsid = NormalizeId( results[ resultKey ] )
			if ( wsid != "" && wsid != "0" ) then
				table.insert( list, WorkshopEntry( wsid ) )
				RequestWorkshopInfo( wsid )
			end
		end

		workshopLists[ key ] = list
		workshopTotals[ category ] = tonumber( data && data.totalresults ) or #keys

		if ( current ) then
			StopLoading()
			BuildList()
		end
	end )

end

function Browser.Refresh()
	workshopLists = {}
	workshopTotals = {}
	LoadLocal()
	LoadSubscribed()
	FetchWorkshopCategory( GModMenuStore.SaveCategory )
	BuildList()
end

function Browser.Find( id )
	if ( !id ) then return end
	for _, save in ipairs( GModMenuStore.Saves ) do
		if ( save.id == id ) then return save end
	end
end

function Browser.GetVisibleSaves()
	return GModMenuStore.Saves
end

function Browser.GetPage()
	return GModMenuStore.SavePage
end

function Browser.GetTotalPages()
	return PageCount( GModMenuStore.SaveTotal, GModMenuStore.SavePageSize )
end

function Browser.SetPage( value )
	local page = math.max( 1, math.floor( tonumber( value ) or 1 ) )
	local totalPages = Browser.GetTotalPages()
	if ( totalPages > 0 ) then page = math.min( page, totalPages ) end
	if ( page == GModMenuStore.SavePage ) then return end

	GModMenuStore.SetSavePage( page )
	FetchWorkshopCategory( GModMenuStore.SaveCategory )
	BuildList()
end

function Browser.SetPageSize( value )
	local size = math.max( 1, math.floor( tonumber( value ) or 1 ) )
	if ( size == GModMenuStore.SavePageSize ) then return end

	GModMenuStore.SetSavePageSize( size )
	local totalPages = Browser.GetTotalPages()
	if ( totalPages > 0 && GModMenuStore.SavePage > totalPages ) then Browser.SetPage( totalPages ) end
	Browser.Refresh()
end

function Browser.GetIcon( id )
	local save = Browser.Find( id )
	if ( save && save.icon ) then return save.icon end

	local wsid = save && save.wsid || id
	return icons[ wsid ] or GetFallbackIcon()
end

function Browser.DrawPreview( mat, x, y, size )
	if ( !GModMenuAssets.IsMaterialReady( mat ) || size <= 0 ) then return end

	local aspect = GModMenuAssets.GetAspectRatio( mat ) or 1
	local u1, v1, u2, v2 = 0, 0, 1, 1
	if ( aspect > 1 ) then
		local crop = ( 1 - 1 / aspect ) / 2
		u1, u2 = crop, 1 - crop
	elseif ( aspect < 1 ) then
		local crop = ( 1 - aspect ) / 2
		v1, v2 = crop, 1 - crop
	end

	surface.SetDrawColor( 255, 255, 255, 255 )
	surface.SetMaterial( mat )
	surface.DrawTexturedRectUV( x, y, size, size, u1, v1, u2, v2 )
end

function Browser.SetCategory( value )
	if ( value == GModMenuStore.SaveCategory ) then return end
	GModMenuStore.SetSaveCategory( value )
	GModMenuStore.SetSelectedSave( nil )
	Browser.Refresh()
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

function Browser.Load( id )
	local save = Browser.Find( id )
	if ( !save || ( !save.localFile && Browser.WorkshopDisabled() ) ) then return false end

	if ( save.localFile ) then
		RequestLoad( save.file, save.map )
		return true
	end

	local wsid = save.wsid
	if ( wsid == "" || wsid == "0" ) then return false end

	steamworks.DownloadUGC( wsid, function( name )
		if ( !name ) then return end
		local map = string.StartsWith( name, "content/4000" ) && "" || SaveMeta( name )
		RequestLoad( name, map )
	end )

	return true
end

function Browser.DeleteLocal( id )
	local save = Browser.Find( id )
	if ( !save || !save.localFile ) then return false end

	file.Delete( save.file, "MOD" )
	file.Delete( save.preview, "MOD" )
	Browser.Refresh()
	local totalPages = Browser.GetTotalPages()
	if ( totalPages > 0 && GModMenuStore.SavePage > totalPages ) then Browser.SetPage( totalPages ) end
	return true
end

function Browser.PublishLocal( id )
	local save = Browser.Find( id )
	if ( !save || !save.localFile ) then return false end

	RunConsoleCommand( "save_publish", save.file, save.preview )
	return true
end

function Browser.SetSubscribed( id, value )
	local save = Browser.Find( id )
	if ( !save || save.localFile || Browser.WorkshopDisabled() ) then return false end

	local wsid = save.wsid
	if ( wsid == "" || wsid == "0" ) then return false end

	if ( value ) then steamworks.Subscribe( wsid ) else steamworks.Unsubscribe( wsid ) end

	if ( value ) then subscribedIds[ wsid ] = true else subscribedIds[ wsid ] = nil end

	local function ApplySubscription( list )
		for _, save in ipairs( list ) do
			if ( save.wsid == wsid ) then save.subscribed = value && true || false end
		end
	end

	ApplySubscription( localSaves )
	ApplySubscription( subscribedSaves )
	for _, list in pairs( workshopLists ) do ApplySubscription( list ) end

	return true
end

function Browser.OpenWorkshop( id )
	local save = Browser.Find( id )
	if ( !save || save.localFile ) then return false end

	steamworks.ViewFile( save.wsid )
	return true
end

function Browser.WorkshopDisabled()
	local _, noworkshop = GetAddonStatus()
	return noworkshop && true || false
end

hook.Add( "PostGameSaved", "GModMenuSavesRefresh", function()
	Browser.Refresh()
end )

GModMenuSavesBrowser = Browser
