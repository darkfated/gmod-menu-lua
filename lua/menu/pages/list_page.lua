
local function CreateListPage( config )

	local PANEL = {}

	function PANEL:Init()

		self:SetMouseInputEnabled( true )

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

		local gm = GModMenuLayout.GetContentMetrics()

		self.Rail:ApplyFrame( gm.railX, gm.railY, gm.railW, gm.railH )
		self.Catalog:ApplyFrame( gm.catalogX, gm.catalogY, gm.catalogW, gm.catalogH )
		self.Details:ApplyFrame( gm.detailsX, gm.detailsY, gm.detailsW, gm.detailsH )

	end

	return PANEL

end

GModMenuCreateListPage = CreateListPage
