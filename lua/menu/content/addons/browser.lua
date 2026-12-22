
local Addons = GModMenu.Store.Addons

local Browser = { State = Addons }

Browser.Pending = {}

local iconMaterials = {}
local addonInfo = {}
local iconState = {}
local userState = {}
local iconQueue = {}
local activeIconLoads = 0
local refreshQueued = false

local function Normalize( entry, source, index )

	local raw = tostring( entry.wsid or "0" )
	local localFile = raw == "0" || raw == ""
	local wsid = localFile && tostring( -index ) || raw
	local added = tonumber( entry.timeadded ) or 0
	if ( added == 0 ) then added = os.time() end

	return {
		id = source .. ":" .. wsid,
		wsid = wsid,
		source = source,
		localFile = localFile,
		title = tostring( entry.title or entry.file or "Unnamed Addon" ),
		file = tostring( entry.file or "" ),
		tags = tostring( entry.tags or "" ),
		description = "",
		author = "",
		size = tonumber( entry.size ) or 0,
		added = added,
		updated = tonumber( entry.updated ) or 0,
		mounted = steamworks.ShouldMountAddon( wsid ) == true
	}

end

local function ApplyAddonInfo( addon )

	local info = addonInfo[ addon.wsid ]
	if ( !info ) then return end
	if ( info.title && info.title != "" ) then addon.title = info.title end
	if ( info.description && info.description != "" ) then addon.description = info.description end
	if ( info.author && info.author != "" ) then addon.author = info.author end
	addon.score = tonumber( info.score ) or addon.score or 0
	addon.up = tonumber( info.up ) or addon.up or 0
	addon.down = tonumber( info.down ) or addon.down or 0
	if ( info.vote != nil ) then addon.vote = info.vote end

end

function Browser.GetIcon( id )

	return iconMaterials[ id ] or GModMenu.Assets.GetFallbackIcon()

end

local function QueueAddonsRefresh()

	if ( refreshQueued || GModMenu.Pages.GetActiveName() != "addons" ) then return end
	refreshQueued = true

	timer.Create( "GModMenuAddonsRefresh", 0.15, 1, function()

		refreshQueued = false
		GModMenu.Events.Broadcast( "AddonsChanged", Addons.List )

	end )

end

local function RequestUserInfo( wsid, addonId )

	if ( !wsid || wsid == "" || wsid == "0" || userState[ wsid ] ) then return end
	local token = {}
	userState[ wsid ] = token

	steamworks.FileUserInfo( wsid, function( info )

		if ( userState[ wsid ] != token || !info || info.error != nil ) then return end

		local data = addonInfo[ wsid ] or {}
		if ( info.voted_up == true ) then data.vote = true
		elseif ( info.voted_down == true ) then data.vote = false end
		addonInfo[ wsid ] = data

		local current = Browser.Find( addonId )
		if ( current ) then
			ApplyAddonInfo( current )
			QueueAddonsRefresh()
		end

	end )

end

local PumpIconQueue

local function FinishIconLoad( addonId, token, state )

	if ( iconState[ addonId ] == token ) then iconState[ addonId ] = state end
	activeIconLoads = math.max( 0, activeIconLoads - 1 )
	PumpIconQueue()

end

