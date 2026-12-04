
local function CreateListPage( config )

	local PANEL = {}

	function PANEL:Init()

		self:SetMouseInputEnabled( true )
		self.DetailOpen = false
		self.LastCategory = ""
		self.LastSelected = ""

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

		self.Catalog.OnSelect = function( id )

			config.setSelected( id )
			self:OpenDetails()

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

	function PANEL:OpenDetails()

		if ( !GModMenuLayout.IsNarrowDetails() ) then return end
		self.DetailOpen = true
		self:RefreshBackButton()
		self:InvalidateLayout( true )

	end

	function PANEL:CloseDetails()

		self.DetailOpen = false
		self:RefreshBackButton()
		self:InvalidateLayout( true )

	end

	function PANEL:RefreshBackButton()

		if ( GModMenuLayout.IsNarrowDetails() && self.DetailOpen ) then
			self.Rail:SetBackText( "Back to List" )
			self.Rail:SetBackAction( function() self:CloseDetails() end )
			return
		end

		self.Rail:BindBackLocalizationKey( "back_to_main_menu" )
		self.Rail:SetBackAction( function() GModMenuPages.Show( "main" ) end )

	end

	function PANEL:RefreshFromStore()

		local category = config.getCategory()
		local selected = config.getSelected()
		if ( category != self.LastCategory ) then self.DetailOpen = false end
		self.LastCategory = category
		self.LastSelected = selected
		self.Rail:SetActive( category )
		self:RefreshBackButton()

		local visible = config.getVisible()
		local selectedItem = config.browser.Find( selected )
		local inView = false

		for _, item in ipairs( visible ) do
			if ( selectedItem && item.id == selectedItem.id ) then
				inView = true
				break
			end
		end

		if ( !inView ) then
			selectedItem = visible[ 1 ]
			config.setSelected( selectedItem && selectedItem.id )
		end

		self.Catalog:Refresh()
		config.setDetails( self.Details, selectedItem )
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

		local gm = GModMenuLayout.GetContentMetrics()
		local narrow = GModMenuLayout.IsNarrowDetails()
		local detailOpen = narrow && self.DetailOpen

		self.Rail:ApplyFrame( gm.railX, gm.railY, gm.railW, gm.railH )

		if ( !narrow ) then
			self.Catalog:SetVisible( true )
			self.Details:SetVisible( true )
			self.Catalog:ApplyFrame( gm.catalogX, gm.catalogY, gm.catalogW, gm.catalogH )
			self.Details:ApplyFrame( gm.detailsX, gm.detailsY, gm.detailsW, gm.detailsH )
			return
		end

		if ( detailOpen ) then
			if ( self.Catalog:IsVisible() ) then self.Catalog:CloseMenus() end
			self.Catalog:SetVisible( false )
			self.Details:SetVisible( true )
			self.Details:ApplyFrame( gm.catalogX, gm.catalogY, gm.screenWidth - gm.catalogX - gm.edge, gm.catalogH )
		else
			self.Details:SetVisible( false )
			self.Catalog:SetVisible( true )
			self.Catalog:ApplyFrame( gm.catalogX, gm.catalogY, gm.screenWidth - gm.catalogX - gm.edge, gm.catalogH )
		end

	end

	return PANEL

end

GModMenuCreateListPage = CreateListPage
