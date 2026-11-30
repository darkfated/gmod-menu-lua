local PANEL = {}

function PANEL:Init()
	self:SetMouseInputEnabled( true )

	self.Rail = vgui.Create( "GModMenuAddonRail", self )
	GModMenuContext.BindPanel( "AddonRail", self.Rail )

	self.Catalog = vgui.Create( "GModMenuAddonsCatalog", self )
	GModMenuContext.BindPanel( "AddonCatalog", self.Catalog )

	self.Details = vgui.Create( "GModMenuAddonsDetails", self )
	GModMenuContext.BindPanel( "AddonDetails", self.Details )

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
		GModMenuStore.SetSelectedAddon( id )
		if ( GModMenuLayout.GetNewGameMetrics( true ).narrow ) then
			self.ShowRightPanel = true
			self:InvalidateLayout( true )
		end
	end

	self.ViewCategory = ""
	self.ShowRightPanel = false

	self:RefreshFromStore()
end

function PANEL:RefreshFromStore()
	self.Rail:Refresh()

	local category = GModMenuStore.AddonCategory
	if ( category != self.ViewCategory ) then self.ShowRightPanel = false end
	self.ViewCategory = category

	local visible = GModMenuAddonsBrowser.GetVisibleAddons()
	local selected = GModMenuAddonsBrowser.Find( GModMenuStore.AddonSelected )
	local inView = false
	for id, addon in ipairs( visible ) do
		if ( selected && addon.id == selected.id ) then inView = true break end
	end

	if ( !inView ) then
		selected = visible[ 1 ]
		GModMenuStore.SetSelectedAddon( selected && selected.id )
	end

	self.Catalog:Refresh()
	self.Details:SetAddon( selected )
	self:InvalidateLayout( true )
end

function PANEL:RefreshSelection()
	self.Catalog:RefreshSelection()
	self.Details:SetAddon( GModMenuAddonsBrowser.Find( GModMenuStore.AddonSelected ) )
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

vgui.Register( "GModMenuAddonsPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "addons", "GModMenuAddonsPage" )
