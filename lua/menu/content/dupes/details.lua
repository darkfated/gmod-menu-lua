
local PANEL = {}

function PANEL:Init()

	local ng = GModMenuTheme.NewGame

	GModMenuDetails.Init( self, GModMenuDupesBrowser, "dupes", "ugc.disabled" )

	self.Deploy = vgui.Create( "GModMenuButton", self )
	self.Deploy:UsePopupStyle( true )
	self.Deploy:SetFont( ng.ControlFont )
	self.Deploy:SetButtonText( "Deploy dupe" )
	self.Deploy.Action = function()

		if ( !self.Record ) then return end
		GModMenuDupesBrowser.Deploy( self.Record.id )

	end

	self.Secondary = vgui.Create( "GModMenuButton", self )
	self.Secondary:UsePopupStyle( true )
	self.Secondary:SetFont( ng.ControlFont )
	self.Secondary.Action = function()

		if ( !self.Record ) then return end
		if ( self.Record.localFile ) then
			self:ConfirmDelete()
		else
			GModMenuDupesBrowser.SetSubscribed( self.Record.id, !self.Record.subscribed )
			if ( self.OnChanged ) then self.OnChanged() end
		end

	end

	self.Tertiary = vgui.Create( "GModMenuButton", self )
	self.Tertiary:UsePopupStyle( true )
	self.Tertiary:SetFont( ng.ControlFont )
	self.Tertiary.Action = function()

		if ( !self.Record ) then return end
		if ( self.Record.localFile ) then
			GModMenuDupesBrowser.PublishLocal( self.Record.id )
		else
			GModMenuDupesBrowser.OpenWorkshop( self.Record.id )
		end

	end

end

function PANEL:SetDupe( dupe )

	GModMenuDetails.SetRecord( self, dupe )

end

function PANEL:DetailRows()

	local dupe = self.Record
	if ( !dupe ) then return {} end

	local sourceValue = language.GetPhrase( "steam_workshop" )
	if ( dupe.localFile ) then
		sourceValue = dupe.file
	elseif ( dupe.wsid != "" ) then
		sourceValue = dupe.wsid
	end

	local author = dupe.author
	if ( author == "" ) then
		author = language.GetPhrase( "steam_workshop" )
		if ( dupe.localFile ) then author = language.GetPhrase( "dupes.local" ) end
	end

	return {
		{ label = "Author", value = author },
		{ label = language.GetPhrase( "steam_workshop" ), value = sourceValue }
	}

end

function PANEL:DetailIcon()

	return GModMenuDupesBrowser.GetIcon( self.Record.id )

end

function PANEL:DetailStatus()

	local t = GModMenuTheme
	local cfg = t.Addons
	local dupe = self.Record
	local status = dupe.localFile && "LOCAL" || "WS"
	local green = dupe.localFile || dupe.subscribed
	return status, green && cfg.StatusOn || cfg.StatusNeutral, t.Colors.White

end

function PANEL:Refresh()

	local dupe = self.Record
	local blocked = GModMenuDupesBrowser.WorkshopDisabled()
	self.DetailsDisabled = blocked && dupe && !dupe.localFile || false

	GModMenuDetails.UpdateVotes( self )

	if ( dupe && !dupe.localFile ) then
		self.Secondary:SetButtonText( dupe.subscribed && "Unsubscribe" || "Subscribe" )
		self.Tertiary:SetButtonText( language.GetPhrase( "problems.open_on_workshop" ) )
	else
		self.Secondary:SetButtonText( "Delete dupe" )
		self.Tertiary:SetButtonText( "Publish dupe" )
	end

	self.Deploy:SetDisabled( !dupe || !IsInGame() || ( blocked && !dupe.localFile ) )
	self.Secondary:SetDisabled( !dupe || ( blocked && !dupe.localFile ) )
	self.Tertiary:SetDisabled( !dupe || ( blocked && !dupe.localFile ) )
	GModMenuDetails.LayoutInfo( self )

end

function PANEL:RefreshLocalization()

	self:Refresh()

end

function PANEL:ConfirmDelete()

	local dupe = self.Record
	if ( !dupe || !dupe.localFile ) then return end

	local popup = GModMenuContext.GetPopup( "dupeConfirm" )
	if ( !IsValid( popup ) ) then return end

	popup:SetRequest(
		dupe.title,
		language.GetPhrase( "addons.cannotundo" ),
		"Delete dupe",
		function()

			if ( GModMenuDupesBrowser.DeleteLocal( dupe.id ) && self.OnChanged ) then self.OnChanged() end

		end
	)
	popup:Open()

end

function PANEL:ApplyFrame( x, y, w, h )

	GModMenuDetails.ApplyFrame( self, x, y, w, h, 3 )

	local pad, innerW, buttonH, gap, buttonY = GModMenuDetails.GetButtonFrame( self, 3 )
	self.Deploy:SetPos( pad, buttonY + buttonH + gap )
	self.Deploy:SetSize( innerW, buttonH )
	self.Secondary:SetPos( pad, buttonY + ( buttonH + gap ) * 2 )
	self.Secondary:SetSize( innerW, buttonH )
	self.Tertiary:SetPos( pad, buttonY + ( buttonH + gap ) * 3 )
	self.Tertiary:SetSize( innerW, buttonH )

end

function PANEL:Paint( w, h )

	GModMenuDetails.Paint( self, w, h )

end

vgui.Register( "GModMenuDupesDetails", PANEL, "EditablePanel" )
