local function RemoveLabel( addon )
	return language.GetPhrase( addon && addon.source == "ugc" && "addon.mark_unused" || "problems.uninstall" )
end

local PANEL = {}

function PANEL:Init()
	local t = GModMenuTheme
	local ng = t.NewGame

	self:SetMouseInputEnabled( true )
	self.Addon = nil
	self.OnChanged = nil

	self.Toggle = vgui.Create( "GModMenuButton", self )
	self.Toggle:UsePopupStyle( true )
	self.Toggle:SetFont( ng.ControlFont )
	self.Toggle.Action = function()
		if ( !self.Addon ) then return end
		if ( GModMenuAddonsBrowser.SetMounted( self.Addon.id, !self.Addon.mounted ) && self.OnChanged ) then self.OnChanged() end
	end

	self.Workshop = vgui.Create( "GModMenuButton", self )
	self.Workshop:UsePopupStyle( true )
	self.Workshop:SetFont( ng.ControlFont )
	self.Workshop:BindLocalizationKey( "problems.open_on_workshop" )
	self.Workshop.Action = function()
		if ( self.Addon ) then GModMenuAddonsBrowser.OpenWorkshop( self.Addon.id ) end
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
	self.Addon = addon
	self:Refresh()
end

function PANEL:Refresh()
	local addon = self.Addon
	self.Toggle:SetButtonText( language.GetPhrase( addon && addon.mounted && "addon.disable" || "addon.enable" ) )
	self.Remove:SetButtonText( RemoveLabel( addon ) )

	local pending = GModMenuAddonsBrowser.PendingCount()
	self.Apply:SetButtonText( pending > 0 && ( "Apply changes (" .. pending .. ")" ) || "Apply changes" )
	self.Apply:SetDisabled( pending == 0 )

	local blocked = GModMenuAddonsBrowser.WorkshopDisabled()
	self.Toggle:SetDisabled( !addon || addon.localFile || blocked )
	self.Workshop:SetDisabled( !addon || addon.localFile )
	self.Remove:SetDisabled( !addon || addon.localFile || ( blocked && addon.source == "addon" ) )
end

function PANEL:RefreshLocalization()
	self.Workshop:ApplyLocalizedText()
	self:Refresh()
end

function PANEL:ConfirmRemove()
	local addon = self.Addon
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
	local t = GModMenuTheme
	local ng = t.NewGame
	local cfg = t.Addons
	local pad = cfg.DetailsPad
	local buttonH = ng.ButtonHeight
	local buttonGap = ng.ControlGap
	local buttonY = h - pad - buttonH * 4 - buttonGap * 3

	self:SetPos( x, y )
	self:SetSize( w, h )

	self.Toggle:SetPos( pad, buttonY )
	self.Toggle:SetSize( math.max( 0, w - pad * 2 ), buttonH )
	self.Workshop:SetPos( pad, buttonY + buttonH + buttonGap )
	self.Workshop:SetSize( math.max( 0, w - pad * 2 ), buttonH )
	self.Remove:SetPos( pad, buttonY + ( buttonH + buttonGap ) * 2 )
	self.Remove:SetSize( math.max( 0, w - pad * 2 ), buttonH )
	self.Apply:SetPos( pad, buttonY + ( buttonH + buttonGap ) * 3 )
	self.Apply:SetSize( math.max( 0, w - pad * 2 ), buttonH )

	self:Refresh()
end

function PANEL:Paint( w, h )
	local t = GModMenuTheme
	local ng = t.NewGame
	local cfg = t.Addons
	local pad = cfg.DetailsPad
	local addon = self.Addon

	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Panel )

	if ( GModMenuAddonsBrowser.WorkshopDisabled() && ( !addon || !addon.localFile ) ) then
		draw.SimpleText( language.GetPhrase( "addons.disabled" ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		return
	end

	if ( !addon ) then
		draw.SimpleText( language.GetPhrase( "manage_addons" ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		return
	end

	local previewSize = math.min( w - pad * 2, cfg.DetailsPreview )
	local previewX = math.floor( ( w - previewSize ) / 2 )
	GModMenuAddonsBrowser.DrawPreview( GModMenuAddonsBrowser.GetIcon( addon.id ), previewX, pad, previewSize )

	local titleY = pad + previewSize + ng.ControlGap
	local status = addon.localFile && "GMA" || ( addon.mounted && "ON" || "OFF" )
	if ( addon.pending && !addon.localFile ) then status = status .. "*" end
	local chipFont = t.Fonts.Body
	local chipW = GModMenuLayout.SnapEven( GModMenuLayout.MeasureTextWidth( status, chipFont ) + ng.HeaderInset )
	local chipFill = ng.Category
	local chipTextColor = ng.Text
	if ( status != "GMA" ) then
		chipFill = string.sub( status, 1, 2 ) == "ON" && cfg.StatusOn || cfg.StatusOff
		chipTextColor = t.Colors.White
	end
	draw.RoundedBox( ng.SmallRadius, w - pad - chipW, titleY, chipW, cfg.ChipHeight, chipFill )
	draw.SimpleText( status, chipFont, w - pad - chipW / 2, titleY + cfg.ChipHeight / 2, chipTextColor, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )

	local title = GModMenuLayout.TruncateText( addon.title, t.Fonts.Title, math.max( 0, w - pad * 2 - chipW - ng.ControlGap ) )
	draw.SimpleText( title, t.Fonts.Title, pad, titleY + cfg.ChipHeight / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	local rows = {
		{ label = language.GetPhrase( "addons.size" ), value = string.format( "%.1f MB", addon.size / 1048576 ) },
		{ label = language.GetPhrase( "addons.update_date" ), value = os.date( "%Y-%m-%d", addon.updated > 0 && addon.updated or addon.added ) },
		{ label = language.GetPhrase( "steam_workshop" ), value = addon.source == "ugc" && language.GetPhrase( "addons.downloaded_ugc" ) || ( addon.localFile && "GMA" || addon.wsid ) }
	}

	local rowY = titleY + cfg.ChipHeight + ng.ControlGap
	local buttonY = h - pad - ng.ButtonHeight * 4 - ng.ControlGap * 3
	local maxRows = math.max( 0, math.floor( ( buttonY - rowY - ng.ControlGap ) / ng.CaptionHeight ) )
	local labelFont = ng.ControlFont
	local valueFont = ng.ControlFont
	local labelLimit = math.max( 0, math.floor( w * 0.42 ) - pad )

	for id, row in ipairs( rows ) do
		if ( id > maxRows ) then break end

		local ry = rowY + ( id - 1 ) * ng.CaptionHeight
		local label = GModMenuLayout.TruncateText( row.label, labelFont, labelLimit )
		local labelW = GModMenuLayout.MeasureTextWidth( label, labelFont )
		local valueLimit = math.max( 0, w - pad * 2 - labelW - ng.ControlGap )
		local value = GModMenuLayout.TruncateText( row.value, valueFont, valueLimit )

		draw.SimpleText( label, labelFont, pad, ry + ng.CaptionHeight / 2, ng.Label, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		draw.SimpleText( value, valueFont, w - pad, ry + ng.CaptionHeight / 2, ng.Text, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )
	end

end

vgui.Register( "GModMenuAddonsDetails", PANEL, "EditablePanel" )
