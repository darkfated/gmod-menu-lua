
local function RemoveLabel( addon )

	if ( addon && addon.source == "ugc" ) then return "Remove addon" end
	return "Uninstall addon"

end

local PANEL = {}

function PANEL:Init()

	local ng = GModMenuTheme.NewGame

	GModMenuDetails.Init( self, GModMenuAddonsBrowser, "manage_addons", "addons.disabled" )

	self.Toggle = vgui.Create( "GModMenuButton", self )
	self.Toggle:UsePopupStyle( true )
	self.Toggle:SetFont( ng.ControlFont )
	self.Toggle.Action = function()

		if ( !self.Record ) then return end
		if ( GModMenuAddonsBrowser.SetMounted( self.Record.id, !self.Record.mounted ) && self.OnChanged ) then self.OnChanged() end

	end

	self.Workshop = vgui.Create( "GModMenuButton", self )
	self.Workshop:UsePopupStyle( true )
	self.Workshop:SetFont( ng.ControlFont )
	self.Workshop:BindLocalizationKey( "problems.open_on_workshop" )
	self.Workshop.Action = function()

		if ( self.Record ) then GModMenuAddonsBrowser.OpenWorkshop( self.Record.id ) end

	end

	self.Remove = vgui.Create( "GModMenuButton", self )
	self.Remove:UsePopupStyle( true )
	self.Remove:SetFont( ng.ControlFont )
	self.Remove.Action = function()

		self:ConfirmRemove()

	end

	self.Apply = vgui.Create( "GModMenuButton", self )
	self.Apply:UsePrimaryStyle( true )
	self.Apply:SetFont( ng.ControlFont )
	self.Apply:SetButtonText( "Apply changes" )
	self.Apply.Action = function()

		if ( GModMenuAddonsBrowser.Apply() && self.OnChanged ) then self.OnChanged() end

	end

end

function PANEL:SetAddon( addon )

	GModMenuDetails.SetRecord( self, addon )

end

function PANEL:DetailRows()

	local addon = self.Record
	if ( !addon ) then return {} end

	local updated = addon.added
	if ( addon.updated > 0 ) then updated = addon.updated end

	local source = addon.wsid
	if ( addon.localFile ) then
		source = "GMA"
	elseif ( addon.source == "ugc" ) then
		source = language.GetPhrase( "addons.downloaded_ugc" )
	end

	return {
		{ label = "Author", value = addon.author != "" && addon.author || language.GetPhrase( "steam_workshop" ) },
		{ label = language.GetPhrase( "addons.size" ), value = string.format( "%.1f MB", addon.size / 1048576 ) },
		{ label = language.GetPhrase( "addons.update_date" ), value = os.date( "%Y-%m-%d", updated ) },
		{ label = language.GetPhrase( "steam_workshop" ), value = source }
	}

end

function PANEL:DetailIcon()

	GModMenuAddonsBrowser.EnsureIcon( self.Record.id )
	return GModMenuAddonsBrowser.GetIcon( self.Record.id )

end

function PANEL:DetailStatus()

	local t = GModMenuTheme
	local cfg = t.Addons
	local addon = self.Record
	local status = addon.mounted && "ON" || "OFF"
	if ( addon.localFile ) then status = "GMA" end
	if ( addon.pending && !addon.localFile ) then status = status .. "*" end

	if ( status == "GMA" ) then return status, cfg.StatusNeutral, t.NewGame.Text end
	return status, addon.mounted && cfg.StatusOn || cfg.StatusOff, t.Colors.White

end

function PANEL:Refresh()

	local addon = self.Record
	local blocked = GModMenuAddonsBrowser.WorkshopDisabled()
	self.DetailsDisabled = blocked && ( !addon || !addon.localFile )
	GModMenuDetails.UpdateVotes( self )

	local toggleText = "Enable addon"
	if ( addon && addon.mounted ) then toggleText = "Disable addon" end
	self.Toggle:SetButtonText( toggleText )
	self.Remove:SetButtonText( RemoveLabel( addon ) )

	local pending = GModMenuAddonsBrowser.PendingCount()
	local applyText = "Apply changes"
	if ( pending > 0 ) then applyText = "Apply changes (" .. pending .. ")" end

	self.Apply:SetButtonText( applyText )
	self.Apply:SetDisabled( pending == 0 )

	self.Toggle:SetDisabled( !addon || addon.localFile || blocked )
	self.Workshop:SetDisabled( !addon || addon.localFile )
	self.Remove:SetDisabled( !addon || addon.localFile || ( blocked && addon.source == "addon" ) )
	GModMenuDetails.LayoutInfo( self )

end

function PANEL:RefreshLocalization()

	self.Workshop:ApplyLocalizedText()
	self:Refresh()

end

function PANEL:ConfirmRemove()

	local addon = self.Record
	if ( !addon || addon.localFile ) then return end

	local popup = GModMenuContext.GetPopup( "addonsconfirm" )
	if ( !IsValid( popup ) ) then return end

	popup:SetRequest(
		addon.title,
		language.GetPhrase( "addons.cannotundo" ),
		RemoveLabel( addon ),
		function()

			if ( GModMenuAddonsBrowser.Remove( addon.id ) && self.OnChanged ) then self.OnChanged() end

		end
	)
	popup:Open()

end

function PANEL:ApplyFrame( x, y, w, h )

	GModMenuDetails.ApplyFrame( self, x, y, w, h, 4 )

	local pad, innerW, buttonH, gap, buttonY = GModMenuDetails.GetButtonFrame( self, 4 )
	self.Toggle:SetPos( pad, buttonY + ( buttonH + gap ) )
	self.Toggle:SetSize( innerW, buttonH )
	self.Workshop:SetPos( pad, buttonY + ( buttonH + gap ) * 2 )
	self.Workshop:SetSize( innerW, buttonH )
	self.Remove:SetPos( pad, buttonY + ( buttonH + gap ) * 3 )
	self.Remove:SetSize( innerW, buttonH )
	self.Apply:SetPos( pad, buttonY + ( buttonH + gap ) * 4 )
	self.Apply:SetSize( innerW, buttonH )

end

function PANEL:Paint( w, h )

	GModMenuDetails.Paint( self, w, h )

end

vgui.Register( "GModMenuAddonsDetails", PANEL, "EditablePanel" )
