
local Assets = {}

local MATERIAL_LIMIT = 512
local materialCache = {}
local materialPaths = {}
local nextSlot = 1
local sizeCache = setmetatable( {}, { __mode = "k" } )
local fallbackIcon = nil

function Assets.GetMaterial( path )

	if ( !path ) then return end

	local mat = materialCache[ path ]
	if ( mat ) then return mat end

	-- Drop only our reference; visible panels may still use the material.
	local previous = materialPaths[ nextSlot ]
	if ( previous ) then materialCache[ previous ] = nil end
	mat = Material( path, "nocull smooth" )
	materialCache[ path ] = mat
	materialPaths[ nextSlot ] = path
	nextSlot = nextSlot % MATERIAL_LIMIT + 1
	return mat

end

function Assets.GetIcon( name )

	return Assets.GetMaterial( "menu/" .. name .. ".png" )

end

function Assets.GetFallbackIcon()

	if ( !fallbackIcon ) then
		fallbackIcon = Assets.GetGamemodeIcon( "" )
		if ( !Assets.IsMaterialReady( fallbackIcon ) ) then fallbackIcon = Assets.GetIcon( "whatsnew" ) end
	end

	return fallbackIcon

end

function Assets.GetLocalImage( path )

	local mat = Assets.GetMaterial( path )
	if ( Assets.IsMaterialReady( mat ) ) then return mat end

	mat = Assets.GetMaterial( "../" .. path )
	if ( Assets.IsMaterialReady( mat ) ) then return mat end

	return Assets.GetFallbackIcon()

end

function Assets.CreateImageMaterial( name )

	if ( AddonMaterial ) then return AddonMaterial( name ) end

	local path = string.gsub( name, "\\", "/" )
	if ( !string.find( path, "^%.%./" ) ) then path = "../" .. path end

	return Assets.GetMaterial( path )

end

function Assets.DrawPreview( mat, x, y, size )

	if ( !Assets.IsMaterialReady( mat ) || size <= 0 ) then return end

	local aspect = Assets.GetAspectRatio( mat )
	if ( aspect <= 0 ) then return end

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

local function FindFirstValidMaterial( paths )

	for id, path in ipairs( paths ) do
		local mat = Assets.GetMaterial( path )
		if ( Assets.IsMaterialReady( mat ) ) then return mat end
	end

end

function Assets.GetGamemodeIcon( name )

	if ( !name || name == "" ) then
		return FindFirstValidMaterial( {
			"gamemodes/base/icon24.png",
			"../gamemodes/base/icon24.png"
		} ) or Assets.GetIcon( "gmod_logo_brave" )
	end

	local mat = FindFirstValidMaterial( {
		"gamemodes/" .. name .. "/icon24.png",
		"../gamemodes/" .. name .. "/icon24.png",
		"gamemodes/base/icon24.png",
		"../gamemodes/base/icon24.png"
	} )
	if ( mat ) then return mat end

	return Assets.GetIcon( "gmod_logo_brave" )

end

function Assets.GetGamemodeLogo( name )

	if ( !name || name == "" ) then return Assets.GetIcon( "gmod_logo_brave" ) end

	local mat = FindFirstValidMaterial( {
		"gamemodes/" .. name .. "/logo.png",
		"../gamemodes/" .. name .. "/logo.png"
	} )
	if ( mat ) then return mat end

	return Assets.GetIcon( "gmod_logo_brave" )

end

function Assets.GetGameIcon( folder )

	if ( !folder || folder == "" ) then return nil end

	local mat = Assets.GetMaterial( "games/16/" .. folder .. ".png" )
	if ( Assets.IsMaterialReady( mat ) ) then return mat end

end

function Assets.GetLanguageIcon( name )

	if ( !name || name == "" ) then name = "en" end

	local mat = Assets.GetMaterial( "resource/localization/" .. name .. ".png" )
	if ( Assets.IsMaterialReady( mat ) ) then return mat end

	return Assets.GetFlag( name )

end

function Assets.GetFlag( name )

	if ( !name || name == "" ) then name = "unk_flag" end

	local mat = Assets.GetMaterial( "flags16/" .. name .. ".png" )
	if ( Assets.IsMaterialReady( mat ) ) then return mat end

	return Assets.GetMaterial( "flags16/unk_flag.png" )

end

function Assets.IsMaterialReady( mat )

	if ( !mat ) then return false end
	return !mat:IsError()

end

function Assets.GetSize( mat )

	if ( !mat ) then return 0, 0 end

	local cached = sizeCache[ mat ]
	if ( cached ) then return cached.w, cached.h end

	local w, h = mat:Width(), mat:Height()
	if ( w > 0 && h > 0 ) then sizeCache[ mat ] = { w = w, h = h } end

	return w, h

end

function Assets.GetAspectRatio( mat )

	local matW, matH = Assets.GetSize( mat )
	if ( matW > 0 && matH > 0 ) then return matW / matH end

	return 0

end

GModMenu.Assets = Assets
