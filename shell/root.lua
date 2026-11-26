local PANEL = {}

local POLL_INTERVAL = 0.2

function PANEL:Init()

	self:SetSize( ScrW(), ScrH() )
	self:SetKeyboardInputEnabled( true )
	self:SetMouseInputEnabled( true )
	self:SetZPos( -1000 )

	self.LastInGame = false
	self.LastCanFavorite = false
	self.LastIsFavorite = false
	self.LastGameUIVisible = true
	if ( gui.IsGameUIVisible ) then self.LastGameUIVisible = gui.IsGameUIVisible() end
	self.LastScreenW = ScrW()
	self.LastScreenH = ScrH()
	self.NextStatePoll = 0

	self.Background = vgui.Create( "GModMenuBackground", self )
	self.Background:SetZPos( -30 )
	self.Background:SetFill( GModMenuBackdrop.GetFill() )
	self.Background:SetGradient( GModMenuBackdrop.GetGradient() )
	self.Background:SetLayers( GModMenuBackdrop.GetLayers() )

	self.PageHost = vgui.Create( "EditablePanel", self )
	self.PageHost:SetZPos( -10 )
	GModMenuContext.BindPanel( "Root", self )
	GModMenuContext.BindPanel( "PageHost", self.PageHost )

	self.VersionBadge = vgui.Create( "GModMenuVersionBadge", self )
	GModMenuContext.BindPanel( "VersionBadge", self.VersionBadge )
	self.VersionBadge:SetVersionText( GModMenuStore.Version )

	self.Popups = {
		gamemodes = vgui.Create( "GModMenuGamemodeCatalogPopup", self ),
		languages = vgui.Create( "GModMenuLanguageCatalogPopup", self ),
		games = vgui.Create( "GModMenuGameCatalogPopup", self ),
		kinect = vgui.Create( "GModMenuKinectPopup", self ),
		filters = vgui.Create( "GModMenuServerFiltersPopup", self ),
		regions = vgui.Create( "GModMenuServerRegionsPopup", self )
	}

	for name, popup in pairs( self.Popups ) do
		GModMenuContext.BindPopup( name, popup )
	end

	GModMenuPages.BindContainer( self.PageHost )
	GModMenuPages.Show( "main" )

	self:MakePopup()
	self:SetPopupStayAtBack( true )
	self:RestoreInput()

	if ( gui.IsConsoleVisible() ) then gui.ShowConsole() end

	self:RefreshAllData()
	self:LayoutRoot()
	self:PollEngineState()

end

function PANEL:RestoreInput()

	self:SetMouseInputEnabled( true )
	self:SetKeyboardInputEnabled( true )
	self:RequestFocus()

end

function PANEL:RefreshAllData()

	GModMenuBackdrop.ReloadSet()
	self.Background:SetFill( GModMenuBackdrop.GetFill() )
	self.Background:SetGradient( GModMenuBackdrop.GetGradient() )
	self.Background:SetLayers( GModMenuBackdrop.GetLayers() )
	GModMenuGamemodeCatalog.Load()
	GModMenuLanguageCatalog.Load()
	GModMenuGameCatalog.Load()
	GModMenuMapCatalog.Load()
	GModMenuNewGameSettings.Load()
	GModMenuNewsFeed.LoadOnce()

	GModMenuStore.SetKinectAvailable( motionsensor.IsAvailable() )
	GModMenuStore.SetVersion( VERSIONSTR )
	GModMenuStore.SetBranch( BRANCH )

	self:RefreshVersionBadge()

end

function PANEL:RefreshVersionBadge()

	local branch = GModMenuStore.Branch
	local version = GModMenuStore.Version
	local onMain = GModMenuPages.GetActiveName() == "main"
	local secondary = ""
	local secondaryColor = GModMenuTheme.Colors.Muted

	self.VersionBadge:SetVisible( onMain )
	self.VersionBadge:SetMouseInputEnabled( onMain )

	if ( branch != "" && branch != "unknown" ) then
		secondary = "You are on the " .. branch .. " branch. Click here to find out more."
	end

	self.VersionBadge:SetVersionText( secondary != "" && "" or version, onMain && secondary or "", secondaryColor )
	self:LayoutRoot()

end

function PANEL:LayoutRoot()

	local m = GModMenuLayout.GetMetrics()
	local t = GModMenuTheme

	self.Background:SetPos( 0, 0 )
	self.Background:SetSize( m.screenWidth, m.screenHeight )

	self.PageHost:SetPos( 0, 0 )
	self.PageHost:SetSize( m.screenWidth, m.screenHeight )
	GModMenuPages.LayoutActive()

	self.VersionBadge:PerformLayout()
	local right = math.max( t.Spacing.M, t.Version.Right )
	self.VersionBadge:SetPos( m.screenWidth - self.VersionBadge:GetWide() - right, m.veryShortHeight and t.Spacing.XS or t.Version.Top )

end

function PANEL:OnScreenSizeChanged()

	self:ApplyScreenSize()

end

function PANEL:PerformLayout()
	self:LayoutRoot()
end

function PANEL:Think()

	local sw, sh = ScrW(), ScrH()
	if ( sw != self.LastScreenW || sh != self.LastScreenH ) then
		self.LastScreenW = sw
		self.LastScreenH = sh
		GModMenuEvents.Broadcast( "ScreenResized" )
	end

	if ( GModMenuBackdrop.HasAnimationOwner( "root" ) ) then
		GModMenuBackdrop.Advance()
		self.Background:SetFill( GModMenuBackdrop.GetFill() )
		self.Background:SetLayers( GModMenuBackdrop.GetLayers() )
	end
	self:PollEngineState()

	local visible = true
	if ( gui.IsGameUIVisible ) then visible = gui.IsGameUIVisible() end
	if ( visible != self.LastGameUIVisible ) then
		self.LastGameUIVisible = visible
		if ( visible ) then self:RestoreInput() end
	end

end

function PANEL:PollEngineState()

	local now = CurTime()
	if ( now < self.NextStatePoll ) then return end
	self.NextStatePoll = now + POLL_INTERVAL

	local ingame = IsInGame()
	if ( self.LastInGame != ingame ) then
		self.LastInGame = ingame
		GModMenuStore.SetInGame( ingame )
	end

	local canAdd = false
	local isFav = false

	if ( ingame ) then
		canAdd = CanAddServerToFavorites()
		isFav = serverlist.IsCurrentServerFavorite()
	end

	if ( self.LastCanFavorite != canAdd || self.LastIsFavorite != isFav ) then
		self.LastCanFavorite = canAdd
		self.LastIsFavorite = isFav
		GModMenuStore.SetServerFavorite( canAdd, isFav )
	end

end

function PANEL:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT ) then return end

	GModMenuContext.ForEachPopup( function( popup ) popup:Close() end )

end

function PANEL:ApplyScreenSize()

	self:SetSize( ScrW(), ScrH() )
	self:LayoutRoot()

end

vgui.Register( "GModMenuRoot", PANEL, "EditablePanel" )
