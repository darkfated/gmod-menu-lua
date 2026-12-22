
local MAX_CACHED_PAGES = 4
local CATEGORY_INFO = {
	trending = { type = "trending", userid = "0" },
	popular = { type = "popular", userid = "0" },
	latest = { type = "latest", userid = "0" },
	favorite = { type = "favorite", userid = "0" },
	mine = { type = "mine", userid = "1" },
	followed = { type = "followed", userid = "0" },
	friends = { type = "friends", userid = "0" }
}

local function CreateBrowser( config )

	local State = config.state
	local Browser = { State = State }

	local localItems = {}
	local subscribedItems = {}
	local workshopLists = {}
	local pageOrder = {}
	local pendingList
	local workshopTotals = {}
	local workshopInfo = {}
	local subscribedIds = {}
	local icons = {}
	local requestedInfo = {}
	local iconState = {}
	local iconWanted = {}
	local previewQueue = {}
	local activePreviewLoads = 0
	local buildTimer = "GModMenuWorkshopBuild_" .. State.EventPrefix

	local BuildList

	local function NormalizeId( value )

		return tostring( value or "" )

	end

	local function MakeKey( source, id )

		return source .. ":" .. id

	end

	local function ListKey( category, tag, page, size )

		return category .. ":" .. ( tag or "" ) .. ":" .. page .. ":" .. size

	end

	local function PageCount( total, size )

		if ( total <= 0 || size <= 0 ) then return 0 end
		return math.ceil( total / size )

	end

	local function ResultKeys( results )

		local keys = {}
		for key in pairs( results ) do
			if ( tonumber( key ) ) then table.insert( keys, key ) end
		end
		table.sort( keys )
		return keys

	end

	local function StopLoading()

		if ( State.Loading ) then State.SetLoading( false ) end

	end

	local function QueueBuildList()

		if ( !timer.Exists( buildTimer ) ) then timer.Create( buildTimer, 0.1, 1, BuildList ) end

	end

	local function CachePage( key, items )

		table.RemoveByValue( pageOrder, key )
		table.insert( pageOrder, key )
		workshopLists[ key ] = items
		if ( #pageOrder <= MAX_CACHED_PAGES ) then return end

		workshopLists[ table.remove( pageOrder, 1 ) ] = nil
		local keep = {}
		for _, list in pairs( workshopLists ) do
			for _, item in ipairs( list ) do keep[ item.wsid ] = true end
		end

		for wsid in pairs( requestedInfo ) do
			if ( keep[ wsid ] ) then continue end
			requestedInfo[ wsid ] = nil
			workshopInfo[ wsid ] = nil
			icons[ wsid ] = nil
			iconState[ wsid ] = nil
			iconWanted[ wsid ] = nil
		end
		for i = #previewQueue, 1, -1 do
			if ( !keep[ previewQueue[ i ].wsid ] ) then table.remove( previewQueue, i ) end
		end

	end

	local PumpPreviewQueue

	local function FinishPreviewLoad( request, state )

		if ( requestedInfo[ request.wsid ] == request.token ) then iconState[ request.wsid ] = state end
		activePreviewLoads = math.max( 0, activePreviewLoads - 1 )
		PumpPreviewQueue()

	end

	PumpPreviewQueue = function()

		while ( activePreviewLoads < 2 && #previewQueue > 0 ) do
			local request = table.remove( previewQueue, 1 )
			local wsid = request.wsid
			if ( requestedInfo[ wsid ] != request.token ) then continue end

			if ( icons[ wsid ] ) then
				iconState[ wsid ] = "ready"
				continue
			end

			activePreviewLoads = activePreviewLoads + 1
			iconState[ wsid ] = "loading"

			steamworks.Download( request.previewid, false, function( name )

				if ( requestedInfo[ wsid ] != request.token || !name ) then
					FinishPreviewLoad( request, "failed" )
					return
				end

				local mat = GModMenu.Assets.CreateImageMaterial( name )
				if ( !GModMenu.Assets.IsMaterialReady( mat ) ) then
					FinishPreviewLoad( request, "failed" )
					return
				end

				icons[ wsid ] = mat
				GModMenu.Events.Broadcast( State.EventPrefix .. "IconChanged", wsid )
				FinishPreviewLoad( request, "ready" )

			end )
		end

	end

	local function RequestPreview( wsid, previewid )

		if ( icons[ wsid ] ) then return end

		local state = iconState[ wsid ]
		if ( state == "loading" || state == "queued" || state == "ready" || state == "failed" ) then return end

		iconState[ wsid ] = "queued"
		table.insert( previewQueue, { wsid = wsid, previewid = previewid, token = requestedInfo[ wsid ] } )
		PumpPreviewQueue()

	end

	function Browser.EnsureIcon( id )

		local item = Browser.Find( id )
		local wsid = item && item.wsid || NormalizeId( id )
		if ( !wsid || wsid == "" || wsid == "0" ) then return end
		if ( icons[ wsid ] ) then return end

		iconWanted[ wsid ] = true

		local record = workshopInfo[ wsid ]
		local previewid = record && record.previewid
		if ( !previewid || previewid == "" || previewid == "0" ) then return end

		RequestPreview( wsid, previewid )

	end

	local function RequestUserInfo( wsid, token )

		steamworks.FileUserInfo( wsid, function( info )

			if ( requestedInfo[ wsid ] != token || !info || info.error != nil ) then return end

			local record = workshopInfo[ wsid ] or {}
			if ( info.favorite != nil ) then record.favorite = info.favorite == true end
			if ( info.voted_up == true ) then record.vote = true
			elseif ( info.voted_down == true ) then record.vote = false end
			workshopInfo[ wsid ] = record
			QueueBuildList()

		end )

	end

	local function ApplyWorkshopInfo( wsid, info )

		local record = workshopInfo[ wsid ] or {}

		if ( info && info.error == nil ) then
			record.title = tostring( info.title or "" )
			record.description = tostring( info.description or "" )
			record.author = tostring( info.ownername or info.owner or "" )
			record.favorite = info.favorite == true
			record.up = tonumber( info.up or info.upvotes or info.votesup or record.up ) or 0
			record.down = tonumber( info.down or info.downvotes or info.votesdown or record.down ) or 0
			record.score = record.up - record.down
			if ( info.voted_up == true ) then record.vote = true
			elseif ( info.voted_down == true ) then record.vote = false
			elseif ( info.vote != nil ) then record.vote = info.vote end

			if ( config.ReadWorkshopInfo ) then config.ReadWorkshopInfo( record, info ) end

			local previewid = NormalizeId( info.previewid )
			if ( previewid != "" && previewid != "0" ) then
				record.previewid = previewid
				if ( iconWanted[ wsid ] ) then RequestPreview( wsid, previewid ) end
			end
		end

		workshopInfo[ wsid ] = record

	end

	local function RequestWorkshopInfo( wsid )

		if ( !wsid || wsid == "" || wsid == "0" || requestedInfo[ wsid ] ) then return end
		local token = {}
		requestedInfo[ wsid ] = token

		steamworks.FileInfo( wsid, function( info )

			if ( requestedInfo[ wsid ] != token ) then return end
			ApplyWorkshopInfo( wsid, info )
			if ( info && info.error == nil ) then RequestUserInfo( wsid, token ) end
			QueueBuildList()

		end )

	end

	local function ApplyRecord( item, wsid )

		local record = workshopInfo[ wsid ]
		if ( !record ) then return end
		if ( record.title && record.title != "" ) then item.title = record.title end
		if ( record.description && record.description != "" ) then item.description = record.description end
		if ( record.author && record.author != "" ) then item.author = record.author end
		item.favorite = record.favorite == true
		item.score = tonumber( record.score ) or 0
		item.up = tonumber( record.up ) or 0
		item.down = tonumber( record.down ) or 0
		item.vote = record.vote

		if ( config.ReadRecord ) then config.ReadRecord( item, record ) end

	end

	local function WorkshopEntry( wsid )

		local record = workshopInfo[ wsid ] or {}
		local title = record.title
		if ( !title || title == "" ) then title = wsid end

		local entry = {
			id = MakeKey( "workshop", wsid ),
			wsid = wsid,
			localFile = false,
			title = title,
			description = record.description or "",
			author = record.author or "",
			subscribed = subscribedIds[ wsid ] == true,
			favorite = record.favorite == true,
			score = tonumber( record.score ) or 0,
			up = tonumber( record.up ) or 0,
			down = tonumber( record.down ) or 0,
			vote = record.vote
		}

		if ( config.DecorateWorkshopEntry ) then config.DecorateWorkshopEntry( entry, record ) end
		return entry

	end

	local function LoadLocal()

		local items = config.workshop:FetchLocal().results

		for index, entry in ipairs( items ) do
			entry.id = MakeKey( "local", entry.file )
			entry.wsid = ""
			entry.localFile = true
			entry.title = entry.name
			entry.author = ""
			entry.favorite = false

			if ( config.DecorateLocalEntry ) then config.DecorateLocalEntry( entry, entry.file, index ) end
		end

		localItems = items

	end

	local function LoadSubscribed()

		local items = {}
		subscribedIds = {}

		for _, content in pairs( engine.GetUserContent() or {} ) do
			local tags = tostring( content.tags or "" )

			if ( string.find( string.lower( tags ), config.tag, 1, true ) ) then
				local wsid = NormalizeId( content.wsid )

				if ( wsid != "" && wsid != "0" ) then
					subscribedIds[ wsid ] = true

					local entry = {
						id = MakeKey( "ugc", wsid ),
						wsid = wsid,
						localFile = false,
						title = tostring( content.title or wsid ),
						description = "",
						author = "",
						subscribed = true,
						favorite = false
					}

					if ( config.DecorateSubscribedEntry ) then config.DecorateSubscribedEntry( entry, content, tags ) end
					table.insert( items, entry )
				end
			end
		end

		subscribedItems = items

	end

	BuildList = function()

		local category = State.Category
		local tag = State.Tag
		local page = State.Page
		local size = State.PageSize
		local source
		local total
		local items = {}

		if ( category == "local" || category == "subscribed_ugc" ) then
			source = category == "local" && localItems || subscribedItems
			if ( tag != "" && category == "subscribed_ugc" ) then
				local filtered = {}
				local needle = string.lower( tag )
				for _, item in ipairs( source ) do
					local tags = string.lower( tostring( item.tags or "" ) )
					if ( tags != "" && string.find( tags, needle, 1, true ) ) then
						table.insert( filtered, item )
					end
				end
				source = filtered
			end
			total = #source

			local first = ( page - 1 ) * size + 1
			local last = math.min( first + size - 1, total )
			for index = first, last do
				local item = source[ index ]
				if ( item.wsid != "" ) then
					RequestWorkshopInfo( item.wsid )
					ApplyRecord( item, item.wsid )
				end
				table.insert( items, item )
			end
			if ( category == "subscribed_ugc" ) then CachePage( ListKey( category, tag, page, size ), items ) end
		else
			source = workshopLists[ ListKey( category, tag, page, size ) ] or {}
			total = workshopTotals[ ListKey( category, tag, "", "" ) ] or #source
			for _, item in ipairs( source ) do
				if ( item.wsid != "" ) then ApplyRecord( item, item.wsid ) end
				table.insert( items, item )
			end
		end

		State.SetList( items, total )

		local selected = State.Selected
		if ( selected ) then
			local found = false
			for _, item in ipairs( items ) do
				if ( item.id == selected ) then
					found = true
					break
				end
			end
			if ( !found ) then State.SetSelected( nil ) end
		end

	end

	local function FetchWorkshopCategory( category )

		local info = CATEGORY_INFO[ category ]
		if ( !info ) then
			pendingList = nil
			StopLoading()
			return
		end

		local tag = State.Tag
		local page = State.Page
		local size = State.PageSize
		local key = ListKey( category, tag, page, size )
		local totalKey = ListKey( category, tag, "", "" )
		if ( pendingList && pendingList.key == key ) then return end
		pendingList = nil
		if ( workshopLists[ key ] ) then
			CachePage( key, workshopLists[ key ] )
			StopLoading()
			return
		end

		if ( !steamworks.GetList || Browser.WorkshopDisabled() ) then
			StopLoading()
			workshopTotals[ totalKey ] = 0
			return
		end

		local request = { key = key }
		pendingList = request
		if ( !State.Loading ) then State.SetLoading( true ) end
		if ( pendingList != request ) then return end

		local tags = { config.tag }
		if ( tag != "" ) then table.insert( tags, tag ) end

		steamworks.GetList( info.type, tags, ( page - 1 ) * size, size, 0, info.userid, function( data )

			if ( pendingList != request ) then return end
			pendingList = nil
			local results = data && data.results || data || {}
			local keys = ResultKeys( results )
			local items = {}

			for _, resultKey in ipairs( keys ) do
				local wsid = NormalizeId( results[ resultKey ] )
				if ( wsid != "" && wsid != "0" ) then
					table.insert( items, WorkshopEntry( wsid ) )
					RequestWorkshopInfo( wsid )
				end
			end

			CachePage( key, items )
			workshopTotals[ totalKey ] = tonumber( data && data.totalresults ) or #keys

			StopLoading()
			BuildList()

		end )

	end

	local function ClearCache()

		timer.Remove( buildTimer )
		pendingList = nil
		pageOrder = {}
		workshopLists = {}
		workshopTotals = {}
		workshopInfo = {}
		requestedInfo = {}
		icons = {}
		iconState = {}
		iconWanted = {}
		previewQueue = {}
		localItems = {}
		subscribedItems = {}
		subscribedIds = {}

	end

	function Browser.Close()

		ClearCache()
		StopLoading()
		State.SetList( {}, 0 )

	end

	function Browser.Refresh()

		ClearCache()
		if ( State.Category == "local" ) then LoadLocal() else LoadSubscribed() end
		FetchWorkshopCategory( State.Category )
		BuildList()

	end

	function Browser.Find( id )

		if ( !id ) then return end
		for _, item in ipairs( State.List ) do
			if ( item.id == id ) then return item end
		end

	end

	function Browser.GetVisible()

		return State.List

	end

	function Browser.GetPage()

		return State.Page

	end

	function Browser.GetTotalPages()

		return PageCount( State.Total, State.PageSize )

	end

	function Browser.SetPage( value )

		local page = math.max( 1, math.floor( tonumber( value ) or 1 ) )
		local totalPages = Browser.GetTotalPages()
		if ( totalPages > 0 ) then page = math.min( page, totalPages ) end
		if ( page == State.Page ) then return end

		State.SetPage( page )
		FetchWorkshopCategory( State.Category )
		BuildList()

	end

	function Browser.SetPageSize( value )

		local size = math.max( 1, math.floor( tonumber( value ) or 1 ) )
		if ( size == State.PageSize ) then return end

		State.SetPageSize( size )
		local totalPages = Browser.GetTotalPages()
		if ( totalPages > 0 && State.Page > totalPages ) then
			State.SetPage( totalPages )
		end

		FetchWorkshopCategory( State.Category )
		BuildList()

	end

	function Browser.GetIcon( id )

		local item = Browser.Find( id )
		if ( item && item.localFile ) then return GModMenu.Assets.GetLocalImage( item.preview ) end

		local wsid = item && item.wsid || id
		return icons[ wsid ] or GModMenu.Assets.GetFallbackIcon()

	end

	function Browser.SetCategory( category, tag )

		if ( category == State.Category && ( tag or "" ) == State.Tag ) then return end
		State.SetCategory( category, tag )
		State.SetSelected( nil )
		Browser.Refresh()

	end

	function Browser.DeleteLocal( id )

		local item = Browser.Find( id )
		if ( !item || !item.localFile ) then return false end

		file.Delete( item.file, "MOD" )
		file.Delete( item.preview, "MOD" )
		Browser.Refresh()

		local totalPages = Browser.GetTotalPages()
		if ( totalPages > 0 && State.Page > totalPages ) then Browser.SetPage( totalPages ) end
		return true

	end

	function Browser.PublishLocal( id )

		local item = Browser.Find( id )
		if ( !item || !item.localFile ) then return false end

		RunConsoleCommand( config.publishCommand, item.file, item.preview )
		return true

	end

	function Browser.SetSubscribed( id, value )

		local item = Browser.Find( id )
		if ( !item || item.localFile || Browser.WorkshopDisabled() ) then return false end

		local wsid = item.wsid
		if ( wsid == "" || wsid == "0" ) then return false end

		if ( value ) then steamworks.Subscribe( wsid ) else steamworks.Unsubscribe( wsid ) end
		if ( value ) then subscribedIds[ wsid ] = true else subscribedIds[ wsid ] = nil end

		local function ApplySubscription( list )

			for _, entry in ipairs( list ) do
				if ( entry.wsid == wsid ) then entry.subscribed = value == true end
			end

		end

		ApplySubscription( localItems )
		ApplySubscription( subscribedItems )
		for _, list in pairs( workshopLists ) do ApplySubscription( list ) end

		return true

	end

	function Browser.SetFavorite( id, value )

		local item = Browser.Find( id )
		if ( !item || item.localFile || Browser.WorkshopDisabled() ) then return false end

		local wsid = item.wsid
		if ( wsid == "" || wsid == "0" ) then return false end

		steamworks.SetFavorite( wsid, value == true )
		local record = workshopInfo[ wsid ] or {}
		record.favorite = value == true
		workshopInfo[ wsid ] = record
		BuildList()
		return true

	end

	function Browser.SetVote( id, value )

		local item = Browser.Find( id )
		if ( !item || item.localFile || Browser.WorkshopDisabled() ) then return false end

		local wsid = item.wsid
		if ( wsid == "" || wsid == "0" ) then return false end

		local vote = value == true
		local record = workshopInfo[ wsid ] or {}
		local up = math.max( 0, tonumber( record.up ) or 0 )
		local down = math.max( 0, tonumber( record.down ) or 0 )
		local old = record.vote
		if ( old == vote ) then return false end

		if ( old == true ) then up = math.max( 0, up - 1 ) elseif ( old == false ) then down = math.max( 0, down - 1 ) end
		if ( vote ) then up = up + 1 else down = down + 1 end

		record.vote = vote
		record.up = up
		record.down = down
		record.score = up - down
		workshopInfo[ wsid ] = record

		steamworks.Vote( wsid, vote )
		BuildList()
		return true

	end

	function Browser.OpenWorkshop( id )

		local item = Browser.Find( id )
		if ( !item || item.localFile ) then return false end

		steamworks.ViewFile( item.wsid )
		return true

	end

	function Browser.WorkshopDisabled()

		local _, noworkshop = GetAddonStatus()
		return noworkshop == true

	end

	Browser[ config.actionName ] = function( id )

		return config.Activate( Browser, id )

	end

	return Browser

end

GModMenu.CreateWorkshopBrowser = CreateBrowser
