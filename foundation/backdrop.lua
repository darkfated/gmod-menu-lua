local Backdrop = {}

local spareMaterial = nil
local gradientMaterial = nil
local animationOwner = nil

local SOLID_FILL = Color( 18, 18, 20, 255 )
local IN_GAME_FILL = Color( 18, 18, 20, 120 )

local function AcquireMaterial( path )

	if ( spareMaterial ) then
		local materialAsset = spareMaterial
		spareMaterial = nil
		materialAsset:SetDynamicImage( path )
		return materialAsset
	end

	return DynamicMaterial( path, "0100010" )

end

local function ReleaseMaterial( materialAsset )

	if ( !materialAsset ) then return end

	if ( spareMaterial ) then spareMaterial = nil end
	spareMaterial = materialAsset

end

local function CoverBase( aspectRatio )

	local screenAspect = ScrW() / math.max( 1, ScrH() )
	if ( aspectRatio <= 0 ) then return 1 end

	return math.max( 1, screenAspect / aspectRatio )

end

local function CreateState( materialAsset, imageName, lifetime )

	local cover = CoverBase( GModMenuAssets.GetAspectRatio( materialAsset ) )
	local state = {
		AspectRatio = GModMenuAssets.GetAspectRatio( materialAsset ),
		CoverBase = cover,
		Size = cover,
		Angle = 0,
		AngleVelocity = -( 5 / 30 ),
		SizeVelocity = 0.3 / 30,
		Alpha = 255,
		StartTime = CurTime(),
		Lifetime = lifetime,
		MaterialAsset = materialAsset,
		ImageName = imageName
	}

	return state

end

local function CanAnimate()
	return !IsInGame() || animationOwner == "loading"
end

function Backdrop.SetAnimationOwner( owner )

	animationOwner = owner

end

function Backdrop.HasAnimationOwner( owner )

	return animationOwner == nil || animationOwner == owner

end

local function AdvanceState( state, outgoing )

	state.Angle = state.Angle + state.AngleVelocity * FrameTime()
	state.Size = state.Size + state.SizeVelocity / state.Size * FrameTime()

	if ( state.AlphaFadeSpeed ) then state.Alpha = state.Alpha - state.AlphaFadeSpeed * FrameTime() end
	if ( state.Alpha < 0 ) then state.Alpha = 0 end

	if ( !outgoing && CurTime() - state.StartTime >= state.Lifetime ) then
		Backdrop.SwitchTo()
	end

end

local function MakeLayer( state )

	local aspectRatio = GModMenuAssets.GetAspectRatio( state.MaterialAsset ) or state.AspectRatio
	local coverBase = CoverBase( aspectRatio )
	local oldBase = state.CoverBase or 1
	local zoom = oldBase > 0 && state.Size / oldBase || 1

	state.AspectRatio = aspectRatio
	state.CoverBase = coverBase
	state.Size = coverBase * math.max( 1, zoom )

	return {
		Material = state.MaterialAsset,
		AspectRatio = state.AspectRatio,
		Size = state.Size,
		Angle = state.Angle,
		Alpha = state.Alpha
	}

end

function Backdrop.GetFill()

	if ( IsInGame() ) then return IN_GAME_FILL end
	return SOLID_FILL

end

function Backdrop.GetGradient()

	if ( !gradientMaterial ) then gradientMaterial = GModMenuAssets.GetMaterial( "gmod_menu_lua/gradient.png" ) end
	return gradientMaterial

end

function Backdrop.GetLayers()

	local layers = {}
	if ( !CanAnimate() ) then return layers end

	if ( Backdrop.MapOverride ) then
		table.insert( layers, MakeLayer( Backdrop.MapOverride ) )
	else
		if ( Backdrop.Active ) then table.insert( layers, MakeLayer( Backdrop.Active ) ) end
		if ( Backdrop.Outgoing ) then table.insert( layers, MakeLayer( Backdrop.Outgoing ) ) end
	end

	return layers

end

function Backdrop.Advance()

	if ( !CanAnimate() ) then return end

	if ( Backdrop.Active ) then AdvanceState( Backdrop.Active, false ) end
	if ( Backdrop.Outgoing ) then AdvanceState( Backdrop.Outgoing, true ) end
	if ( Backdrop.MapOverride ) then AdvanceState( Backdrop.MapOverride, true ) end

end

function Backdrop.SwitchTo( gamemode )

	gamemode = gamemode or ""
	if ( !CanAnimate() ) then return end

	if ( gamemode != "" && gamemode == Backdrop.LastGamemode ) then return end
	if ( gamemode != "" ) then Backdrop.LastGamemode = gamemode end

	local images = Backdrop.Images
	local imageName = nil
	local materialAsset = nil

	for attempt = 1, 24 do
		imageName = table.Random( images )
		if ( !imageName ) then return end

		if ( Backdrop.Active && imageName == Backdrop.Active.ImageName && #images > 1 ) then
			imageName = nil
		else
			materialAsset = AcquireMaterial( imageName )
			if ( !materialAsset:IsError() ) then break end

			if ( spareMaterial == materialAsset ) then spareMaterial = nil end
			table.RemoveByValue( images, imageName )
			imageName = nil
			materialAsset = nil
		end
	end

	if ( !imageName || !materialAsset ) then return end

	if ( Backdrop.Outgoing ) then
		ReleaseMaterial( Backdrop.Outgoing.MaterialAsset )
		Backdrop.Outgoing = nil
	end

	Backdrop.Outgoing = Backdrop.Active
	if ( Backdrop.Outgoing ) then Backdrop.Outgoing.AlphaFadeSpeed = 255 end

	Backdrop.Active = CreateState( materialAsset, imageName, 30 )

end

function Backdrop.ShowMap( mapName )

	mapName = string.Trim( mapName or "" )
	if ( mapName == "" ) then return end
	if ( Backdrop.MapOverride && Backdrop.MapOverride.MapName == mapName ) then return end

	Backdrop.ClearMapOverride()

	local materialAsset = AcquireMaterial( "maps/thumb/" .. mapName .. ".png" )
	if ( materialAsset:IsError() ) then
		ReleaseMaterial( materialAsset )
		return
	end

	Backdrop.MapOverride = CreateState( materialAsset, mapName, math.huge )
	Backdrop.MapOverride.MapName = mapName

end

function Backdrop.ClearMapOverride()

	if ( !Backdrop.MapOverride ) then return end

	ReleaseMaterial( Backdrop.MapOverride.MaterialAsset )
	Backdrop.MapOverride = nil

end

function Backdrop.ReloadSet()

	local gamemode = engine.ActiveGamemode()
	local images = {}

	local function Scan( folder, prefix )

		local files = file.Find( folder .. "*.*", "GAME" )

		for id, name in ipairs( files ) do
			table.insert( images, ( prefix or "" ) .. folder .. name )
		end

	end

	if ( gamemode != "" ) then Scan( "gamemodes/" .. gamemode .. "/backgrounds/" ) end
	if ( #images == 0 ) then Scan( "backgrounds/", "../" ) end

	Backdrop.Images = images
	Backdrop.LastGamemode = ""
	Backdrop.SwitchTo( gamemode )

end

GModMenuBackdrop = Backdrop
