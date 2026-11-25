local function CreateNavButton( parent, key, icon, size, action )

	local button = vgui.Create( "GModMenuNavButton", parent )
	button:BindLocalizationKey( key )
	button:SetIconByName( icon, size )
	button:PerformLayout()
	button.Action = action

	return button

end

local function ToggleContextPopup( name )

	local popup = GModMenuContext.GetPopup( name )
	local navBar = GModMenuContext.Panel( "NavBar" )

	if ( !IsValid( popup ) || !IsValid( navBar ) ) then return end

	popup:BindAnchorButton( navBar.PopupAnchors[ name ] )
	popup:Toggle()

end

local PANEL = {}

function PANEL:Init()

	local t = GModMenuTheme
	self.FrameX, self.FrameY, self.FrameW, self.FrameH = 0, 0, ScrW(), t.Nav.Height
	self.NavButtons = {}
	self.PopupAnchors = {}

	self.BackToMenu = CreateNavButton( self, "back_to_main_menu", "back_to_main_menu", t.Icons.Large, function()
		GModMenuPages.Show( "main" )
	end )
	self.BackToGame = CreateNavButton( self, "back_to_game", "back_to_game", t.Icons.Large, function()
		gui.HideGameUI()
	end )
	self.FavAdd = CreateNavButton( self, "favorite_this_server", "favourite_server", t.Icons.Medium, function()
		serverlist.AddCurrentServerToFavorites( true )
	end )
	self.FavRemove = CreateNavButton( self, "unfavorite_this_server", "favourite_server_del", t.Icons.Medium, function()
		serverlist.AddCurrentServerToFavorites( false )
	end )
	self.Problems = CreateNavButton( self, "problems", "error", t.Icons.Small, function()
		OpenProblemsPanel()
	end )
	self.Kinect = CreateNavButton( self, "", "kinect", t.Icons.Small, function()
		ToggleContextPopup( "kinect" )
	end )
	self.Games = CreateNavButton( self, "games", "games", t.Icons.Small, function()
		ToggleContextPopup( "games" )
	end )
	self.Language = CreateNavButton( self, "", "unk_flag", t.Icons.FlagWidth, function()
		ToggleContextPopup( "languages" )
	end )
	self.Gamemode = CreateNavButton( self, "", "gmod_logo_brave", t.Icons.Gamemode, function()
		ToggleContextPopup( "gamemodes" )
	end )

	self.PopupAnchors.gamemodes = self.Gamemode
	self.PopupAnchors.languages = self.Language
	self.PopupAnchors.games = self.Games
	self.PopupAnchors.kinect = self.Kinect

	self.NavButtons = {
		self.BackToMenu, self.BackToGame, self.FavAdd, self.FavRemove,
		self.Problems, self.Kinect, self.Games, self.Language, self.Gamemode
	}

	self:RefreshFromStore()

end

function PANEL:ApplyFrame( x, y, w, h )

	self.FrameX, self.FrameY, self.FrameW, self.FrameH = x, y, w, h
	self:SetPos( x, y )
	self:SetSize( w, h )
	self:LayoutButtonGroups()

end

