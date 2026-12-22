
local PANEL = {}

local POLL_INTERVAL = 0.2

function PANEL:Init()

	self:SetSize( ScrW(), ScrH() )
	self:SetKeyboardInputEnabled( true )
	self:SetMouseInputEnabled( true )
	self:SetZPos( -1000 )

	self.LastInGame = false
	self.LastGameUIVisible = true
	if ( gui.IsGameUIVisible ) then self.LastGameUIVisible = gui.IsGameUIVisible() end
	self.LastScreenW = ScrW()
	self.LastScreenH = ScrH()
	self.NextStatePoll = 0

	self.Background = vgui.Create( "GModMenuBackground", self )
	self.Background:SetZPos( -30 )
	self.Background:SetBackdrop()

	self.PageHost = vgui.Create( "EditablePanel", self )
	self.PageHost:SetZPos( -10 )
	GModMenu.Context.Root = self

	self.VersionBadge = vgui.Create( "GModMenuVersionBadge", self )

	self.Popups = {
		gamemodes = vgui.Create( "GModMenuGamemodeCatalogPopup", self ),
		languages = vgui.Create( "GModMenuLanguageCatalogPopup", self ),
		games = vgui.Create( "GModMenuGameCatalogPopup", self ),
		kinect = vgui.Create( "GModMenuKinectPopup", self ),
		filters = vgui.Create( "GModMenuServerFiltersPopup", self ),
		regions = vgui.Create( "GModMenuServerRegionsPopup", self ),
		confirm = vgui.Create( "GModMenuConfirmPopup", self )
	}

	GModMenu.Events.Listen( "ScreenResized", self, self.ApplyScreenSize )
	GModMenu.Events.Listen( "PageChanged", self, self.OnPageChanged )

	GModMenu.Pages.BindContainer( self.PageHost )
	GModMenu.Pages.Show( "main" )

	self:MakePopup()
	self:SetPopupStayAtBack( true )
	self:RestoreInput()

	if ( gui.IsConsoleVisible() ) then gui.ShowConsole() end

	self:PollEngineState()

end

function PANEL:RestoreInput()

	self:SetMouseInputEnabled( true )
	self:SetKeyboardInputEnabled( true )
	self:RequestFocus()

end

function PANEL:OnPageChanged( name )

	local branch = GModMenu.Store.Branch
	local version = GModMenu.Store.Version
	local onMain = name == "main"
	local text = version

	if ( branch != "" && branch != "unknown" ) then
		text = "You are on the " .. branch .. " branch. Click here to find out more. ( " .. version .. " )"
	end

	self.VersionBadge:SetVisible( onMain )
	self.VersionBadge:SetMouseInputEnabled( onMain )
	self.VersionBadge:SetVersionText( text )
	self:LayoutRoot()

end

function PANEL:LayoutRoot()

	local m = GModMenu.Layout.GetMetrics()
	local t = GModMenu.Theme

	self.Background:SetPos( 0, 0 )
	self.Background:SetSize( m.screenWidth, m.screenHeight )

	self.PageHost:SetPos( 0, 0 )
	self.PageHost:SetSize( m.screenWidth, m.screenHeight )

	self.VersionBadge:PerformLayout()
	local right = math.max( t.Spacing.M, t.Version.Right )
	self.VersionBadge:SetPos( m.screenWidth - self.VersionBadge:GetWide() - right, m.veryShortHeight and t.Spacing.XS or t.Version.Top )

end

function PANEL:HandleScreenSize()

	local sw, sh = ScrW(), ScrH()
	if ( sw == self.LastScreenW && sh == self.LastScreenH ) then return false end

	self.LastScreenW, self.LastScreenH = sw, sh
	GModMenu.Events.Broadcast( "ScreenResized" )
	return true

end

function PANEL:OnScreenSizeChanged()

	self:HandleScreenSize()

end

function PANEL:PerformLayout()

	self:LayoutRoot()

end

function PANEL:Think()

	self:HandleScreenSize()

	if ( GModMenu.Backdrop.HasAnimationOwner( "root" ) ) then
		GModMenu.Backdrop.Advance()
		self.Background:SetBackdrop()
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
		GModMenu.Store.SetInGame( ingame )
	end

	local page = GModMenu.Pages.GetActive()
	if ( ingame && IsValid( page ) && IsValid( page.Actions ) ) then page.Actions:RefreshFavorite() end

end

function PANEL:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT ) then return end

	GModMenu.Context.SetActivePopup( nil )

end

function PANEL:ApplyScreenSize()

	self:SetSize( ScrW(), ScrH() )
	self:LayoutRoot()
	local popup = GModMenu.Context.ActivePopup
	if ( IsValid( popup ) ) then popup:UpdatePosition() end

end

vgui.Register( "GModMenuRoot", PANEL, "EditablePanel" )

function LanguageChanged( lang )

	if ( !lang || lang == "" ) then return end

	GModMenu.LanguageCatalog.Load()
	GModMenu.LanguageCatalog.ApplyActive( lang )

end

hook.Add( "GameContentChanged", "GModMenuRefreshContent", function()

	if ( !IsValid( GModMenu.Context.Root ) ) then return end

	GModMenu.GamemodeCatalog.Load()
	GModMenu.GameCatalog.Load()
	GModMenu.MapCatalog.Load()
	GModMenu.NewGameSettings.Load()
	GModMenu.AddonsBrowser.Refresh()

end )

hook.Add( "WorkshopSubscriptionsChanged", "GModMenuRefreshAddons", function()

	GModMenu.AddonsBrowser.Refresh()

end )

hook.Add( "OnScreenSizeChanged", "GModMenuResize", function()

	local root = GModMenu.Context.Root
	if ( IsValid( root ) ) then root:HandleScreenSize() end

end )

local function LoadManifest()

	local loading = true
	GetAPIManifest( function( result )

		loading = false
		if ( isstring( result ) ) then result = util.JSONToTable( result ) end
		if ( !istable( result ) ) then result = {} end

		local banned = istable( result.Servers ) && result.Servers.Banned
		if ( istable( banned ) ) then GModMenu.ServerBrowser.SetBlacklist( banned ) end

		local blogs = istable( result.News ) && result.News.Blogs
		GModMenu.NewsFeed.SetBlogs( istable( blogs ) && blogs or {} )

	end )

	timer.Simple( 8, function()

		if ( loading ) then GModMenu.NewsFeed.SetBlogs( {} ) end

	end )

end

timer.Simple( 0, function()

	if ( IsValid( GModMenu.Context.Root ) ) then return end

	GModMenu.Store.SetVersion( VERSIONSTR )
	GModMenu.Store.SetBranch( BRANCH )

	local root = vgui.Create( "GModMenuRoot" )
	if ( !IsValid( root ) ) then return end

	local lang = GetConVarString( "gmod_language" )
	if ( lang == "" ) then lang = "en" end

	LanguageChanged( lang )
	GModMenu.Store.SetKinectAvailable( motionsensor.IsAvailable() )
	LoadManifest()

	hook.Run( "GameContentChanged" )

end )
