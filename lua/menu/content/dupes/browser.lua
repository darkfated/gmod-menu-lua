local Browser = {}

local TAG = "dupe"

local CATEGORY_INFO = {
	trending = { type = "trending", userid = "0" },
	popular = { type = "popular", userid = "0" },
	latest = { type = "latest", userid = "0" },
	favorite = { type = "favorite", userid = "0" },
	mine = { type = "mine", userid = "1" },
	followed = { type = "followed", userid = "0" },
	friends = { type = "friends", userid = "0" }
}

local localDupes = {}
local subscribedDupes = {}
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
	if ( GModMenuStore.DupeLoading ) then GModMenuStore.SetDupeLoading( false ) end
end

local function GetFallbackIcon()
	if ( !fallbackIcon ) then fallbackIcon = GModMenuAssets.GetGamemodeIcon( "" ) end
	return fallbackIcon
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
		GModMenuEvents.Broadcast( "DupeIconChanged", wsid )
	end )
end

local function ApplyWorkshopInfo( wsid, info )
	local record = workshopInfo[ wsid ] or {}
	record.wsid = wsid

	if ( info && info.error == nil ) then
		record.title = tostring( info.title or "" )
		record.description = tostring( info.description or "" )
		record.author = tostring( info.ownername or info.owner or "" )
		record.tags = tostring( info.tags or "" )
		record.updated = tonumber( info.timeupdated or info.time_updated or 0 ) or 0
		record.up = tonumber( info.up or 0 ) or 0
		record.down = tonumber( info.down or 0 ) or 0
		record.blocked = info.blocked && true || false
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

local function ApplyDupeRecord( dupe, wsid )
	local record = workshopInfo[ wsid ]
	if ( !record ) then return end
	if ( record.title && record.title != "" ) then dupe.title = record.title end
	if ( record.description && record.description != "" ) then dupe.description = record.description end
	if ( record.author && record.author != "" ) then dupe.author = record.author end
	if ( record.tags && record.tags != "" ) then dupe.tags = record.tags end
	if ( ( tonumber( record.updated ) or 0 ) > 0 ) then dupe.updated = tonumber( record.updated ) end
	dupe.blocked = record.blocked && true || false
	dupe.favorite = record.favorite && true || false
end

local function WorkshopEntry( wsid )
	local record = workshopInfo[ wsid ] or {}
	local title = record.title && record.title != "" && record.title || wsid

	return {
		id = MakeKey( "workshop", wsid ),
		wsid = wsid,
		source = "workshop",
		localFile = false,
		title = title,
		file = "",
		preview = "",
		description = record.description or "",
		tags = record.tags or "",
		author = record.author or "",
		updated = record.updated or 0,
		added = 0,
		blocked = record.blocked && true || false,
		subscribed = subscribedIds[ wsid ] && true || false,
		favorite = record.favorite && true || false,
		up = record.up or 0,
		down = record.down or 0
	}
end

local function LoadLocal()
	local files = file.Find( "dupes/*.dupe", "MOD", "datedesc" ) or {}
	local list = {}

	for index, name in ipairs( files ) do
		local path = "dupes/" .. name
		local base = name:StripExtension()
		local preview = "dupes/" .. base .. ".jpg"

		table.insert( list, {
			id = MakeKey( "local", path ),
			wsid = "",
			source = "local",
			localFile = true,
			title = base,
			file = path,
			preview = preview,
			description = language.GetPhrase( "dupes.local_description" ),
			tags = "",
			author = "",
			updated = 0,
			added = index,
			blocked = false,
			subscribed = false,
			favorite = false,
			up = 0,
			down = 0,
			icon = LocalIcon( preview )
		} )
	end

	localDupes = list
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
					source = "ugc",
					localFile = false,
					title = tostring( entry.title or wsid ),
					file = tostring( entry.file or "" ),
					preview = "",
					description = "",
					tags = tags,
					author = "",
					updated = tonumber( entry.updated or 0 ) or 0,
					added = tonumber( entry.timeadded or 0 ) or 0,
					blocked = false,
					subscribed = true,
					favorite = false,
					up = 0,
					down = 0
				} )
				RequestWorkshopInfo( wsid )
			end
		end
	end

	subscribedDupes = list
end

BuildList = function()

	local category = GModMenuStore.DupeCategory
	local page = GModMenuStore.DupePage
	local size = GModMenuStore.DupePageSize
	local source
	local total
	local result = {}

	if ( category == "local" || category == "subscribed_ugc" ) then
		source = category == "local" && localDupes || subscribedDupes
		total = #source

		local first = ( page - 1 ) * size + 1
		local last = math.min( first + size - 1, total )
		for index = first, last do
			local dupe = source[ index ]
			if ( dupe && dupe.wsid != "" ) then ApplyDupeRecord( dupe, dupe.wsid ) end
			table.insert( result, dupe )
		end

	else
		source = workshopLists[ ListKey( category, page, size ) ] or {}
		total = workshopTotals[ category ] or #source
		for _, dupe in ipairs( source ) do
			if ( dupe.wsid != "" ) then ApplyDupeRecord( dupe, dupe.wsid ) end
			table.insert( result, dupe )
		end
	end

	GModMenuStore.SetDupes( result, total )

	local selected = GModMenuStore.DupeSelected
	if ( selected ) then
		local found = false
		for _, dupe in ipairs( result ) do
			if ( dupe.id == selected ) then found = true break end
		end
		if ( !found ) then GModMenuStore.SetSelectedDupe( nil ) end
	end

end

