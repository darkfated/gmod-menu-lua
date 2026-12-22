
local function CreateListPage( config )

	local State = config.browser.State
	local PANEL = {}

	function PANEL:Init()

		self:SetMouseInputEnabled( true )
		self.DetailOpen = false
		self.LastCategory = ""
		self.LastTag = ""

		self.Rail = vgui.Create( "GModMenuNavRail", self )

		self.Catalog = vgui.Create( config.catalogClass, self )
		self.Details = vgui.Create( config.detailsClass, self )

		GModMenuContext.BindPanel( config.railRole, self.Rail )
		GModMenuContext.BindPanel( config.catalogRole, self.Catalog )
		GModMenuContext.BindPanel( config.detailsRole, self.Details )

		self.Catalog.OnSelect = function( id )

			State.SetSelected( id )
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

		local prefix = State.EventPrefix
		GModMenuEvents.Listen( prefix .. "sChanged", self, self.RefreshFromStore )
		GModMenuEvents.Listen( prefix .. "ViewChanged", self, self.RefreshFromStore )
		GModMenuEvents.Listen( prefix .. "SelectionChanged", self, self.RefreshSelection )
		GModMenuEvents.Listen( prefix .. "IconChanged", self, self.RefreshIcons )
		if ( config.refreshInGame ) then GModMenuEvents.Listen( "InGameChanged", self, self.RefreshSelection ) end

		self:RefreshFromStore()

	end

	function PANEL:GetNavActiveValue()

		if ( State.Tag && State.Tag != "" ) then return State.Category .. "::" .. State.Tag end
		return State.Category

	end

	function PANEL:BuildNav()

		self.Rail:ClearItems()

		local active = self:GetNavActiveValue()
		local activeCategory = State.Category

		for id, item in ipairs( config.navItems ) do
			local value = item.value
			local navItem = self.Rail:AddItem( item.key, value, function()

				config.browser.SetCategory( item.value )

			end )
			navItem.Active = value == active || value == activeCategory

			if ( item.subItems && activeCategory == item.value ) then
				for _, sub in ipairs( item.subItems ) do
					local subValue = item.value .. "::" .. sub.value
					local subItem = self.Rail:AddItem( sub.key, subValue, function()

						config.browser.SetCategory( item.value, sub.value )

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

		local category = State.Category
		local selected = State.Selected
		local tag = State.Tag or ""
		if ( category != self.LastCategory ) then self.DetailOpen = false end
		if ( category != self.LastCategory || tag != self.LastTag ) then
			self.LastCategory = category
			self.LastTag = tag
			self:BuildNav()
		end
		self.Rail:SetActive( self:GetNavActiveValue() )
		for _, item in ipairs( self.Rail.Items ) do
			if ( item.Value == category ) then item.Active = true end
		end
		self:RefreshBackButton()

		local visible = config.browser.GetVisible()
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
				State.SetSelected( selectedItem && selectedItem.id )
			end
		end

		self.Catalog:Refresh()
		config.setDetails( self.Details, selectedItem )
		self:InvalidateLayout( true )

	end

	function PANEL:RefreshSelection()

		self.Catalog:RefreshSelection()
		config.setDetails( self.Details, config.browser.Find( State.Selected ) )

	end

	function PANEL:RefreshIcons()

		self.Catalog:RefreshIcons()
		self.Details:Refresh()

	end

	function PANEL:RefreshLocalization()

		self:BuildNav()
		local category = State.Category
		self.Rail:SetActive( self:GetNavActiveValue() )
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
