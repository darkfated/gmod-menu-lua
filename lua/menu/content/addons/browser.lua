
local Browser = {}

Browser.Pending = {}

local iconMaterials = {}
local iconRequested = {}
local addonInfo = {}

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

end

function Browser.GetIcon( id )

	return iconMaterials[ id ] or GModMenuAssets.GetFallbackIcon()

end

local function RequestIcons()

	for index, addon in ipairs( GModMenuStore.Addons ) do
		if ( addon.localFile || iconMaterials[ addon.id ] || iconRequested[ addon.id ] ) then continue end

		local wsid = addon.wsid
		if ( !wsid || wsid == "" || wsid == "0" || string.sub( wsid, 1, 1 ) == "-" ) then continue end

		local addonId = addon.id
		iconRequested[ addonId ] = true

		local function OnInfo( result )

			if ( !result || result.error != nil ) then
				iconRequested[ addonId ] = nil
				return
			end

			addonInfo[ wsid ] = {
				title = tostring( result.title or "" ),
				description = tostring( result.description or "" ),
				author = tostring( result.ownername or result.owner or "" )
			}

			local current = Browser.Find( addonId )
			if ( current ) then
				ApplyAddonInfo( current )
				GModMenuEvents.Broadcast( "AddonsChanged", GModMenuStore.Addons )
			end

			local previewid = result.previewid
			if ( !previewid || previewid == "" || previewid == "0" ) then
				iconRequested[ addonId ] = nil
				return
			end

			steamworks.Download( previewid, false, function( name )

				if ( !name ) then
					iconRequested[ addonId ] = nil
					return
				end

				local mat = GModMenuAssets.CreateImageMaterial( name )
				if ( !GModMenuAssets.IsMaterialReady( mat ) ) then
					iconRequested[ addonId ] = nil
					return
				end

				GModMenuAssets.GetAspectRatio( mat )
				iconMaterials[ addonId ] = mat
				GModMenuEvents.Broadcast( "AddonIconChanged", addonId )

			end )

		end

		steamworks.FileInfo( wsid, OnInfo )
	end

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
	for index, addon in ipairs( list ) do
		active[ addon.id ] = true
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

	GModMenuStore.SetAddons( list )
	RequestIcons()
	if ( GModMenuStore.AddonSelected && !Browser.Find( GModMenuStore.AddonSelected ) ) then
		GModMenuStore.SetSelectedAddon( nil )
	end

end

function Browser.Find( id )

	if ( !id ) then return end
	for index, addon in ipairs( GModMenuStore.Addons ) do
		if ( addon.id == id ) then return addon end
	end

end

function Browser.GetVisible()

	local category = GModMenuStore.AddonCategory
	local search = string.lower( string.Trim( GModMenuStore.AddonSearch or "" ) )
	local result = {}

	for index, addon in ipairs( GModMenuStore.Addons ) do
		if ( category == "enabled" && !addon.mounted ) then continue end
		if ( category == "disabled" && addon.mounted ) then continue end
		if ( category == "ugc" && addon.source != "ugc" ) then continue end
		if ( category == "subscribed" && addon.source == "ugc" ) then continue end
		if ( search != "" && !string.find( string.lower( addon.title .. " " .. addon.tags .. " " .. addon.file ), search, 1, true ) ) then continue end
		table.insert( result, addon )
	end

	local sort = GModMenuStore.AddonSort
	table.sort( result, function( a, b )

		if ( sort == "name" ) then return string.lower( a.title ) < string.lower( b.title ) end
		if ( sort == "size" ) then return a.size > b.size end
		if ( sort == "updated" ) then return a.updated > b.updated end
		return a.added > b.added

	end )

	return result

end

function Browser.SetCategory( value )

	GModMenuStore.SetAddonCategory( value )

end

function Browser.SetSearch( value )

	GModMenuStore.SetAddonSearch( value )

end

function Browser.SetSort( value )

	GModMenuStore.SetAddonSort( value )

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

GModMenuAddonsBrowser = Browser