PumpIconQueue = function()

	while ( activeIconLoads < 2 && #iconQueue > 0 ) do
		local addonId = table.remove( iconQueue, 1 )
		local addon = Browser.Find( addonId )

		if ( !addon || addon.localFile || iconMaterials[ addonId ] ) then
			iconState[ addonId ] = iconMaterials[ addonId ] && "ready" || nil
			continue
		end

		local wsid = addon.wsid
		if ( !wsid || wsid == "" || wsid == "0" || string.sub( wsid, 1, 1 ) == "-" ) then
			iconState[ addonId ] = "failed"
			continue
		end

		activeIconLoads = activeIconLoads + 1
		local token = {}
		iconState[ addonId ] = token

		steamworks.FileInfo( wsid, function( result )

			if ( iconState[ addonId ] != token || !result || result.error != nil ) then
				FinishIconLoad( addonId, token, "failed" )
				return
			end

			local data = addonInfo[ wsid ] or {}
			data.title = tostring( result.title or "" )
			data.description = tostring( result.description or "" )
			data.author = tostring( result.ownername or result.owner or "" )
			data.up = tonumber( result.up or result.upvotes or result.votesup or data.up ) or 0
			data.down = tonumber( result.down or result.downvotes or result.votesdown or data.down ) or 0
			data.score = data.up - data.down
			addonInfo[ wsid ] = data
			RequestUserInfo( wsid, addonId )

			local current = Browser.Find( addonId )
			if ( current ) then
				ApplyAddonInfo( current )
				QueueAddonsRefresh()
			end

			local previewid = tostring( result.previewid or "" )
			if ( previewid == "" || previewid == "0" ) then
				FinishIconLoad( addonId, token, "failed" )
				return
			end

			steamworks.Download( previewid, false, function( name )

				if ( iconState[ addonId ] != token || !name ) then
					FinishIconLoad( addonId, token, "failed" )
					return
				end

				local mat = GModMenu.Assets.CreateImageMaterial( name )
				if ( !GModMenu.Assets.IsMaterialReady( mat ) ) then
					FinishIconLoad( addonId, token, "failed" )
					return
				end

				iconMaterials[ addonId ] = mat
				GModMenu.Events.Broadcast( "AddonIconChanged", addonId )
				FinishIconLoad( addonId, token, "ready" )

			end )

		end )
	end

end

function Browser.EnsureIcon( id )

	local addon = Browser.Find( id )
	if ( !addon || addon.localFile ) then return end
	if ( addon.title == "Hidden addon #" .. addon.wsid ) then return end

	local addonId = addon.id
	if ( iconMaterials[ addonId ] ) then return end

	if ( iconState[ addonId ] ) then return end

	iconState[ addonId ] = "queued"
	table.insert( iconQueue, addonId )
	PumpIconQueue()

end

function Browser.Close()

	timer.Remove( "GModMenuAddonsRefresh" )
	refreshQueued = false
	for _, id in ipairs( iconQueue ) do iconState[ id ] = nil end
	iconQueue = {}

end

function Browser.Refresh()

	local list = {}
	local addons = engine.GetAddons()
	local ugc = engine.GetUserContent() or {}
	local localIndex = 0

	for _, entry in pairs( addons ) do
		local raw = tostring( entry.wsid or "0" )
		if ( raw == "0" || raw == "" ) then localIndex = localIndex + 1 end
		table.insert( list, Normalize( entry, "addon", localIndex ) )
	end

	for _, entry in pairs( ugc ) do
		table.insert( list, Normalize( entry, "ugc", 0 ) )
	end

	local active = {}
	local activeIds = {}
	for index, addon in ipairs( list ) do
		active[ addon.id ] = true
		activeIds[ addon.wsid ] = true
		ApplyAddonInfo( addon )
		local pending = Browser.Pending[ addon.id ]
		if ( pending != nil ) then
			addon.mounted = pending
			addon.pending = true
		end
	end

	for id, value in pairs( Browser.Pending ) do
		if ( !active[ id ] ) then Browser.Pending[ id ] = nil end
	end

	for i = #iconQueue, 1, -1 do
		if ( !active[ iconQueue[ i ] ] ) then table.remove( iconQueue, i ) end
	end
	for id in pairs( iconState ) do
		if ( active[ id ] ) then continue end
		iconMaterials[ id ] = nil
		iconState[ id ] = nil
	end
	for wsid in pairs( addonInfo ) do
		if ( activeIds[ wsid ] ) then continue end
		addonInfo[ wsid ] = nil
		userState[ wsid ] = nil
	end

	Addons.SetList( list )
	if ( Addons.Selected && !Browser.Find( Addons.Selected ) ) then
		Addons.SetSelected( nil )
	end

end

function Browser.Find( id )

	if ( !id ) then return end
	for index, addon in ipairs( Addons.List ) do
		if ( addon.id == id ) then return addon end
	end

end

function Browser.GetVisible()

	local category = Addons.Category
	local search = string.lower( string.Trim( Addons.Search or "" ) )
	local result = {}

	for index, addon in ipairs( Addons.List ) do
		if ( category == "enabled" && !addon.mounted ) then continue end
		if ( category == "disabled" && addon.mounted ) then continue end
		if ( category == "ugc" && addon.source != "ugc" ) then continue end
		if ( category == "subscribed" && addon.source == "ugc" ) then continue end
		if ( search != "" && !string.find( string.lower( addon.title .. " " .. addon.tags .. " " .. addon.file ), search, 1, true ) ) then continue end
		table.insert( result, addon )
	end

	local sort = Addons.Sort
	table.sort( result, function( a, b )

		if ( sort == "name" ) then return string.lower( a.title ) < string.lower( b.title ) end
		if ( sort == "size" ) then return a.size > b.size end
		if ( sort == "updated" ) then return a.updated > b.updated end
		return a.added > b.added

	end )

	return result

end

function Browser.SetCategory( value )

	Addons.SetCategory( value )

end

function Browser.SetSearch( value )

	Addons.SetSearch( value )

end

function Browser.SetSort( value )

	Addons.SetSort( value )

end

function Browser.SetMounted( id, enabled )

	local addon = Browser.Find( id )
	if ( !addon ) then return false end

	local value = enabled == true
	steamworks.SetShouldMountAddon( addon.wsid, value )

	Browser.Pending[ addon.id ] = value
	Browser.Refresh()
	return true

end

function Browser.PendingCount()

	return table.Count( Browser.Pending )

end

function Browser.Apply()

	if ( Browser.PendingCount() == 0 ) then return false end

	steamworks.ApplyAddons()
	Browser.Pending = {}
	Browser.Refresh()
	return true

end

function Browser.Remove( id )

	local addon = Browser.Find( id )
	if ( !addon || addon.localFile ) then return false end

	if ( addon.source == "ugc" ) then
		steamworks.MarkDownloadedItemAsUnused( addon.wsid )
	else
		steamworks.Unsubscribe( addon.wsid )
	end

	Browser.Pending[ addon.id ] = nil
	steamworks.ApplyAddons()
	Browser.Refresh()
	return true

end

function Browser.SetVote( id, value )

	local addon = Browser.Find( id )
	if ( !addon || addon.localFile || Browser.WorkshopDisabled() ) then return false end

	local wsid = addon.wsid
	if ( !wsid || wsid == "" || wsid == "0" ) then return false end

	local vote = value == true
	local info = addonInfo[ wsid ] or {}
	local up = math.max( 0, tonumber( info.up ) or 0 )
	local down = math.max( 0, tonumber( info.down ) or 0 )
	local old = info.vote
	if ( old == vote ) then return false end

	if ( old == true ) then up = math.max( 0, up - 1 ) elseif ( old == false ) then down = math.max( 0, down - 1 ) end
	if ( vote ) then up = up + 1 else down = down + 1 end

	info.vote = vote
	info.up = up
	info.down = down
	info.score = up - down
	addonInfo[ wsid ] = info

	steamworks.Vote( wsid, vote )
	Browser.Refresh()
	return true

end

function Browser.OpenWorkshop( id )

	local addon = Browser.Find( id )
	if ( !addon || addon.localFile ) then return false end
	steamworks.ViewFile( addon.wsid )
	return true

end

function Browser.WorkshopDisabled()

	local _, noworkshop = GetAddonStatus()
	return noworkshop == true

end

GModMenu.AddonsBrowser = Browser
