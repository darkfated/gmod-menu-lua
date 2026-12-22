
local Details = {}

local function CanVote( panel )

	local record = panel.Record
	return !panel.DetailsDisabled && record && !record.localFile && panel.DetailsBrowser.WorkshopDisabled() != true

end

function Details.Init( panel, browser, emptyText, disabledText )

	local t = GModMenu.Theme
	local ng = t.NewGame

	panel:SetMouseInputEnabled( true )
	panel.Record = nil
	panel.OnChanged = nil
	panel.DetailsBrowser = browser
	panel.DetailsEmptyText = emptyText
	panel.DetailsDisabledText = disabledText
	panel.DetailsDisabled = false
	panel.TitleLines = {}
	panel.RowData = {}
	panel.DescriptionLines = {}

	panel.InfoScroll = vgui.Create( "GModMenuScrollPanel", panel )
	panel.InfoScroll.Paint = function() end
	panel.Info = vgui.Create( "EditablePanel", panel.InfoScroll:GetCanvas() )
	panel.Info.Paint = function( _, w, h ) Details.DrawInfo( panel, w, h ) end

	panel.Like = vgui.Create( "GModMenuButton", panel )
	panel.Like:UsePopupStyle( true )
	panel.Like:SetFont( ng.ControlFont )
	panel.Like:SetButtonText( "Like" )
	panel.Like.Action = function() Details.Vote( panel, true ) end

	panel.Unlike = vgui.Create( "GModMenuButton", panel )
	panel.Unlike:UsePopupStyle( true )
	panel.Unlike:SetFont( ng.ControlFont )
	panel.Unlike:SetButtonText( "Unlike" )
	panel.Unlike.Action = function() Details.Vote( panel, false ) end

end

function Details.SetRecord( panel, record )

	local same = panel.Record && record && panel.Record.id == record.id
	panel.Record = record
	if ( !same ) then panel.InfoScroll:GetVBar():SetScroll( 0 ) end
	panel:Refresh()

end

function Details.Vote( panel, value )

	local record = panel.Record
	if ( !CanVote( panel ) || record.vote == value ) then return end
	if ( panel.DetailsBrowser.SetVote( record.id, value ) && panel.OnChanged ) then panel.OnChanged() end

end

function Details.UpdateVotes( panel )

	local record = panel.Record
	local canVote = CanVote( panel )
	if ( !canVote ) then
		panel.Like:SetVisible( false )
		panel.Unlike:SetVisible( false )
		return
	end

	panel.Like:SetVisible( true )
	panel.Unlike:SetVisible( true )
	panel.Like.Active = record.vote == true
	panel.Unlike.Active = record.vote == false
	panel.Like:SetDisabled( record.vote == true )
	panel.Unlike:SetDisabled( record.vote == false )

end

