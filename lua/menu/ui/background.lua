
local PANEL = {}

local function MakeLayer( materialAsset, transform )

	transform = transform or {}

	local aspectRatio = tonumber( transform.AspectRatio )
	if ( !aspectRatio || aspectRatio <= 0 ) then aspectRatio = GModMenu.Assets.GetAspectRatio( materialAsset ) end

	return {
		Material = materialAsset,
		AspectRatio = aspectRatio,
		Zoom = tonumber( transform.Zoom ) or 1,
		Angle = tonumber( transform.Angle ) or 0,
		Alpha = tonumber( transform.Alpha ) or 255
	}

end

function PANEL:Init()

	self:SetMouseInputEnabled( false )
	self:SetKeyboardInputEnabled( false )

	self.FillColor = nil
	self.FillRadius = 0
	self.Gradient = nil
	self.Layers = {}
	self.URL = nil
	self.URLRadius = 0
	self.Web = nil
	self.WebSource = nil

end

function PANEL:SetFill( color, radius )

	self.FillColor = color
	self.FillRadius = math.max( 0, math.floor( tonumber( radius ) or 0 ) )

end

function PANEL:SetGradient( materialAsset )

	self.Gradient = materialAsset

end

function PANEL:SetBackdrop()

	self:SetFill( GModMenu.Backdrop.GetFill() )
	self:SetGradient( GModMenu.Backdrop.GetGradient() )
	self:SetLayers( GModMenu.Backdrop.GetLayers() )

end

function PANEL:GetURL()

	return self.URL

end

function PANEL:ClearURL()

	local hadURL = self.URL != nil
	self.URL = nil
	self.URLRadius = 0

	if ( !hadURL || !IsValid( self.Web ) ) then return end

	self.Web:SetVisible( false )

end

function PANEL:SetMaterial( materialAsset, transform )

	self:ClearURL()
	self.Layers = {}

	if ( !GModMenu.Assets.IsMaterialReady( materialAsset ) ) then return end

	table.insert( self.Layers, MakeLayer( materialAsset, transform ) )

end

function PANEL:SetLayers( layers )

	self:ClearURL()
	self.Layers = {}

	for _, layer in ipairs( layers ) do

		if ( GModMenu.Assets.IsMaterialReady( layer.Material ) ) then
			table.insert( self.Layers, MakeLayer( layer.Material, layer ) )
		end

	end

end

function PANEL:SetURL( url, radius )

	url = isstring( url ) and url or ""
	radius = math.max( 0, math.floor( tonumber( radius ) or 0 ) )

	if ( url == "" ) then self:ClearURL(); return end
	if ( self.URL == url && self.URLRadius == radius && IsValid( self.Web ) && self.Web:IsVisible() ) then return end

	self.Layers = {}
	self.URL = url
	self.URLRadius = radius

	if ( !IsValid( self.Web ) ) then
		self.Web = vgui.Create( "HTML", self )
		self.Web:SetZPos( 0 )
		self.Web:SetMouseInputEnabled( false )
		self.Web:SetKeyboardInputEnabled( false )
		self:PerformLayout()
	end

	local document = GModMenu.NewsMarkup.BuildCoverDocument( url, radius )
	if ( self.WebSource != document ) then
		self.Web:SetHTML( document )
		self.WebSource = document
	end
	self.Web:SetVisible( true )

end

function PANEL:SetSource( source, radius, transform )

	if ( isstring( source ) ) then
		self:SetURL( source, radius )
	else
		self:SetMaterial( source, transform )
	end

end

function PANEL:Clear()

	self:ClearURL()
	self.Layers = {}

end

function PANEL:PerformLayout()

	if ( !IsValid( self.Web ) ) then return end

	self.Web:SetPos( 0, 0 )
	self.Web:SetSize( self:GetWide(), self:GetTall() )

end

function PANEL:Paint( w, h )

	if ( self.FillColor ) then draw.RoundedBox( self.FillRadius, 0, 0, w, h, self.FillColor ) end
	if ( self.URL ) then return end

	local panelAspect = w / math.max( 1, h )

	for _, layer in ipairs( self.Layers ) do

		local aspect = layer.AspectRatio
		if ( !aspect || aspect <= 0 ) then aspect = panelAspect end

		local radians = math.rad( layer.Angle )
		local cos, sin = math.abs( math.cos( radians ) ), math.abs( math.sin( radians ) )
		local drawW = math.max( w * cos + h * sin, ( w * sin + h * cos ) * aspect )
		local drawH = drawW / aspect

		drawW = drawW * layer.Zoom
		drawH = drawH * layer.Zoom

		surface.SetMaterial( layer.Material )
		surface.SetDrawColor( 255, 255, 255, layer.Alpha )
		surface.DrawTexturedRectRotated( w * 0.5, h * 0.5, drawW, drawH, layer.Angle )

	end

	if ( self.Gradient ) then
		surface.SetMaterial( self.Gradient )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawTexturedRect( 0, 0, w, h )
	end

end

vgui.Register( "GModMenuBackground", PANEL, "Panel" )
