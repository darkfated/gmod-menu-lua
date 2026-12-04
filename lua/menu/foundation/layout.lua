
local Layout = {}

function Layout.SnapEven( value )

	return math.floor( ( value or 0 ) / 2 ) * 2

end

local SnapEven = Layout.SnapEven

local function IsCompactWidth()

	return ScrW() <= 1180

end

local function IsTinyWidth()

	return ScrW() <= 780

end

local function IsShortHeight()

	return ScrH() <= 660

end

local function IsVeryShortHeight()

	return ScrH() <= 500

end

function Layout.GetMetrics()

	local screenWidth, screenHeight = ScrW(), ScrH()
	local t = GModMenuTheme
	local veryShortHeight = IsVeryShortHeight()
	local shortHeight = IsShortHeight() or veryShortHeight
	local tinyWidth = IsTinyWidth()
	local compactWidth = IsCompactWidth() or shortHeight

	local bottomInset = t.Nav.SafeBottom
	local actionsWidth = SnapEven( t.News.ActionsWidth )
	local actionsGap = t.News.ActionsGap

	local sidePad = tinyWidth and 16 or SnapEven( math.Clamp( screenWidth * 0.04, t.Rail.XMin, t.Rail.XMax ) )
	local railWidth = tinyWidth and SnapEven( math.Clamp( screenWidth * 0.36, 150, 210 ) ) or SnapEven( math.Clamp( screenWidth * 0.2, 220, 320 ) )
	railWidth = math.min( railWidth, math.max( 140, screenWidth - sidePad * 2 ) )

	local railY = veryShortHeight and 16 or tinyWidth and 30 or SnapEven( math.Clamp( screenHeight * 0.075, t.Rail.YMin, t.Rail.YMax ) )
	local brandHeight = 0
	if ( !tinyWidth && !veryShortHeight ) then brandHeight = SnapEven( math.Clamp( screenHeight * 0.15, 80, t.Rail.LogoMaxHeight ) ) end

	local itemHeight = veryShortHeight and 28 or shortHeight and 32 or math.min( 40, t.Rail.ItemHeight )
	local groupGap = veryShortHeight and t.Spacing.M or t.Spacing.M * 2

	local newsY = veryShortHeight and 36 or tinyWidth and 48 or SnapEven( math.Clamp( screenHeight * 0.09, t.News.TopMin, t.News.TopMax ) )
	local newsRight = tinyWidth and t.News.RightMin or SnapEven( math.Clamp( screenWidth * 0.045, t.News.RightMin, t.News.RightMax ) )
	local newsWidth = tinyWidth and math.min( SnapEven( screenWidth - sidePad * 2 ), 320 ) or SnapEven( math.Clamp( screenWidth * 0.38, t.News.WidthMin, t.News.WidthMax ) )
	newsWidth = math.min( newsWidth, math.max( 180, screenWidth - railWidth - sidePad - newsRight - actionsWidth - actionsGap - t.Spacing.M ) )

	local availableHeight = math.max( 90, screenHeight - bottomInset - newsY - t.Spacing.M )
	local bannerHeight = SnapEven( newsWidth * 0.5 )
	if ( bannerHeight > availableHeight ) then
		bannerHeight = SnapEven( math.max( t.Rail.ItemHeight * 2, availableHeight ) )
		newsWidth = math.min( newsWidth, bannerHeight * 2 )
	end

	local newsX = screenWidth - newsRight - actionsWidth - actionsGap - newsWidth
	if ( !tinyWidth ) then newsX = math.max( newsX, sidePad + railWidth + t.Spacing.M ) end
	local actionsX = screenWidth - newsRight - actionsWidth

	local problemsGap = t.Spacing.M * 2
	local problemsY = newsY + bannerHeight + problemsGap
	local problemsW = newsWidth + actionsGap + actionsWidth
	local problemsH = math.max( 140, screenHeight - bottomInset - problemsY - t.Spacing.M )

	return {
		screenWidth = screenWidth,
		screenHeight = screenHeight,
		bottomInset = bottomInset,
		sidePad = sidePad,
		railX = sidePad,
		railY = railY,
		railWidth = railWidth,
		brandHeight = brandHeight,
		itemHeight = itemHeight,
		groupGap = groupGap,
		optionFont = t.Fonts.Menu,
		newsX = math.max( 0, newsX ),
		newsY = newsY,
		newsWidth = newsWidth,
		newsHeight = bannerHeight,
		newsBannerHeight = bannerHeight,
		actionsX = math.max( 0, actionsX ),
		actionsY = newsY,
		actionsWidth = actionsWidth,
		actionsHeight = bannerHeight,
		problemsX = math.max( 0, newsX ),
		problemsY = problemsY,
		problemsW = problemsW,
		problemsH = problemsH,
		compactWidth = compactWidth,
		tinyWidth = tinyWidth,
		shortHeight = shortHeight,
		veryShortHeight = veryShortHeight
	}

end

function Layout.IsNarrowLayout()

	return ScrW() <= 800 || ScrH() <= 600

end

