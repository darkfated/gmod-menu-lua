local PANEL = {}

function PANEL:Init()
	local ng = GModMenuTheme.NewGame

	self:SetMouseInputEnabled( true )
	self.Save = nil
	self.OnChanged = nil
	self.TitleLines = {}
	self.RowData = {}
	self.DescriptionLines = {}

	self.InfoScroll = vgui.Create( "GModMenuScrollPanel", self )
	self.InfoScroll.Paint = function() end
	self.Info = vgui.Create( "EditablePanel", self.InfoScroll:GetCanvas() )
	self.Info.Paint = function( _, w, h ) self:DrawInfo( w, h ) end

	self.Load = vgui.Create( "GModMenuButton", self )
	self.Load:UsePopupStyle( true )
	self.Load:UsePrimaryStyle( true )
	self.Load:SetFont( ng.ControlFont )
	self.Load:BindLocalizationKey( "saves.load" )
	self.Load.Action = function()
		if ( !self.Save ) then return end
		if ( GModMenuSavesBrowser.Load( self.Save.id ) && self.Save.localFile ) then self:Refresh() end
	end

	self.Secondary = vgui.Create( "GModMenuButton", self )
	self.Secondary:UsePopupStyle( true )
	self.Secondary:SetFont( ng.ControlFont )
	self.Secondary.Action = function()
		if ( !self.Save ) then return end
		if ( self.Save.localFile ) then
			self:ConfirmDelete()
		else
			GModMenuSavesBrowser.SetSubscribed( self.Save.id, !self.Save.subscribed )
			if ( self.OnChanged ) then self.OnChanged() end
		end
	end

	self.Tertiary = vgui.Create( "GModMenuButton", self )
	self.Tertiary:UsePopupStyle( true )
	self.Tertiary:SetFont( ng.ControlFont )
	self.Tertiary.Action = function()
		if ( !self.Save ) then return end
		if ( self.Save.localFile ) then
			GModMenuSavesBrowser.PublishLocal( self.Save.id )
		else
			GModMenuSavesBrowser.OpenWorkshop( self.Save.id )
		end
	end
end

function PANEL:SetSave( save )
	self.Save = save
	self.InfoScroll:GetVBar():SetScroll( 0 )
	self:Refresh()
end

function PANEL:SaveRows()
	local save = self.Save
	if ( !save ) then return {} end

	local sourceValue = save.localFile && save.file || ( save.wsid != "" && save.wsid || language.GetPhrase( "steam_workshop" ) )
	local author = save.author != "" && save.author || ( save.localFile && language.GetPhrase( "saves.local" ) || language.GetPhrase( "steam_workshop" ) )
	local map = save.map != "" && save.map || language.GetPhrase( "saves.noneonmap" )

	return {
		{ label = language.GetPhrase( "steam_workshop" ), value = sourceValue },
		{ label = "Author", value = author },
		{ label = "Map", value = map },
		{ label = "Size", value = self:FormatSize( save.size ) }
	}
end

function PANEL:FormatSize( size )
	size = tonumber( size ) or 0
	if ( size <= 0 ) then return "" end
	if ( size < 1024 ) then return size .. " B" end
	if ( size < 1024 * 1024 ) then return math.floor( size / 1024 ) .. " KB" end
	return string.format( "%.1f MB", size / 1024 / 1024 )
end

function PANEL:LayoutInfo()
	local save = self.Save
	local blocked = GModMenuSavesBrowser.WorkshopDisabled() && save && !save.localFile
	if ( !save || blocked || self.InfoScroll:GetWide() <= 0 ) then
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

	self.TitleLines = GModMenuLayout.WrapText( save.title, titleFont, wrapW )
	self.RowData = self:SaveRows()
	self.DescriptionLines = GModMenuLayout.WrapText( save.description, valueFont, wrapW )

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
	local save = self.Save

	if ( save && !save.localFile ) then
		self.Secondary:SetButtonText( language.GetPhrase( save.subscribed && "ugc.unsubscribe" || "ugc.subscribe" ) )
		self.Tertiary:SetButtonText( language.GetPhrase( "problems.open_on_workshop" ) )
	else
		self.Secondary:SetButtonText( language.GetPhrase( "saves.delete" ) )
		self.Tertiary:SetButtonText( language.GetPhrase( "saves.publish" ) )
	end

	local blocked = GModMenuSavesBrowser.WorkshopDisabled()
	self.Load:SetDisabled( !save || ( blocked && !save.localFile ) )
	self.Secondary:SetDisabled( !save || ( blocked && !save.localFile ) )
	self.Tertiary:SetDisabled( !save || ( blocked && !save.localFile ) )
	self:LayoutInfo()
end

function PANEL:RefreshLocalization()
	self.Load:ApplyLocalizedText()
	self:Refresh()
end

function PANEL:ConfirmDelete()
	local save = self.Save
	if ( !save || !save.localFile ) then return end

	local popup = GModMenuContext.GetPopup( "saveConfirm" )
	if ( !IsValid( popup ) ) then return end

	popup:SetRequest(
		save.title,
		language.GetPhrase( "addons.cannotundo" ),
		language.GetPhrase( "saves.delete" ),
		function()
			if ( GModMenuSavesBrowser.DeleteLocal( save.id ) && self.OnChanged ) then self.OnChanged() end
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
	local buttonY = h - pad - buttonH * 3 - buttonGap * 2

	self:SetPos( x, y )
	self:SetSize( w, h )

	self.Load:SetPos( pad, buttonY )
	self.Load:SetSize( math.max( 0, w - pad * 2 ), buttonH )
	self.Secondary:SetPos( pad, buttonY + buttonH + buttonGap )
	self.Secondary:SetSize( math.max( 0, w - pad * 2 ), buttonH )
	self.Tertiary:SetPos( pad, buttonY + ( buttonH + buttonGap ) * 2 )
	self.Tertiary:SetSize( math.max( 0, w - pad * 2 ), buttonH )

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
	local save = self.Save

	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Panel )

	if ( !save ) then
		draw.SimpleText( language.GetPhrase( "saves" ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		return
	end

	if ( GModMenuSavesBrowser.WorkshopDisabled() && !save.localFile ) then
		draw.SimpleText( language.GetPhrase( "ugc.disabled" ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		return
	end

	local previewSize = math.min( w - pad * 2, cfg.DetailsPreview )
	local previewX = math.floor( ( w - previewSize ) / 2 )
	GModMenuSavesBrowser.DrawPreview( GModMenuSavesBrowser.GetIcon( save.id ), previewX, pad, previewSize )

	local titleY = pad + previewSize + ng.ControlGap
	local status = save.localFile && "LOCAL" || "WS"
	local chipFont = t.Fonts.Body
	local chipW = GModMenuLayout.SnapEven( GModMenuLayout.MeasureTextWidth( status, chipFont ) + ng.HeaderInset )
	local greenChip = save.localFile || save.subscribed
	local chipFill = greenChip && cfg.StatusOn || ng.CategoryActive
	draw.RoundedBox( ng.SmallRadius, w - pad - chipW, titleY, chipW, cfg.ChipHeight, chipFill )
	draw.SimpleText( status, chipFont, w - pad - chipW / 2, titleY + cfg.ChipHeight / 2, greenChip && t.Colors.White || ng.Text, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
end

vgui.Register( "GModMenuSavesDetails", PANEL, "EditablePanel" )
