
local function RemoveLabel( addon )

	if ( addon && addon.source == "ugc" ) then return "Remove addon" end
	return "Uninstall addon"

end

local PANEL = {}

function PANEL:Init()

	local t = GModMenuTheme
	local ng = t.NewGame

	self:SetMouseInputEnabled( true )
	self.Addon = nil
	self.OnChanged = nil
	self.TitleLines = {}
	self.RowData = {}
	self.DescriptionLines = {}

	self.InfoScroll = vgui.Create( "GModMenuScrollPanel", self )
	self.InfoScroll.Paint = function() end
	self.Info = vgui.Create( "EditablePanel", self.InfoScroll:GetCanvas() )
	self.Info.Paint = function( _, w, h ) self:DrawInfo( w, h ) end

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

	local same = self.Addon && addon && self.Addon.id == addon.id
	self.Addon = addon
	if ( !same ) then self.InfoScroll:GetVBar():SetScroll( 0 ) end
	self:Refresh()

end

function PANEL:AddonRows()

	local addon = self.Addon
	if ( !addon ) then return {} end

	local updated = addon.added
	if ( addon.updated > 0 ) then updated = addon.updated end

	local source = addon.wsid
	if ( addon.localFile ) then
		source = "GMA"
	elseif ( addon.source == "ugc" ) then
		source = language.GetPhrase( "addons.downloaded_ugc" )
	end

	local rows = {
		{ label = language.GetPhrase( "addons.size" ), value = string.format( "%.1f MB", addon.size / 1048576 ) },
		{ label = language.GetPhrase( "addons.update_date" ), value = os.date( "%Y-%m-%d", updated ) },
		{ label = language.GetPhrase( "steam_workshop" ), value = source }
	}

	if ( addon.author && addon.author != "" ) then table.insert( rows, { label = "Author", value = addon.author } ) end

	return rows

end

function PANEL:LayoutInfo()

	local addon = self.Addon
	local blocked = GModMenuAddonsBrowser.WorkshopDisabled() && addon && !addon.localFile
	if ( !addon || blocked || self.InfoScroll:GetWide() <= 0 ) then
		self.InfoScroll:SetVisible( false )
		return
	end

	local t = GModMenuTheme
	local ng = t.NewGame
	local cfg = t.Addons
	local bar = self.InfoScroll:GetVBar()
	local infoW = math.max( 0, self.InfoScroll:GetWide() - bar:GetWide() - t.ScrollGap )
	local pad = cfg.DetailsPad
	local wrapW = math.max( 0, infoW - pad * 2 )
	local rowH = ng.CaptionHeight
	local titleFont = t.Fonts.Title
	local valueFont = ng.ControlFont

	self.TitleLines = GModMenuLayout.WrapText( addon.title, titleFont, wrapW )
	self.RowData = self:AddonRows()
	self.DescriptionLines = GModMenuLayout.WrapText( addon.description, valueFont, wrapW )

	local contentH = #self.TitleLines * rowH
	if ( #self.RowData > 0 ) then contentH = contentH + ng.ControlGap + #self.RowData * rowH end
	if ( #self.DescriptionLines > 0 ) then contentH = contentH + ng.ControlGap + #self.DescriptionLines * rowH end
	contentH = contentH + cfg.DetailsPad

	self.Info:SetPos( 0, 0 )
	self.Info:SetSize( infoW, contentH )
	self.InfoScroll:GetCanvas():SetTall( contentH )
	self.InfoScroll:SetVisible( true )

end

function PANEL:DrawInfo( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local cfg = t.Addons
	local pad = cfg.DetailsPad
	local rowH = ng.CaptionHeight
	local titleFont = t.Fonts.Title
	local valueFont = ng.ControlFont
	local labelFont = ng.ControlFont
	local y = 0

	for id, line in ipairs( self.TitleLines ) do
		draw.SimpleText( line, titleFont, pad, y + rowH / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		y = y + rowH
	end

	if ( #self.RowData > 0 ) then y = y + ng.ControlGap end

	local labelLimit = math.max( 0, math.floor( w * 0.42 ) - pad )
	for id, row in ipairs( self.RowData ) do
		local label = GModMenuLayout.TruncateText( row.label, labelFont, labelLimit )
		local labelW = GModMenuLayout.MeasureTextWidth( label, labelFont )
		local valueLimit = math.max( 0, w - pad * 2 - labelW - ng.ControlGap )
		local value = GModMenuLayout.TruncateText( row.value, valueFont, valueLimit )

		draw.SimpleText( label, labelFont, pad, y + rowH / 2, ng.Label, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		draw.SimpleText( value, valueFont, w - pad, y + rowH / 2, ng.Text, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )
		y = y + rowH
	end

	if ( #self.DescriptionLines > 0 ) then y = y + ng.ControlGap end

	for id, line in ipairs( self.DescriptionLines ) do
		draw.SimpleText( line, valueFont, pad, y + rowH / 2, ng.Label, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		y = y + rowH
	end

end

function PANEL:Refresh()

	local addon = self.Addon

	local toggleText = "Enable addon"
	if ( addon && addon.mounted ) then toggleText = "Disable addon" end
	self.Toggle:SetButtonText( toggleText )
	self.Remove:SetButtonText( RemoveLabel( addon ) )

	local pending = GModMenuAddonsBrowser.PendingCount()
	local applyText = "Apply changes"
	if ( pending > 0 ) then applyText = "Apply changes (" .. pending .. ")" end

	self.Apply:SetButtonText( applyText )
	self.Apply:SetDisabled( pending == 0 )

	local blocked = GModMenuAddonsBrowser.WorkshopDisabled()
	self.Toggle:SetDisabled( !addon || addon.localFile || blocked )
	self.Workshop:SetDisabled( !addon || addon.localFile )
	self.Remove:SetDisabled( !addon || addon.localFile || ( blocked && addon.source == "addon" ) )
	self:LayoutInfo()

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

	local previewSize = math.min( w - pad * 2, cfg.DetailsPreview )
	local infoY = pad + previewSize + ng.ControlGap + cfg.ChipHeight + ng.ControlGap
	local infoH = math.max( 0, buttonY - infoY - ng.ControlGap )
	self.InfoScroll:SetPos( 0, infoY )
	self.InfoScroll:SetSize( math.max( 0, w ), infoH )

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
	GModMenuAssets.DrawPreview( GModMenuAddonsBrowser.GetIcon( addon.id ), previewX, pad, previewSize )

	local titleY = pad + previewSize + ng.ControlGap

	local status = addon.mounted && "ON" || "OFF"
	if ( addon.localFile ) then status = "GMA" end
	if ( addon.pending && !addon.localFile ) then status = status .. "*" end

	local chipFont = t.Fonts.Body
	local chipW = GModMenuLayout.SnapEven( GModMenuLayout.MeasureTextWidth( status, chipFont ) + ng.HeaderInset )
	local chipFill = ng.Category
	local chipTextColor = ng.Text

	if ( status != "GMA" ) then
		chipFill = cfg.StatusOff
		if ( addon.mounted ) then chipFill = cfg.StatusOn end
		chipTextColor = t.Colors.White
	end
	draw.RoundedBox( ng.SmallRadius, w - pad - chipW, titleY, chipW, cfg.ChipHeight, chipFill )
	draw.SimpleText( status, chipFont, w - pad - chipW / 2, titleY + cfg.ChipHeight / 2, chipTextColor, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )

end

vgui.Register( "GModMenuAddonsDetails", PANEL, "EditablePanel" )