local function FetchWorkshopCategory( category )

	local config = CATEGORY_INFO[ category ]
	if ( !config ) then
		StopLoading()
		BuildList()
		return
	end

	local page = GModMenuStore.DupePage
	local size = GModMenuStore.DupePageSize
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

	GModMenuStore.SetDupeLoading( true )

	steamworks.GetList( config.type, { TAG }, ( page - 1 ) * size, size, 0, config.userid, function( data )
		local current = GModMenuStore.DupeCategory == category && GModMenuStore.DupePage == page && GModMenuStore.DupePageSize == size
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
	FetchWorkshopCategory( GModMenuStore.DupeCategory )
	BuildList()
end

function Browser.Find( id )
	if ( !id ) then return end
	for _, dupe in ipairs( GModMenuStore.Dupes ) do
		if ( dupe.id == id ) then return dupe end
	end
end

function Browser.GetVisibleDupes()
	return GModMenuStore.Dupes
end

function Browser.GetPage()
	return GModMenuStore.DupePage
end

function Browser.GetTotalPages()
	return PageCount( GModMenuStore.DupeTotal, GModMenuStore.DupePageSize )
end

function Browser.SetPage( value )
	local page = math.max( 1, math.floor( tonumber( value ) or 1 ) )
	local totalPages = Browser.GetTotalPages()
	if ( totalPages > 0 ) then page = math.min( page, totalPages ) end
	if ( page == GModMenuStore.DupePage ) then return end

	GModMenuStore.SetDupePage( page )
	FetchWorkshopCategory( GModMenuStore.DupeCategory )
	BuildList()
end

function Browser.SetPageSize( value )
	local size = math.max( 1, math.floor( tonumber( value ) or 1 ) )
	if ( size == GModMenuStore.DupePageSize ) then return end

	GModMenuStore.SetDupePageSize( size )
	local totalPages = Browser.GetTotalPages()
	if ( totalPages > 0 && GModMenuStore.DupePage > totalPages ) then Browser.SetPage( totalPages ) end
	Browser.Refresh()
end

function Browser.GetIcon( id )
	local dupe = Browser.Find( id )
	if ( dupe && dupe.icon ) then return dupe.icon end

	local wsid = dupe && dupe.wsid || id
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
	if ( value == GModMenuStore.DupeCategory ) then return end
	GModMenuStore.SetDupeCategory( value )
	GModMenuStore.SetSelectedDupe( nil )
	Browser.Refresh()
end

function Browser.Deploy( id )
	local dupe = Browser.Find( id )
	if ( !dupe || !IsInGame() ) then return false end
	if ( !dupe.localFile && Browser.WorkshopDisabled() ) then return false end

	if ( dupe.localFile ) then
		RunConsoleCommand( "dupe_arm", dupe.file )
		return true
	end

	local wsid = dupe.wsid
	if ( wsid == "" || wsid == "0" ) then return false end

	local allowed = hook.Run( "CanArmDupe", LocalPlayer() )
	if ( allowed == false ) then return false end

	steamworks.DownloadUGC( wsid, function( name )
		if ( name ) then RunConsoleCommand( "dupe_arm", name ) end
	end )

	return true
end

function Browser.DeleteLocal( id )
	local dupe = Browser.Find( id )
	if ( !dupe || !dupe.localFile ) then return false end

	file.Delete( dupe.file, "MOD" )
	file.Delete( dupe.preview, "MOD" )
	Browser.Refresh()
	local totalPages = Browser.GetTotalPages()
	if ( totalPages > 0 && GModMenuStore.DupePage > totalPages ) then Browser.SetPage( totalPages ) end
	return true
end

function Browser.PublishLocal( id )
	local dupe = Browser.Find( id )
	if ( !dupe || !dupe.localFile ) then return false end

	RunConsoleCommand( "dupe_publish", dupe.file, dupe.preview )
	return true
end

function Browser.SetSubscribed( id, value )
	local dupe = Browser.Find( id )
	if ( !dupe || dupe.localFile || Browser.WorkshopDisabled() ) then return false end

	local wsid = dupe.wsid
	if ( wsid == "" || wsid == "0" ) then return false end

	if ( value ) then steamworks.Subscribe( wsid ) else steamworks.Unsubscribe( wsid ) end

	if ( value ) then subscribedIds[ wsid ] = true else subscribedIds[ wsid ] = nil end

	local function ApplySubscription( list )
		for _, dupe in ipairs( list ) do
			if ( dupe.wsid == wsid ) then dupe.subscribed = value && true || false end
		end
	end

	ApplySubscription( localDupes )
	ApplySubscription( subscribedDupes )
	for _, list in pairs( workshopLists ) do ApplySubscription( list ) end

	return true
end

function Browser.SetFavorite( id, value )
	local dupe = Browser.Find( id )
	if ( !dupe || dupe.localFile || Browser.WorkshopDisabled() ) then return false end

	local wsid = dupe.wsid
	if ( wsid == "" || wsid == "0" ) then return false end

	steamworks.SetFavorite( wsid, value && true || false )
	local record = workshopInfo[ wsid ] or {}
	record.favorite = value && true || false
	workshopInfo[ wsid ] = record
	BuildList()
	return true
end

function Browser.OpenWorkshop( id )
	local dupe = Browser.Find( id )
	if ( !dupe || dupe.localFile ) then return false end

	steamworks.ViewFile( dupe.wsid )
	return true
end

function Browser.WorkshopDisabled()
	local _, noworkshop = GetAddonStatus()
	return noworkshop && true || false
end

GModMenuDupesBrowser = Browser
