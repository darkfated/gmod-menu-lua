
local function CreateListPage( config )

	local PANEL = {}

	function PANEL:Init()

		self:SetMouseInputEnabled( true )
		self.DetailOpen = false
		self.LastCategory = ""
		self.LastSelected = ""
		self.LastTag = ""

		self.Rail = vgui.Create( "GModMenuNavRail", self )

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

		self:BuildNav()

		if ( config.refreshOnInit ) then
			config.browser.Refresh()
		end

		local prefix = config.eventPrefix
		GModMenuEvents.Listen( prefix .. "sChanged", self, self.RefreshFromStore )
		GModMenuEvents.Listen( prefix .. "ViewChanged", self, self.RefreshFromStore )
		GModMenuEvents.Listen( prefix .. "SelectionChanged", self, self.RefreshSelection )
		GModMenuEvents.Listen( prefix .. "IconChanged", self, self.RefreshIcons )
		if ( config.refreshInGame ) then GModMenuEvents.Listen( "InGameChanged", self, self.RefreshSelection ) end

		self:RefreshFromStore()

	end

	function PANEL:GetNavActiveValue()

		if ( config.getActiveNavValue ) then return config.getActiveNavValue() end
		return config.getCategory()

	end

	function PANEL:BuildNav()

		self.Rail:ClearItems()

		local active = self:GetNavActiveValue()
		local activeCategory = config.getCategory()

		for id, item in ipairs( config.navItems ) do
			local value = item.value
			local navItem = self.Rail:AddItem( item.key, value, function()

				if ( config.onSelectNav ) then
					config.onSelectNav( item )
				else
					config.setCategory( item.value )
				end

			end )
			navItem.Active = value == active || value == activeCategory

			if ( item.subItems && activeCategory == item.value ) then
				for _, sub in ipairs( item.subItems ) do
					local subValue = item.value .. "::" .. sub.value
					local subItem = self.Rail:AddItem( sub.key, subValue, function()

						if ( config.onSelectSubNav ) then
							config.onSelectSubNav( item, sub )
						elseif ( config.setTag ) then
							if ( config.getCategory() != item.value ) then config.setCategory( item.value ) end
							config.setTag( sub.value )
						end

					end, GModMenuTheme.Spacing.M * 2 )
					subItem.Active = subValue == active
				end
			end
		end

		self.Rail:LayoutItems()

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
		local tag = config.getTag and config.getTag() or ""
		if ( category != self.LastCategory ) then self.DetailOpen = false end
		if ( category != self.LastCategory || tag != self.LastTag ) then
			self.LastCategory = category
			self.LastTag = tag
			self:BuildNav()
		else
			self.LastCategory = category
			self.LastTag = tag
		end
		self.LastSelected = selected
		self.Rail:SetActive( ( tag != "" ) && ( category .. "::" .. tag ) || category )
		for _, item in ipairs( self.Rail.Items ) do
			if ( item.Value == category ) then item.Active = true end
		end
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
			if ( ( selectedItem && selectedItem.id ) != selected ) then
				config.setSelected( selectedItem && selectedItem.id )
			end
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

		self:BuildNav()
		local category = config.getCategory()
		local tag = config.getTag and config.getTag() or ""
		self.Rail:SetActive( ( tag != "" ) && ( category .. "::" .. tag ) || category )
		for _, item in ipairs( self.Rail.Items ) do
			if ( item.Value == category ) then item.Active = true end
		end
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
			if ( self.Catalog:IsVisible() && self.Catalog.CloseMenus ) then self.Catalog:CloseMenus() end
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
