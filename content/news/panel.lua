local function PlainText( value )

	if ( !isstring( value ) ) then return "" end

	local text = value
	text = text:gsub( "<br%s*/?>", "\n" )
	text = text:gsub( "</p%s*>", "\n" )
	text = text:gsub( "<[^>]+>", "" )
	text = text:gsub( "&quot;", "\"" )
	text = text:gsub( "&apos;", "'" )
	text = text:gsub( "&nbsp;", " " )
	text = text:gsub( "&amp;", "&" )
	text = text:gsub( "\n%s*\n", "\n" )

	return text:gsub( "^%s+", "" ):gsub( "%s+$", "" )

end

local function WrapText( text, font, maxWidth )

	local lines = {}
	local line = ""

	for word in string.gmatch( text or "", "%S+" ) do
		local candidate = line == "" and word or line .. " " .. word

		if ( GModMenuLayout.MeasureTextWidth( candidate, font ) <= maxWidth || line == "" ) then
			line = candidate
		else
			table.insert( lines, line )
			line = word
		end
	end

	if ( line != "" ) then table.insert( lines, line ) end
	return lines

end

local function DrawCover( mat, w, h )

	local mw, mh = mat:Width(), mat:Height()

	if ( mw > 0 && mh > 0 ) then
		local target = w / h
		local source = mw / mh
		local u0, v0, u1, v1 = 0, 0, 1, 1

		if ( source > target ) then
			local used = target / source
			u0 = ( 1 - used ) / 2
			u1 = u0 + used
		else
			local used = source / target
			v0 = ( 1 - used ) / 2
			v1 = v0 + used
		end

		surface.DrawTexturedRectUV( 0, 0, w, h, u0, v0, u1, v1 )
	else
		surface.DrawTexturedRect( 0, 0, w, h )
	end

end