function Details.LayoutInfo( panel )

	local record = panel.Record
	if ( !record || panel.DetailsDisabled || panel.InfoScroll:GetWide() <= 0 ) then
		panel.InfoScroll:SetVisible( false )
		return
	end

	local t = GModMenu.Theme
	local ng = t.NewGame
	local cfg = t.Addons
	local bar = panel.InfoScroll:GetVBar()
	local infoW = math.max( 0, panel.InfoScroll:GetWide() - bar:GetWide() - t.ScrollGap )
	local pad = cfg.DetailsPad
	local wrapW = math.max( 0, infoW - pad * 2 )
	local titleFont = t.Fonts.Tab
	local labelFont = t.Fonts.Control
	local valueFont = t.Fonts.Control
	local descFont = t.Fonts.Control
	local rowH = ng.ButtonHeight - ng.ControlSubGap
	local descH = ng.CaptionHeight

	panel.TitleLines = GModMenu.Layout.WrapText( record.title, titleFont, wrapW )
	panel.RowData = panel:DetailRows()
	panel.DescriptionLines = GModMenu.Layout.WrapText( record.description, descFont, wrapW )

	local contentH = #panel.TitleLines * rowH
	if ( #panel.RowData > 0 ) then contentH = contentH + ng.ControlGap + #panel.RowData * rowH end
	if ( #panel.DescriptionLines > 0 ) then contentH = contentH + ng.ControlGap + #panel.DescriptionLines * descH end
	contentH = contentH + pad

	panel.Info:SetPos( 0, 0 )
	panel.Info:SetSize( infoW, contentH )
	panel.InfoScroll:GetCanvas():SetTall( contentH )
	panel.InfoScroll:SetVisible( true )

end

function Details.DrawInfo( panel, w, h )

	local t = GModMenu.Theme
	local ng = t.NewGame
	local cfg = t.Addons
	local pad = cfg.DetailsPad
	local titleFont = t.Fonts.Tab
	local labelFont = t.Fonts.Control
	local valueFont = t.Fonts.Control
	local descFont = t.Fonts.Control
	local rowH = ng.ButtonHeight - ng.ControlSubGap
	local descH = ng.CaptionHeight
	local y = 0

	for id, line in ipairs( panel.TitleLines ) do
		draw.SimpleText( line, titleFont, pad, y + rowH / 2, ng.Text, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		y = y + rowH
	end

	if ( #panel.RowData > 0 ) then y = y + ng.ControlGap end

	local labelMax = math.max( 0, math.floor( w * 0.46 ) - pad )
	for id, row in ipairs( panel.RowData ) do
		local label = GModMenu.Layout.TruncateText( row.label, labelFont, labelMax )
		local labelW = GModMenu.Layout.MeasureTextWidth( label, labelFont )
		local valueLimit = math.max( 0, w - pad * 2 - labelW - ng.ControlGap )
		local value = GModMenu.Layout.TruncateText( row.value, valueFont, valueLimit )

		draw.SimpleText( label, labelFont, pad, y + rowH / 2, ng.Label, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		draw.SimpleText( value, valueFont, w - pad, y + rowH / 2, ng.Text, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_CENTER )
		y = y + rowH
	end

	if ( #panel.DescriptionLines > 0 ) then y = y + ng.ControlGap end

	for id, line in ipairs( panel.DescriptionLines ) do
		draw.SimpleText( line, descFont, pad, y + descH / 2, ng.Label, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		y = y + descH
	end

end

function Details.GetButtonFrame( panel, actions )

	local t = GModMenu.Theme
	local ng = t.NewGame
	local cfg = t.Addons
	local pad = cfg.DetailsPad
	local buttonH = ng.ButtonHeight
	local gap = ng.ControlGap
	local innerW = math.max( 0, panel:GetWide() - pad * 2 )
	local bottomH = buttonH * ( actions + 1 ) + gap * actions

	return pad, innerW, buttonH, gap, panel:GetTall() - pad - bottomH

end

function Details.ApplyFrame( panel, x, y, w, h, actions )

	local t = GModMenu.Theme
	local ng = t.NewGame
	local cfg = t.Addons
	local pad = cfg.DetailsPad
	local gap = ng.ControlGap

	panel:SetPos( x, y )
	panel:SetSize( w, h )

	local px, innerW, buttonH, gap, buttonY = Details.GetButtonFrame( panel, actions )
	local voteW = math.floor( ( innerW - gap ) / 2 )

	panel.Like:SetPos( px, buttonY )
	panel.Like:SetSize( voteW, buttonH )
	panel.Unlike:SetPos( px + voteW + gap, buttonY )
	panel.Unlike:SetSize( innerW - voteW - gap, buttonH )

	local previewSize = math.min( innerW, cfg.DetailsPreview )
	local infoY = pad + previewSize + gap + cfg.ChipHeight + gap
	local infoH = math.max( 0, buttonY - infoY - gap )
	panel.InfoScroll:SetPos( 0, infoY )
	panel.InfoScroll:SetSize( math.max( 0, w ), infoH )

	panel:Refresh()

end

function Details.Paint( panel, w, h )

	local t = GModMenu.Theme
	local ng = t.NewGame
	local cfg = t.Addons
	local pad = cfg.DetailsPad
	local record = panel.Record

	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Panel )

	if ( panel.DetailsDisabled ) then
		draw.SimpleText( language.GetPhrase( panel.DetailsDisabledText ), t.Fonts.Title, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		return
	end

	if ( !record ) then
		draw.SimpleText( language.GetPhrase( panel.DetailsEmptyText ), t.Fonts.Title, w / 2, h / 2, ng.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
		return
	end

	local previewSize = math.min( w - pad * 2, cfg.DetailsPreview )
	local previewX = math.floor( ( w - previewSize ) / 2 )
	GModMenu.Assets.DrawPreview( panel:DetailIcon(), previewX, pad, previewSize )

	local chipY = pad + previewSize + ng.ControlGap
	local chipFont = t.Fonts.Control
	local chipH = cfg.ChipHeight
	local status, statusFill, statusText = panel:DetailStatus()
	local score = GModMenu.Layout.FormatScore( record.score )
	local scoreFill = cfg.StatusNeutral
	if ( ( record.score or 0 ) > 0 ) then scoreFill = cfg.StatusOn
	elseif ( ( record.score or 0 ) < 0 ) then scoreFill = cfg.StatusOff end

	local scoreW = GModMenu.Layout.SnapEven( GModMenu.Layout.MeasureTextWidth( score, chipFont ) + ng.HeaderInset )
	local statusW = GModMenu.Layout.SnapEven( GModMenu.Layout.MeasureTextWidth( status, chipFont ) + ng.HeaderInset )
	local scoreX = w - pad - scoreW
	local statusX = scoreX - ng.ControlGap - statusW

	draw.RoundedBox( ng.SmallRadius, statusX, chipY, statusW, chipH, statusFill )
	draw.SimpleText( status, chipFont, statusX + statusW / 2, chipY + chipH / 2, statusText, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )
	draw.RoundedBox( ng.SmallRadius, scoreX, chipY, scoreW, chipH, scoreFill )
	draw.SimpleText( score, chipFont, scoreX + scoreW / 2, chipY + chipH / 2, t.Colors.White, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )

end

GModMenu.Details = Details
