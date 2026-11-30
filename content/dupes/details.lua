local function DrawLines( text, x, y, maxW, lineH, maxLines, font, color )
	surface.SetFont( font )

	local lines = {}
	local line = ""
	for word in string.gmatch( text or "", "%S+" ) do
		local candidate = line == "" && word || line .. " " .. word
		if ( surface.GetTextSize( candidate ) <= maxW ) then
			line = candidate
		else
			if ( line != "" ) then table.insert( lines, line ) end
			line = word
		end
	end
	if ( line != "" ) then table.insert( lines, line ) end

	for id, value in ipairs( lines ) do
		if ( id > maxLines ) then break end
		draw.SimpleText( GModMenuLayout.TruncateText( value, font, maxW ), font, x, y + ( id - 1 ) * lineH, color, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_TOP )
	end
end

local PANEL = {}

function PANEL:Init()
	local ng = GModMenuTheme.NewGame

	self:SetMouseInputEnabled( true )
	self.Dupe = nil
	self.OnChanged = nil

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
	self:Refresh()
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

	local title = GModMenuLayout.TruncateText( dupe.title, t.Fonts.Title, math.max( 0, w - pad * 2 - chipW - ng.ControlGap ) )
	draw.SimpleText( title, t.Fonts.Title, pad, titleY + cfg.ChipHeight / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	local sourceValue = dupe.localFile && dupe.file || ( dupe.wsid != "" && dupe.wsid || language.GetPhrase( "steam_workshop" ) )
	local author = dupe.author != "" && dupe.author || ( dupe.localFile && language.GetPhrase( "dupes.local" ) || language.GetPhrase( "ugc.loading" ) )
	local rows = {
		{ label = language.GetPhrase( "steam_workshop" ), value = sourceValue },
		{ label = "Author", value = author }
	}

	local rowY = titleY + cfg.ChipHeight + ng.ControlGap
	local buttonY = h - pad - ng.ButtonHeight * 3 - ng.ControlGap * 2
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

	local descriptionY = rowY + math.min( #rows, maxRows ) * ng.CaptionHeight + ng.ControlGap
	local descriptionH = math.max( 0, buttonY - descriptionY - ng.ControlGap )
	DrawLines( dupe.description, pad, descriptionY, math.max( 0, w - pad * 2 ), ng.CaptionHeight, math.max( 0, math.floor( descriptionH / ng.CaptionHeight ) ), ng.ControlFont, ng.Label )
end

vgui.Register( "GModMenuDupesDetails", PANEL, "EditablePanel" )
