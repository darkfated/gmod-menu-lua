local Assets = {}

local materialCache = {}

function Assets.GetMaterial( path )

	if ( !path ) then return end

	if ( !materialCache[ path ] ) then
		materialCache[ path ] = Material( path, "nocull smooth" )
	end

	return materialCache[ path ]

end

function Assets.GetIcon( name )
	return Assets.GetMaterial( "gmod_menu_lua/" .. name .. ".png" )
end

local function FindFirstValidMaterial( paths )

	for id, path in ipairs( paths ) do
		local mat = Assets.GetMaterial( path )
		if ( Assets.IsMaterialReady( mat ) ) then return mat end
	end

end

function Assets.GetGamemodeIcon( name )

	if ( !name || name == "" ) then return Assets.GetIcon( "gmod_logo_brave" ) end

	local mat = FindFirstValidMaterial( {
		"gamemodes/" .. name .. "/icon24.png",
		"../gamemodes/" .. name .. "/icon24.png"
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

	return nil

end

function Assets.GetFlag( name )

	if ( !name || name == "" ) then name = "unk_flag" end

	local mat = Assets.GetMaterial( "gmod_menu_lua/flags/" .. name .. ".png" )
	if ( Assets.IsMaterialReady( mat ) ) then return mat end

	return Assets.GetMaterial( "gmod_menu_lua/flags/unk_flag.png" )

end

function Assets.IsMaterialReady( mat )

	if ( !mat ) then return false end
	return !mat:IsError()

end

GModMenuAssets = Assets
