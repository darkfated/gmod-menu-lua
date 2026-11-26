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

	return nil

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

	if ( !mat ) then return end

	local ok, matW, matH = pcall( function() return mat:Width(), mat:Height() end )
	if ( ok && matW && matH && matW > 0 && matH > 0 ) then return matW, matH end

	if ( mat.GetTexture ) then
		local texOk, tex = pcall( function() return mat:GetTexture( "$basetexture" ) end )
		if ( texOk && tex ) then
			local sizeOk, texW, texH = pcall( function() return tex:Width(), tex:Height() end )
			if ( sizeOk && texW && texH && texW > 0 && texH > 0 ) then return texW, texH end
		end
	end

	local realOk, realW, realH = pcall( function() return mat:GetInt( "$realwidth" ), mat:GetInt( "$realheight" ) end )
	if ( realOk && realW && realH && realW > 0 && realH > 0 ) then return realW, realH end

end

function Assets.GetAspectRatio( mat )

	local matW, matH = Assets.GetSize( mat )
	if ( matW && matH && matW > 0 && matH > 0 ) then return matW / matH end

	return 1.777

end

GModMenuAssets = Assets
