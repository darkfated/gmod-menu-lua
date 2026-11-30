local PANEL = {}

function PANEL:Init()
	self:SetMouseInputEnabled( true )

	self.Rail = vgui.Create( "GModMenuDupesRail", self )
	GModMenuContext.BindPanel( "DupeRail", self.Rail )

	self.Catalog = vgui.Create( "GModMenuDupesCatalog", self )
	GModMenuContext.BindPanel( "DupeCatalog", self.Catalog )

	self.Details = vgui.Create( "GModMenuDupesDetails", self )
	GModMenuContext.BindPanel( "DupeDetails", self.Details )

	self.BackButton = vgui.Create( "GModMenuButton", self )
	self.BackButton:UsePopupStyle( true )
	self.BackButton:SetFont( GModMenuTheme.NewGame.ControlFont )
	self.BackButton:SetTruncate( false )
	self.BackButton:SetButtonText( "Back" )
	self.BackButton:UseBackIcon()
	self.BackButton.Action = function()
		self.ShowRightPanel = false
		self:InvalidateLayout( true )
	end

	self.Catalog.OnSelect = function( id )
		GModMenuStore.SetSelectedDupe( id )
		if ( GModMenuLayout.GetNewGameMetrics( true ).narrow ) then
			self.ShowRightPanel = true
			self:InvalidateLayout( true )
		end
	end

	self.Catalog.OnStart = function( id )
		GModMenuDupesBrowser.Deploy( id )
	end

	self.Details.OnChanged = function()
		self:RefreshFromStore()
	end

	self.ViewCategory = ""
	self.ShowRightPanel = false

	GModMenuDupesBrowser.Refresh()
	self:RefreshFromStore()
end

function PANEL:RefreshFromStore()
	self.Rail:Refresh()

	local category = GModMenuStore.DupeCategory
	if ( category != self.ViewCategory ) then self.ShowRightPanel = false end
	self.ViewCategory = category

	local visible = GModMenuDupesBrowser.GetVisibleDupes()
	local selected = GModMenuDupesBrowser.Find( GModMenuStore.DupeSelected )
	local inView = false
	for id, dupe in ipairs( visible ) do
		if ( selected && dupe.id == selected.id ) then inView = true break end
	end

	if ( !inView ) then
		selected = visible[ 1 ]
		GModMenuStore.SetSelectedDupe( selected && selected.id )
	end

	self.Catalog:Refresh()
	self.Details:SetDupe( selected )
	self:InvalidateLayout( true )
end

function PANEL:RefreshSelection()
	self.Catalog:RefreshSelection()
	self.Details:SetDupe( GModMenuDupesBrowser.Find( GModMenuStore.DupeSelected ) )
end

function PANEL:RefreshIcons()
	self.Catalog:RefreshIcons()
	self.Details:Refresh()
end

function PANEL:RefreshLocalization()
	self.Rail:Refresh()
	self.Catalog:RefreshLocalization()
	self.Details:RefreshLocalization()
end

function PANEL:LayoutPage()
	local narrow = GModMenuLayout.GetNewGameMetrics( true ).narrow
	local showRightPanel = narrow && self.ShowRightPanel
	local showLeftPanel = !showRightPanel
	local gm = GModMenuLayout.GetNewGameMetrics( !narrow || showRightPanel )

	self.Rail:SetVisible( showLeftPanel )
	self.Catalog:SetVisible( showLeftPanel )
	self.Details:SetVisible( !narrow || showRightPanel )
	self.BackButton:SetVisible( showRightPanel )

	if ( !self.Catalog:IsVisible() ) then self.Catalog:CloseMenus() end

	if ( self.Rail:IsVisible() ) then
		self.Rail:ApplyFrame( gm.categoryX, gm.categoryY, gm.categoryW, gm.categoryH )
	end

	if ( self.Catalog:IsVisible() ) then
		self.Catalog:ApplyFrame( gm.gridX, gm.gridY, gm.gridW, gm.gridH )
	end

	if ( self.Details:IsVisible() ) then
		if ( showRightPanel ) then
			local ng = GModMenuTheme.NewGame
			local btnH = ng.ButtonHeight
			local gap = ng.ControlGap
			local btnW = math.max( 120, self.BackButton:GetContentWidth( ng.Pad ) )

			self.BackButton:SetPos( gm.settingsX, gm.settingsY )
			self.BackButton:SetSize( btnW, btnH )
			self.Details:ApplyFrame( gm.settingsX, gm.settingsY + btnH + gap, gm.settingsW, math.max( 0, gm.settingsH - btnH - gap ) )
		else
			self.Details:ApplyFrame( gm.settingsX, gm.settingsY, gm.settingsW, gm.settingsH )
		end
	end
end

vgui.Register( "GModMenuDupesPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "dupes", "GModMenuDupesPage" )
