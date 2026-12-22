local PANEL = {}
local LIFETIME = 30
local gradient = GModMenu.Assets.GetIcon( "gradient" )

function PANEL:Init()

	self:SetMouseInputEnabled( false )
	self:SetKeyboardInputEnabled( false )
	GModMenu.Events.Listen( "GamemodeChanged", self, self.SetGamemode )
	self:SetGamemode( GModMenu.Store.Gamemode )

end

function PANEL:SetGamemode( name )

	if ( !name || name == "" ) then name = engine.ActiveGamemode() end
	if ( name == self.Gamemode ) then return end
	self.Gamemode = name
	self.Folder = "gamemodes/" .. name .. "/backgrounds/"
	self.Images = file.Find( self.Folder .. "*.*", "GAME" )
	if ( #self.Images == 0 ) then
		self.Folder = "../backgrounds/"
		self.Images = file.Find( "backgrounds/*.*", "GAME" )
	end
	self.Remaining = 0

end

function PANEL:ChangeImage()

	self.Remaining = LIFETIME
	local images = self.Images
	while ( #images > 0 ) do
		local index = math.random( #images )
		if ( self.Current && self.Current.path == self.Folder .. images[ index ] ) then
			if ( #images == 1 ) then return end
			index = index % #images + 1
		end

		local path = self.Folder .. images[ index ]
		-- Reuse the previous image's material once its fade has finished.
		local mat = self.Previous && self.Previous.mat
		if ( mat ) then
			mat:SetDynamicImage( path )
		else
			mat = DynamicMaterial( path, "0100010" )
		end
		self.Previous = nil
		if ( !mat || mat:IsError() ) then
			table.remove( images, index )
			continue
		end

		local width, height = mat:GetInt( "$realwidth" ), mat:GetInt( "$realheight" )
		local ratio = width > 0 && height > 0 && width / height || 16 / 9
		self.Previous = self.Current
		self.Current = { mat = mat, path = path, ratio = ratio, age = 0 }
		return
	end

end

local function DrawImage( image, w, h, alpha )

	local angle = -image.age / 6
	local radians = math.rad( angle )
	local cos, sin = math.cos( radians ), math.abs( math.sin( radians ) )
	local size = math.max( h, w / image.ratio ) * math.sqrt( 1 + image.age * 0.02 )
	size = math.max( size, h * cos + w * sin, ( w * cos + h * sin ) / image.ratio )
	surface.SetMaterial( image.mat )
	surface.SetDrawColor( 255, 255, 255, alpha )
	surface.DrawTexturedRectRotated( w / 2, h / 2, size * image.ratio, size, angle )

end

function PANEL:Advance()

	-- Loading can pause the game clock or block rendering for several frames.
	local now = SysTime()
	local delta = math.Clamp( now - ( self.LastDraw or now ), 0, 0.05 )
	self.LastDraw = now
	self.Remaining = self.Remaining - delta
	if ( self.Remaining <= 0 ) then self:ChangeImage() end
	if ( !self.Current ) then return end

	self.Current.age = math.min( self.Current.age + delta, LIFETIME )
	if ( self.Previous && self.Current.age < 1 ) then
		self.Previous.age = self.Previous.age + delta
	end

end

function PANEL:DrawBackground( w, h, showImages )

	if ( showImages ) then
		surface.SetDrawColor( GModMenu.Theme.Colors.Ink )
		surface.DrawRect( 0, 0, w, h )
		self:Advance()
		if ( self.Current ) then
			DrawImage( self.Current, w, h, 255 )
			if ( self.Previous && self.Current.age < 1 ) then
				DrawImage( self.Previous, w, h, 255 * ( 1 - self.Current.age ) )
			end
		end
	end

	surface.SetMaterial( gradient )
	surface.SetDrawColor( 255, 255, 255, 255 )
	surface.DrawTexturedRect( 0, 0, 1024, h )

end

function PANEL:Paint( w, h )

	if ( IsInLoading() ) then return end
	self:DrawBackground( w, h, !IsInGame() )

end

vgui.Register( "GModMenuBackground", PANEL, "Panel" )
