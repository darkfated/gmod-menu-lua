local Assets = {}

local materialCache = {}
local sizeCache = setmetatable( {}, { __mode = "k" } )

function Assets.GetMaterial( path )

	if ( !path ) then return end

	if ( !materialCache[ path ] ) then
		materialCache[ path ] = Material( path, "nocull smooth" )
	end

	return materialCache[ path ]

end

function Assets.GetIcon( name )
	return Assets.GetMaterial( "menu/" .. name .. ".png" )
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

	local cached = sizeCache[ mat ]
	if ( cached ) then return cached.w, cached.h end

	local w, h = mat:Width(), mat:Height()
	sizeCache[ mat ] = { w = w, h = h }
	return w, h

end

function Assets.GetAspectRatio( mat )

	local matW, matH = Assets.GetSize( mat )
	if ( matH > 0 ) then return matW / matH end

	return 1.777

end

GModMenuAssets = Assets
