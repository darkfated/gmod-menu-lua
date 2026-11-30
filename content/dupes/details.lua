local PANEL = {}

function PANEL:Init()
	local ng = GModMenuTheme.NewGame

	self:SetMouseInputEnabled( true )
	self.Dupe = nil
	self.OnChanged = nil
	self.TitleLines = {}
	self.RowData = {}
	self.DescriptionLines = {}

	self.InfoScroll = vgui.Create( "GModMenuScrollPanel", self )
	self.InfoScroll.Paint = function() end
	self.Info = vgui.Create( "EditablePanel", self.InfoScroll:GetCanvas() )
	self.Info.Paint = function( _, w, h ) self:DrawInfo( w, h ) end

	self.Deploy = vgui.Create( "GModMenuButton", self )
	self.Deploy:UsePopupStyle( true )
	self.Deploy:SetFont( ng.ControlFont )
	self.Deploy:BindLocalizationKey( "dupes.arm" )
	self.Deploy.Action = function()
		if ( !self.Dupe ) then return end
		GModMenuDupesBrowser.Deploy( self.Dupe.id )
	end

	self.Secondary = vgui.Create( "GModMenuButton", self )
	self.Secondary:UsePopupStyle( true )
	self.Secondary:SetFont( ng.ControlFont )
	self.Secondary.Action = function()
		if ( !self.Dupe ) then return end
		if ( self.Dupe.localFile ) then
			self:ConfirmDelete()
		else
			GModMenuDupesBrowser.SetSubscribed( self.Dupe.id, !self.Dupe.subscribed )
			if ( self.OnChanged ) then self.OnChanged() end
		end
	end

	self.Tertiary = vgui.Create( "GModMenuButton", self )
	self.Tertiary:UsePopupStyle( true )
	self.Tertiary:SetFont( ng.ControlFont )
	self.Tertiary.Action = function()
		if ( !self.Dupe ) then return end
		if ( self.Dupe.localFile ) then
			GModMenuDupesBrowser.PublishLocal( self.Dupe.id )
		else
			GModMenuDupesBrowser.OpenWorkshop( self.Dupe.id )
		end
	end
end

function PANEL:SetDupe( dupe )
	self.Dupe = dupe
	self.InfoScroll:GetVBar():SetScroll( 0 )
	self:Refresh()
end

function PANEL:DupeRows()
	local dupe = self.Dupe
	if ( !dupe ) then return {} end

	local sourceValue = dupe.localFile && dupe.file || ( dupe.wsid != "" && dupe.wsid || language.GetPhrase( "steam_workshop" ) )
	local author = dupe.author != "" && dupe.author || ( dupe.localFile && language.GetPhrase( "dupes.local" ) || language.GetPhrase( "steam_workshop" ) )

	return {
		{ label = language.GetPhrase( "steam_workshop" ), value = sourceValue },
		{ label = "Author", value = author }
	}
end

function PANEL:LayoutInfo()
	local dupe = self.Dupe
	local blocked = GModMenuDupesBrowser.WorkshopDisabled() && dupe && !dupe.localFile
	if ( !dupe || blocked || self.InfoScroll:GetWide() <= 0 ) then
		self.InfoScroll:SetVisible( false )
		return
	end

	local t = GModMenuTheme
	local ng = t.NewGame
	local cfg = t.Addons
	local bar = self.InfoScroll:GetVBar()
	local infoW = math.max( 0, self.InfoScroll:GetWide() - bar:GetWide() - t.ScrollGap )
	local rowH = ng.CaptionHeight
	local titleFont = t.Fonts.Title
	local valueFont = ng.ControlFont

	self.TitleLines = GModMenuLayout.WrapText( dupe.title, titleFont, infoW )
	self.RowData = self:DupeRows()
	self.DescriptionLines = GModMenuLayout.WrapText( dupe.description, valueFont, infoW )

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
		local text = GModMenuLayout.TruncateText( line, titleFont, math.max( 0, w - pad * 2 ) )
		draw.SimpleText( text, titleFont, pad, y + rowH / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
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
		local text = GModMenuLayout.TruncateText( line, valueFont, math.max( 0, w - pad * 2 ) )
		draw.SimpleText( text, valueFont, pad, y + rowH / 2, ng.Label, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		y = y + rowH
	end
end

function PANEL:Refresh()
	local dupe = self.Dupe

	if ( dupe && !dupe.localFile ) then
		self.Secondary:SetButtonText( language.GetPhrase( dupe.subscribed && "ugc.unsubscribe" || "ugc.subscribe" ) )
		self.Tertiary:SetButtonText( language.GetPhrase( "problems.open_on_workshop" ) )
	else
		self.Secondary:SetButtonText( language.GetPhrase( "dupes.delete" ) )
		self.Tertiary:SetButtonText( language.GetPhrase( "dupes.publish" ) )
	end

	local blocked = GModMenuDupesBrowser.WorkshopDisabled()
	self.Deploy:SetDisabled( !dupe || !IsInGame() || ( blocked && !dupe.localFile ) )
	self.Secondary:SetDisabled( !dupe || ( blocked && !dupe.localFile ) )
	self.Tertiary:SetDisabled( !dupe || ( blocked && !dupe.localFile ) )
	self:LayoutInfo()
end

function PANEL:RefreshLocalization()
	self.Deploy:ApplyLocalizedText()
	self:Refresh()
end

function PANEL:ConfirmDelete()
	local dupe = self.Dupe
	if ( !dupe || !dupe.localFile ) then return end

	local popup = GModMenuContext.GetPopup( "dupeConfirm" )
	if ( !IsValid( popup ) ) then return end

	popup:SetRequest(
		dupe.title,
		language.GetPhrase( "addons.cannotundo" ),
		language.GetPhrase( "dupes.delete" ),
		function()
			if ( GModMenuDupesBrowser.DeleteLocal( dupe.id ) && self.OnChanged ) then self.OnChanged() end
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

	self.Deploy:SetPos( pad, buttonY )
	self.Deploy:SetSize( math.max( 0, w - pad * 2 ), buttonH )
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
	local dupe = self.Dupe

	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Panel )

	if ( !dupe ) then
		draw.SimpleText( language.GetPhrase( "dupes" ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		return
	end

	if ( GModMenuDupesBrowser.WorkshopDisabled() && !dupe.localFile ) then
		draw.SimpleText( language.GetPhrase( "ugc.disabled" ), t.Fonts.Control, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		return
	end

	local previewSize = math.min( w - pad * 2, cfg.DetailsPreview )
	local previewX = math.floor( ( w - previewSize ) / 2 )
	GModMenuDupesBrowser.DrawPreview( GModMenuDupesBrowser.GetIcon( dupe.id ), previewX, pad, previewSize )

	local titleY = pad + previewSize + ng.ControlGap
	local status = dupe.localFile && "LOCAL" || "WS"
	local chipFont = t.Fonts.Body
	local chipW = GModMenuLayout.SnapEven( GModMenuLayout.MeasureTextWidth( status, chipFont ) + ng.HeaderInset )
	local chipFill = dupe.localFile && cfg.StatusOn || ng.CategoryActive
	draw.RoundedBox( ng.SmallRadius, w - pad - chipW, titleY, chipW, cfg.ChipHeight, chipFill )
	draw.SimpleText( status, chipFont, w - pad - chipW / 2, titleY + cfg.ChipHeight / 2, dupe.localFile && t.Colors.White || ng.Text, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
end

vgui.Register( "GModMenuDupesDetails", PANEL, "EditablePanel" )
