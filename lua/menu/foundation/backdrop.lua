
local Backdrop = {}

local materialCache = {}
local gradientMaterial = nil
local animationOwner = nil

local SOLID_FILL = Color( 18, 18, 20, 255 )
local IN_GAME_FILL = Color( 18, 18, 20, 120 )

local FADE = {
	none = 0,
	fast = 220,
	slow = 110
}

local MENU_LIFETIME = 45
local MAX_ZOOM = 1.7
local ZOOM_SPEED = 0.2 / 30
local ANGLE_SPEED = 2 / 30

local function AcquireMaterial( path )

	local materialAsset = materialCache[ path ]

	if ( materialAsset && materialAsset:IsError() ) then
		materialCache[ path ] = nil
		materialAsset = nil
	end

	if ( !materialAsset ) then
		materialAsset = DynamicMaterial( path, "0100010" )
		if ( !materialAsset || materialAsset:IsError() ) then return end
		materialCache[ path ] = materialAsset
	end

	return materialAsset

end

local function CreateState( materialAsset, image, options )

	options = options or {}

	return {
		Material = materialAsset,
		Image = image,
		StartTime = CurTime(),
		Lifetime = options.Lifetime or 0,
		Zoom = 1,
		Angle = 0,
		Alpha = 255,
		Rotate = options.Rotate != false
	}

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

local function GetFade( transition, fallback )

	return FADE[ transition ] or FADE[ fallback ]

end

local function SwitchTo( image, options )

	options = options or {}

	local materialAsset = AcquireMaterial( image )
	if ( !GModMenu.Assets.IsMaterialReady( materialAsset ) ) then return false end

	if ( Backdrop.Active && Backdrop.Active.Material == materialAsset ) then return true end

	local fadeSpeed = options.FadeSpeed or FADE.slow

	if ( Backdrop.Active && fadeSpeed > 0 ) then
		Backdrop.Outgoing = Backdrop.Active
		Backdrop.Outgoing.AlphaFadeSpeed = fadeSpeed
		Backdrop.Outgoing.Rotate = false
	else
		Backdrop.Outgoing = nil
	end

	Backdrop.Active = CreateState( materialAsset, image, options )
	return true

end

local function AdvanceState( state, delta )

	if ( state.Rotate ) then
		state.Angle = state.Angle + ANGLE_SPEED * delta
	end

	state.Zoom = math.min( MAX_ZOOM, state.Zoom + ZOOM_SPEED / state.Zoom * delta )

	if ( state.AlphaFadeSpeed ) then
		state.Alpha = math.max( 0, state.Alpha - state.AlphaFadeSpeed * delta )
	end

end

local function MakeLayer( state )

	return {
		Material = state.Material,
		AspectRatio = GModMenu.Assets.GetAspectRatio( state.Material ),
		Zoom = state.Zoom,
		Angle = state.Angle,
		Alpha = state.Alpha
	}

end

function Backdrop.GetFill()

	if ( IsInGame() ) then return IN_GAME_FILL end
	return SOLID_FILL

end

function Backdrop.GetGradient()

	if ( !gradientMaterial ) then gradientMaterial = GModMenu.Assets.GetMaterial( "menu/gradient.png" ) end
	return gradientMaterial

end

function Backdrop.GetLayers()

	local layers = {}
	if ( !CanAnimate() ) then return layers end

	if ( Backdrop.Active ) then table.insert( layers, MakeLayer( Backdrop.Active ) ) end
	if ( Backdrop.Outgoing ) then table.insert( layers, MakeLayer( Backdrop.Outgoing ) ) end

	return layers

end

function Backdrop.Advance()

	if ( !CanAnimate() ) then return end

	local delta = FrameTime()

	if ( Backdrop.Active ) then AdvanceState( Backdrop.Active, delta ) end

	if ( Backdrop.Outgoing ) then
		AdvanceState( Backdrop.Outgoing, delta )
		if ( Backdrop.Outgoing.Alpha <= 0 ) then Backdrop.Outgoing = nil end
	end

	if ( Backdrop.Active && Backdrop.Active.Lifetime > 0 && CurTime() - Backdrop.Active.StartTime >= Backdrop.Active.Lifetime && Backdrop.Images && #Backdrop.Images > 1 ) then
		Backdrop.ShowMenu()
	end

end

function Backdrop.ShowMenu( transition )

	local images = Backdrop.Images
	if ( !images || #images == 0 ) then return false end

	local fadeSpeed = GetFade( transition, "slow" )

	local candidates = {}
	for id, image in ipairs( images ) do table.insert( candidates, image ) end

	if ( #candidates > 1 && Backdrop.Active ) then table.RemoveByValue( candidates, Backdrop.Active.Image ) end

	for id = 1, math.min( #candidates, 24 ) do

		local image = table.Random( candidates )
		if ( SwitchTo( image, { Lifetime = MENU_LIFETIME, Rotate = true, FadeSpeed = fadeSpeed } ) ) then
			Backdrop.MapName = nil
			return true
		end

		table.RemoveByValue( candidates, image )

	end

	return false

end

function Backdrop.ShowMap( mapName, transition )

	mapName = string.Trim( tostring( mapName or "" ) )
	if ( mapName == "" ) then return false end

	local image = "maps/thumb/" .. mapName .. ".png"
	local fadeSpeed = GetFade( transition, "fast" )

	if ( !SwitchTo( image, { Lifetime = 0, Rotate = false, FadeSpeed = fadeSpeed } ) ) then return false end

	Backdrop.MapName = mapName
	return true

end

function Backdrop.ReloadSet( gamemode )

	if ( !gamemode || gamemode == "" ) then gamemode = engine.ActiveGamemode() end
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

	local sameGamemode = gamemode == Backdrop.LastGamemode
	Backdrop.LastGamemode = gamemode

	if ( Backdrop.MapName || ( sameGamemode && Backdrop.Active ) ) then return end

	Backdrop.ShowMenu()

end

GModMenu.Events.Listen( "GamemodeChanged", "BackdropApplyGamemode", Backdrop.ReloadSet )

GModMenu.Events.Listen( "MapChanged", "BackdropPreviewMap", function( map )

	if ( GModMenu.Pages.GetActiveName() != "newgame" ) then return end
	if ( !Backdrop.ShowMap( map, "none" ) && Backdrop.MapName ) then Backdrop.ShowMenu( "none" ) end

end )

GModMenu.Events.Listen( "PageChanged", "BackdropApplyPage", function( name )

	if ( name == "newgame" && Backdrop.ShowMap( GModMenu.Store.NewGame.Map, "none" ) ) then return end
	if ( Backdrop.MapName ) then Backdrop.ShowMenu( "none" ) end

end )

GModMenu.Backdrop = Backdrop