function Layout.GetContentMetrics( showSidePanel )

	local m = Layout.GetMetrics()
	local t = GModMenuTheme.NewGame

	local narrow = Layout.IsNarrowLayout()
	local top = t.Edge
	local height = math.max( 160, SnapEven( m.screenHeight - m.bottomInset - t.Edge ) )
	local settingsW = showSidePanel && t.SettingsWidth || 0
	local categoryW = t.CategoryWidth
	local pad = t.Pad
	local minRowW = t.MapRowMinWidth + pad * 2

	if ( narrow ) then
		if ( showSidePanel ) then
			settingsW = m.screenWidth - t.Edge * 2
			categoryW = 0
		else
			settingsW = 0
		end
	end

	local function MapWidth()

		return math.max( 0, m.screenWidth - t.Edge * 2 - settingsW - ( settingsW > 0 && t.Gap || 0 ) )

	end

	if ( settingsW > 0 && !narrow ) then
		local minMapW = categoryW + pad * 2 + t.ContentGap + minRowW
		if ( MapWidth() < minMapW ) then
			settingsW = math.max( t.SettingsMinWidth, settingsW - ( minMapW - MapWidth() ) )
		end
		if ( MapWidth() < minMapW ) then
			categoryW = math.max( t.CategoryMinWidth, categoryW - ( minMapW - MapWidth() ) )
		end
	end

	local mapW = MapWidth()
	local gridW = math.max( 0, mapW - pad * 2 - categoryW - ( categoryW > 0 && t.ContentGap || 0 ) )
	local rowW = math.max( t.MapRowMinWidth, SnapEven( math.max( minRowW, gridW - pad * 2 ) ) )

	return {
		y = top,
		height = height,
		edge = t.Edge,
		gap = t.Gap,
		pad = pad,
		row = t.Row,
		narrow = narrow,
		mapX = t.Edge,
		mapY = top,
		mapW = mapW,
		mapH = height,
		categoryX = t.Edge + pad,
		categoryY = top + pad,
		categoryW = categoryW,
		categoryH = height - pad * 2,
		gridX = t.Edge + pad + categoryW + t.ContentGap,
		gridY = top + pad,
		gridW = gridW,
		gridH = height - pad * 2,
		settingsX = settingsW > 0 && m.screenWidth - t.Edge - settingsW || 0,
		settingsY = top,
		settingsW = settingsW,
		settingsH = height,
		mapRowW = rowW,
		mapRowH = t.MapRowHeight,
		mapRowGap = t.MapRowGap
	}

end

function Layout.ApplySidePanelFrame( panel, backButton, metrics )

	local ng = GModMenuTheme.NewGame
	local buttonHeight = ng.ButtonHeight
	local gap = ng.ControlGap
	local buttonWidth = math.max( 120, backButton:GetContentWidth( ng.Pad ) )

	backButton:SetPos( metrics.settingsX, metrics.settingsY )
	backButton:SetSize( buttonWidth, buttonHeight )
	panel:ApplyFrame( metrics.settingsX, metrics.settingsY + buttonHeight + gap, metrics.settingsW, math.max( 0, metrics.settingsH - buttonHeight - gap ) )

end

function Layout.GetFallbackPopupPosition( margin, height )

	local metrics = Layout.GetMetrics()
	return metrics.screenWidth - margin - GModMenuTheme.Spacing.M, metrics.screenHeight - metrics.bottomInset - height - GModMenuTheme.Spacing.M

end

function Layout.MeasureTextWidth( text, font )

	surface.SetFont( font or GModMenuTheme.Fonts.Body )
	return surface.GetTextSize( text or "" )

end

function Layout.TruncateText( text, font, maxWidth )

	text = text or ""
	if ( Layout.MeasureTextWidth( text, font ) <= maxWidth ) then return text end

	local ellipsis = "..."
	local result = text
	while ( #result > #ellipsis && Layout.MeasureTextWidth( result .. ellipsis, font ) > maxWidth ) do
		result = result:sub( 1, -2 )
	end

	return result .. ellipsis

end

function Layout.WrapText( text, font, maxWidth )

	surface.SetFont( font or GModMenuTheme.Fonts.Body )

	local lines = {}
	local line = ""
	for word in string.gmatch( text or "", "%S+" ) do
		local candidate = line == "" && word || line .. " " .. word
		if ( surface.GetTextSize( candidate ) <= maxWidth ) then
			line = candidate
		else
			if ( line != "" ) then table.insert( lines, line ) end
			line = word
		end
	end
	if ( line != "" ) then table.insert( lines, line ) end

	return lines

end

function Layout.GetTileGrid( scroll, columns, rows )

	local t = GModMenuTheme
	local pad = t.NewGame.Pad
	local gap = t.Addons.TileGap
	local bar = scroll:GetVBar()
	local available = math.max( gap * ( columns - 1 ) + 1, scroll:GetWide() - bar:GetWide() - t.ScrollGap - pad * 2 )
	local availableH = math.max( gap * ( rows - 1 ) + 1, scroll:GetTall() - pad * 2 )
	local tileW = math.max( 1, math.floor( ( available - gap * ( columns - 1 ) ) / columns ) )
	local tileH = math.max( 1, math.floor( ( availableH - gap * ( rows - 1 ) ) / rows ) )
	local rowW = columns * tileW + gap * ( columns - 1 )

	return {
		w = tileW,
		h = tileH,
		x = pad + math.max( 0, math.floor( ( available - rowW ) / 2 ) ),
		gap = gap,
		stepX = tileW + gap,
		stepY = tileH + gap,
		available = available,
		availableH = availableH
	}

end

function Layout.FormatScore( value )

	value = math.floor( tonumber( value ) or 0 )
	if ( value > 0 ) then return "+" .. value end
	return tostring( value )

end

GModMenuLayout = Layout
