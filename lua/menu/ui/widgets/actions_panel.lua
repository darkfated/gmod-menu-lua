
local ICON = {}

function ICON:Init()

	self:SetMouseInputEnabled( true )
	self.Icon = nil
	self.IconWidth = 0
	self.IconHeight = 0
	self.Tint = GModMenuTheme.Colors.PopupIcon
	self.ValueText = ""
	self.ValueColor = nil
	self.Font = GModMenuTheme.Fonts.Body
	self.Action = nil

end

function ICON:SetIcon( material, w, h, tint )

	self.Icon = material
	self.IconWidth = w
	self.IconHeight = h
	self.Tint = tint or GModMenuTheme.Colors.PopupIcon

end

function ICON:SetValueText( text )

	self.ValueText = text or ""

end

function ICON:SetValueColor( color )

	self.ValueColor = color

end

function ICON:GetContentWidth()

	local t = GModMenuTheme
	local gap = self.ValueText == "" and 0 or t.Spacing.S
	local valueW = self.ValueText == "" and 0 or GModMenuLayout.MeasureTextWidth( self.ValueText, self.Font )

	return self.IconWidth + gap + valueW

end

function ICON:Paint( w, h )

	local t = GModMenuTheme
	local contentW = self:GetContentWidth()
	local x = math.floor( ( w - contentW ) / 2 )
	local y = math.floor( ( h - self.IconHeight ) / 2 )

	if ( GModMenuAssets.IsMaterialReady( self.Icon ) ) then
		surface.SetDrawColor( self.Tint )
		surface.SetMaterial( self.Icon )
		surface.DrawTexturedRect( x, y, self.IconWidth, self.IconHeight )
	end

	if ( self.ValueText != "" ) then
		local gap = t.Spacing.S
		local color = self.ValueColor or t.NewGame.InputBorder
		draw.SimpleText( self.ValueText, self.Font, x + self.IconWidth + gap, h / 2, color, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	end

end

function ICON:OnCursorEntered()

	self:SetCursor( "hand" )

end

function ICON:OnCursorExited()

	self:SetCursor( "arrow" )

end

function ICON:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT ) then return end

	if ( self.Action ) then self:Action() end
	return true

end

