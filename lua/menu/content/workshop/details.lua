function GModMenu.CreateWorkshopDetails( config )

	local PANEL = {}

	function PANEL:Init()

		local ng = GModMenu.Theme.NewGame

		GModMenu.Details.Init( self, config.browser, config.kind, "ugc.disabled" )

		self.Primary = vgui.Create( "GModMenuButton", self )
		self.Primary:UsePopupStyle( true )
		if ( config.primaryPrimary ) then self.Primary:UsePrimaryStyle( true ) end
		self.Primary:SetFont( ng.ControlFont )
		self.Primary:SetButtonText( config.primaryText )
		self.Primary.Action = function()

			if ( !self.Record ) then return end
			config.PrimaryAction( self )

		end

		self.Secondary = vgui.Create( "GModMenuButton", self )
		self.Secondary:UsePopupStyle( true )
		self.Secondary:SetFont( ng.ControlFont )
		self.Secondary.Action = function()

			if ( !self.Record ) then return end
			if ( self.Record.localFile ) then
				self:ConfirmDelete()
			else
				config.browser.SetSubscribed( self.Record.id, !self.Record.subscribed )
				if ( self.OnChanged ) then self.OnChanged() end
			end

		end

		self.Tertiary = vgui.Create( "GModMenuButton", self )
		self.Tertiary:UsePopupStyle( true )
		self.Tertiary:SetFont( ng.ControlFont )
		self.Tertiary.Action = function()

			if ( !self.Record ) then return end
			if ( self.Record.localFile ) then
				config.browser.PublishLocal( self.Record.id )
			else
				config.browser.OpenWorkshop( self.Record.id )
			end

		end

	end

	PANEL[ config.setMethod ] = function( self, record )

		GModMenu.Details.SetRecord( self, record )

	end

	function PANEL:DetailRows()

		return config.GetRows( self )

	end

	function PANEL:DetailIcon()

		if ( config.browser.EnsureIcon && self.Record ) then config.browser.EnsureIcon( self.Record.id ) end
		return config.browser.GetIcon( self.Record.id )

	end

	function PANEL:DetailStatus()

		local t = GModMenu.Theme
		local cfg = t.Addons
		local record = self.Record
		local status = record.localFile && "LOCAL" || "WS"
		local green = record.localFile || record.subscribed
		return status, green && cfg.StatusOn || cfg.StatusNeutral, t.Colors.White

	end

	function PANEL:Refresh()

		local record = self.Record
		local blocked = config.browser.WorkshopDisabled()
		self.DetailsDisabled = blocked && record && !record.localFile || false

		GModMenu.Details.UpdateVotes( self )

		if ( record && !record.localFile ) then
			self.Secondary:SetButtonText( record.subscribed && "Unsubscribe" || "Subscribe" )
			self.Tertiary:SetButtonText( language.GetPhrase( "problems.open_on_workshop" ) )
		else
			self.Secondary:SetButtonText( config.deleteText )
			self.Tertiary:SetButtonText( config.publishText )
		end

		self.Primary:SetDisabled( config.IsPrimaryDisabled( self, record, blocked ) )
		self.Secondary:SetDisabled( !record || ( blocked && !record.localFile ) )
		self.Tertiary:SetDisabled( !record || ( blocked && !record.localFile ) )
		GModMenu.Details.LayoutInfo( self )

	end

	function PANEL:RefreshLocalization()

		self:Refresh()

	end

	function PANEL:ConfirmDelete()

		local record = self.Record
		if ( !record || !record.localFile ) then return end

		GModMenu.Context.Confirm(
			record.title,
			language.GetPhrase( "addons.cannotundo" ),
			config.deleteText,
			function()

				if ( config.browser.DeleteLocal( record.id ) && self.OnChanged ) then self.OnChanged() end

			end
		)

	end

	function PANEL:ApplyFrame( x, y, w, h )

		GModMenu.Details.ApplyFrame( self, x, y, w, h, 3 )

		local pad, innerW, buttonH, gap, buttonY = GModMenu.Details.GetButtonFrame( self, 3 )
		self.Primary:SetPos( pad, buttonY + buttonH + gap )
		self.Primary:SetSize( innerW, buttonH )
		self.Secondary:SetPos( pad, buttonY + ( buttonH + gap ) * 2 )
		self.Secondary:SetSize( innerW, buttonH )
		self.Tertiary:SetPos( pad, buttonY + ( buttonH + gap ) * 3 )
		self.Tertiary:SetSize( innerW, buttonH )

	end

	function PANEL:Paint( w, h )

		GModMenu.Details.Paint( self, w, h )

	end

	vgui.Register( config.className, PANEL, "EditablePanel" )

end
