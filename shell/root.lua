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
	self.NextStatePoll = 0

	self.PageHost = vgui.Create( "EditablePanel", self )
	self.PageHost:SetZPos( -10 )
	GModMenuContext.BindPanel( "Root", self )
	GModMenuContext.BindPanel( "PageHost", self.PageHost )

	self.NavBar = vgui.Create( "GModMenuNavBar", self )
	self.NavBar:SetZPos( 10 )
	GModMenuContext.BindPanel( "NavBar", self.NavBar )

	self.VersionBadge = vgui.Create( "GModMenuVersionBadge", self )
	GModMenuContext.BindPanel( "VersionBadge", self.VersionBadge )
	self.VersionBadge:SetVersionText( GModMenuStore.Version )

	self.Popups = {
		gamemodes = vgui.Create( "GModMenuGamemodeCatalogPopup", self ),
		languages = vgui.Create( "GModMenuLanguageCatalogPopup", self ),
		games = vgui.Create( "GModMenuGameCatalogPopup", self ),
		kinect = vgui.Create( "GModMenuKinectPopup", self )
	}

	for name, popup in pairs( self.Popups ) do
		GModMenuContext.BindPopup( name, popup )
		popup:BindAnchorButton( self.NavBar.PopupAnchors[ name ] )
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
	local text = version
	local onMain = GModMenuPages.GetActiveName() == "main"

	self.VersionBadge:SetVisible( onMain )
	self.VersionBadge:SetMouseInputEnabled( onMain )

	if ( branch != "" && branch != "unknown" && onMain ) then
		text = "You are on the " .. branch .. " branch. Click here to find out more. ( " .. version .. " )"
	end

	self.VersionBadge:SetVersionText( text )
	self:LayoutRoot()

end

function PANEL:LayoutRoot()

	local m = GModMenuLayout.GetMetrics()
	local t = GModMenuTheme

	self.PageHost:SetPos( 0, 0 )
	self.PageHost:SetSize( m.screenWidth, m.screenHeight )
	GModMenuPages.LayoutActive()

	self.NavBar:ApplyFrame( 0, m.screenHeight - m.navHeight, m.screenWidth, m.navHeight )

	self.VersionBadge:PerformLayout()
	self.VersionBadge:SetPos( m.screenWidth - self.VersionBadge:GetWide() - t.Version.Right, m.veryShortHeight and t.Spacing.XS or t.Version.Top )

	self.NavBar:LayoutButtonGroups()

end

function PANEL:PerformLayout()
	self:LayoutRoot()
end

function PANEL:Think()

	GModMenuBackdrop.Advance()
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

function PANEL:Paint( w, h )

	GModMenuBackdrop.Draw()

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