local function PaintOverlay( overlay, w, h )

	local self = overlay:GetParent()
	if ( !IsValid( self ) ) then return end

	local t = GModMenuTheme
	local ih = self.ImageHeight
	local item = self.Items[ self.Current + 1 ]

	if ( item ) then
		local maxTextW = w - t.News.CaptionPad * 2
		local title = GModMenuLayout.TruncateText( PlainText( item.Title ), t.Fonts.Title, maxTextW )
		local summary = WrapText( PlainText( item.SummaryHtml or item.Summary ), t.Fonts.Body, maxTextW )

		surface.SetFont( t.Fonts.Title )
		local _, titleH = surface.GetTextSize( title )
		surface.SetFont( t.Fonts.Body )
		local _, summaryH = surface.GetTextSize( "Wg" )

		local lineCount = math.min( #summary, 2 )
		local lineStep = summaryH + t.Spacing.XS
		local captionLimit = GModMenuLayout.SnapEven( ih * 0.6 )

		while ( lineCount > 0 && t.News.CaptionPad * 2 + titleH + t.Spacing.S + lineCount * lineStep > captionLimit ) do
			lineCount = lineCount - 1
		end

		local captionH = t.News.CaptionPad * 2 + titleH
		if ( lineCount > 0 ) then captionH = captionH + t.Spacing.S + lineCount * lineStep end
		captionH = math.min( captionH, captionLimit )

		draw.RoundedBoxEx( t.Radius, 0, ih - captionH, w, captionH, t.Colors.Caption, false, false, true, true )

		local y = ih - captionH + t.News.CaptionPad
		draw.SimpleText( title, t.Fonts.Title, w - t.News.CaptionPad, y, t.Colors.White, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_TOP )
		y = y + titleH + t.Spacing.S

		for i = 1, lineCount do
			draw.SimpleText( summary[ i ], t.Fonts.Body, w - t.News.CaptionPad, y, t.Colors.Paper, draw.TEXT_ALIGN_RIGHT, draw.TEXT_ALIGN_TOP )
			y = y + lineStep
		end
	end

	local ds = t.News.DotSize
	local dg = t.News.DotGap
	local x = w

	for i = #self.Items, 1, -1 do
		x = x - ds - dg
		local color = t.Colors.NewsDot

		if ( GModMenuNewsFeed.IsNew( self.Items[ i ] ) ) then color = t.Colors.NewsDotNew end
		if ( i - 1 == self.Current ) then
			color = GModMenuNewsFeed.IsNew( self.Items[ i ] ) and t.Colors.NewsDotSelectedNew or t.Colors.NewsDotSelected
		end

		draw.RoundedBox( t.Spacing.XS, x, ih + t.News.DotTop, ds, ds, color )
	end

end

local PANEL = {}

function PANEL:Init()

	self:SetMouseInputEnabled( true )
	self.Current = 0
	self.Items = {}
	self.Image = nil
	self.ImageUrl = nil
	self.UseHTML = false
	self.ImageHeight = 1

	self.ImageHTML = vgui.Create( "DHTML", self )
	self.ImageHTML:SetMouseInputEnabled( false )
	self.ImageHTML:SetKeyboardInputEnabled( false )
	self.ImageHTML:SetZPos( 1 )

	self.Overlay = vgui.Create( "EditablePanel", self )
	self.Overlay:SetMouseInputEnabled( false )
	self.Overlay:SetZPos( 2 )
	self.Overlay.Paint = PaintOverlay

	self:RefreshFromStore()

end

function PANEL:RefreshFromStore()

	self.Items = GModMenuNewsFeed.GetList()
	if ( self.Current >= #self.Items ) then self.Current = 0 end
	self:UpdateBannerImage()
	self:InvalidateLayout()

end

function PANEL:UpdateBannerImage()

	self.Image = nil
	self.UseHTML = false

	local item = self.Items[ self.Current + 1 ]
	if ( !item ) then
		self.ImageUrl = nil
		self.ImageHTML:SetHTML( "" )
		return
	end

	local normalized = GModMenuNewsFeed.NormalizeURL( item.HeaderImage or item.headerimage or item.image )
	if ( !normalized ) then
		self.ImageUrl = nil
		self.ImageHTML:SetHTML( "" )
		self.Image = GModMenuAssets.GetIcon( "whatsnew" )
		return
	end

	self.UseHTML = true
	if ( self.ImageUrl != normalized ) then
		self.ImageUrl = normalized
		self.ImageHTML:SetHTML( GModMenuNewsMarkup.BuildCoverDocument( normalized, GModMenuTheme.Radius ) )
	end

end

function PANEL:SelectNewsDot( index )

	if ( index < 1 || index > #self.Items ) then return end

	self.Current = index - 1
	self:UpdateBannerImage()

end

function PANEL:PerformLayout()

	local t = GModMenuTheme
	local w, h = self:GetSize()
	self.ImageHeight = math.max( 1, h - t.News.DotTop - t.News.DotSize )

	self.ImageHTML:SetPos( 0, 0 )
	self.ImageHTML:SetSize( w, self.ImageHeight )
	self.Overlay:SetPos( 0, 0 )
	self.Overlay:SetSize( w, h )

end

function PANEL:Paint( w, h )

	local ih = self.ImageHeight
	local t = GModMenuTheme

	draw.RoundedBox( t.Radius, 0, t.Spacing.XS, w, ih, t.Colors.Shadow )
	draw.RoundedBox( t.Radius, 0, 0, w, ih, t.Colors.Card )

	if ( !self.UseHTML ) then
		local image = GModMenuAssets.IsMaterialReady( self.Image ) and self.Image or GModMenuAssets.GetIcon( "whatsnew" )
		if ( GModMenuAssets.IsMaterialReady( image ) ) then
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( image )
			DrawCover( image, w, ih )
		end
	end

end

function PANEL:OnCursorEntered()
	self:SetCursor( "hand" )
end

function PANEL:OnCursorExited()
	self:SetCursor( "arrow" )
end

function PANEL:OnMousePressed( mouse )

	if ( mouse == MOUSE_RIGHT ) then
		self:SelectNewsDot( ( ( self.Current + 1 ) % math.max( 1, #self.Items ) ) + 1 )
		return
	end

	if ( mouse == MOUSE_MIDDLE ) then
		self:SelectNewsDot( ( self.Current - 1 + #self.Items ) % math.max( 1, #self.Items ) + 1 )
		return
	end

	if ( mouse != MOUSE_LEFT ) then return end

	local mx, my = gui.MousePos()
	mx, my = self:ScreenToLocal( mx, my )
	local t = GModMenuTheme
	local ih = self.ImageHeight
	local ds = t.News.DotSize
	local dg = t.News.DotGap
	local x = self:GetWide()

	if ( my > ih && my < ih + t.News.DotTop + ds ) then
		for i = #self.Items, 1, -1 do
			x = x - ds - dg
			if ( mx >= x && mx <= x + ds ) then
				self:SelectNewsDot( i )
				return
			end
		end
		return
	end

	local item = self.Items[ self.Current + 1 ]
	GModMenuNewsFeed.OpenItem( item )

end



vgui.Register( "GModMenuNewsPanel", PANEL, "EditablePanel" )
