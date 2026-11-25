local Backdrop = {}

local spareMaterial = nil
local gradientMaterial = nil

local IN_GAME_FILL_ALPHA = 120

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

local function GetAspectRatio( materialAsset )

	local ok, matW, matH = pcall( function() return materialAsset:Width(), materialAsset:Height() end )
	if ( ok && matW && matH && matW > 0 && matH > 0 ) then return matW / matH end

	local realW = materialAsset:GetInt( "$realwidth" )
	local realH = materialAsset:GetInt( "$realheight" )
	if ( realW > 0 && realH > 0 ) then return realW / realH end

	return 1.777

end

local function CreateState( materialAsset, imageName, lifetime )

	local state = {
		AspectRatio = GetAspectRatio( materialAsset ),
		Size = 1,
		Angle = 0,
		AngleVelocity = -( 5 / 30 ),
		SizeVelocity = 0.3 / 30,
		Alpha = 255,
		StartTime = CurTime(),
		Lifetime = lifetime,
		MaterialAsset = materialAsset,
		ImageName = imageName
	}

	if ( state.AspectRatio < ScrW() / ScrH() ) then
		state.Size = state.Size + ( ScrW() / ScrH() ) - state.AspectRatio
	end

	return state

end

local function CanAnimate()
	return !IsInGame()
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

local function RenderState( state )

	if ( !state.MaterialAsset ) then return end

	surface.SetMaterial( state.MaterialAsset )
	surface.SetDrawColor( 255, 255, 255, state.Alpha )

	local width = ScrH() * state.Size * state.AspectRatio
	local height = ScrH() * state.Size

	surface.DrawTexturedRectRotated( ScrW() * 0.5, ScrH() * 0.5, width, height, state.Angle )

end

function Backdrop.Advance()

	if ( !CanAnimate() ) then return end

	if ( Backdrop.Active ) then AdvanceState( Backdrop.Active, false ) end
	if ( Backdrop.Outgoing ) then AdvanceState( Backdrop.Outgoing, true ) end
	if ( Backdrop.MapOverride ) then AdvanceState( Backdrop.MapOverride, true ) end

end

function Backdrop.Draw()

	local alpha = 255
	if ( IsInGame() ) then alpha = IN_GAME_FILL_ALPHA end

	surface.SetDrawColor( 18, 18, 20, alpha )
	surface.DrawRect( 0, 0, ScrW(), ScrH() )

	if ( CanAnimate() ) then
		if ( Backdrop.MapOverride ) then
			RenderState( Backdrop.MapOverride )
		else
			if ( Backdrop.Active ) then RenderState( Backdrop.Active ) end
			if ( Backdrop.Outgoing ) then RenderState( Backdrop.Outgoing ) end
		end
	end

	if ( !gradientMaterial ) then gradientMaterial = Material( "gmod_menu_lua/gradient.png", "nocull smooth" ) end

	surface.SetMaterial( gradientMaterial )
	surface.SetDrawColor( 255, 255, 255, 255 )
	surface.DrawTexturedRect( 0, 0, ScrW(), ScrH() )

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