function PANEL:RefreshFromStore()

	local m = GModMenuLayout.GetMetrics()
	local t = GModMenuTheme

	self.BackToMenu:SetVisible( GModMenuStore.ShowBack )
	self.BackToMenu.HideText = m.compactWidth

	self.BackToGame:SetVisible( GModMenuStore.InGame )
	self.BackToGame.HideText = m.tinyWidth

	self.FavAdd:SetVisible( GModMenuStore.InGame && GModMenuStore.ShowFavButton && !GModMenuStore.IsCurrentServerFav )
	self.FavRemove:SetVisible( GModMenuStore.InGame && GModMenuStore.ShowFavButton && GModMenuStore.IsCurrentServerFav )

	self.Problems:SetProblemBadge( GModMenuStore.ProblemCount, GModMenuStore.ProblemSeverity )
	self.Problems.HideText = m.compactWidth

	self.Kinect:SetVisible( GModMenuStore.KinectAvailable )
	self.Games.HideText = m.compactWidth

	self.Language:SetIconMaterialAsset( GModMenuAssets.GetFlag( GModMenuStore.Language ), t.Icons.FlagWidth, t.Icons.FlagHeight )
	self.Gamemode:SetButtonText( GModMenuStore.GamemodeTitle )
	self.Gamemode:SetIconMaterialAsset( GModMenuAssets.GetGamemodeIcon( GModMenuStore.Gamemode ), t.Icons.Gamemode, t.Icons.Gamemode )
	self.Gamemode.HideText = m.tinyWidth

	for id, button in ipairs( self.NavButtons ) do button:PerformLayout() end

	self:LayoutButtonGroups()

end

local function MeasureVisibleGroupWidth( list, gap )

	local total = 0
	local count = 0

	for id, button in ipairs( list ) do
		if ( button:IsVisible() ) then
			total = total + button:GetWide()
			count = count + 1
		end
	end

	if ( count > 1 ) then total = total + gap * ( count - 1 ) end

	return total

end

local function PlaceVisibleButtons( list, x, y, gap )

	for id, button in ipairs( list ) do
		if ( button:IsVisible() ) then
			button:SetPos( x, y )
			x = x + button:GetWide() + gap
		end
	end

end

function PANEL:LayoutButtonGroups()

	local t = GModMenuTheme
	local m = GModMenuLayout.GetMetrics()
	local w, h = self.FrameW, self.FrameH
	local square = t.Nav.ButtonHeight
	local gap = t.Nav.Gap
	local edge = t.Nav.Edge
	local y = math.floor( ( h - square ) / 2 )

	self.BackToMenu.HideText = m.compactWidth || w < 1000
	self.Problems.HideText = m.compactWidth || w < 1000
	self.Games.HideText = m.compactWidth || w < 1000
	self.BackToGame.HideText = m.tinyWidth || w < 700
	self.Gamemode.HideText = m.tinyWidth || w < 700

	local leftButtons = { self.BackToMenu, self.BackToGame, self.FavAdd, self.FavRemove }
	local rightButtons = { self.Problems, self.Kinect, self.Games, self.Language, self.Gamemode }
	local buttonGroups = { leftButtons, rightButtons }

	local function FitButtonsToSquare()

		for id, list in ipairs( buttonGroups ) do
			for j, button in ipairs( list ) do
				button:PerformLayout()
				if ( button.HideText || button.Text == "" ) then
					button:SetWide( square )
				else
					button:SetWide( math.Clamp( button:GetContentWidth(), square, 220 ) )
				end
			end
		end

	end

	local function MeasureGroups()
		return MeasureVisibleGroupWidth( leftButtons, gap ), MeasureVisibleGroupWidth( rightButtons, gap )
	end

	FitButtonsToSquare()

	local leftW, rightW = MeasureGroups()
	if ( leftW + rightW + gap + edge * 2 > w ) then
		for id, list in ipairs( buttonGroups ) do
			for j, button in ipairs( list ) do button.HideText = true end
		end
		FitButtonsToSquare()
		leftW, rightW = MeasureGroups()
	end

	PlaceVisibleButtons( leftButtons, edge, y, gap )

	local rightX = w - edge - rightW
	if ( rightX < edge + leftW + gap ) then rightX = edge + leftW + gap end
	PlaceVisibleButtons( rightButtons, rightX, y, gap )

	GModMenuContext.ForEachPopup( function( popup ) popup:UpdatePosition() end )

end

function PANEL:Paint( w, h )

	draw.RoundedBox( 0, 0, 0, w, h, GModMenuTheme.Colors.NavBar )

end

vgui.Register( "GModMenuNavBar", PANEL, "EditablePanel" )
