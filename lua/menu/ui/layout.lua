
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
	local t = GModMenu.Theme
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

function Layout.IsNarrowDetails()

	return ScrW() <= 1024

end

function Layout.GetContentMetrics()

	local m = Layout.GetMetrics()
	local ng = GModMenu.Theme.NewGame

	local edge = SnapEven( math.Clamp( m.screenWidth * 0.02, ng.Edge, ng.Edge * 2 ) )
	local gap = ng.Gap
	local top = edge
	local height = math.max( 200, SnapEven( m.screenHeight - top - m.bottomInset ) )
	local usable = math.max( 0, m.screenWidth - edge * 2 - gap * 2 )

	local railW = SnapEven( math.Clamp( m.screenWidth * 0.16, 190, 260 ) )
	local detailsW = SnapEven( math.Clamp( m.screenWidth * 0.21, 260, 340 ) )
	railW = math.min( railW, math.floor( usable * 0.34 ) )
	detailsW = math.min( detailsW, math.floor( usable * 0.38 ) )

	local catalogW = math.max( 0, usable - railW - detailsW )

	return {
		screenWidth = m.screenWidth,
		edge = edge,
		gap = gap,
		top = top,
		height = height,
		railX = edge,
		railY = top,
		railW = railW,
		railH = height,
		catalogX = edge + railW + gap,
		catalogY = top,
		catalogW = catalogW,
		catalogH = height,
		detailsX = m.screenWidth - edge - detailsW,
		detailsY = top,
		detailsW = detailsW,
		detailsH = height
	}

end

function Layout.GetFallbackPopupPosition( margin, height )

	local metrics = Layout.GetMetrics()
	return metrics.screenWidth - margin - GModMenu.Theme.Spacing.M, metrics.screenHeight - metrics.bottomInset - height - GModMenu.Theme.Spacing.M

end

function Layout.MeasureTextWidth( text, font )

	surface.SetFont( font or GModMenu.Theme.Fonts.Body )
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

function Layout.DrawHoverScrolledText( panel, text, font, x, y, w, color, alignY, margin )

	text = text or ""
	margin = margin or 12

	surface.SetFont( font or GModMenu.Theme.Fonts.Body )
	local textW, textH = surface.GetTextSize( text )

	if ( textW <= w ) then
		draw.SimpleText( text, font, x, y, color, draw.TEXT_ALIGN_LEFT, alignY )
		return
	end

	local mx, my = panel:ScreenToLocal( gui.MouseX(), gui.MouseY() )
	local top = y - math.ceil( textH * 0.5 ) - 2
	local bottom = y + math.ceil( textH * 0.5 ) + 2
	local hovered = mx >= x && mx <= x + w && my >= top && my <= bottom
	if ( !hovered ) then
		draw.SimpleText( Layout.TruncateText( text, font, w ), font, x, y, color, draw.TEXT_ALIGN_LEFT, alignY )
		return
	end

	local left = x + margin
	local right = x + w - margin
	local frac = 0
	if ( right > left ) then
		frac = math.Clamp( ( mx - left ) / ( right - left ), 0, 1 )
	elseif ( mx >= x + w * 0.5 ) then
		frac = 1
	end

	local offset = ( textW - w ) * frac
	local sx = panel:LocalToScreen( x, 0 )
	local _, sy = panel:LocalToScreen( 0, y )
	local clipTop = sy - math.ceil( textH * 0.5 ) - 2
	local clipBottom = sy + math.ceil( textH * 0.5 ) + 2

	render.SetScissorRect( sx, clipTop, sx + w, clipBottom, true )
	draw.SimpleText( text, font, x - offset, y, color, draw.TEXT_ALIGN_LEFT, alignY )
	render.SetScissorRect( 0, 0, 0, 0, false )

end

function Layout.WrapText( text, font, maxWidth )

	surface.SetFont( font or GModMenu.Theme.Fonts.Body )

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

function Layout.GetTileGrid( scroll )

	local t = GModMenu.Theme
	local cfg = t.Addons
	local pad = t.NewGame.Pad
	local gap = cfg.TileGap
	local available = math.max( 1, scroll:GetListWidth( 0, pad ) )
	local availableH = math.max( 1, scroll:GetTall() - pad * 2 )
	local columns = math.max( 1, math.floor( ( available + gap ) / ( cfg.TileMinWidth + gap ) ) )
	columns = math.min( columns, 16 )
	local tileW = math.max( 1, math.floor( ( available - gap * ( columns - 1 ) ) / columns ) )
	local rows = math.max( 1, math.floor( ( availableH + gap ) / ( tileW + gap ) + 0.5 ) )
	rows = math.min( rows, 8 )
	local tileH = math.max( 1, math.floor( ( availableH - gap * ( rows - 1 ) ) / rows ) )

	return {
		w = tileW,
		h = tileH,
		gap = gap,
		stepY = tileH + gap,
		available = available,
		availableH = availableH,
		columns = columns,
		rows = rows
	}

end

function Layout.GetTileColumn( grid, column )

	local span = grid.available + grid.gap
	local left = math.floor( column * span / grid.columns )
	local right = math.floor( ( column + 1 ) * span / grid.columns ) - grid.gap
	return GModMenu.Theme.NewGame.Pad + left, math.max( 1, right - left )

end

function Layout.FormatScore( value )

	value = math.floor( tonumber( value ) or 0 )
	if ( value > 0 ) then return "+" .. value end
	return tostring( value )

end

GModMenu.Layout = Layout
