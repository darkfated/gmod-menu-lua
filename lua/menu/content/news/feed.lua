
local Feed = {}

local loaded = false
local loading = false

local function ParsePublicationDate( value )

	if ( isnumber( value ) ) then
		if ( value > 100000000000 ) then return value / 1000 end
		return value
	end
	if ( !isstring( value ) ) then return 0 end

	local year, month, day, hour, min, sec = value:match( "(%d+)-(%d+)-(%d+)T(%d+):(%d+):(%d+)" )
	if ( !year ) then return 0 end

	return os.time( {
		year = tonumber( year ),
		month = tonumber( month ),
		day = tonumber( day ),
		hour = tonumber( hour ),
		min = tonumber( min ),
		sec = tonumber( sec )
	} )

end

local function DecodeManifest( result )

	if ( istable( result ) ) then return result end
	if ( !isstring( result ) ) then return nil end

	return util.JSONToTable( result )

end

local function PublishManifest( result )

	local manifest = DecodeManifest( result )
	local source = manifest && manifest.News && manifest.News.Blogs or {}
	local list = {}

	for id, item in ipairs( source ) do
		if ( istable( item ) ) then
			item.Timestamp = ParsePublicationDate( item.Date )
			item.IsNew = item.Timestamp > os.time() - 302400
			table.insert( list, item )
		end
	end

	table.sort( list, function( a, b )

		return ( a.Timestamp or 0 ) > ( b.Timestamp or 0 )

	end )

	GModMenu.Store.SetNews( list )

end

function Feed.LoadOnce()

	if ( loaded || loading ) then return end

	loaded = true
	loading = true

	GetAPIManifest( function( result )

		loading = false
		PublishManifest( result )

	end )

	timer.Simple( 8, function()

		if ( !loading ) then return end

		loading = false
		PublishManifest( {} )

	end )

end

function Feed.GetList()

	return GModMenu.Store.NewsList

end

function Feed.IsNew( item )

	return istable( item ) && item.IsNew == true

end

local function NormalizeArticleURL( url )

	if ( !isstring( url ) || url == "" ) then return nil end
	if ( url:find( "^//", 1 ) ) then return "https:" .. url end
	if ( !url:find( "^https?://", 1 ) ) then return nil end

	return url

end

function Feed.NormalizeURL( url )

	return NormalizeArticleURL( url )

end

local function OpenExternalURL( url )

	url = NormalizeArticleURL( url )
	if ( url ) then gui.OpenURL( url ) end

end

function Feed.OpenItem( item )

	item = item or GModMenu.Store.CurrentNews
	if ( !istable( item ) ) then return end

	OpenExternalURL( item.Url or item.URL or item.url )

end

function Feed.OpenChangelog()

	local branch = GModMenu.Store.Branch

	if ( branch != "" && branch != "unknown" ) then
		OpenExternalURL( "https://commits.facepunch.com/r/garrysmod.main" )
	else
		OpenExternalURL( "https://gmod.facepunch.com/changes/" )
	end

end

GModMenu.NewsFeed = Feed
