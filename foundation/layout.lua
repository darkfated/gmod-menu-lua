local Layout = {}

local function SnapEven( value )
	return math.floor( ( value or 0 ) / 2 ) * 2
end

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

function Layout.SnapEven( value )
	return SnapEven( value )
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

function Layout.GetNewGameMetrics()

	local m = Layout.GetMetrics()
	local t = GModMenuTheme.NewGame

	local top = t.Edge
	local height = math.max( 160, SnapEven( m.screenHeight - m.bottomInset - t.Edge ) )
	local settingsW = t.SettingsWidth
	local categoryW = t.CategoryWidth
	local pad = t.Pad
	local minRowW = t.MapRowMinWidth + pad * 2

	local function MapWidth()
		return m.screenWidth - t.Edge * 2 - settingsW - t.Gap
	end

	local minMapW = categoryW + pad * 2 + t.ContentGap + minRowW
	if ( MapWidth() < minMapW ) then
		settingsW = math.max( t.SettingsMinWidth, settingsW - ( minMapW - MapWidth() ) )
	end
	if ( MapWidth() < minMapW ) then
		categoryW = math.max( t.CategoryMinWidth, categoryW - ( minMapW - MapWidth() ) )
	end

	local mapW = MapWidth()
	local gridW = math.max( minRowW, mapW - pad * 2 - categoryW - t.ContentGap )
	local rowW = math.max( t.MapRowMinWidth, SnapEven( gridW - pad * 2 ) )

	return {
		y = top,
		height = height,
		edge = t.Edge,
		gap = t.Gap,
		pad = pad,
		row = t.Row,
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
		settingsX = m.screenWidth - t.Edge - settingsW,
		settingsY = top,
		settingsW = settingsW,
		settingsH = height,
		mapRowW = rowW,
		mapRowH = t.MapRowHeight,
		mapRowGap = t.MapRowGap
	}

end

function Layout.GetMultiplayerMetrics()

	local m = Layout.GetMetrics()
	local s = GModMenuTheme.Servers
	local edge = s.Edge
	local gap = s.Gap
	local contentX = edge + s.RailWidth + gap
	local contentW = math.max( 0, m.screenWidth - edge - contentX )

	local settingsW = GModMenuTheme.NewGame.SettingsWidth
	local detailW = math.min( settingsW, math.floor( contentW * 0.4 ) )
	detailW = SnapEven( math.max( 0, detailW ) )
	if ( detailW > 0 && contentW - detailW - gap < 240 ) then detailW = math.max( 0, contentW - 240 - gap ) end
	detailW = SnapEven( detailW )

	local listW = math.max( 0, contentW - detailW - ( detailW > 0 && gap or 0 ) )
	local toolbarY = edge
	local bodyY = edge
	local height = math.max( 160, m.screenHeight - m.bottomInset - bodyY )

	return {
		edge = edge,
		gap = gap,
		railX = edge,
		railY = edge,
		railW = s.RailWidth,
		railH = math.max( 0, m.screenHeight - m.bottomInset - edge ),
		toolbarX = contentX,
		toolbarY = toolbarY,
		toolbarW = contentW,
		toolbarH = s.ToolbarHeight,
		listX = contentX,
		listY = bodyY,
		listW = listW,
		listH = height,
		detailX = detailW > 0 && contentX + listW + gap or 0,
		detailY = bodyY,
		detailW = detailW,
		detailH = height
	}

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

GModMenuLayout = Layout
