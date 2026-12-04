
local function CreateListPage( config )

	local PANEL = {}

	function PANEL:Init()

		self:SetMouseInputEnabled( true )
		self.ShowRightPanel = false
		self.ViewCategory = ""

		self.Rail = vgui.Create( "GModMenuNavRail", self )
		for id, item in ipairs( config.navItems ) do
			self.Rail:AddItem( item.key, item.value, function()

				config.setCategory( item.value )

			end )
		end

		self.Catalog = vgui.Create( config.catalogClass, self )
		self.Details = vgui.Create( config.detailsClass, self )

		GModMenuContext.BindPanel( config.railRole, self.Rail )
		GModMenuContext.BindPanel( config.catalogRole, self.Catalog )
		GModMenuContext.BindPanel( config.detailsRole, self.Details )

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

			config.setSelected( id )
			if ( GModMenuLayout.IsNarrowLayout() ) then
				self.ShowRightPanel = true
				self:InvalidateLayout( true )
			end

		end

		if ( config.onStart ) then
			self.Catalog.OnStart = config.onStart
		end

		if ( config.onChanged ) then
			self.Details.OnChanged = function()

				self:RefreshFromStore()

			end
		end

		if ( config.refreshOnInit ) then
			config.browser.Refresh()
		end

		self:RefreshFromStore()

	end

	function PANEL:RefreshFromStore()

		local category = config.getCategory()
		self.Rail:SetActive( category )

		if ( category != self.ViewCategory ) then self.ShowRightPanel = false end
		self.ViewCategory = category

		local visible = config.getVisible()
		local selected = config.browser.Find( config.getSelected() )
		local inView = false

		for _, item in ipairs( visible ) do
			if ( selected && item.id == selected.id ) then
				inView = true
				break
			end
		end

		if ( !inView ) then
			selected = visible[ 1 ]
			config.setSelected( selected && selected.id )
		end

		self.Catalog:Refresh()
		config.setDetails( self.Details, selected )
		self:InvalidateLayout( true )

	end

	function PANEL:RefreshSelection()

		self.Catalog:RefreshSelection()
		config.setDetails( self.Details, config.browser.Find( config.getSelected() ) )

	end

	function PANEL:RefreshIcons()

		self.Catalog:RefreshIcons()
		self.Details:Refresh()

	end

	function PANEL:RefreshLocalization()

		self.Rail:SetActive( config.getCategory() )
		self.Catalog:RefreshLocalization()
		self.Details:RefreshLocalization()

	end

	function PANEL:LayoutPage()

		local narrow = GModMenuLayout.IsNarrowLayout()
		local showRightPanel = narrow && self.ShowRightPanel
		local showLeftPanel = !showRightPanel
		local gm = GModMenuLayout.GetContentMetrics( !narrow || showRightPanel )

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
				GModMenuLayout.ApplySidePanelFrame( self.Details, self.BackButton, gm )
			else
				self.Details:ApplyFrame( gm.settingsX, gm.settingsY, gm.settingsW, gm.settingsH )
			end
		end

	end

	return PANEL

end

GModMenuCreateListPage = CreateListPage