vgui.Register( "GModMenuActionsIcon", ICON, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	self:SetMouseInputEnabled( true )
	self.Icons = {}
	self.PopupAnchors = {}

	self.News = self:AddIcon()
	self.News:SetIcon( GModMenuAssets.GetMaterial( "icon16/date.png" ), 16, 16, GModMenuTheme.Colors.White )
	self.News.Action = function() self:ToggleNews() end

	self.Settings = self:AddIcon()
	self.Settings.Action = function() self:TogglePopup( "languages" ) end

	self.Gamemode = self:AddIcon()
	self.Gamemode.Action = function() self:TogglePopup( "gamemodes" ) end

	self.Games = self:AddIcon()
	self.Games:SetTooltip( "#games" )
	self.Games.Action = function() self:TogglePopup( "games" ) end

	self.Kinect = self:AddIcon()
	self.Kinect:SetTooltip( "Kinect" )
	self.Kinect.Action = function() self:TogglePopup( "kinect" ) end

	self.Problems = self:AddIcon()
	self.Problems.Action = function() self:ToggleProblems() end

	self.Favorite = self:AddIcon()
	self.Favorite.Action = function()

		if ( !IsInGame() || !CanAddServerToFavorites() ) then return end

		serverlist.AddCurrentServerToFavorites( !serverlist.IsCurrentServerFavorite() )
		self:RefreshFavorite()

	end

	self.PopupAnchors.gamemodes = self.Gamemode
	self.PopupAnchors.languages = self.Settings
	self.PopupAnchors.games = self.Games
	self.PopupAnchors.kinect = self.Kinect

	GModMenuEvents.Listen( "ProblemsChanged", self, self.RefreshFromStore )
	GModMenuEvents.Listen( "GamemodeChanged", self, self.RefreshFromStore )
	GModMenuEvents.Listen( "LanguageChanged", self, self.RefreshFromStore )
	GModMenuEvents.Listen( "KinectChanged", self, self.RefreshFromStore )

	self:RefreshFromStore()

end

function PANEL:AddIcon()

	local icon = vgui.Create( "GModMenuActionsIcon", self )
	table.insert( self.Icons, icon )
	return icon

end

function PANEL:GetPopupAnchor( name )

	return self.PopupAnchors[ name ]

end

function PANEL:TogglePopup( name )

	local popup = GModMenuContext.GetPopup( name )
	if ( !IsValid( popup ) ) then return end

	popup:BindAnchorButton( self:GetPopupAnchor( name ), self )
	popup:Toggle()

end

function PANEL:ToggleNews()

	local news = GModMenuContext.Panel( "News" )
	if ( !IsValid( news ) ) then return end

	news:SetVisible( !news:IsVisible() )
	self:RefreshFromStore()

end

function PANEL:ToggleProblems()

	local problems = GModMenuContext.Panel( "Problems" )
	if ( !IsValid( problems ) ) then return end

	if ( problems:IsVisible() ) then problems:Hide() else problems:Open() end
	self:RefreshFromStore()

end

function PANEL:RefreshFavorite()

	local visible = IsInGame() && CanAddServerToFavorites()
	if ( self.Favorite:IsVisible() != visible ) then
		self.Favorite:SetVisible( visible )
		self:LayoutIcons()
	end

	if ( !visible ) then return end

	local favorite = serverlist.IsCurrentServerFavorite()
	if ( self.CurrentServerFavorite == favorite ) then return end
	self.CurrentServerFavorite = favorite

	local t = GModMenuTheme
	local icon = favorite && "favourite_server_del" || "favourite_server"
	self.Favorite:SetIcon( GModMenuAssets.GetIcon( icon ), t.Icons.Small, t.Icons.Small, t.Colors.White )
	self.Favorite:SetTooltip( favorite && "#unfavorite_this_server" || "#favorite_this_server" )

end

function PANEL:RefreshFromStore()

	local t = GModMenuTheme

	self.Gamemode:SetIcon( GModMenuAssets.GetGamemodeIcon( GModMenuStore.Gamemode ), t.Icons.Gamemode, t.Icons.Gamemode, t.Colors.White )
	self.Settings:SetIcon( GModMenuAssets.GetLanguageIcon( GModMenuStore.Language ), t.Icons.FlagWidth, t.Icons.FlagHeight, t.Colors.White )
	self.Games:SetIcon( GModMenuAssets.GetIcon( "games" ), t.Icons.Small, t.Icons.Small, t.Colors.White )
	self.Kinect:SetIcon( GModMenuAssets.GetIcon( "kinect" ), t.Icons.Small, t.Icons.Small, t.Colors.White )
	self.Kinect:SetVisible( GModMenuStore.KinectAvailable )
	self.Problems:SetIcon( GModMenuAssets.GetIcon( "error" ), t.Icons.Small, t.Icons.Small, GModMenuTheme.Colors.White )

	local count = math.max( 0, math.floor( GModMenuStore.ProblemCount ) )
	local limit = t.ProblemsLimit
	self.Problems:SetValueText( count > limit and ( tostring( limit ) .. "+" ) or ( count > 0 and tostring( count ) or "" ) )
	self.Problems:SetValueColor( GModMenuStore.ProblemSeverity == 2 and t.Colors.Severity2 or GModMenuStore.ProblemSeverity == 1 and t.Colors.Severity1 or t.NewGame.InputBorder )

	self:RefreshFavorite()
	self:LayoutIcons()

end

function PANEL:ApplyFrame( x, y, w, h )

	self:SetPos( x, y )
	self:SetSize( w, h )
	self:LayoutIcons()

end

function PANEL:LayoutIcons()

	local w = self:GetWide()
	local h = self:GetTall()
	local count = 0

	for _, icon in ipairs( self.Icons ) do
		if ( icon:IsVisible() ) then count = count + 1 end
	end

	local cellH = math.max( 1, math.floor( h / math.max( count, 1 ) ) )
	local id = 0

	for _, icon in ipairs( self.Icons ) do
		if ( !icon:IsVisible() ) then continue end
		id = id + 1
		icon:SetPos( 0, ( id - 1 ) * cellH )
		icon:SetSize( w, id == count and h - ( id - 1 ) * cellH or cellH )
	end

end

function PANEL:Paint( w, h )

	local t = GModMenuTheme
	draw.RoundedBox( t.Radius, 0, 0, w, h, Color( 255, 255, 255, 255 ) )

end

vgui.Register( "GModMenuActionsPanel", PANEL, "EditablePanel" )
